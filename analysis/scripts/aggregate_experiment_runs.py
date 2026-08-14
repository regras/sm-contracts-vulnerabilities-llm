#!/usr/bin/env python3
"""Aggregate metrics across repeated experiment runs."""

from __future__ import annotations

import argparse
import csv
import json
import os
import shutil
import sys
import tempfile
from datetime import datetime
from pathlib import Path
from typing import Any

repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
if repo_root not in sys.path:
    sys.path.insert(0, repo_root)

from analysis import config
from analysis.scripts.compute_metrics import compute_metrics_from_dirs
from analysis.scripts.experiment_runs import (
    aggregate_runs_metrics,
    analysis_json_files,
    dataset_prefix,
    experiment_dir,
    list_run_dirs,
    model_dir_name,
    run_execution_stats,
    write_aggregate_csv,
)

METRICS_TOTAL_COLUMNS = [
    "Modelo",
    "Versão",
    "Dataset",
    "run_count",
    "tp_mean",
    "tp_stddev",
    "fp_mean",
    "fp_stddev",
    "fn_mean",
    "fn_stddev",
    "precision_mean",
    "precision_stddev",
    "recall_mean",
    "recall_stddev",
    "f1_mean",
    "f1_stddev",
    "accuracy_mean",
    "accuracy_stddev",
    "error_count_mean",
    "error_count_stddev",
]

VERSION_LABELS = {
    "baseline": "Baseline",
    "prefix": "Prefixo",
    "prefix_slither": "Prefixo + Slither",
    "slither": "Slither",
}


def expand_datasets(dataset_arg: str) -> list[str]:
    """Expand the special dataset selector used by the CLI."""
    if dataset_arg == "all":
        return list(config.DATASET_VARIANTS.keys())
    return [dataset_arg]


def discover_versions(outputs_dir: Path, version_arg: str) -> list[str]:
    if version_arg != "all":
        return [version_arg]
    if not outputs_dir.exists():
        return []
    return sorted(
        path.name
        for path in outputs_dir.iterdir()
        if path.is_dir() and not path.name.startswith(".")
    )


def discover_models(version_dir: Path, model_arg: str) -> list[str]:
    if model_arg != "all":
        return [model_dir_name(model_arg)]
    if not version_dir.exists():
        return []
    return sorted(
        path.name
        for path in version_dir.iterdir()
        if path.is_dir() and not path.name.startswith(".")
    )


def discover_datasets(model_dir: Path, dataset_arg: str) -> list[str]:
    if dataset_arg != "all":
        return expand_datasets(dataset_arg)

    configured_order = expand_datasets("all")
    return [
        dataset
        for dataset in configured_order
        if (model_dir / dataset / "runs").is_dir()
    ]


def discover_experiment_combinations(
    outputs_dir: str | Path,
    version_arg: str,
    model_arg: str,
    dataset_arg: str,
) -> list[tuple[str, str, str]]:
    outputs_path = Path(outputs_dir)
    combinations: list[tuple[str, str, str]] = []

    for version in discover_versions(outputs_path, version_arg):
        version_dir = outputs_path / version
        for model in discover_models(version_dir, model_arg):
            model_dir = version_dir / model
            for dataset in discover_datasets(model_dir, dataset_arg):
                if (model_dir / dataset / "runs").is_dir():
                    combinations.append((version, model, dataset))

    return combinations


def expected_contract_ids(dataset: str, dataset_root: str) -> list[str]:
    root = Path(dataset_root)
    candidates = [
        root / "contracts",
        root / dataset_prefix(dataset) / "contracts",
        Path(config.DATASET_VARIANTS[dataset]) / "contracts",
    ]
    for contracts_dir in candidates:
        if contracts_dir.exists():
            return sorted(
                path.name
                for path in contracts_dir.iterdir()
                if path.is_dir() and path.name.startswith("smartbugs_")
            )
    raise FileNotFoundError(
        f"Diretório de contratos não encontrado para dataset '{dataset}' em {dataset_root}"
    )


