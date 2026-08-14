#!/usr/bin/env python3
"""Helpers for repeated experiment runs.

The public scripts keep their CLI logic thin and share the path/run/statistics
rules here so the behavior is easy to test without invoking an LLM.
"""

from __future__ import annotations

import csv
import math
import re
from pathlib import Path
from statistics import mean, stdev
from typing import Any, Iterable

from analysis.core.model_registry import resolve_model_name, validate_supported_model


RUN_DIR_RE = re.compile(r"^r(\d{3})$")
SUMMARY_FILENAMES = {
    "summary.json",
    "metrics_summary.json",
    "aggregate_metrics.json",
    "benchmark_summary.json",
}


def resolve_experiment_model(model_name: str) -> str:
    """Resolve and validate a model name accepted by experiment CLIs.

    Besides canonical names such as ``llama3.1:8b``, this accepts the directory
    form used by previous outputs, e.g. ``llama3.1_8b``.

    When ``LLM_PROVIDER=nvidia``, validation against the Ollama registry is
    skipped because NVIDIA NIM has its own model catalogue.
    """
    import analysis.config as config

    provider = getattr(config, "LLM_PROVIDER", "openai")
    try:
        return validate_supported_model(model_name, provider=provider)
    except ValueError:
        if ":" not in model_name and "_" in model_name:
            candidate = model_name.rsplit("_", 1)
            if len(candidate) == 2:
                return validate_supported_model(":".join(candidate), provider=provider)
        raise


def model_dir_name(model_name: str, *, validate: bool = False) -> str:
    """Return the output-directory-safe model name."""
    if validate:
        resolved = resolve_experiment_model(model_name)
    else:
        try:
            resolved = resolve_experiment_model(model_name)
        except ValueError:
            resolved = resolve_model_name(model_name)
    return resolved.replace(":", "_").replace("/", "_")


def dataset_prefix(dataset: str) -> str:
    prefixes = {
        "curated": "smartbugs_curated",
        "no_comments": "smartbugs_curated_no_comments",
        "smartbugs_curated_no_comments_renamed": "smartbugs_curated_no_comments_renamed",
        "smartbugs_curated_renamed": "smartbugs_curated_renamed",
    }
    return prefixes.get(dataset, dataset)


def experiment_dir(
    outputs_dir: Path | str, version: str, model: str, dataset: str
) -> Path:
    return Path(outputs_dir) / version / model_dir_name(model) / dataset


def runs_dir(base_dir: Path | str) -> Path:
    return Path(base_dir) / "runs"


def analysis_json_files(directory: Path | str) -> list[Path]:
    """Return analysis output JSONs, excluding summaries/metrics."""
    directory = Path(directory)
    if not directory.exists():
        return []
    return sorted(
        path
        for path in directory.glob("*.json")
        if path.name not in SUMMARY_FILENAMES and path.name.endswith("_analysis.json")
    )


def expected_output_filename(dataset: str, contract_id: str) -> str:
    return f"{dataset_prefix(dataset)}_{contract_id}_analysis.json"


def run_index(path: Path) -> int | None:
    match = RUN_DIR_RE.match(path.name)
    if not match:
        return None
    return int(match.group(1))


def list_run_dirs(base_dir: Path | str, *, include_legacy: bool = True) -> list[Path]:
    root = runs_dir(base_dir)
    if not root.exists():
        return []

    result = []
    for path in root.iterdir():
        if not path.is_dir():
            continue
        index = run_index(path)
        if index is None:
            continue
        if not include_legacy and index == 0:
            continue
        result.append(path)
    return sorted(result, key=lambda path: run_index(path) or 0)


def count_runs(base_dir: Path | str, *, include_legacy: bool = True) -> int:
    return len(list_run_dirs(base_dir, include_legacy=include_legacy))


def next_run_dir(base_dir: Path | str) -> Path:
    root = runs_dir(base_dir)
    indexes = [
        index
        for index in (run_index(path) for path in list_run_dirs(base_dir))
        if index is not None
    ]
    next_index = (max(indexes) + 1) if indexes else 1
    return root / f"r{next_index:03d}"


def count_complete_nonlegacy_runs(
    base_dir: Path | str, expected_contract_ids: Iterable[str], dataset: str
) -> int:
    expected = set(expected_contract_ids)
    return sum(
        1
        for path in list_run_dirs(base_dir, include_legacy=False)
        if missing_contract_ids(path, expected, dataset) == []
    )


