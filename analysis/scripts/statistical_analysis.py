#!/usr/bin/env python3
"""Statistical analysis of the robustness experiments.

Addresses the reviewers' requests: full standard deviations (replacing the "x%"
placeholder), 95% bootstrap confidence intervals, and paired significance tests
between the original and the semantically-transformed datasets.

For each (version, model, dataset) it recomputes per-run and per-contract
precision/recall/F1 from the raw analysis outputs (same matching rule as
``compute_metrics.py``). It then, for the ``baseline`` version, pairs contracts
between the original dataset and each transformed variant and runs a Wilcoxon
signed-rank test (normal approximation, tie/zero corrected) plus a paired
bootstrap CI on the mean per-contract F1 difference.

Outputs (under --out-dir, default analysis/outputs/stats):
  * per_condition.csv     run-level mean/std + bootstrap CI of P/R/F1
  * paired_tests.csv      original-vs-transformed significance tests
  * figures/*.png         degradation bar charts with error bars

Usage:
  python analysis/scripts/statistical_analysis.py            # auto-discover all
  python analysis/scripts/statistical_analysis.py --version baseline
"""

from __future__ import annotations

import argparse
import csv
import json
import math
import os
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
if repo_root not in sys.path:
    sys.path.insert(0, repo_root)

from analysis import config
from analysis.scripts.compute_metrics import (
    load_json,
    match_predictions,
    find_metadata_path,
)
from analysis.scripts.experiment_runs import list_run_dirs, dataset_prefix

# original -> transformed variants to compare (per dataset family)
COMPARISONS = {
    "curated": ["no_comments", "smartbugs_curated_no_comments_renamed"],
    "solidifi_curated": ["solidifi_no_comments", "solidifi_no_comments_renamed"],
}

MARGIN = 2
MATCH_TYPE = True


def prf(tp: int, fp: int, fn: int) -> tuple[float, float, float]:
    precision = tp / (tp + fp) if (tp + fp) else 0.0
    recall = tp / (tp + fn) if (tp + fn) else 0.0
    f1 = (
        2 * precision * recall / (precision + recall)
        if (precision + recall)
        else 0.0
    )
    return precision, recall, f1


def dataset_root_for(dataset: str) -> str | None:
    return config.DATASET_VARIANTS.get(dataset)


_META_INDEX: dict[str, dict[str, str]] = {}


def metadata_index(root: str) -> dict[str, str]:
    """Build once: {contract_id: metadata_path} for a dataset root."""
    if root in _META_INDEX:
        return _META_INDEX[root]
    index: dict[str, str] = {}
    contracts_dir = Path(root) / "contracts"
    if contracts_dir.is_dir():
        for meta in contracts_dir.glob("*/metadata.json"):
            index[meta.parent.name] = str(meta)
    _META_INDEX[root] = index
    return index


def per_contract_run_counts(run_dir: Path, dataset: str) -> dict[str, tuple[int, int, int]]:
    """Return {contract_id: (tp, fp, fn)} for one run directory."""
    root = dataset_root_for(dataset)
    out: dict[str, tuple[int, int, int]] = {}
    if not root:
        return out
    for out_path in run_dir.glob("*_analysis.json"):
        try:
            data = load_json(str(out_path))
        except Exception:
            continue
        contract_id = data.get("contract_id")
        if not contract_id:
            continue
        preds = data.get("vulnerabilities") or data.get("vulnerabilidades") or []
        meta_path = metadata_index(root).get(contract_id)
        if not meta_path:
            continue
        gts = load_json(meta_path).get("vulnerabilities", [])
        tp, fp, fn, _, _ = match_predictions(preds, gts, MARGIN, MATCH_TYPE)
        out[contract_id] = (tp, fp, fn)
    return out


def collect(version: str, model_dir: str, dataset: str):
    """Return (run_level_prf, per_contract_f1) for a config.

    run_level_prf: list of (P,R,F1) per run (corpus-level)
    per_contract_f1: {contract_id: mean F1 across runs}
    """
    base = Path(config.OUTPUT_DIR) / version / model_dir / dataset
    run_dirs = list_run_dirs(base, include_legacy=True)
    if not run_dirs:
        return [], {}

    run_level = []
    contract_f1_runs: dict[str, list[float]] = defaultdict(list)
    for rd in run_dirs:
        counts = per_contract_run_counts(rd, dataset)
        if not counts:
            continue
        tp = sum(c[0] for c in counts.values())
        fp = sum(c[1] for c in counts.values())
        fn = sum(c[2] for c in counts.values())
        run_level.append(prf(tp, fp, fn))
        for cid, (t, f, n) in counts.items():
            _, _, f1 = prf(t, f, n)
            contract_f1_runs[cid].append(f1)

    per_contract_f1 = {
        cid: float(np.mean(v)) for cid, v in contract_f1_runs.items() if v
    }
    return run_level, per_contract_f1


