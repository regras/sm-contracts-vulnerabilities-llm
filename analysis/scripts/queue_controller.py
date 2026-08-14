"""
Controlador de fila para processar múltiplos contratos
"""

import sys
import json
import logging
import argparse
import os
import importlib
from pathlib import Path
from datetime import datetime

sys.path.insert(0, str(Path(__file__).parent.parent.parent))

from analysis.config import (
    DATASET_VARIANTS,
    DEFAULT_DATASET,
    OUTPUT_DIR,
    LOG_LEVEL,
    LOG_FILE,
)
from analysis.core.workflow import run_analysis
from analysis.config import ENABLED_TOOLS
from analysis.core.model_registry import validate_supported_model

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


class QueueController:
    """Controlador de fila para processamento em lote"""

    def __init__(self, dataset_variant: str, output_dir: str, limit: int = None):
        self.dataset_variant = dataset_variant
        self.output_dir = Path(output_dir)
        self.limit = limit

        # Validar dataset
        if dataset_variant not in DATASET_VARIANTS:
            raise ValueError(f"Dataset inválido: {dataset_variant}")

        self.dataset_path = Path(DATASET_VARIANTS[dataset_variant])
        self.contracts_path = self.dataset_path / "contracts"

        if not self.contracts_path.exists():
            raise FileNotFoundError(
                f"Diretório de contratos não encontrado: {self.contracts_path}"
            )

        # Criar diretório de saída
        self.output_dir.mkdir(parents=True, exist_ok=True)

        self.stats = {
            "total": 0,
            "processados": 0,
            "sucesso": 0,
            "falha": 0,
            "erros": [],
        }

    def get_contracts(self):
        """Lista todos os contratos disponíveis"""
        contracts = sorted(
            [
                d
                for d in self.contracts_path.iterdir()
                if d.is_dir() and d.name.startswith("smartbugs_")
            ]
        )

        if self.limit:
            contracts = contracts[: self.limit]

        return contracts

    def process_contract(self, contract_dir: Path) -> bool:
        """
        Processa um contrato individual

        Args:
            contract_dir: Caminho para pasta do contrato

        Returns:
            True se sucesso, False se falha
        """
        try:
            source_file = contract_dir / "source.sol"

            if not source_file.exists():
                logger.warning(f"source.sol não encontrado em {contract_dir}")
                return False

            # Ler código
            with open(source_file, "r", encoding="utf-8") as f:
                source_code = f.read()

            logger.info(f"Analisando: {contract_dir.name}")

            # Executar análise
            state = {"contract_source": source_code}
            if ENABLED_TOOLS:
                state["contract_path"] = str(source_file)

            resultado = run_analysis(state)

            # Salvar resultado
            output_file = (
                self.output_dir / f"{self.dataset_variant}_{contract_dir.name}.json"
            )
            with open(output_file, "w", encoding="utf-8") as f:
                json.dump(
                    {"contract_id": contract_dir.name, **resultado},
                    f,
                    indent=2,
                    ensure_ascii=False,
                )

            vuln_count = len(resultado.get("vulnerabilities", resultado.get("vulnerabilidades", [])))
            logger.info(
                f"✓ {contract_dir.name}: {vuln_count} vulnerabilidades encontradas"
            )

            return True

        except Exception as e:
            logger.error(f"✗ Erro ao processar {contract_dir.name}: {str(e)}")
            self.stats["erros"].append({"contract": contract_dir.name, "error": str(e)})
            return False

    def run(self):
        """Executa processamento de todos os contratos"""
        contracts = self.get_contracts()
        self.stats["total"] = len(contracts)

        logger.info(
            f"Iniciando processamento de {self.stats['total']} contratos do dataset '{self.dataset_variant}'"
        )
        logger.info(f"Saída: {self.output_dir}")

        for i, contract_dir in enumerate(contracts, 1):
            logger.info(
                f"\n[{i}/{self.stats['total']}] Processando {contract_dir.name}..."
            )

            if self.process_contract(contract_dir):
                self.stats["sucesso"] += 1
            else:
                self.stats["falha"] += 1

            self.stats["processados"] += 1

        return self.stats

    def save_summary(self):
        """Salva resumo de execução"""
        summary = {
            "dataset": self.dataset_variant,
            "timestamp": datetime.now().isoformat(),
            "stats": self.stats,
        }

        summary_file = self.output_dir / "summary.json"
        with open(summary_file, "w", encoding="utf-8") as f:
            json.dump(summary, f, indent=2, ensure_ascii=False)

        logger.info(f"\n{'='*60}")
        logger.info("RESUMO DE EXECUÇÃO")
        logger.info(f"{'='*60}")
        logger.info(f"Total: {self.stats['total']}")
        logger.info(f"Processados: {self.stats['processados']}")
        logger.info(f"Sucesso: {self.stats['sucesso']}")
        logger.info(f"Falha: {self.stats['falha']}")

        if self.stats["erros"]:
            logger.warning(f"\nErros encontrados ({len(self.stats['erros'])}):")
            for error in self.stats["erros"][:5]:
                logger.warning(f"  - {error['contract']}: {error['error']}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description="Processar múltiplos contratos em fila"
    )
    parser.add_argument(
        "--dataset",
        choices=list(DATASET_VARIANTS.keys()),
        default=DEFAULT_DATASET,
        help=f"Variante do dataset a usar (padrão: {DEFAULT_DATASET})",
    )
    parser.add_argument(
        "--limit", type=int, default=None, help="Limite máximo de contratos a processar"
    )
    parser.add_argument(
        "--output-dir",
        default=OUTPUT_DIR,
        help=f"Diretório de saída (padrão: {OUTPUT_DIR})",
    )
    parser.add_argument(
        "--tools",
        default=None,
        help="Ferramentas a habilitar (separadas por vírgula). Ex: --tools slither ou --tools slither,custom",
    )
    parser.add_argument(
        "--model",
        default=None,
        help="Modelo LLM a usar nesta execução (ex: llama3.1:8b)",
    )

    args = parser.parse_args()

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

    try:
        controller = QueueController(
            dataset_variant=args.dataset, output_dir=args.output_dir, limit=args.limit
        )

        stats = controller.run()
        controller.save_summary()

        # Exit com código apropriado
        sys.exit(0 if stats["falha"] == 0 else 1)

    except Exception as e:
        logger.error(f"Erro fatal: {str(e)}", exc_info=True)
        sys.exit(1)
