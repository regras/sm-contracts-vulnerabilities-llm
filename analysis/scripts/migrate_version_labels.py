#!/usr/bin/env python3
"""Rename version directory labels in analysis/outputs.

Old → New:
  v0  → baseline
  v1  → prefix
  v2  → prefix_slither
  v3  → slither

Renames directories and updates the "version" + "outputs_dir" fields
inside aggregate_metrics.json files. The CSV "Versão" column uses
display labels that stay the same, so no CSV update is needed.
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path


VERSION_MAP = {
    "v0": "baseline",
    "v1": "prefix",
    "v2": "prefix_slither",
    "v3": "slither",
}


def rename_dirs(outputs_dir: Path) -> list[tuple[str, str, Path, Path]]:
    renamed: list[tuple[str, str, Path, Path]] = []
    for old_name, new_name in VERSION_MAP.items():
        old_path = outputs_dir / old_name
        if not old_path.is_dir():
            continue
        new_path = outputs_dir / new_name
        if new_path.exists():
            print(f"  SKIP  {old_name} → {new_name}: {new_name} already exists")
            continue
        os.rename(str(old_path), str(new_path))
        renamed.append((old_name, new_name, old_path, new_path))
        print(f"  OK    {old_name} → {new_name}")
    return renamed


def update_aggregate_json(dataset_dir: Path) -> bool:
    agg_file = dataset_dir / "aggregate_metrics.json"
    if not agg_file.exists():
        return False
    with open(agg_file, "r", encoding="utf-8") as f:
        data = json.load(f)

    changed = False
    old_version = data.get("version", "")
    if old_version in VERSION_MAP:
        data["version"] = VERSION_MAP[old_version]
        changed = True

    old_outputs_dir = data.get("outputs_dir", "")
    if old_outputs_dir:
        parts = old_outputs_dir.split("/")
        new_parts = [VERSION_MAP.get(p, p) for p in parts]
        new_outputs_dir = "/".join(new_parts)
        if new_outputs_dir != old_outputs_dir:
            data["outputs_dir"] = new_outputs_dir
            changed = True

    if changed:
        with open(agg_file, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
            f.write("\n")
    return changed


def update_all_aggregate_json(outputs_dir: Path) -> int:
    count = 0
    for agg_file in sorted(outputs_dir.rglob("aggregate_metrics.json")):
        if update_aggregate_json(agg_file.parent):
            count += 1
    return count


def update_json_version_field(path: Path) -> bool:
    if not path.exists():
        return False
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)
    old_version = data.get("version", "")
    if old_version not in VERSION_MAP:
        return False
    data["version"] = VERSION_MAP[old_version]
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    return True


def update_all_summary_json(outputs_dir: Path) -> int:
    count = 0
    for summary_file in sorted(outputs_dir.rglob("**/summary.json")):
        if update_json_version_field(summary_file):
            count += 1
    return count


def main() -> int:
    repo_root = Path(__file__).resolve().parents[2]
    outputs_dir = repo_root / "analysis" / "outputs"

    if not outputs_dir.is_dir():
        print(f"Outputs directory not found: {outputs_dir}")
        return 1

    print("=== Renaming directories ===")
    renamed = rename_dirs(outputs_dir)

    print(f"\n=== Updating aggregate_metrics.json files ===")
    agg_updated = update_all_aggregate_json(outputs_dir)
    print(f"  Updated {agg_updated} files")

    print(f"\n=== Updating summary.json files ===")
    sum_updated = update_all_summary_json(outputs_dir)
    print(f"  Updated {sum_updated} files")

    print(f"\nDone. {len(renamed)} directories renamed, {agg_updated} aggregate JSONs, {sum_updated} summary JSONs.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
