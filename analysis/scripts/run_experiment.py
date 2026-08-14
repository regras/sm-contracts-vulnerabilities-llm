#!/usr/bin/env python3
"""Run repeated contract-analysis experiments.

Example:
  python analysis/scripts/run_experiment.py \
    --version slither \
    --dataset smartbugs_curated_no_comments_renamed \
    --model llama3.1:8b \
    --target-runs 10
"""

from __future__ import annotations

import argparse
import importlib
import json
import logging
import os
import sys
import time
from datetime import datetime
from pathlib import Path
from typing import Any

repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
if repo_root not in sys.path:
    sys.path.insert(0, repo_root)

from analysis import config
from analysis.scripts.experiment_runs import (
    count_runs,
    dataset_prefix,
    expected_output_filename,
    experiment_dir,
    list_run_dirs,
    missing_contract_ids,
    model_dir_name,
    next_run_dir,
    resolve_experiment_model,
    run_execution_stats,
)

logger = logging.getLogger(__name__)


def expand_datasets(dataset_arg: str) -> list[str]:
    """Expand the special dataset selector used by the CLI."""
    if dataset_arg == "all":
        return list(config.DATASET_VARIANTS.keys())
    return [dataset_arg]


def configure_logging() -> None:
    logging.basicConfig(
        level=config.LOG_LEVEL,
        format="%(asctime)s - %(name)s - %(levelname)s - %(message)s",
        handlers=[
            logging.FileHandler(config.LOG_FILE),
            logging.StreamHandler(sys.stdout),
        ],
    )


def configure_runtime(model: str, tools: str | None) -> str:
    """Set runtime env and reload config-backed modules."""
    resolved_model = resolve_experiment_model(model)
    os.environ["LLM_MODEL"] = resolved_model
    if tools is not None:
        os.environ["ENABLED_TOOLS"] = tools

    import analysis.config as analysis_config
    import analysis.core.llm_client as llm_client
    import analysis.core.workflow as workflow

    importlib.reload(analysis_config)
    importlib.reload(llm_client)
    importlib.reload(workflow)
    return resolved_model


def get_contract_dirs(dataset: str, limit: int | None = None) -> list[Path]:
    if dataset not in config.DATASET_VARIANTS:
        raise ValueError(
            f"Dataset inválido: {dataset}. Opções: {', '.join(config.DATASET_VARIANTS)}"
        )

    contracts_dir = Path(config.DATASET_VARIANTS[dataset]) / "contracts"
    if not contracts_dir.exists():
        raise FileNotFoundError(f"Diretório de contratos não encontrado: {contracts_dir}")

    contracts = sorted(
        path for path in contracts_dir.iterdir() if path.is_dir() and path.name.startswith("smartbugs_")
    )
    if limit is not None:
        contracts = contracts[:limit]
    return contracts


def find_incomplete_run(
    base_dir: Path,
    expected_contract_ids: list[str],
    dataset: str,
    *,
    include_legacy: bool = True,
) -> Path | None:
    for run_dir in list_run_dirs(base_dir, include_legacy=include_legacy):
        if missing_contract_ids(run_dir, expected_contract_ids, dataset):
            return run_dir
    return None


def load_source(contract_dir: Path) -> tuple[Path, str]:
    source_file = contract_dir / "source.sol"
    if not source_file.exists():
        raise FileNotFoundError(f"source.sol não encontrado em {contract_dir}")
    return source_file, source_file.read_text(encoding="utf-8")


