"""
Catálogo central de modelos LLM suportados pelo benchmark.

Mantém nomes canônicos, aliases e utilitários de validação/resolução.
"""

from dataclasses import dataclass
from typing import Dict, List, Tuple


@dataclass(frozen=True)
class ModelSpec:
    """Especificação de um modelo suportado."""

    model_id: str
    display_name: str
    aliases: Tuple[str, ...] = ()


SUPPORTED_BENCHMARK_MODELS: Tuple[ModelSpec, ...] = (
    ModelSpec(
        model_id="llama3.1:8b",
        display_name="Llama 3.1 8B",
        aliases=("llama31", "llama3.1-8b", "llama-3.1-8b", "llama3_1_8b"),
    ),
    ModelSpec(
        model_id="deepseek-coder:6.7b",
        display_name="DeepSeek-Coder 6.7B",
        aliases=(
            "deepseek-coder-6.7b",
            "deepseek67",
            "deepseek-coder-67b",
            "deepseekcoder67",
        ),
    ),
    ModelSpec(
        model_id="deepseek-r1:7b",
        display_name="DeepSeek-R1 7B",
        aliases=(
            "deepseek-r1-7b",
            "deepseekr1",
            "deepseek-r1",
        ),
    ),
    ModelSpec(
        model_id="qwen2.5-coder:7b",
        display_name="Qwen2.5-Coder 7B",
        aliases=("qwen25", "qwen2.5-coder-7b", "qwen25-coder-7b"),
    ),
    ModelSpec(
        model_id="qwen3.5:9b",
        display_name="Qwen 3.5 9B",
        aliases=("qwen35", "qwen3.5-9b", "qwen-3.5-9b", "qwen3_5_9b"),
    ),
    ModelSpec(
        model_id="mistral-nemo:12b",
        display_name="Mistral-Nemo 12B",
        aliases=("nemo12", "mistral-nemo-12b"),
    ),
    ModelSpec(
        model_id="deepseek-v4-pro",
        display_name="DeepSeek V4 Pro",
        aliases=("deepseek-v4", "ds-v4-pro", "dsv4pro", "deepseekv4pro"),
    ),
    ModelSpec(
        model_id="deepseek-v4-flash",
        display_name="DeepSeek V4 Flash",
        aliases=("ds-v4-flash", "dsv4flash", "deepseekv4flash"),
    ),
    # ------------------------------------------------------------------
    # NVIDIA NIM catalogue (OpenAI-compatible, integrate.api.nvidia.com).
    # Model ids follow the "vendor/model" convention used by NIM. Aliases
    # give short handles for the CLI. Validation is skipped when
    # LLM_PROVIDER=nvidia, so these are mainly for clean output dirs/docs.
    # ------------------------------------------------------------------
    ModelSpec(
        model_id="meta/llama-3.1-8b-instruct",
        display_name="Llama 3.1 8B Instruct (NIM)",
        aliases=("nim-llama31-8b", "llama31-8b-nim"),
    ),
    ModelSpec(
        model_id="meta/llama-3.3-70b-instruct",
        display_name="Llama 3.3 70B Instruct (NIM)",
        aliases=("nim-llama33-70b", "llama33-70b"),
    ),
    ModelSpec(
        model_id="meta/llama-3.1-405b-instruct",
        display_name="Llama 3.1 405B Instruct (NIM)",
        aliases=("nim-llama31-405b", "llama31-405b"),
    ),
    ModelSpec(
        model_id="qwen/qwen2.5-coder-32b-instruct",
        display_name="Qwen2.5-Coder 32B Instruct (NIM)",
        aliases=("nim-qwen25-coder-32b", "qwen25-coder-32b"),
    ),
    ModelSpec(
        model_id="deepseek-ai/deepseek-r1",
        display_name="DeepSeek-R1 (NIM)",
        aliases=("nim-deepseek-r1", "deepseek-r1-nim"),
    ),
    ModelSpec(
        model_id="nvidia/llama-3.1-nemotron-70b-instruct",
        display_name="Llama-3.1-Nemotron 70B Instruct (NIM)",
        aliases=("nim-nemotron-70b", "nemotron-70b"),
    ),
    
    # Compatibilidade legada: mantém nome curto histórico do projeto.
    ModelSpec(model_id="llama3", display_name="Llama3 (legado)", aliases=("llama",)),
)


