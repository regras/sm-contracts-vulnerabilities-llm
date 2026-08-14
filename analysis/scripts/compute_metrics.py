#!/usr/bin/env python3
"""Compute evaluation metrics comparing analysis outputs with dataset metadata.

Usage examples:
  # Auto-discover and process all versions/models/datasets
  python analysis/scripts/compute_metrics.py

  # Manual single directory mode (legacy)
  python analysis/scripts/compute_metrics.py --outputs-dir path/to/dir --output-json output.json
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import tempfile
from collections import defaultdict
from glob import glob
from typing import Dict, List, Tuple, Any

import sys

# Ensure repo root is on sys.path so we can import `analysis.config`
repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
if repo_root not in sys.path:
    sys.path.insert(0, repo_root)

from analysis import config


def normalize_type(t: str) -> str:
    return t.strip().lower().replace(" ", "_")


def find_metadata_path(dataset_root: str, contract_id: str) -> str | None:
    pattern = os.path.join(dataset_root, "**", contract_id, "metadata.json")
    matches = glob(pattern, recursive=True)
    return matches[0] if matches else None


def load_json(path: str) -> Any:
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def match_predictions(
    preds: List[Dict[str, Any]],
    gts: List[Dict[str, Any]],
    margin: int,
    match_type: bool,
) -> Tuple[int, int, int, List[bool], List[bool]]:
    """Return TP, FP, FN and lists of matched flags for preds and gts.

    preds: list of {'type': str, 'line': int}
    gts: list of {'type': str, 'lines': [int,..]}
    """
    gt_matched = [False] * len(gts)
    pred_matched = [False] * len(preds)

    for i, pred in enumerate(preds):
        p_line = int(pred.get("line", pred.get("linha", -1)))
        p_type = normalize_type(pred.get("type", pred.get("tipo", "")))
        for j, gt in enumerate(gts):
            if gt_matched[j]:
                continue
            gt_lines = gt.get("lines") or gt.get("lines", [])
            # ground-truth may use 'lines' or 'line'
            if not gt_lines and gt.get("line"):
                gt_lines = [int(gt.get("line"))]
            gt_type = normalize_type(gt.get("type", gt.get("tipo", "")))
            line_match = any(abs(p_line - int(gl)) <= margin for gl in gt_lines)
            type_match = (not match_type) or (p_type == gt_type)
            if line_match and type_match:
                gt_matched[j] = True
                pred_matched[i] = True
                break

    tp = sum(pred_matched)
    fp = sum(1 for m in pred_matched if not m)
    fn = sum(1 for m in gt_matched if not m)
    return tp, fp, fn, pred_matched, gt_matched


def compute_metrics_from_dirs(
    outputs_dir: str, dataset_root: str, margin: int, match_type: bool
) -> Dict[str, Any]:
    outputs = glob(os.path.join(outputs_dir, "*.json"))

    total_tp = total_fp = total_fn = 0
    per_type = defaultdict(lambda: {"tp": 0, "fp": 0, "fn": 0})

    details = {}

    for out_path in outputs:
        out = load_json(out_path)
        contract_id = (
            out.get("contract_id") or os.path.splitext(os.path.basename(out_path))[0]
        )
        preds = out.get("vulnerabilities") or out.get("vulnerabilidades") or []

        meta_path = find_metadata_path(dataset_root, contract_id)
        if not meta_path:
            # skip if no ground-truth
            continue
        meta = load_json(meta_path)
        gts = meta.get("vulnerabilities", [])

        tp, fp, fn, pred_flags, gt_flags = match_predictions(
            preds, gts, margin, match_type
        )
        total_tp += tp
        total_fp += fp
        total_fn += fn

        # per-type accounting
        for i, gt in enumerate(gts):
            t = normalize_type(gt.get("type", "unknown"))
            if gt_flags[i]:
                per_type[t]["tp"] += 1
            else:
                per_type[t]["fn"] += 1

        for i, pred in enumerate(preds):
            t = normalize_type(pred.get("type", pred.get("tipo", "unknown")))
            if not pred_flags[i]:
                per_type[t]["fp"] += 1

        details[contract_id] = {
            "tp": tp,
            "fp": fp,
            "fn": fn,
            "predictions": preds,
            "ground_truth_count": len(gts),
        }

    # compute overall metrics
    def safe_div(a, b):
        return a / b if b else None

    precision = safe_div(total_tp, total_tp + total_fp)
    recall = safe_div(total_tp, total_tp + total_fn)
    f1 = None
    if precision and recall:
        f1 = (
            2 * precision * recall / (precision + recall)
            if (precision + recall)
            else None
        )

    # accuracy wrt ground-truth (fraction of ground-truth vulnerabilities found)
    total_gt = total_tp + total_fn
    accuracy = safe_div(total_tp, total_gt)

    per_type_metrics = {}
    for t, counts in per_type.items():
        tp_t = counts["tp"]
        fp_t = counts["fp"]
        fn_t = counts["fn"]
        p = safe_div(tp_t, tp_t + fp_t)
        r = safe_div(tp_t, tp_t + fn_t)
        f = None
        if p and r:
            f = 2 * p * r / (p + r) if (p + r) else None
        per_type_metrics[t] = {
            "tp": tp_t,
            "fp": fp_t,
            "fn": fn_t,
            "precision": p,
            "recall": r,
            "f1": f,
        }

    result = {
        "total": {
            "tp": total_tp,
            "fp": total_fp,
            "fn": total_fn,
            "precision": precision,
            "recall": recall,
            "f1": f1,
            "accuracy": accuracy,
            "total_ground_truth": total_gt,
        },
        "per_type": per_type_metrics,
        "details": details,
    }
    return result


def discover_versions_and_models(root_outputs: str) -> Dict[str, Dict[str, str]]:
    """Discover all versions/models in outputs directory.

    Expected structure: analysis/outputs/<version>/<model>/
    Returns: {version: {model: path}}
    """
    structure = {}
    for version_name in os.listdir(root_outputs):
        version_path = os.path.join(root_outputs, version_name)
        if not os.path.isdir(version_path) or version_name.startswith("."):
            continue
        structure[version_name] = {}
        for model_name in os.listdir(version_path):
            model_path = os.path.join(version_path, model_name)
            if os.path.isdir(model_path) and not model_name.startswith("."):
                structure[version_name][model_name] = model_path
    return structure


def extract_datasets_from_structure(model_dir: str) -> set[str]:
    """Extract dataset names from subdirectories in model directory.

    Expected structure: <model_dir>/<dataset>/
    Returns set of dataset names found.
    """
    datasets = set()
    for item_name in os.listdir(model_dir):
        item_path = os.path.join(model_dir, item_name)
        if os.path.isdir(item_path) and not item_name.startswith("."):
            datasets.add(item_name)
    return datasets


def process_dataset_dir(
    dataset_dir: str,
    dataset_root: str,
    margin: int,
    match_type: bool,
) -> Dict[str, Any] | None:
    """Process analysis outputs from a dataset directory.

    Copies all JSON files to a temp dir and computes metrics.
    """
    dataset_files = glob(os.path.join(dataset_dir, "*.json"))
    if not dataset_files:
        return None

    with tempfile.TemporaryDirectory() as tmpdir:
        for fpath in dataset_files:
            fname = os.path.basename(fpath)
            shutil.copy(fpath, os.path.join(tmpdir, fname))
        metrics = compute_metrics_from_dirs(tmpdir, dataset_root, margin, match_type)
    return metrics


def main():
    parser = argparse.ArgumentParser(
        description="Compute metrics from analysis outputs"
    )
    parser.add_argument(
        "--outputs-dir",
        default=None,
        help="Directory with analysis output JSONs (auto-detected if not specified)",
    )
    parser.add_argument(
        "--dataset-root", default=config.DATASET_ROOT, help="Root of datasets"
    )
    parser.add_argument(
        "--margin", type=int, default=0, help="Line tolerance margin (±N)"
    )
    parser.add_argument(
        "--match-type",
        action="store_true",
        default=True,
        help="Require vulnerability type to match",
    )
    parser.add_argument("--output-json", default=None, help="Path to save JSON summary")
    args = parser.parse_args()

    # If no explicit outputs-dir, auto-discover versions/models
    if args.outputs_dir is None:
        root_outputs = os.path.join(os.path.dirname(__file__), "..", "outputs")
        root_outputs = os.path.abspath(root_outputs)

        print(f"Auto-discovering versions and models in: {root_outputs}\n")
        structure = discover_versions_and_models(root_outputs)
        dataset_root = os.path.abspath(args.dataset_root)

        total_processed = 0
        for version in sorted(structure.keys()):
            for model in sorted(structure[version].keys()):
                model_dir = structure[version][model]
                datasets = extract_datasets_from_structure(model_dir)

                if not datasets:
                    continue

                print(f"Processing {version}/{model}")
                for dataset in sorted(datasets):
                    dataset_dir = os.path.join(model_dir, dataset)
                    if not os.path.isdir(dataset_dir):
                        continue

                    metrics = process_dataset_dir(
                        dataset_dir, dataset_root, args.margin, args.match_type
                    )
                    if metrics is None:
                        continue

                    output_path = os.path.join(model_dir, f"metrics_{dataset}.json")
                    with open(output_path, "w", encoding="utf-8") as f:
                        json.dump(metrics, f, indent=2, ensure_ascii=False)

                    tot = metrics["total"]
                    f1_str = f"{tot['f1']:.4f}" if tot["f1"] is not None else "N/A"
                    acc_str = (
                        f"{tot['accuracy']:.4f}"
                        if tot["accuracy"] is not None
                        else "N/A"
                    )
                    print(
                        f"  {dataset:15s} -> TP: {tot['tp']:3d}, FP: {tot['fp']:3d}, FN: {tot['fn']:3d}, "
                        f"F1: {f1_str}, Accuracy: {acc_str}"
                    )
                    total_processed += 1

        print(f"\nTotal datasets processed: {total_processed}")
    else:
        # Single directory mode (backward compatible)
        outputs_dir = os.path.abspath(args.outputs_dir)
        dataset_root = os.path.abspath(args.dataset_root)

        metrics = compute_metrics_from_dirs(
            outputs_dir, dataset_root, args.margin, args.match_type
        )

        # Print concise summary
        tot = metrics["total"]
        print("Metrics summary:")
        print(f"  TP: {tot['tp']}, FP: {tot['fp']}, FN: {tot['fn']}")
        print(
            f"  Precision: {tot['precision']}, Recall: {tot['recall']}, F1: {tot['f1']}, Accuracy: {tot['accuracy']}"
        )

        if args.output_json:
            outp = os.path.abspath(args.output_json)
            with open(outp, "w", encoding="utf-8") as f:
                json.dump(metrics, f, indent=2, ensure_ascii=False)
            print(f"Saved detailed metrics to: {outp}")


if __name__ == "__main__":
    main()
