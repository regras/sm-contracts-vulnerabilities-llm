#!/usr/bin/env python3
"""Run the baseline target-5 model experiments sequentially."""

from __future__ import annotations

import argparse
import subprocess
import sys
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]

COMMANDS = [
    [
        sys.executable,
        "analysis/scripts/run_experiment.py",
        "--version",
        "baseline",
        "--dataset",
        "all",
        "--model",
        "deepseek-coder:6.7b",
        "--target-runs",
        "5",
        "--retry-missing",
    ],
    [
        sys.executable,
        "analysis/scripts/run_experiment.py",
        "--version",
        "baseline",
        "--dataset",
        "all",
        "--model",
        "qwen2.5-coder:7b",
        "--target-runs",
        "5",
        "--retry-missing",
    ],
    [
        sys.executable,
        "analysis/scripts/run_experiment.py",
        "--version",
        "baseline",
        "--dataset",
        "all",
        "--model",
        "deepseek-r1:7b",
        "--target-runs",
        "5",
        "--retry-missing",
    ],
]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Executa sequencialmente os experimentos baseline target-runs=5"
    )
    parser.add_argument(
        "--stop-on-failure",
        action="store_true",
        help="Interrompe a sequencia no primeiro comando com erro",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Mostra os comandos sem executa-los",
    )
    return parser.parse_args()


def format_command(command: list[str]) -> str:
    return " ".join(command)


def main() -> int:
    args = parse_args()
    results: list[tuple[int, int, float]] = []

    for index, command in enumerate(COMMANDS, start=1):
        print("=" * 80)
        print(f"Comando {index}/{len(COMMANDS)}")
        print(format_command(command))
        print("=" * 80, flush=True)

        if args.dry_run:
            results.append((index, 0, 0.0))
            continue

        start = time.monotonic()
        completed = subprocess.run(command, cwd=REPO_ROOT)
        duration = time.monotonic() - start
        results.append((index, completed.returncode, duration))

        print(
            f"\nComando {index} finalizado com exit code {completed.returncode} "
            f"em {duration:.1f}s\n",
            flush=True,
        )

        if completed.returncode != 0 and args.stop_on_failure:
            break

    failures = [result for result in results if result[1] != 0]

    print("=" * 80)
    print("Resumo")
    print("=" * 80)
    for index, returncode, duration in results:
        print(f"Comando {index}: exit={returncode}, duracao={duration:.1f}s")

    if failures:
        print(f"Falhas: {len(failures)}")
        return 1

    print("Todos os comandos terminaram com sucesso.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