_CANONICAL_BY_NORMALIZED: Dict[str, str] = {
    spec.model_id.lower(): spec.model_id for spec in SUPPORTED_BENCHMARK_MODELS
}

_CANONICAL_BY_ALIAS: Dict[str, str] = {
    alias.lower(): spec.model_id
    for spec in SUPPORTED_BENCHMARK_MODELS
    for alias in spec.aliases
}


def list_supported_models() -> List[str]:
    """Retorna lista de modelos canônicos suportados."""
    return [spec.model_id for spec in SUPPORTED_BENCHMARK_MODELS]


def list_supported_models_display() -> List[str]:
    """Retorna lista para exibição em logs/mensagens."""
    return [
        f"{spec.display_name} ({spec.model_id})" for spec in SUPPORTED_BENCHMARK_MODELS
    ]


def resolve_model_name(model_name: str) -> str:
    """
    Resolve nome informado para modelo canônico.

    Se o valor não for do catálogo, retorna o próprio valor normalizado por strip,
    preservando compatibilidade com modelos customizados via Ollama.
    """
    if model_name is None:
        raise ValueError("Nome de modelo não pode ser None")

    normalized = model_name.strip().lower()
    if not normalized:
        raise ValueError("Nome de modelo vazio")

    if normalized in _CANONICAL_BY_ALIAS:
        return _CANONICAL_BY_ALIAS[normalized]

    if normalized in _CANONICAL_BY_NORMALIZED:
        return _CANONICAL_BY_NORMALIZED[normalized]

    # Compatibilidade: modelo não catalogado segue permitido fora do benchmark.
    return model_name.strip()


def validate_supported_model(model_name: str, provider: str = "openai") -> str:
    """Valida se o modelo pertence ao catálogo suportado pelo benchmark.

    Quando ``provider`` é ``"nvidia"``, a validação é ignorada porque o catálogo
    NVIDIA NIM é independente do registro local de Ollama.
    """
    if provider == "nvidia":
        return model_name.strip()

    resolved = resolve_model_name(model_name)
    if resolved.lower() in _CANONICAL_BY_NORMALIZED:
        return resolved

    supported = ", ".join(list_supported_models())
    raise ValueError(
        f"Modelo '{model_name}' não suportado para benchmark. Modelos suportados: {supported}"
    )


def check_ollama_model_available(
    model_id: str, base_url: str = "http://localhost:11434"
) -> bool:
    """
    Verifica se modelo está disponível no Ollama antes de usar.

    Args:
        model_id: ID do modelo (ex: 'llama3.1:8b')
        base_url: URL base do Ollama

    Returns:
        True se modelo está disponível

    Raises:
        RuntimeError se Ollama não está respondendo ou modelo não está disponível
    """
    try:
        import requests
    except ImportError:
        # Se requests não estiver disponível, assumir que está ok
        return True

    try:
        # Tentar chamar API de tags do Ollama
        # Remover /v1 se presente na base_url, pois /api/tags não está sob /v1
        ollama_base = base_url.replace("/v1", "") if "/v1" in base_url else base_url
        api_url = f"{ollama_base}/api/tags"
        response = requests.get(api_url, timeout=5)
        response.raise_for_status()

        data = response.json()
        models = data.get("models", [])

        # Verificar se modelo está na lista
        available_models = [m.get("name", "") for m in models]

        if model_id in available_models:
            return True

        # Se não encontrou, lançar erro informativo
        available_str = (
            "\n  - ".join(available_models) if available_models else "nenhum"
        )
        raise RuntimeError(
            f"Modelo '{model_id}' não está disponível no Ollama.\n"
            f"Modelos disponíveis:\n  - {available_str}\n"
            f"Para instalar o modelo, execute:\n  ollama pull {model_id}"
        )

    except requests.exceptions.ConnectionError:
        raise RuntimeError(
            f"Não foi possível conectar ao Ollama em {base_url}.\n"
            f"Verifique se:\n"
            f"  1. Ollama está instalado e rodando\n"
            f"  2. O endpoint está correto: {base_url}\n"
            f"Para iniciar Ollama, execute: ollama serve"
        )
    except requests.exceptions.Timeout:
        raise RuntimeError(
            f"Timeout ao conectar ao Ollama em {base_url}.\n"
            f"Verifique se Ollama está respondendo."
        )
