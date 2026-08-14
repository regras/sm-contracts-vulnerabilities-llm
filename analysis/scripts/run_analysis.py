"""
Script para analisar um contrato Solidity individual
"""

import sys
import json
import logging
import argparse
import importlib
import os
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent.parent))

from analysis.config import OUTPUT_DIR, LOG_LEVEL, LOG_FILE
from analysis.core.workflow import run_analysis
from analysis.config import ENABLED_TOOLS
from analysis.core.model_registry import validate_supported_model

# If tools are enabled, we pass contract path into workflow state via environment-like field

# Configurar logging
logging.basicConfig(
    level=LOG_LEVEL,
    format="%(asctime)s - %(name)s - %(levelname)s - %(message)s",
    handlers=[
        logging.FileHandler(LOG_FILE),
        logging.StreamHandler(sys.stdout),
    ],
)
logger = logging.getLogger(__name__)


def analyze_contract_file(contract_path: str) -> dict:
    """
    Analisa um arquivo de contrato Solidity

    Args:
        contract_path: Caminho para arquivo .sol

    Returns:
        Resultado da análise (JSON estruturado)
    """
    contract_path = Path(contract_path)

    if not contract_path.exists():
        logger.error(f"Arquivo não encontrado: {contract_path}")
        sys.exit(1)

    if not contract_path.suffix == ".sol":
        logger.warning(f"Arquivo pode não ser Solidity: {contract_path}")

    contract_id = (
        contract_path.parent.name
        if contract_path.name == "source.sol"
        else contract_path.stem
    )

    dataset_id = (
        contract_path.parent.parent.parent.name
        if contract_path.name == "source.sol"
        else contract_path.stem
    )

    # Ler código do contrato
    logger.info(f"Lendo contrato: {contract_path}")
    with open(contract_path, "r", encoding="utf-8") as f:
        source_code = f.read()

    logger.info(f"Analisando contrato ({len(source_code)} caracteres)...")

    # Executar análise
    # Se ferramentas externas estiverem habilitadas, envie o caminho do contrato para que o nó
    # de análise possa invocar ferramentas como Slither.
    state = {"contract_source": source_code}
    if ENABLED_TOOLS:
        state["contract_path"] = str(contract_path)

    resultado = run_analysis(state)

    if isinstance(resultado, dict) and "contract_id" not in resultado:
        resultado["contract_id"] = contract_id
    if isinstance(resultado, dict) and "dataset_id" not in resultado:
        resultado["dataset_id"] = dataset_id

    # Salvar resultado
    output_file = Path(OUTPUT_DIR) / f"{dataset_id}_{contract_id}_analysis.json"
    logger.info(f"Salvando resultado em: {output_file}")

    with open(output_file, "w", encoding="utf-8") as f:
        json.dump(resultado, f, indent=2, ensure_ascii=False)

    logger.info(
        f"Analysis complete. Vulnerabilities found: {len(resultado.get('vulnerabilities', resultado.get('vulnerabilidades', [])))}"
    )

    return resultado


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Analisar um contrato Solidity individual"
    )
    parser.add_argument("contract_path", help="Caminho para o arquivo .sol")
    parser.add_argument(
        "--tools",
        default=None,
        help="Ferramentas a habilitar (separadas por vírgula). Ex: --tools slither ou --tools slither,custom",
    )
    parser.add_argument(
        "--model",
        default=None,
        help="Modelo LLM a usar nesta execução (ex: qwen2.5-coder:7b)",
    )

    args = parser.parse_args()
    contract_path = args.contract_path

    reload_config = False

    if args.model:
        import analysis.config as _cfg

        try:
            resolved_model = validate_supported_model(
                args.model, provider=getattr(_cfg, "LLM_PROVIDER", "openai")
            )
        except ValueError as exc:
            parser.error(str(exc))

        os.environ["LLM_MODEL"] = resolved_model
        reload_config = True
        logger.info(f"Modelo LLM via CLI: {resolved_model}")

    # Se --tools foi fornecido, sobrescreve a variável de ambiente
    if args.tools:
        os.environ["ENABLED_TOOLS"] = args.tools
        reload_config = True

    if reload_config:
        # Recarregar config para pegar os novos valores
        import analysis.config

        importlib.reload(analysis.config)
        from analysis.config import ENABLED_TOOLS as RELOADED_TOOLS
        from analysis.config import MODEL as RELOADED_MODEL

        logger.info(
            f"Ferramentas habilitadas via CLI: {', '.join(RELOADED_TOOLS) or 'nenhuma'}"
        )
        logger.info(f"Modelo LLM ativo: {RELOADED_MODEL}")

    resultado = analyze_contract_file(contract_path)

    print("\n=== Resultado da Análise ===")
    print(json.dumps(resultado, indent=2, ensure_ascii=False))
