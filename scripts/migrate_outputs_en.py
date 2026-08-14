#!/usr/bin/env python3
"""Migrate existing JSON analysis outputs from Portuguese to English field names.

Targets:
  - analysis/outputs/**/*_analysis.json: vulnerabilidades→vulnerabilities, tipo→type, linha→line, descricao→description
  - analysis/outputs/**/metrics_summary.json: predictions arrays inside details
  - analysis/outputs/**/aggregate_metrics.json: PT type names in per_type keys

Usage:
  python scripts/migrate_outputs_en.py [--dry-run]
"""

from __future__ import annotations

import argparse
import json
import os
import sys
from glob import glob
from pathlib import Path

TYPE_NAME_MAP = {
    "vulnerabilidade_de_reentrância": "reentrancy",
    "vulnerabilidade_de_reentrancy": "reentrancy",
    "vulnerabilidade_de_execução_remota": "remote_execution",
    "vulnerabilidade_de_execucao_remota": "remote_execution",
    "vulnerabilidade_de_overflow": "arithmetic",
    "vulnerabilidade_de_underflow": "arithmetic",
    "vulnerabilidade_de_acesso": "access_control",
    "falha_de_controle_de_acesso": "access_control",
    "falhas_de_controle_de_acesso": "access_control",
    "reentrância": "reentrancy",
}


def migrate_vuln_item(item: dict) -> dict:
    """Migrate a single vulnerability dict from PT to EN field names."""
    if not isinstance(item, dict):
        return item
    out = {}
    out["type"] = item.get("type") or item.get("tipo") or ""
    out["line"] = item.get("line") or item.get("linha") or 0
    out["description"] = item.get("description") or item.get("descricao") or ""
    if "source" in item:
        out["source"] = item["source"]
    return out


def migrate_analysis_json(path: str) -> bool:
    """Migrate a single *_analysis.json file. Returns True if modified."""
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)

    modified = False

    # Top-level: vulnerabilidades → vulnerabilities
    if "vulnerabilidades" in data and "vulnerabilities" not in data:
        data["vulnerabilities"] = data.pop("vulnerabilidades")
        modified = True

    # Migrate each vulnerability in the list
    vulns = data.get("vulnerabilities", [])
    new_vulns = []
    for v in vulns:
        if isinstance(v, dict):
            migrated = migrate_vuln_item(v)
            if migrated != v:
                modified = True
            new_vulns.append(migrated)
        else:
            new_vulns.append(v)
    if new_vulns != vulns:
        data["vulnerabilities"] = new_vulns
        modified = True

    if modified:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2, ensure_ascii=False)

    return modified


def migrate_metrics_summary(path: str) -> bool:
    """Migrate a metrics_summary.json file. Returns True if modified."""
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)

    modified = False
    details = data.get("details", {})
    for cid, info in details.items():
        preds = info.get("predictions", [])
        new_preds = []
        for p in preds:
            if isinstance(p, dict):
                migrated = migrate_vuln_item(p)
                if migrated != p:
                    modified = True
                new_preds.append(migrated)
            else:
                new_preds.append(p)
        if new_preds != preds:
            info["predictions"] = new_preds
            modified = True

    if modified:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2, ensure_ascii=False)

    return modified


def migrate_aggregate_metrics(path: str) -> bool:
    """Migrate PT type names in per_type keys of aggregate_metrics.json."""
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)

    modified = False
    per_type = data.get("aggregate", {}).get("per_type", {})
    keys_to_migrate = [k for k in per_type if k in TYPE_NAME_MAP]

    for old_key in keys_to_migrate:
        new_key = TYPE_NAME_MAP[old_key]
        if new_key not in per_type:
            per_type[new_key] = per_type.pop(old_key)
            modified = True
        else:
            # Merge if target already exists
            target = per_type[new_key]
            source = per_type.pop(old_key)
            for metric, stats in source.items():
                if metric not in target:
                    target[metric] = stats
            modified = True

    if modified:
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2, ensure_ascii=False)

    return modified


def main():
    parser = argparse.ArgumentParser(description="Migrate analysis outputs from PT to EN field names")
    parser.add_argument("--dry-run", action="store_true", help="Show what would be changed without modifying files")
    parser.add_argument("--outputs-dir", default=None, help="Outputs root (default: analysis/outputs)")
    args = parser.parse_args()

    if args.outputs_dir:
        root = Path(args.outputs_dir)
    else:
        root = Path(__file__).parent.parent / "analysis" / "outputs"

    if not root.exists():
        print(f"Directory not found: {root}")
        sys.exit(1)

    analysis_files = sorted(glob(str(root / "**" / "*_analysis.json"), recursive=True))
    metrics_files = sorted(glob(str(root / "**" / "metrics_summary.json"), recursive=True))
    aggregate_files = sorted(glob(str(root / "**" / "aggregate_metrics.json"), recursive=True))

    print(f"Found {len(analysis_files)} analysis files")
    print(f"Found {len(metrics_files)} metrics_summary files")
    print(f"Found {len(aggregate_files)} aggregate_metrics files")

    analysis_modified = 0
    metrics_modified = 0
    aggregate_modified = 0

    for path in analysis_files:
        try:
            if migrate_analysis_json(path):
                analysis_modified += 1
                if args.dry_run:
                    print(f"  [DRY] Would migrate: {path}")
        except Exception as e:
            print(f"  ERROR migrating {path}: {e}")

    for path in metrics_files:
        try:
            if migrate_metrics_summary(path):
                metrics_modified += 1
                if args.dry_run:
                    print(f"  [DRY] Would migrate: {path}")
        except Exception as e:
            print(f"  ERROR migrating {path}: {e}")

    for path in aggregate_files:
        try:
            if migrate_aggregate_metrics(path):
                aggregate_modified += 1
                if args.dry_run:
                    print(f"  [DRY] Would migrate: {path}")
        except Exception as e:
            print(f"  ERROR migrating {path}: {e}")

    print(f"\nResults:")
    print(f"  Analysis files migrated: {analysis_modified}/{len(analysis_files)}")
    print(f"  Metrics summaries migrated: {metrics_modified}/{len(metrics_files)}")
    print(f"  Aggregate metrics migrated: {aggregate_modified}/{len(aggregate_files)}")


if __name__ == "__main__":
    main()
