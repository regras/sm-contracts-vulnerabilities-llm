"""
Configuração centralizada para análise de vulnerabilidades
"""

import os
from dotenv import load_dotenv
from analysis.core.model_registry import resolve_model_name

load_dotenv()

# ============================================================
# LLM Configuration
# ============================================================

# Provedor LLM: "openai" (default, compatível com Ollama/OpenAI), "nvidia" (NVIDIA NIM).
# O provedor "nvidia" usa o endpoint OpenAI-compatible do NVIDIA NIM
# (https://integrate.api.nvidia.com/v1), evitando dependências extras.
LLM_PROVIDER = os.getenv("LLM_PROVIDER", "openai")

# Modelo a usar
MODEL = resolve_model_name(os.getenv("LLM_MODEL", "llama3.1:8b"))

# Endpoint OpenAI-compatible padrão do NVIDIA NIM
NVIDIA_NIM_BASE_URL = os.getenv(
    "NVIDIA_NIM_BASE_URL", "https://integrate.api.nvidia.com/v1"
)

# Endpoint do LLM. Quando LLM_PROVIDER=nvidia e o usuário não sobrescreve
# LLM_BASE_URL, usamos automaticamente o endpoint do NIM.
_default_base_url = (
    NVIDIA_NIM_BASE_URL if LLM_PROVIDER == "nvidia" else "http://localhost:11434/v1"
)
BASE_URL = os.getenv("LLM_BASE_URL", _default_base_url)

# Chave de API (se necessário). Para o NIM, use a chave "nvapi-...".
# Aceita tanto LLM_API_KEY quanto NVIDIA_API_KEY por conveniência.
API_KEY = os.getenv("LLM_API_KEY") or os.getenv("NVIDIA_API_KEY") or "not-needed"

# ============================================================
# Model Parameters
# ============================================================

# Temperature para determinismo máximo
TEMPERATURE = float(os.getenv("LLM_TEMPERATURE", "0"))

# Timeout para requisições
REQUEST_TIMEOUT = int(os.getenv("LLM_REQUEST_TIMEOUT", "300"))

# Número máximo de retries no cliente OpenAI-compatible (ChatOpenAI).
# Use 0 para desabilitar retries automáticos em timeouts/falhas transitórias.
LLM_MAX_RETRIES = int(os.getenv("LLM_MAX_RETRIES", "3"))

# Intervalo mínimo (segundos) entre requisições, para respeitar limites de taxa.
# O free tier do NVIDIA NIM permite ~40 req/min; use ~1.6 para ficar abaixo.
LLM_MIN_INTERVAL_S = float(os.getenv("LLM_MIN_INTERVAL_S", "0"))

# Pausa extra (segundos) após uma falha de contrato (ex: 503/504 do NIM sob
# sobrecarga), antes de seguir para o próximo. Evita martelar um endpoint que
# acabou de falhar; fica em cima do LLM_MIN_INTERVAL_S normal.
LLM_ERROR_COOLDOWN_S = float(os.getenv("LLM_ERROR_COOLDOWN_S", "0"))

# Pausa (segundos) ao receber HTTP 429 (Too Many Requests). Após a pausa, a
# requisição é re-tentada uma única vez.
LLM_RATE_LIMIT_PAUSE_S = float(os.getenv("LLM_RATE_LIMIT_PAUSE_S", "30"))

# ------------------------------------------------------------
# Ollama native API options (when you need native fields like
# `num_predict` / `num_ctx` that the OpenAI-compatible /v1 path
# does not accept).
# ------------------------------------------------------------
# Use Ollama native endpoints (/api/generate) instead of OpenAI-compatible /v1
LLM_USE_OLLAMA_NATIVE = os.getenv("LLM_USE_OLLAMA_NATIVE", "false").lower() in (
    "1",
    "true",
    "yes",
)

# Number of tokens / predictions to request from Ollama (num_predict)
LLM_NUM_PREDICT = int(os.getenv("LLM_NUM_PREDICT", "16384"))

# Ollama base URL (no /v1 suffix) when using native API
LLM_OLLAMA_BASE = os.getenv("LLM_OLLAMA_BASE", "http://localhost:11434")

# ============================================================
# System Prompt
# ============================================================

SYSTEM_PROMPT = """You are a security auditor specialized in Ethereum smart \
contracts written in Solidity. Given the source code of a single contract, \
identify the security vulnerabilities it contains.

Use the DASP Top 10 taxonomy. Classify each vulnerability using EXACTLY one of \
the following type labels:
- reentrancy: reentrancy through external calls
- access_control: missing or flawed authorization
- arithmetic: integer overflow/underflow and related numeric errors
- unchecked_low_level_calls: unchecked return values of low-level calls (call, send, delegatecall)
- denial_of_service: conditions that block normal execution
- bad_randomness: use of predictable sources of randomness
- front_running: transaction-ordering dependence
- time_manipulation: unsafe reliance on block timestamp/number
- short_addresses: short address / parameter-encoding attacks
- other: any other security-relevant flaw (unknown unknowns)

For each vulnerability found, report:
- "type": one of the labels above (exactly as written);
- "line": the integer line number where the vulnerability occurs, counting from \
1 at the FIRST line of the code exactly as provided (count every line, including \
blank lines and comments; do not renumber);
- "description": a brief technical justification.

Output ONLY a valid JSON object of the form:
{"vulnerabilities": [{"type": "...", "line": 0, "description": "..."}]}
If the contract contains no vulnerability, output {"vulnerabilities": []}. Do \
not output any text outside the JSON."""

