#!/usr/bin/env python3
"""Rename dataset variant from smartbugs_curated_no_comment_renamed to smartbugs_curated_no_comments_renamed.

Renames the dataset directory on disk and updates:
  - All metadata.json files within the dataset
  - All analysis output files (gitignored, updated for consistency)

Usage:
    python analysis/scripts/migrate_dataset_name.py
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path

OLD_NAME = "smartbugs_curated_no_comment_renamed"
NEW_NAME = "smartbugs_curated_no_comments_renamed"


def rename_dataset_dir(repo_root: Path) -> bool:
    old_path = repo_root / "dataset" / OLD_NAME
    new_path = repo_root / "dataset" / NEW_NAME
    if not old_path.is_dir():
        print(f"  SKIP  dataset directory not found: {old_path}")
        return False
    if new_path.exists():
        print(f"  SKIP  {new_path} already exists")
        return False
    os.rename(str(old_path), str(new_path))
    print(f"  OK    dataset/{OLD_NAME} → dataset/{NEW_NAME}")
    return True


def update_metadata_jsons(dataset_dir: Path) -> int:
    count = 0
    for json_file in sorted(dataset_dir.rglob("*.json")):
        try:
            text = json_file.read_text(encoding="utf-8")
        except (UnicodeDecodeError, PermissionError):
            continue
        if f'"dataset": "{OLD_NAME}"' not in text:
            continue
        text = text.replace(f'"dataset": "{OLD_NAME}"', f'"dataset": "{NEW_NAME}"')
        json_file.write_text(text, encoding="utf-8")
        count += 1
    return count


def migrate_outputs(outputs_dir: Path) -> dict:
    results = {"dirs_renamed": 0, "files_renamed": 0, "jsons_updated": 0, "csv_updated": 0}

    # Rename dataset dirs inside outputs/*/*/smartbugs_curated_no_comment_renamed/
    for version_dir in sorted(outputs_dir.iterdir()):
        if not version_dir.is_dir() or version_dir.name.startswith("."):
            continue
        for model_dir in sorted(version_dir.iterdir()):
            if not model_dir.is_dir():
                continue
            old_path = model_dir / OLD_NAME
            if not old_path.is_dir():
                continue
            new_path = model_dir / NEW_NAME
            if new_path.exists():
                print(f"  SKIP  output dir already exists: {new_path}")
                continue
            os.rename(str(old_path), str(new_path))
            results["dirs_renamed"] += 1

    # Rename individual JSON files that still carry OLD_NAME in their filename
    for json_file in sorted(outputs_dir.rglob("*.json")):
        if OLD_NAME not in json_file.name:
            continue
        new_name = json_file.name.replace(OLD_NAME, NEW_NAME)
        json_file.rename(json_file.parent / new_name)
        results["files_renamed"] += 1

    # Update JSON content inside outputs
    for json_file in sorted(outputs_dir.rglob("*.json")):
        try:
            text = json_file.read_text(encoding="utf-8")
        except (UnicodeDecodeError, PermissionError):
            continue
        if OLD_NAME not in text:
            continue
        text = text.replace(OLD_NAME, NEW_NAME)
        json_file.write_text(text, encoding="utf-8")
        results["jsons_updated"] += 1

    # Update metrics_total.csv
    csv_path = outputs_dir / "metrics_total.csv"
    if csv_path.exists():
        content = csv_path.read_text(encoding="utf-8")
        if OLD_NAME in content:
            content = content.replace(OLD_NAME, NEW_NAME)
            csv_path.write_text(content, encoding="utf-8")
            results["csv_updated"] += 1

    return results


def main() -> int:
    repo_root = Path(__file__).resolve().parents[2]
    outputs_dir = repo_root / "analysis" / "outputs"
    dataset_dir = repo_root / "dataset" / NEW_NAME  # after rename

    print("=== Renaming dataset directory ===")
    renamed = rename_dataset_dir(repo_root)

    print(f"\n=== Updating metadata.json files ===")
    if renamed or dataset_dir.is_dir():
        meta_count = update_metadata_jsons(dataset_dir)
        print(f"  Updated {meta_count} metadata JSONs")

    print(f"\n=== Migrating analysis output files ===")
    if outputs_dir.is_dir():
        out_results = migrate_outputs(outputs_dir)
        print(f"  Directories renamed: {out_results['dirs_renamed']}")
        print(f"  Files renamed: {out_results['files_renamed']}")
        print(f"  JSON files updated: {out_results['jsons_updated']}")
        print(f"  CSV files updated: {out_results['csv_updated']}")

    print("\nDone.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