def compute_run_metrics(
    run_dir: Path, dataset_root: str, margin: int, match_type: bool
) -> dict[str, Any] | None:
    files = analysis_json_files(run_dir)
    if not files:
        return None

    with tempfile.TemporaryDirectory() as tmpdir:
        tmp_path = Path(tmpdir)
        for source in files:
            shutil.copy2(source, tmp_path / source.name)
        metrics = compute_metrics_from_dirs(
            str(tmp_path), dataset_root, margin, match_type
        )

    (run_dir / "metrics_summary.json").write_text(
        json.dumps(metrics, indent=2, ensure_ascii=False),
        encoding="utf-8",
    )
    return metrics


def aggregate_experiment_runs(
    version: str,
    dataset: str,
    model: str,
    outputs_dir: str,
    dataset_root: str,
    margin: int,
    match_type: bool,
    *,
    include_legacy: bool = True,
) -> dict[str, Any]:
    base_dir = experiment_dir(outputs_dir, version, model, dataset)
    run_dirs = list_run_dirs(base_dir, include_legacy=include_legacy)
    if not run_dirs:
        raise FileNotFoundError(f"Nenhuma run encontrada em {base_dir / 'runs'}")

    expected_ids = expected_contract_ids(dataset, dataset_root)
    per_run = []
    for run_dir in run_dirs:
        execution = run_execution_stats(run_dir, expected_ids, dataset)
        metrics = compute_run_metrics(run_dir, dataset_root, margin, match_type)
        per_run.append(
            {
                "run": run_dir.name,
                "path": str(run_dir),
                "execution": execution,
                "metrics": metrics,
            }
        )

    aggregate = aggregate_runs_metrics(
        [item["metrics"] for item in per_run if item["metrics"] is not None],
        [item["execution"] for item in per_run],
    )
    output = {
        "version": version,
        "model": model,
        "model_dir": model_dir_name(model),
        "dataset": dataset,
        "outputs_dir": str(base_dir),
        "generated_at": datetime.now().isoformat(),
        "parameters": {
            "dataset_root": dataset_root,
            "margin": margin,
            "match_type": match_type,
            "include_legacy": include_legacy,
        },
        "runs": per_run,
        "aggregate": aggregate,
    }

    base_dir.mkdir(parents=True, exist_ok=True)
    json_path = base_dir / "aggregate_metrics.json"
    csv_path = base_dir / "aggregate_metrics.csv"
    json_path.write_text(
        json.dumps(output, indent=2, ensure_ascii=False),
        encoding="utf-8",
    )
    write_aggregate_csv(csv_path, aggregate)
    return output


