#!/usr/bin/env python3
"""Ingest the SolidiFI-benchmark dataset into the SmartIA dataset layout.

SolidiFI-benchmark (Ghaleb & Pattabiraman, ISSTA 2020) provides Solidity
contracts with *injected* bugs and, for every contract, a ``BugLog_i.csv`` that
records the injection locations. Each CSV row has columns::

    loc,length,bug type,approach

where ``loc`` is the (1-based) starting line of the injected snippet in the
buggy contract and ``length`` is the number of lines it spans. Because the bug
locations are known by construction, this yields precise line-level ground
truth -- exactly what the reviewers asked for as a second dataset.

This script builds ``dataset/solidifi_curated`` with the same
``contracts/<id>/{source.sol,metadata.json}`` + ``metadata/<id>.json`` layout
used by the SmartBugs variants, so the existing comment-removal and AST-based
renaming pipeline can be reused verbatim::

    # 1. Base (original) variant
    python scripts/dataset-generator/ingest_solidifi.py \
        --solidifi-root /path/to/SolidiFI-benchmark \
        --sample-per-type 10

    # 2. No-comments variant (same code as SmartBugs, preserves line numbers)
    node scripts/dataset-generator/create_no_comments.js \
        --source dataset/solidifi_curated \
        --target dataset/solidifi_no_comments

    # 3. No-comments + renamed identifiers (same AST rename as SmartBugs)
    cp -r dataset/solidifi_no_comments dataset/solidifi_no_comments_renamed
    node scripts/dataset-generator/rename_contracts.js dataset/solidifi_no_comments_renamed
"""

from __future__ import annotations

import argparse
import csv
import json
import random
import re
import shutil
from pathlib import Path

# SolidiFI bug-type folder -> canonical type used across SmartIA.
TYPE_MAP = {
    "Re-entrancy": "reentrancy",
    "Reentrancy": "reentrancy",
    "Timestamp-Dependency": "time_manipulation",
    "Unchecked-Send": "unchecked_low_level_calls",
    "Unhandled-Exceptions": "unchecked_low_level_calls",
    "TOD": "front_running",
    "Overflow-Underflow": "arithmetic",
    "tx.origin": "access_control",
}

# Folder -> short slug for contract ids.
SLUG_MAP = {
    "Re-entrancy": "reentrancy",
    "Reentrancy": "reentrancy",
    "Timestamp-Dependency": "timestamp",
    "Unchecked-Send": "unchecked_send",
    "Unhandled-Exceptions": "unhandled_exc",
    "TOD": "tod",
    "Overflow-Underflow": "overflow",
    "tx.origin": "txorigin",
}

BUGGY_RE = re.compile(r"buggy_(\d+)\.sol$", re.IGNORECASE)


def find_buggy_root(solidifi_root: Path) -> Path:
    """Locate the folder that holds the per-type bug folders."""
    candidates = [
        solidifi_root / "buggy_contracts",
        solidifi_root,
    ]
    for cand in candidates:
        if cand.is_dir() and any((cand / t).is_dir() for t in TYPE_MAP):
            return cand
    raise FileNotFoundError(
        "Could not find SolidiFI bug-type folders (e.g. 'Re-entrancy') under "
        f"{solidifi_root}. Point --solidifi-root at the cloned repo root."
    )


def parse_buglog(csv_path: Path, canonical_type: str, line_mode: str) -> list[dict]:
    """Parse a BugLog CSV into a list of vulnerability entries."""
    vulns: list[dict] = []
    with csv_path.open(newline="", encoding="utf-8", errors="replace") as fh:
        reader = csv.DictReader(fh)
        for row in reader:
            try:
                loc = int(str(row.get("loc", "")).strip())
            except (TypeError, ValueError):
                continue
            try:
                length = int(str(row.get("length", "1")).strip())
            except (TypeError, ValueError):
                length = 1
            length = max(1, length)
            if line_mode == "range":
                lines = list(range(loc, loc + length))
            else:  # "loc": single representative line (comparable to SmartBugs)
                lines = [loc]
            vulns.append(
                {
                    "type": canonical_type,
                    "lines": lines,
                    "function": None,
                    "description": f"Injected {canonical_type} bug (SolidiFI).",
                }
            )
    return vulns