# ============================================================
# Dataset Configuration
# ============================================================

# Raiz do dataset
DATASET_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../dataset"))

# Variantes disponíveis
DATASET_VARIANTS = {
    "curated": os.path.join(DATASET_ROOT, "smartbugs_curated"),
    "no_comments": os.path.join(DATASET_ROOT, "smartbugs_curated_no_comments"),
    "smartbugs_curated_no_comments_renamed": os.path.join(DATASET_ROOT, "smartbugs_curated_no_comments_renamed"),
    "smartbugs_curated_renamed": os.path.join(DATASET_ROOT, "smartbugs_curated_renamed"),
    "smartbugs_curated_adversarial": os.path.join(DATASET_ROOT, "smartbugs_curated_adversarial"),
    # Second dataset (SolidiFI-benchmark, injected bugs with line-level ground truth)
    "solidifi_curated": os.path.join(DATASET_ROOT, "solidifi_curated"),
    "solidifi_no_comments": os.path.join(DATASET_ROOT, "solidifi_no_comments"),
    "solidifi_no_comments_renamed": os.path.join(DATASET_ROOT, "solidifi_no_comments_renamed"),
}

# Dataset padrão a usar
DEFAULT_DATASET = "smartbugs_curated_no_comments_renamed"

# ============================================================
# Output Configuration
# ============================================================

# Diretório de saída
OUTPUT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "outputs"))

# Criar diretório se não existir
os.makedirs(OUTPUT_DIR, exist_ok=True)

# ============================================================
# Logging
# ============================================================

LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")
LOG_FILE = os.path.join(OUTPUT_DIR, "run.log")

# ============================================================
# External Tools (e.g., Slither)
# ============================================================

SLITHER_ENABLED = os.getenv("SLITHER_ENABLED", "false").lower() in ("1", "true", "yes")
SLITHER_PATH = os.getenv("SLITHER_PATH", "slither")
SLITHER_TIMEOUT = int(os.getenv("SLITHER_TIMEOUT", "60"))

# Tools list: comma-separated tool names (e.g., "slither,custom") or empty for none
ENABLED_TOOLS = [
    t.strip() for t in os.getenv("ENABLED_TOOLS", "").split(",") if t.strip()
]

if SLITHER_ENABLED and "slither" not in ENABLED_TOOLS:
    ENABLED_TOOLS.append("slither")

# ============================================================
# Workflow Options
# ============================================================

# Habilitar prefixação de linhas no source code enviado para LLM
ENABLE_LINE_PREFIXING = os.getenv("ENABLE_LINE_PREFIXING", "false").lower() in (
    "1",
    "true",
    "yes",
)

# Salvar o prompt exato enviado ao modelo em cada saída (reprodutibilidade).
LOG_PROMPTS = os.getenv("LOG_PROMPTS", "true").lower() in ("1", "true", "yes")

# ============================================================
# Prompt variants (controle de sensibilidade ao prompt)
# ============================================================
# Permite avaliar a hipótese alternativa de que a variação de desempenho vem da
# formulação do prompt, e não apenas da remoção de pistas semânticas do código.
# "default"  -> instrução detalhada (usada nos experimentos principais)
# "minimal"  -> instrução curta/direta
# "cot"      -> pede raciocínio passo a passo antes do JSON
PROMPT_VARIANT = os.getenv("PROMPT_VARIANT", "default").strip().lower()

_TASK_INSTRUCTIONS = {
    "default": SYSTEM_PROMPT,
    "minimal": (
        "You are a Solidity security auditor. Find vulnerabilities in the contract "
        "below and return ONLY a JSON object with a `vulnerabilities` array; each "
        "item has `type`, `line` (integer), and `description`. If none, return an "
        "empty array."
    ),
    "cot": (
        "You are a Solidity security auditor. Reason step by step about the "
        "contract's data flow and external calls to locate vulnerabilities, then "
        "output ONLY a final JSON object with a `vulnerabilities` array; each item "
        "has `type`, `line` (integer), and `description`. Do not include the "
        "reasoning in the JSON."
    ),
}


def get_task_instructions() -> str:
    """Return the task instruction block for the active PROMPT_VARIANT."""
    return _TASK_INSTRUCTIONS.get(PROMPT_VARIANT, SYSTEM_PROMPT)


# ============================================================
# Validation
# ============================================================


def validate_config():
    """Valida configurações básicas"""
    if not os.path.exists(DATASET_ROOT):
        raise FileNotFoundError(f"Dataset root não encontrado: {DATASET_ROOT}")

    default_variant = DATASET_VARIANTS[DEFAULT_DATASET]
    if not os.path.exists(default_variant):
        raise FileNotFoundError(f"Dataset variante não encontrada: {default_variant}")

    return True
