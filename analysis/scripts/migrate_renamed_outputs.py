#!/usr/bin/env python3
"""Migrate existing analysis outputs from old 'renamed' key to new key.

Migrates directories, filenames, and JSON content fields so that existing
results remain discoverable after the dataset rename.

Usage:
    python analysis/scripts/migrate_renamed_outputs.py
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path

repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
if repo_root not in sys.path:
    sys.path.insert(0, repo_root)

from analysis import config

ROOT = Path(config.OUTPUT_DIR)
OLD_DIR_KEY = "renamed"
NEW_DIR_KEY = "smartbugs_curated_no_comments_renamed"
OLD_PREFIX = "smartbugs_renamed"
NEW_PREFIX = NEW_DIR_KEY


def migrate_dataset_dir(old_dir: Path) -> dict:
    """Migrate a single dataset output directory from old key to new key."""
    results = {"old": str(old_dir), "renamed_files": 0, "updated_jsons": 0}

    # Step 1: rename files whose names contain the old prefix
    for file in sorted(old_dir.rglob("*")):
        if not file.is_file():
            continue
        if OLD_PREFIX in file.name:
            new_name = file.name.replace(OLD_PREFIX, NEW_PREFIX)
            file.rename(file.parent / new_name)
            results["renamed_files"] += 1

    # Step 2: update JSON content fields
    for json_file in sorted(old_dir.rglob("*.json")):
        try:
            text = json_file.read_text(encoding="utf-8")
        except (UnicodeDecodeError, PermissionError):
            continue

        original = text

        text = text.replace(
            f'"dataset_id": "{OLD_PREFIX}"',
            f'"dataset_id": "{NEW_PREFIX}"',
        )
        text = text.replace(
            f'"dataset": "{OLD_DIR_KEY}"',
            f'"dataset": "{NEW_DIR_KEY}"',
        )
        text = text.replace(
            f'"dataset_prefix": "{OLD_PREFIX}"',
            f'"dataset_prefix": "{NEW_PREFIX}"',
        )
        text = text.replace(f"/{OLD_DIR_KEY}/", f"/{NEW_DIR_KEY}/")
        text = text.replace(f'/{OLD_DIR_KEY}"', f'/{NEW_DIR_KEY}"')

        if text != original:
            json_file.write_text(text, encoding="utf-8")
            results["updated_jsons"] += 1

    # Step 3: rename the directory itself
    new_dir = old_dir.parent / NEW_DIR_KEY
    old_dir.rename(new_dir)
    results["new"] = str(new_dir)

    return results


def main() -> int:
    discovered = 0
    migrated = 0
    errors = []

    for version_dir in sorted(ROOT.iterdir()):
        if not version_dir.is_dir() or version_dir.name.startswith("."):
            continue
        for model_dir in sorted(version_dir.iterdir()):
            if not model_dir.is_dir():
                continue
            old_dir = model_dir / OLD_DIR_KEY
            if not old_dir.is_dir():
                continue

            discovered += 1
            try:
                result = migrate_dataset_dir(old_dir)
                migrated += 1
                print(
                    f"  OK  {result['old']} → {result['new']}  "
                    f"(files renamed: {result['renamed_files']}, "
                    f"JSONs updated: {result['updated_jsons']})"
                )
            except Exception as exc:
                errors.append((str(old_dir), str(exc)))
                print(f"  ERR {old_dir}: {exc}")

    # Update root-level metrics_total.csv if present
    csv_path = ROOT / "metrics_total.csv"
    if csv_path.exists():
        content = csv_path.read_text(encoding="utf-8")
        if OLD_DIR_KEY in content or OLD_PREFIX in content:
            content = content.replace(OLD_DIR_KEY, NEW_DIR_KEY)
            content = content.replace(OLD_PREFIX, NEW_PREFIX)
            csv_path.write_text(content, encoding="utf-8")
            print(f"  CSV  {csv_path} updated")

    print(f"\nDiscovered: {discovered}, Migrated: {migrated}, Errors: {len(errors)}")
    for path, err in errors:
        print(f"  Error: {path}: {err}")
    return 1 if errors else 0


if __name__ == "__main__":
    raise SystemExit(main())