def build(
    solidifi_root: Path,
    out_root: Path,
    sample_per_type: int,
    line_mode: str,
    seed: int,
) -> dict:
    buggy_root = find_buggy_root(solidifi_root)
    rng = random.Random(seed)

    contracts_dir = out_root / "contracts"
    metadata_dir = out_root / "metadata"
    if out_root.exists():
        shutil.rmtree(out_root)
    contracts_dir.mkdir(parents=True, exist_ok=True)
    metadata_dir.mkdir(parents=True, exist_ok=True)

    summary = {"types": {}, "total_contracts": 0, "total_vulns": 0}

    for type_folder in sorted(TYPE_MAP):
        src_dir = buggy_root / type_folder
        if not src_dir.is_dir():
            continue
        canonical = TYPE_MAP[type_folder]
        slug = SLUG_MAP[type_folder]

        indices = sorted(
            int(BUGGY_RE.search(p.name).group(1))
            for p in src_dir.glob("buggy_*.sol")
            if BUGGY_RE.search(p.name)
        )
        if sample_per_type and sample_per_type > 0 and len(indices) > sample_per_type:
            indices = sorted(rng.sample(indices, sample_per_type))

        kept = 0
        for i in indices:
            sol = src_dir / f"buggy_{i}.sol"
            buglog = src_dir / f"BugLog_{i}.csv"
            if not sol.exists() or not buglog.exists():
                continue
            vulns = parse_buglog(buglog, canonical, line_mode)
            if not vulns:
                continue

            contract_id = f"solidifi_{slug}_{i:02d}"
            cdir = contracts_dir / contract_id
            cdir.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(sol, cdir / "source.sol")

            meta = {
                "contract_id": contract_id,
                "dataset": out_root.name,
                "original_path": f"buggy_contracts/{type_folder}/buggy_{i}.sol",
                "source_benchmark": "SolidiFI-benchmark",
                "vulnerabilities": vulns,
                "num_vulnerabilities": len(vulns),
                "inconsistency": {"found": False, "details": None},
            }
            serialized = json.dumps(meta, indent=2, ensure_ascii=False)
            (cdir / "metadata.json").write_text(serialized, encoding="utf-8")
            (metadata_dir / f"{contract_id}.json").write_text(
                serialized, encoding="utf-8"
            )
            kept += 1
            summary["total_vulns"] += len(vulns)

        summary["types"][type_folder] = {"canonical": canonical, "contracts": kept}
        summary["total_contracts"] += kept

    (out_root / "ingest_summary.json").write_text(
        json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8"
    )
    return summary


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--solidifi-root",
        required=True,
        help="Path to the cloned SolidiFI-benchmark repository.",
    )
    ap.add_argument(
        "--out-root",
        default=None,
        help="Output dataset root (default: <repo>/dataset/solidifi_curated).",
    )
    ap.add_argument(
        "--sample-per-type",
        type=int,
        default=10,
        help="Contracts to keep per bug type (0 = all 50). Default 10.",
    )
    ap.add_argument(
        "--line-mode",
        choices=["loc", "range"],
        default="loc",
        help="'loc' = single start line per bug (comparable to SmartBugs); "
        "'range' = all injected lines.",
    )
    ap.add_argument("--seed", type=int, default=42, help="Sampling seed.")
    args = ap.parse_args()

    repo_root = Path(__file__).resolve().parents[2]
    out_root = (
        Path(args.out_root).resolve()
        if args.out_root
        else repo_root / "dataset" / "solidifi_curated"
    )

    summary = build(
        solidifi_root=Path(args.solidifi_root).resolve(),
        out_root=out_root,
        sample_per_type=args.sample_per_type,
        line_mode=args.line_mode,
        seed=args.seed,
    )
    print(f"Ingested SolidiFI into {out_root}")
    print(json.dumps(summary, indent=2, ensure_ascii=False))
    print(
        "\nNext:\n"
        f"  node scripts/dataset-generator/create_no_comments.js "
        f"--source {out_root} --target {out_root.parent / 'solidifi_no_comments'}\n"
        f"  cp -r {out_root.parent / 'solidifi_no_comments'} "
        f"{out_root.parent / 'solidifi_no_comments_renamed'}\n"
        f"  node scripts/dataset-generator/rename_contracts.js "
        f"{out_root.parent / 'solidifi_no_comments_renamed'}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