def generated_contract_ids(run_path: Path | str, dataset: str) -> set[str]:
    prefix = f"{dataset_prefix(dataset)}_"
    generated = set()
    for path in analysis_json_files(run_path):
        stem = path.name[:-5]
        if stem.endswith("_analysis"):
            stem = stem[: -len("_analysis")]
        if stem.startswith(prefix):
            generated.add(stem[len(prefix) :])
    return generated


def missing_contract_ids(
    run_path: Path | str, expected_contract_ids: Iterable[str], dataset: str
) -> list[str]:
    generated = generated_contract_ids(run_path, dataset)
    return sorted(set(expected_contract_ids) - generated)


def run_execution_stats(
    run_path: Path | str, expected_contract_ids: Iterable[str], dataset: str
) -> dict[str, Any]:
    expected = sorted(set(expected_contract_ids))
    generated = generated_contract_ids(run_path, dataset)
    missing = sorted(set(expected) - generated)
    return {
        "expected_contracts": len(expected),
        "generated_contracts": len(generated),
        "missing_contracts": len(missing),
        "missing_contract_ids": missing,
        "error_count": len(missing),
        "complete": len(missing) == 0,
    }


def summarize_values(values: list[float | int | None]) -> dict[str, Any]:
    numeric = [float(value) for value in values if value is not None]
    if not numeric:
        return {"count": 0, "mean": None, "stddev": None, "min": None, "max": None}
    return {
        "count": len(numeric),
        "mean": mean(numeric),
        "stddev": stdev(numeric) if len(numeric) >= 2 else None,
        "min": min(numeric),
        "max": max(numeric),
    }


def aggregate_metric_values(
    per_run_metrics: list[dict[str, Any]], metric_names: Iterable[str]
) -> dict[str, dict[str, Any]]:
    return {
        metric: summarize_values(
            [
                metrics.get(metric)
                for metrics in per_run_metrics
                if isinstance(metrics, dict)
            ]
        )
        for metric in metric_names
    }


def aggregate_runs_metrics(
    run_metrics: list[dict[str, Any]],
    execution_stats: list[dict[str, Any]] | None = None,
) -> dict[str, Any]:
    total_metrics = ("precision", "recall", "f1", "accuracy", "tp", "fp", "fn")
    per_type_metrics = ("precision", "recall", "f1", "tp", "fp", "fn")

    totals = [
        metrics.get("total", {})
        for metrics in run_metrics
        if isinstance(metrics.get("total"), dict)
    ]

    type_names = sorted(
        {
            type_name
            for metrics in run_metrics
            for type_name, values in metrics.get("per_type", {}).items()
            if isinstance(values, dict)
        }
    )

    per_type = {}
    for type_name in type_names:
        values_for_type = [
            metrics.get("per_type", {}).get(type_name, {}) for metrics in run_metrics
        ]
        per_type[type_name] = aggregate_metric_values(
            values_for_type, per_type_metrics
        )

    aggregate = {
        "total": aggregate_metric_values(totals, total_metrics),
        "per_type": per_type,
    }

    if execution_stats is not None:
        aggregate["execution"] = aggregate_metric_values(
            execution_stats,
            (
                "expected_contracts",
                "generated_contracts",
                "missing_contracts",
                "error_count",
                "complete",
            ),
        )

    return aggregate


def flatten_aggregate_rows(aggregate: dict[str, Any]) -> list[dict[str, Any]]:
    rows = []

    for metric, stats in aggregate.get("execution", {}).items():
        rows.append({"scope": "execution", "type": "", "metric": metric, **stats})

    for metric, stats in aggregate.get("total", {}).items():
        rows.append({"scope": "total", "type": "", "metric": metric, **stats})

    for type_name, metrics in aggregate.get("per_type", {}).items():
        for metric, stats in metrics.items():
            rows.append(
                {"scope": "per_type", "type": type_name, "metric": metric, **stats}
            )

    return rows


def write_aggregate_csv(path: Path | str, aggregate: dict[str, Any]) -> None:
    rows = flatten_aggregate_rows(aggregate)
    fieldnames = ["scope", "type", "metric", "count", "mean", "stddev", "min", "max"]
    with Path(path).open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def is_json_number(value: Any) -> bool:
    return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)
