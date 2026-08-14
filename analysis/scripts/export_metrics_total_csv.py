#!/usr/bin/env python3
"""Exporta os campos de `total` de arquivos metrics_*.json para CSV.

Estrutura esperada dos arquivos:
  analysis/outputs/<versao>/<modelo>/metrics_<dataset>.json

Uso:
  python analysis/scripts/export_metrics_total_csv.py \
    --outputs-dir analysis/outputs \
    --output-csv analysis/outputs/metrics_total.csv
"""

from __future__ import annotations

import argparse
import csv
import json
from pathlib import Path
from typing import Any

CSV_COLUMNS = [
    "Modelo",
    "Versão",
    "Dataset",
    "tp",
    "fp",
    "fn",
    "precision",
    "recall",
    "f1",
    "accuracy",
    "total_ground_truth",
]


def load_json(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as handle:
        data = json.load(handle)
    if not isinstance(data, dict):
        raise ValueError("JSON raiz deve ser um objeto")
    return data


def extract_context(metrics_file: Path, outputs_dir: Path) -> tuple[str, str, str]:
    rel_parts = metrics_file.relative_to(outputs_dir).parts

    if len(rel_parts) < 3:
        raise ValueError(
            "Caminho fora do padrão esperado '<versao>/<modelo>/metrics_<dataset>.json'"
        )

    versao = rel_parts[0]
    modelo = rel_parts[1]
    filename = metrics_file.name

    if not (filename.startswith("metrics_") and filename.endswith(".json")):
        raise ValueError("Nome de arquivo fora do padrão 'metrics_<dataset>.json'")

    dataset = filename[len("metrics_") : -len(".json")]
    return modelo, versao, dataset


def collect_rows(
    outputs_dir: Path,
) -> tuple[list[dict[str, Any]], list[tuple[Path, str]]]:
    rows: list[dict[str, Any]] = []
    warnings: list[tuple[Path, str]] = []

    for metrics_file in sorted(outputs_dir.rglob("metrics_*.json")):
        try:
            modelo, versao, dataset = extract_context(metrics_file, outputs_dir)
            payload = load_json(metrics_file)
            total = payload.get("total")

            if not isinstance(total, dict):
                raise ValueError("Campo 'total' ausente ou inválido")

            rows.append(
                {
                    "Modelo": modelo,
                    "Versão": versao,
                    "Dataset": dataset,
                    "tp": total.get("tp"),
                    "fp": total.get("fp"),
                    "fn": total.get("fn"),
                    "precision": total.get("precision"),
                    "recall": total.get("recall"),
                    "f1": total.get("f1"),
                    "accuracy": total.get("accuracy"),
                    "total_ground_truth": total.get("total_ground_truth"),
                }
            )
        except Exception as exc:
            warnings.append((metrics_file, str(exc)))

    return rows, warnings


def write_csv(path: Path, rows: list[dict[str, Any]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)

    def format_value(value: Any) -> Any:
        if isinstance(value, float):
            return str(value).replace(".", ",")
        return value

    formatted_rows = [
        {column: format_value(row.get(column)) for column in CSV_COLUMNS}
        for row in rows
    ]

    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=CSV_COLUMNS, delimiter=";")
        writer.writeheader()
        writer.writerows(formatted_rows)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Consolida total de metrics_*.json em um CSV"
    )
    parser.add_argument(
        "--outputs-dir",
        default="analysis/outputs",
        help="Diretorio raiz onde estao as pastas de versao/modelo",
    )
    parser.add_argument(
        "--output-csv",
        default="analysis/outputs/metrics_total.csv",
        help="Caminho do CSV de saida",
    )
    args = parser.parse_args()

    outputs_dir = Path(args.outputs_dir).resolve()
    output_csv = Path(args.output_csv).resolve()

    if not outputs_dir.exists():
        raise SystemExit(f"Diretorio nao encontrado: {outputs_dir}")

    rows, warnings = collect_rows(outputs_dir)
    write_csv(output_csv, rows)

    print(f"Arquivos processados com sucesso: {len(rows)}")
    print(f"CSV gerado em: {output_csv}")

    if warnings:
        print(f"Arquivos ignorados por erro: {len(warnings)}")
        for file_path, reason in warnings:
            print(f"- {file_path}: {reason}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
