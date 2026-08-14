#!/usr/bin/env python3
"""Copy legacy one-shot outputs into runs/r000 without deleting originals."""

from __future__ import annotations

import argparse
import json
import os
import shutil
import sys
from datetime import datetime
from pathlib import Path
from typing import Any

repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
if repo_root not in sys.path:
    sys.path.insert(0, repo_root)

from analysis import config
from analysis.scripts.experiment_runs import analysis_json_files


def parse_csv_arg(value: str | None) -> list[str] | None:
    if value is None:
        return None
    values = [item.strip() for item in value.split(",") if item.strip()]
    return values or None


def discover_versions(outputs_dir: Path) -> list[str]:
    if not outputs_dir.exists():
        return []
    return sorted(path.name for path in outputs_dir.iterdir() if path.is_dir())


def discover_models(version_dir: Path) -> list[str]:
    if not version_dir.exists():
        return []
    return sorted(path.name for path in version_dir.iterdir() if path.is_dir())


def migrate_dataset_dir(dataset_dir: Path, *, force: bool = False) -> dict[str, Any]:
    legacy_files = analysis_json_files(dataset_dir)
    r000_dir = dataset_dir / "runs" / "r000"

    if not legacy_files:
        return {
            "dataset_dir": str(dataset_dir),
            "status": "skipped_no_legacy_json",
            "files_copied": 0,
        }

    if r000_dir.exists() and not force:
        return {
            "dataset_dir": str(dataset_dir),
            "status": "skipped_r000_exists",
            "files_copied": 0,
        }

    r000_dir.mkdir(parents=True, exist_ok=True)
    copied = 0
    for source in legacy_files:
        destination = r000_dir / source.name
        if destination.exists() and not force:
            continue
        shutil.copy2(source, destination)
        copied += 1

    summary = {
        "run": "r000",
        "legacy_source_dir": str(dataset_dir),
        "timestamp": datetime.now().isoformat(),
        "files_copied": copied,
        "source_files": [path.name for path in legacy_files],
    }
    (r000_dir / "summary.json").write_text(
        json.dumps(summary, indent=2, ensure_ascii=False),
        encoding="utf-8",
    )

    return {
        "dataset_dir": str(dataset_dir),
        "status": "migrated",
        "files_copied": copied,
        "r000_dir": str(r000_dir),
    }


def migrate_legacy_outputs(
    outputs_dir: str,
    versions: list[str] | None = None,
    models: list[str] | None = None,
    datasets: list[str] | None = None,
    *,
    force: bool = False,
) -> list[dict[str, Any]]:
    root = Path(outputs_dir)
    selected_versions = versions or discover_versions(root)
    selected_datasets = datasets or list(config.DATASET_VARIANTS.keys())

    results = []
    for version in selected_versions:
        version_dir = root / version
        selected_models = models or discover_models(version_dir)
        for model in selected_models:
            for dataset in selected_datasets:
                dataset_dir = version_dir / model / dataset
                if not dataset_dir.exists():
                    continue
                results.append(migrate_dataset_dir(dataset_dir, force=force))
    return results


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Copia outputs legados para analysis/outputs/<version>/<model>/<dataset>/runs/r000"
    )
    parser.add_argument(
        "--outputs-dir",
        default=config.OUTPUT_DIR,
        help=f"Diretório raiz de outputs (padrão: {config.OUTPUT_DIR})",
    )
    parser.add_argument(
        "--versions",
        default=None,
        help="Versões separadas por vírgula, ex: baseline,prefix,prefix_slither,slither. Padrão: autodetectar",
    )
    parser.add_argument(
        "--models",
        default=None,
        help="Modelos separados por vírgula. Padrão: autodetectar por versão",
    )
    parser.add_argument(
        "--datasets",
        default=None,
        help="Datasets separados por vírgula. Padrão: todos do config",
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Permite copiar para r000 existente e sobrescrever arquivos de mesmo nome",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    results = migrate_legacy_outputs(
        outputs_dir=args.outputs_dir,
        versions=parse_csv_arg(args.versions),
        models=parse_csv_arg(args.models),
        datasets=parse_csv_arg(args.datasets),
        force=args.force,
    )

    migrated = sum(1 for result in results if result["status"] == "migrated")
    skipped = len(results) - migrated
    copied = sum(result["files_copied"] for result in results)

    print(f"Combinações migradas: {migrated}")
    print(f"Combinações puladas: {skipped}")
    print(f"Arquivos copiados: {copied}")
    for result in results:
        print(
            f"- {result['status']}: {result['dataset_dir']} ({result['files_copied']} arquivos)"
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
