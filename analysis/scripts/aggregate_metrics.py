#!/usr/bin/env python3
"""Aggregate all metrics_summary.json files under benchmark_results.

Creates:
- benchmark_summary.json: nested structure results[model][config][dataset] = metrics
- benchmark_comparison.html: simple HTML comparison table
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any, Dict


def load_json(path: Path) -> Any:
    with path.open("r", encoding="utf-8") as handle:
        return json.load(handle)


def write_json(path: Path, data: Any) -> None:
    with path.open("w", encoding="utf-8") as handle:
        json.dump(data, handle, indent=2, ensure_ascii=False)


def extract_key_parts(metrics_file: Path, output_dir: Path) -> tuple[str, str, str]:
    rel_parts = metrics_file.relative_to(output_dir).parts
    # Esperado: model/config/dataset/metrics_summary.json
    if len(rel_parts) >= 4:
        return rel_parts[0], rel_parts[1], rel_parts[2]
    if len(rel_parts) == 3:
        return rel_parts[0], rel_parts[1], rel_parts[2]
    return "unknown", "unknown", "unknown"


def collect_results(output_dir: Path) -> tuple[Dict[str, Dict[str, Dict[str, Any]]], list[tuple[str, str, str, Any]]]:
    results: Dict[str, Dict[str, Dict[str, Any]]] = {}
    rows: list[tuple[str, str, str, Any]] = []

    for metrics_file in sorted(output_dir.rglob("metrics_summary.json")):
        try:
            model, config_name, dataset = extract_key_parts(metrics_file, output_dir)
            metrics = load_json(metrics_file)
            results.setdefault(model, {}).setdefault(config_name, {})[dataset] = metrics
            f1 = None
            total = metrics.get("total", {}) if isinstance(metrics, dict) else {}
            if isinstance(total, dict):
                f1 = total.get("f1")
            rows.append((model, config_name, dataset, f1))
        except Exception as exc:
            print(f"Warning: falha ao ler {metrics_file}: {exc}")

    return results, rows


def build_html(rows: list[tuple[str, str, str, Any]], summary_path: str) -> str:
    html_rows = []
    for model, config_name, dataset, f1 in rows:
        f1_display = "N/A" if f1 is None else f"{f1:.4f}"
        html_rows.append(
            "<tr>"
            f"<td>{model}</td>"
            f"<td>{config_name}</td>"
            f"<td>{dataset}</td>"
            f"<td>{f1_display}</td>"
            "</tr>"
        )

    return f"""<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Benchmark comparison</title>
  <style>
    body {{ font-family: Arial, sans-serif; margin: 24px; color: #222; }}
    table {{ border-collapse: collapse; width: 100%; margin-top: 16px; }}
    th, td {{ border: 1px solid #ccc; padding: 8px 10px; text-align: left; }}
    th {{ background: #f3f4f6; }}
    .meta {{ color: #555; font-size: 14px; }}
  </style>
</head>
<body>
  <h1>Benchmark comparison</h1>
  <p class="meta">Resumo agregado salvo em: {summary_path}</p>
  <table>
    <thead>
      <tr>
        <th>Model</th>
        <th>Config</th>
        <th>Dataset</th>
        <th>F1</th>
      </tr>
    </thead>
    <tbody>
      {''.join(html_rows)}
    </tbody>
  </table>
</body>
</html>
"""


def main() -> int:
    parser = argparse.ArgumentParser(description="Aggregate metrics_summary.json files")
    parser.add_argument(
        "--output-dir",
        default="benchmark_results",
        help="Diretório raiz dos resultados do benchmark",
    )
    args = parser.parse_args()

    output_dir = Path(args.output_dir).resolve()
    if not output_dir.exists():
        raise SystemExit(f"Diretório não encontrado: {output_dir}")

    results, rows = collect_results(output_dir)
    summary_path = output_dir / "benchmark_summary.json"
    html_path = output_dir / "benchmark_comparison.html"

    write_json(summary_path, results)
    html_path.write_text(build_html(rows, str(summary_path)), encoding="utf-8")

    total_files = len(rows)
    total_models = len(results)
    total_configs = sum(len(configs) for configs in results.values())
    total_datasets = sum(
        len(datasets)
        for configs in results.values()
        for datasets in configs.values()
    )

    print(f"Arquivos encontrados: {total_files}")
    print(f"Modelos agregados: {total_models}")
    print(f"Configurações agregadas: {total_configs}")
    print(f"Datasets agregados: {total_datasets}")
    print(f"Resumo salvo em: {summary_path}")
    print(f"HTML salvo em: {html_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