def run_single_repetition(
    run_dir: Path,
    contracts: list[Path],
    dataset: str,
    model: str,
    version: str,
    tools: str | None,
) -> dict[str, Any]:
    from analysis import config as active_config
    from analysis.core.workflow import run_analysis

    run_dir.mkdir(parents=True, exist_ok=True)
    expected_ids = [contract.name for contract in contracts]
    missing_ids = set(missing_contract_ids(run_dir, expected_ids, dataset))

    stats: dict[str, Any] = {
        "version": version,
        "model": model,
        "model_dir": model_dir_name(model),
        "dataset": dataset,
        "dataset_prefix": dataset_prefix(dataset),
        "tools": active_config.ENABLED_TOOLS,
        "requested_tools": tools,
        "run": run_dir.name,
        "output_dir": str(run_dir),
        "timestamp_start": datetime.now().isoformat(),
        "total": len(contracts),
        "already_present": len(contracts) - len(missing_ids),
        "processados": 0,
        "sucesso": 0,
        "falha": 0,
        "erros": [],
    }

    logger.info(
        "Iniciando %s: %s contratos faltantes de %s",
        run_dir.name,
        len(missing_ids),
        len(contracts),
    )

    min_interval = float(getattr(active_config, "LLM_MIN_INTERVAL_S", 0) or 0)
    contract_by_id = {contract.name: contract for contract in contracts}
    for index, contract_id in enumerate(sorted(missing_ids), 1):
        if min_interval > 0 and index > 1:
            time.sleep(min_interval)
        contract_dir = contract_by_id[contract_id]
        output_file = run_dir / expected_output_filename(dataset, contract_id)
        try:
            source_file, source_code = load_source(contract_dir)
            logger.info("[%s/%s] Analisando %s", index, len(missing_ids), contract_id)

            state: dict[str, Any] = {"contract_source": source_code}
            if active_config.ENABLED_TOOLS:
                state["contract_path"] = str(source_file)

            t_start = time.monotonic()
            result = run_analysis(state)
            duration_ms = round((time.monotonic() - t_start) * 1000)

            import analysis.core.llm_client as llm_mod
            import analysis.core.workflow as workflow_mod

            client = llm_mod._cached_client
            tokens_used = getattr(client, "last_usage", None)

            payload = {
                "contract_id": contract_id,
                "dataset_id": dataset_prefix(dataset),
                **(result if isinstance(result, dict) else {"resultado": result}),
                "duration_ms": duration_ms,
                "tokens_used": tokens_used,
                "model": model,
                "prompt_variant": getattr(workflow_mod, "LAST_PROMPT_VARIANT", None),
            }
            if getattr(active_config, "LOG_PROMPTS", False):
                payload["prompt"] = getattr(workflow_mod, "LAST_PROMPT", None)
            output_file.write_text(
                json.dumps(payload, indent=2, ensure_ascii=False),
                encoding="utf-8",
            )
            stats["sucesso"] += 1
        except Exception as exc:  # pragma: no cover - exercised through integration usage
            logger.error("Erro ao processar %s: %s", contract_id, exc, exc_info=True)
            stats["falha"] += 1
            stats["erros"].append({"contract": contract_id, "error": str(exc)})
            error_cooldown = float(getattr(active_config, "LLM_ERROR_COOLDOWN_S", 0) or 0)
            if error_cooldown > 0:
                logger.info(
                    "Aguardando %.1fs após falha antes de continuar (LLM_ERROR_COOLDOWN_S)",
                    error_cooldown,
                )
                time.sleep(error_cooldown)
        finally:
            stats["processados"] += 1

    execution = run_execution_stats(run_dir, expected_ids, dataset)
    stats.update(execution)
    stats["remaining"] = execution["missing_contract_ids"]
    stats["timestamp_end"] = datetime.now().isoformat()

    summary_file = run_dir / "summary.json"
    summary_file.write_text(
        json.dumps(stats, indent=2, ensure_ascii=False),
        encoding="utf-8",
    )

    logger.info(
        "Run %s concluída: sucesso=%s falha=%s complete=%s",
        run_dir.name,
        stats["sucesso"],
        stats["falha"],
        stats["complete"],
    )
    return stats