def bootstrap_ci_mean(values: np.ndarray, n_boot: int = 5000, seed: int = 42):
    if len(values) == 0:
        return (float("nan"), float("nan"))
    rng = np.random.default_rng(seed)
    idx = rng.integers(0, len(values), size=(n_boot, len(values)))
    means = values[idx].mean(axis=1)
    return float(np.percentile(means, 2.5)), float(np.percentile(means, 97.5))


def wilcoxon_signed_rank(diff: np.ndarray):
    """Two-sided Wilcoxon signed-rank test (normal approx, tie/zero corrected).

    Returns (statistic_W, z, p_value, n_effective).
    """
    d = diff[diff != 0]
    n = len(d)
    if n == 0:
        return (0.0, 0.0, 1.0, 0)
    ranks = _rankdata(np.abs(d))
    W_plus = float(np.sum(ranks[d > 0]))
    W_minus = float(np.sum(ranks[d < 0]))
    W = min(W_plus, W_minus)
    mean_w = n * (n + 1) / 4.0
    # tie correction
    _, counts = np.unique(np.abs(d), return_counts=True)
    tie_term = np.sum(counts ** 3 - counts)
    var_w = (n * (n + 1) * (2 * n + 1) - tie_term / 2.0) / 24.0
    if var_w <= 0:
        return (W, 0.0, 1.0, n)
    z = (W - mean_w) / math.sqrt(var_w)
    # continuity correction
    z = (abs(W - mean_w) - 0.5) / math.sqrt(var_w)
    z = -z
    p = 2.0 * _norm_sf(abs(z))
    return (W, z, min(1.0, p), n)


def _rankdata(a: np.ndarray) -> np.ndarray:
    order = np.argsort(a, kind="mergesort")
    ranks = np.empty(len(a), dtype=float)
    sorted_a = a[order]
    i = 0
    while i < len(a):
        j = i
        while j + 1 < len(a) and sorted_a[j + 1] == sorted_a[i]:
            j += 1
        avg = (i + j) / 2.0 + 1.0  # average rank (1-based)
        ranks[order[i : j + 1]] = avg
        i = j + 1
    return ranks


def _norm_sf(x: float) -> float:
    return 0.5 * math.erfc(x / math.sqrt(2.0))


def paired_bootstrap_diff_ci(a: np.ndarray, b: np.ndarray, n_boot=5000, seed=42):
    """CI of mean(a-b) via paired bootstrap."""
    d = a - b
    return bootstrap_ci_mean(d, n_boot=n_boot, seed=seed)