def load_json(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as handle:
        payload = json.load(handle)
    if not isinstance(payload, dict):
        raise ValueError("JSON raiz deve ser um objeto")
    return payload


def extract_aggregate_context(
    aggregate_file: Path, outputs_dir: Path
) -> tuple[str, str, str]:
    rel_parts = aggregate_file.relative_to(outputs_dir).parts
    if len(rel_parts) < 4 or aggregate_file.name != "aggregate_metrics.json":
        raise ValueError(
            "Caminho fora do padrão '<versao>/<modelo>/<dataset>/aggregate_metrics.json'"
        )
    version, model, dataset = rel_parts[0], rel_parts[1], rel_parts[2]
    return model, version, dataset


def display_version_name(version: str) -> str:
    return VERSION_LABELS.get(version, version)


def aggregate_stat(payload: dict[str, Any], scope: str, metric: str, field: str) -> Any:
    return payload.get("aggregate", {}).get(scope, {}).get(metric, {}).get(field)


def build_metrics_total_row(aggregate_file: Path, outputs_dir: Path) -> dict[str, Any]:
    model, version, dataset = extract_aggregate_context(aggregate_file, outputs_dir)
    payload = load_json(aggregate_file)
    runs = payload.get("runs")

    row = {
        "Modelo": model,
        "Versão": display_version_name(version),
        "Dataset": dataset,
        "run_count": len(runs) if isinstance(runs, list) else 0,
    }

    for metric in ("tp", "fp", "fn", "precision", "recall", "f1", "accuracy"):
        row[f"{metric}_mean"] = aggregate_stat(payload, "total", metric, "mean")
        row[f"{metric}_stddev"] = aggregate_stat(payload, "total", metric, "stddev")

    row["error_count_mean"] = aggregate_stat(
        payload, "execution", "error_count", "mean"
    )
    row["error_count_stddev"] = aggregate_stat(
        payload, "execution", "error_count", "stddev"
    )
    return row


def collect_metrics_total_rows(
    outputs_dir: Path,
) -> tuple[list[dict[str, Any]], list[tuple[Path, str]]]:
    rows: list[dict[str, Any]] = []
    warnings: list[tuple[Path, str]] = []

    for aggregate_file in sorted(outputs_dir.rglob("aggregate_metrics.json")):
        try:
            rows.append(build_metrics_total_row(aggregate_file, outputs_dir))
        except Exception as exc:
            warnings.append((aggregate_file, str(exc)))

    return rows, warnings


def write_metrics_total_csv(
    outputs_dir: str | Path,
) -> tuple[Path, int, list[tuple[Path, str]]]:
    outputs_path = Path(outputs_dir).resolve()
    output_csv = outputs_path / "metrics_total.csv"
    rows, warnings = collect_metrics_total_rows(outputs_path)

    def format_value(value: Any) -> Any:
        if isinstance(value, float):
            return str(value).replace(".", ",")
        return value

    formatted_rows = [
        {column: format_value(row.get(column)) for column in METRICS_TOTAL_COLUMNS}
        for row in rows
    ]

    output_csv.parent.mkdir(parents=True, exist_ok=True)
    with output_csv.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=METRICS_TOTAL_COLUMNS, delimiter=";")
        writer.writeheader()
        writer.writerows(formatted_rows)

    return output_csv, len(rows), warnings


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Agrega métricas de runs repetidas de um experimento"
    )
    parser.add_argument(
        "--version",
        default="all",
        help="Versão do experimento, ex: slither, ou 'all' para descobrir todas",
    )
    parser.add_argument(
        "--dataset",
        default="all",
        choices=[*config.DATASET_VARIANTS.keys(), "all"],
        help="Variante do dataset, ou 'all' para agregar todas em sequência",
    )
    parser.add_argument(
        "--model",
        default="all",
        help="Modelo no formato canônico/nome de diretório, ou 'all' para descobrir todos",
    )
    parser.add_argument(
        "--outputs-dir",
        default=config.OUTPUT_DIR,
        help=f"Diretório raiz de outputs (padrão: {config.OUTPUT_DIR})",
    )
    parser.add_argument(
        "--dataset-root",
        default=config.DATASET_ROOT,
        help=f"Raiz dos datasets (padrão: {config.DATASET_ROOT})",
    )
    parser.add_argument(
        "--margin",
        type=int,
        default=0,
        help="Margem de tolerância de linha para matching",
    )
    parser.add_argument(
        "--match-type",
        action="store_true",
        default=True,
        help="Exigir match de tipo de vulnerabilidade",
    )
    parser.add_argument(
        "--exclude-legacy",
        action="store_true",
        help="Ignora runs/r000 na agregação",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    aggregated = 0
    failed = 0
    combinations = discover_experiment_combinations(
        args.outputs_dir,
        args.version,
        args.model,
        args.dataset,
    )

    if not combinations:
        print("Nenhuma combinação com runs encontrada.")

    for version, model, dataset in combinations:
        print(f"\n=== {version}/{model}/{dataset} ===")
        try:
            result = aggregate_experiment_runs(
                version=version,
                dataset=dataset,
                model=model,
                outputs_dir=args.outputs_dir,
                dataset_root=os.path.abspath(args.dataset_root),
                margin=args.margin,
                match_type=args.match_type,
                include_legacy=not args.exclude_legacy,
            )
        except Exception as exc:
            print(f"Erro no dataset {dataset}: {exc}", file=sys.stderr)
            failed += 1
            continue

        base_dir = Path(result["outputs_dir"])
        print(f"Runs agregadas: {len(result['runs'])}")
        print(f"JSON: {base_dir / 'aggregate_metrics.json'}")
        print(f"CSV: {base_dir / 'aggregate_metrics.csv'}")
        aggregated += 1

    print("\n=== Resumo geral ===")
    print(f"Datasets agregados: {aggregated}")
    print(f"Datasets com falha: {failed}")
    metrics_total_path, rows_count, warnings = write_metrics_total_csv(args.outputs_dir)
    print(f"metrics_total.csv: {metrics_total_path}")
    print(f"Linhas no metrics_total.csv: {rows_count}")
    if warnings:
        print(f"Arquivos ignorados no metrics_total.csv: {len(warnings)}")
        for file_path, reason in warnings:
            print(f"- {file_path}: {reason}")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