def run_until_target(
    version: str,
    dataset: str,
    model: str,
    target_runs: int,
    outputs_dir: str,
    tools: str | None = None,
    limit: int | None = None,
    retry_missing: bool = False,
    retry_rounds: int = 1,
    retry_cooldown_s: float = 0.0,
) -> list[dict[str, Any]]:
    if target_runs < 0:
        raise ValueError("--target-runs deve ser >= 0")

    resolved_model = configure_runtime(model, tools)
    contracts = get_contract_dirs(dataset, limit)
    expected_ids = [contract.name for contract in contracts]
    base_dir = experiment_dir(outputs_dir, version, resolved_model, dataset)
    (base_dir / "runs").mkdir(parents=True, exist_ok=True)

    logger.info(
        "Experimento %s/%s/%s: %s/%s runs totais",
        version,
        model_dir_name(resolved_model),
        dataset,
        count_runs(base_dir),
        target_runs,
    )

    summaries = []

    if retry_missing:
        for round_idx in range(max(1, retry_rounds)):
            round_had_missing = False
            for run_dir in list_run_dirs(base_dir, include_legacy=True):
                if not missing_contract_ids(run_dir, expected_ids, dataset):
                    continue
                round_had_missing = True
                summary = run_single_repetition(
                    run_dir,
                    contracts,
                    dataset,
                    resolved_model,
                    version,
                    tools,
                )
                summaries.append(summary)

            is_last_round = round_idx == retry_rounds - 1
            still_missing = any(
                missing_contract_ids(run_dir, expected_ids, dataset)
                for run_dir in list_run_dirs(base_dir, include_legacy=True)
            )
            if not round_had_missing or not still_missing or is_last_round:
                break
            if retry_cooldown_s > 0:
                logger.info(
                    "Retry round %s/%s: contratos ainda faltando, aguardando %.1fs antes da próxima rodada",
                    round_idx + 1,
                    retry_rounds,
                    retry_cooldown_s,
                )
                time.sleep(retry_cooldown_s)

    while count_runs(base_dir) < target_runs:
        run_dir = next_run_dir(base_dir)
        summary = run_single_repetition(
            run_dir,
            contracts,
            dataset,
            resolved_model,
            version,
            tools,
        )
        summaries.append(summary)

    return summaries


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Executa experimentos repetidos por versão/modelo/dataset"
    )
    parser.add_argument("--version", required=True, help="Versão do experimento, ex: slither")
    parser.add_argument(
        "--dataset",
        required=True,
        choices=[*config.DATASET_VARIANTS.keys(), "all"],
        help="Variante do dataset, ou 'all' para executar todas em sequência",
    )
    parser.add_argument(
        "--model",
        required=True,
        help="Modelo LLM, ex: llama3.1:8b ou llama3.1_8b",
    )
    parser.add_argument(
        "--target-runs",
        type=int,
        required=True,
        help="Quantidade total de runs desejadas, incluindo r000 quando existir",
    )
    parser.add_argument(
        "--outputs-dir",
        default=config.OUTPUT_DIR,
        help=f"Diretório raiz de outputs (padrão: {config.OUTPUT_DIR})",
    )
    parser.add_argument(
        "--tools",
        default=None,
        help="Ferramentas a habilitar, separadas por vírgula. Ex: slither",
    )
    parser.add_argument(
        "--limit",
        type=int,
        default=None,
        help="Limite opcional de contratos, útil para smoke tests",
    )
    parser.add_argument(
        "--retry-missing",
        action="store_true",
        help="Tenta os contratos faltantes de todas as runs existentes antes de criar runs novas",
    )
    parser.add_argument(
        "--retry-rounds",
        type=int,
        default=1,
        help="Com --retry-missing, quantas rodadas repetir a varredura de contratos "
        "faltantes (útil para absorver erros transitórios do provedor, ex: NIM 503/504). "
        "Padrão: 1 (comportamento antigo, uma única tentativa).",
    )
    parser.add_argument(
        "--retry-cooldown-s",
        type=float,
        default=30.0,
        help="Pausa em segundos entre rodadas de --retry-rounds (padrão: 30s)",
    )
    return parser.parse_args()


def main() -> int:
    configure_logging()
    args = parse_args()
    total_summaries = 0
    total_failed = 0
    had_error = False

    for dataset in expand_datasets(args.dataset):
        print(f"\n=== Dataset: {dataset} ===")
        try:
            summaries = run_until_target(
                version=args.version,
                dataset=dataset,
                model=args.model,
                target_runs=args.target_runs,
                outputs_dir=args.outputs_dir,
                tools=args.tools,
                limit=args.limit,
                retry_missing=args.retry_missing,
                retry_rounds=args.retry_rounds,
                retry_cooldown_s=args.retry_cooldown_s,
            )
        except Exception as exc:
            logger.error("Erro fatal no dataset %s: %s", dataset, exc, exc_info=True)
            had_error = True
            continue

        if summaries:
            failed = sum(summary.get("falha", 0) for summary in summaries)
            total_summaries += len(summaries)
            total_failed += failed
            print(f"Runs executadas/retomadas neste dataset: {len(summaries)}")
            print(f"Falhas neste dataset: {failed}")
        else:
            print("Nenhuma run necessária neste dataset; target já atendido.")

    print("\n=== Resumo geral ===")
    print(f"Runs executadas/retomadas: {total_summaries}")
    print(f"Falhas nesta chamada: {total_failed}")
    return 0 if not had_error and total_failed == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