def discover(version_filter: str | None):
    """Yield (version, model_dir, dataset) present under OUTPUT_DIR."""
    out = Path(config.OUTPUT_DIR)
    for vdir in sorted(p for p in out.iterdir() if p.is_dir()):
        version = vdir.name
        if version in {"stats"}:
            continue
        if version_filter and version != version_filter:
            continue
        for mdir in sorted(p for p in vdir.iterdir() if p.is_dir()):
            for ddir in sorted(p for p in mdir.iterdir() if p.is_dir()):
                if (ddir / "runs").is_dir():
                    yield version, mdir.name, ddir.name


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--version", default=None, help="Filter to one version dir.")
    ap.add_argument(
        "--out-dir",
        default=os.path.join(config.OUTPUT_DIR, "stats"),
        help="Where to write CSVs and figures.",
    )
    ap.add_argument("--no-figures", action="store_true")
    args = ap.parse_args()

    out_dir = Path(args.out_dir)
    (out_dir / "figures").mkdir(parents=True, exist_ok=True)

    # 1) Per-condition run-level stats + bootstrap CI over contracts (F1)
    per_condition_rows = []
    cache: dict[tuple[str, str, str], tuple] = {}
    for version, model_dir, dataset in discover(args.version):
        run_level, per_contract_f1 = collect(version, model_dir, dataset)
        cache[(version, model_dir, dataset)] = (run_level, per_contract_f1)
        if not run_level:
            continue
        arr = np.array(run_level)  # rows: runs, cols: P,R,F1
        f1_vec = np.array(list(per_contract_f1.values()))
        ci_lo, ci_hi = bootstrap_ci_mean(f1_vec)
        p_mean, r_mean, f_mean = arr.mean(axis=0)
        p_std, r_std, f_std = arr.std(axis=0, ddof=1) if len(arr) > 1 else (0, 0, 0)
        rel_std = (f_std / f_mean * 100) if f_mean else 0.0
        per_condition_rows.append(
            {
                "version": version,
                "model": model_dir,
                "dataset": dataset,
                "n_runs": len(run_level),
                "n_contracts": len(per_contract_f1),
                "precision_mean": round(p_mean, 4),
                "precision_std": round(p_std, 4),
                "recall_mean": round(r_mean, 4),
                "recall_std": round(r_std, 4),
                "f1_mean": round(f_mean, 4),
                "f1_std": round(f_std, 4),
                "f1_rel_std_pct": round(rel_std, 2),
                "f1_contract_ci95_low": round(ci_lo, 4),
                "f1_contract_ci95_high": round(ci_hi, 4),
            }
        )

    _write_csv(out_dir / "per_condition.csv", per_condition_rows)

    # 2) Paired significance tests: original vs transformed (baseline version)
    paired_rows = []
    for (version, model_dir, dataset), (_, base_f1) in cache.items():
        if dataset not in COMPARISONS or not base_f1:
            continue
        for transformed in COMPARISONS[dataset]:
            key = (version, model_dir, transformed)
            if key not in cache:
                continue
            _, trans_f1 = cache[key]
            common = sorted(set(base_f1) & set(trans_f1))
            if len(common) < 5:
                continue
            a = np.array([base_f1[c] for c in common])  # original
            b = np.array([trans_f1[c] for c in common])  # transformed
            W, z, p, n_eff = wilcoxon_signed_rank(a - b)
            ci_lo, ci_hi = paired_bootstrap_diff_ci(a, b)
            paired_rows.append(
                {
                    "version": version,
                    "model": model_dir,
                    "original": dataset,
                    "transformed": transformed,
                    "n_pairs": len(common),
                    "n_nonzero": n_eff,
                    "mean_f1_original": round(float(a.mean()), 4),
                    "mean_f1_transformed": round(float(b.mean()), 4),
                    "mean_diff": round(float((a - b).mean()), 4),
                    "diff_ci95_low": round(ci_lo, 4),
                    "diff_ci95_high": round(ci_hi, 4),
                    "wilcoxon_W": round(W, 2),
                    "z": round(z, 3),
                    "p_value": f"{p:.3e}",
                }
            )

    _write_csv(out_dir / "paired_tests.csv", paired_rows)

    # 3) Figures
    if not args.no_figures:
        _make_figures(per_condition_rows, out_dir / "figures")

    print(f"Wrote {len(per_condition_rows)} condition rows and "
          f"{len(paired_rows)} paired tests to {out_dir}")
    for r in paired_rows:
        print(f"  {r['model']} {r['original']}->{r['transformed']}: "
              f"F1 {r['mean_f1_original']}→{r['mean_f1_transformed']} "
              f"(Δ={r['mean_diff']}, p={r['p_value']}, n={r['n_pairs']})")
    return 0


def _write_csv(path: Path, rows: list[dict]):
    if not rows:
        path.write_text("", encoding="utf-8")
        return
    with path.open("w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)


def _make_figures(rows: list[dict], fig_dir: Path):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    # group baseline rows by model, plot F1 across the three curated variants
    order = ["curated", "no_comments", "smartbugs_curated_no_comments_renamed"]
    labels = ["original", "no comments", "no comments\n+ renamed"]
    by_model = defaultdict(dict)
    for r in rows:
        if r["version"] == "baseline" and r["dataset"] in order:
            by_model[r["model"]][r["dataset"]] = (r["f1_mean"], r["f1_std"])
    if not by_model:
        return
    fig, ax = plt.subplots(figsize=(8, 5))
    x = np.arange(len(order))
    width = 0.8 / max(1, len(by_model))
    for i, (model, d) in enumerate(sorted(by_model.items())):
        means = [d.get(k, (0, 0))[0] for k in order]
        errs = [d.get(k, (0, 0))[1] for k in order]
        ax.bar(x + i * width, means, width, yerr=errs, capsize=3,
               label=model.replace("_", "/"))
    ax.set_xticks(x + width * (len(by_model) - 1) / 2)
    ax.set_xticklabels(labels)
    ax.set_ylabel("F1 (line-level, mean ± std over runs)")
    ax.set_title("Detection F1 under semantic-preserving transformations")
    ax.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(fig_dir / "f1_degradation.png", dpi=150)
    plt.close(fig)


if __name__ == "__main__":
    raise SystemExit(main())
