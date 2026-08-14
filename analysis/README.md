# Analysis with LangGraph

Sistema de análise de vulnerabilidades em contratos Solidity usando LangGraph.

## Arquitetura

A análise é dividida em dois componentes principais:

### 1. **Workflow** (`core/workflow.py`)
- Define o grafo LangGraph para análise
- Orquestra a chamada ao LLM com instruções determinísticas
- Retorna resultado estruturado (JSON) com vulnerabilidades encontradas

### 2. **Queue Controller** (`scripts/queue_controller.py`)
- Gerencia fila de contratos a processar
- Controla execução em lote
- Registra resultados em `outputs/`

## Setup

### Requisitos

- Python 3.9+
- Ollama (ou endpoint OpenAI/compatível)
- Dependências em `requirements.txt`

### Instalação

```bash
# Instalar dependências
pip install -r requirements.txt

# Configurar (editar config.py)
# - Modelo LLM
# - Endpoint (local Ollama ou OpenAI API)
# - Parâmetros de temperatura, etc.
```

## Modelos LLM

Os modelos suportados e suas instruções de configuração estão em [models/README.md](models/README.md), incluindo:

- `llama3.1:8b`
- `deepseek-coder:6.7b`
- `qwen2.5-coder:7b`
- `mistral-nemo:12b`

## Uso

### Analisar um contrato único

```bash
python scripts/run_analysis.py /path/to/contract.sol
```

**Saída:** JSON estruturado em `outputs/{contract_id}.json`

```json
{
  "contract_id": "smartbugs_arithmetic_10",
  "vulnerabilities": [
    {
      "tipo": "arithmetic_overflow",
      "linha": 15,
      "descricao": "Overflow possível em subtração sem validação"
    }
  ]
}
```

### Processar múltiplos contratos (fila)

```bash
python scripts/queue_controller.py [--dataset {curated|no_comments|renamed}] [--limit N]
```

**Opções:**
- `--dataset`: Qual variante usar (padrão: `renamed`)
- `--limit`: Máximo de contratos a processar (padrão: todos)
- `--output-dir`: Onde salvar resultados (padrão: `outputs/`)
- `--model`: Modelo LLM para a execução (ex: `llama3.1:8b`)

**Exemplo:**
```bash
# Processar primeiros 10 contratos do dataset renomeado
python scripts/queue_controller.py --dataset smartbugs_curated_no_comments_renamed --limit 10

# Processar com modelo específico do catálogo
python scripts/queue_controller.py --dataset smartbugs_curated_no_comments_renamed --model qwen2.5-coder:7b --limit 10
```

## Estrutura de Resultados

```
analysis/outputs/
├── smartbugs_arithmetic_10.json
├── smartbugs_access_control_01.json
├── results_summary.json
└── run_log.txt
```

## Configuração

Edit `config.py`:

```python
# Modelo e endpoint
MODEL = "llama3"
BASE_URL = "http://localhost:11434/v1"  # Ollama local

# Parâmetros de temperatura
TEMPERATURE = 0  # Máximo determinismo para reprodutibilidade

# Instruções do sistema
SYSTEM_PROMPT = """Analise este contrato Solidity...
"""
```

Variáveis de ambiente relevantes para estabilidade de rede:

- `LLM_REQUEST_TIMEOUT`: timeout de cada requisição em segundos.
- `LLM_MAX_RETRIES`: número máximo de retries automáticos no cliente OpenAI-compatible.

Exemplo de execução sem retry automático:

```bash
LLM_REQUEST_TIMEOUT=60 LLM_MAX_RETRIES=0 python scripts/run_analysis.py /path/to/contract.sol
```

## Componentes

### `core/vulnerabilities_schema.py`
Define modelos Pydantic para:
- `Vulnerabilidade` - uma vulnerabilidade individual
- `ResultadoAuditoria` - resultado completo da análise

### `core/llm_client.py`
Inicializa o cliente LLM com saída estruturada.

### `core/workflow.py`
Define o workflow LangGraph:
1. Input: código do contrato
2. Processamento: chamada ao LLM
3. Output: JSON estruturado

### `scripts/run_analysis.py`
CLI para analisar um contrato único.

### `scripts/queue_controller.py`
Gerenciador de fila para processar múltiplos contratos:
- Itera sobre contratos do dataset
- Chama `run_analysis.py` para cada um
- Registra progresso e erros

## Testes

```bash
python -m pytest tests/
```

## Parâmetros Determinísticos

Para máxima consistência durante testes:
- `temperature=0` (sempre mesma resposta)
- Contexto limpo (sem histórico de conversas)
- Instruções específicas para cada tipo de vulnerabilidade
- Formato JSON estruturado (validação Pydantic)

## Próximos Passos

- [ ] Integração com Frente 3 (Validation) para comparação com metadata
- [ ] Relatórios de acurácia
- [ ] Análise comparativa entre variantes do dataset

## Evaluation

Use the `compute_metrics.py` script to compare analyzer outputs with ground-truth metadata and compute standard metrics (Precision, Recall, F1, Accuracy). The script supports a line-tolerance margin and an option to require vulnerability-type matching.

Basic usage:

```bash
python analysis/scripts/compute_metrics.py \
  --outputs-dir analysis/outputs \
  --margin 2 \
  --match-type \
  --output-json analysis/outputs/metrics_summary.json
```

Options:
- `--outputs-dir`: directory with analysis JSON outputs (default: `analysis/outputs`)
- `--dataset-root`: root dataset path (default from `analysis/config.py`)
- `--margin`: integer line tolerance (±N lines) for matching predictions to ground-truth
- `--match-type`: require vulnerability type names to match when evaluating
- `--output-json`: optional path to save a detailed JSON report

Notes:
- The script locates ground-truth `metadata.json` files under the dataset by `contract_id`.
- When `--margin` is set to N, a predicted vulnerability at line L matches a ground-truth line G if |L - G| <= N.
- If `--match-type` is not provided, only line proximity is used to determine matches.
- The generated JSON report includes overall counts (TP/FP/FN), per-type metrics, and per-contract details.

### Auditing Missing Results

Use the `audit_missing_results.py` script to identify which contracts in a dataset variant do NOT have analysis results yet. This is useful for detecting incomplete analysis runs without re-executing any analyses.

Basic usage:

```bash
python analysis/scripts/audit_missing_results.py --model llama3.1_8b --dataset curated
python analysis/scripts/audit_missing_results.py --model deepseek-coder_6.7b --dataset curated
python analysis/scripts/audit_missing_results.py --model qwen2.5-coder_7b --dataset smartbugs_curated_no_comments_renamed
```

Options:
- `--model`: Model name (required) — e.g., `llama3.1_8b`, `deepseek-coder_6.7b`, `qwen2.5-coder_7b`
- `--dataset`: Dataset variant (default: `curated`) — choose from `curated`, `no_comments`, `smartbugs_curated_no_comments_renamed`
- `--outputs-dir`: Root outputs directory (default: `analysis/outputs`)
- `--json`: Save results as JSON to this file

Output example:

```
======================================================================
AUDIT: Missing Analysis Results
======================================================================
Model:   deepseek-coder_6.7b
Dataset: curated
Output:  analysis/outputs/deepseek-coder_6.7b/curated
----------------------------------------------------------------------
Total expected:  242
Total generated: 241
Total missing:   1
----------------------------------------------------------------------

Contracts WITHOUT results (1):
  - smartbugs_bad_randomness_08
======================================================================
```

The script compares the list of expected contracts in the dataset with the actual analysis JSON files present in the outputs directory. It does not re-run any analyses; it only reports discrepancies.

## Repeated Experiments

Para acumular várias execuções do mesmo experimento e depois calcular média/desvio padrão, use a estrutura `runs/rNNN`:

```text
analysis/outputs/<version>/<model>/<dataset>/
├── runs/
│   ├── r000/   # cópia opcional de resultados legados
│   ├── r001/
│   └── r002/
├── aggregate_metrics.json
└── aggregate_metrics.csv
```

Copiar resultados antigos para `r000`, preservando os arquivos originais:

```bash
python analysis/scripts/migrate_legacy_outputs.py --versions baseline,prefix,prefix_slither,slither
```

Garantir 10 runs totais para uma combinação de versão/modelo/dataset. Se `r000` existir, ela conta para esse total:

```bash
python analysis/scripts/run_experiment.py \
  --version slither \
  --dataset smartbugs_curated_no_comments_renamed \
  --model llama3.1:8b \
  --target-runs 10
```

Para executar a mesma configuração em `curated`, `no_comments` e `smartbugs_curated_no_comments_renamed`, em sequência:

```bash
python analysis/scripts/run_experiment.py \
  --version slither \
  --dataset all \
  --model llama3.1:8b \
  --target-runs 10
```

Por padrão, o comando não retenta contratos faltantes de runs já existentes; ele apenas cria novas runs até atingir `--target-runs`. Para tentar uma vez os contratos faltantes de todas as runs existentes antes de criar novas runs, use:

```bash
python analysis/scripts/run_experiment.py \
  --version slither \
  --dataset smartbugs_curated_no_comments_renamed \
  --model llama3.1:8b \
  --target-runs 10 \
  --retry-missing
```

Se algum contrato continuar falhando, a run permanece incompleta, o erro fica refletido no `summary.json` e o script segue para as próximas runs necessárias. Por padrão, cada contrato faltante é tentado uma vez por chamada (`--retry-rounds 1`).

Provedores como o NVIDIA NIM free tier costumam devolver erros transitórios (503/504) sob sobrecarga. Para absorver isso sem precisar reinvocar o comando manualmente, use `--retry-rounds` para repetir a varredura de contratos faltantes várias vezes, com uma pausa (`--retry-cooldown-s`, padrão 30s) entre rodadas:

```bash
python analysis/scripts/run_experiment.py \
  --version baseline \
  --dataset curated \
  --model meta/llama-3.3-70b-instruct \
  --target-runs 1 \
  --retry-missing \
  --retry-rounds 5 \
  --retry-cooldown-s 30
```

Cada rodada para assim que não sobrar nenhum contrato faltante. Combine com `LLM_MAX_RETRIES` (tentativas do cliente HTTP por requisição, padrão 3) e `LLM_ERROR_COOLDOWN_S` (pausa após um contrato falhar, antes do próximo) em `.env` para reduzir o tempo perdido quando o endpoint está instável: menos tentativas por requisição falha mais rápido e libera tempo para as rodadas de retry pegarem de novo, e o cooldown evita martelar um endpoint que acabou de devolver erro.

Agregação das métricas por run, incluindo `r000` quando existir:

```bash
python analysis/scripts/aggregate_experiment_runs.py
```

Sem argumentos, o script descobre todas as combinações disponíveis em `analysis/outputs/<version>/<model>/<dataset>/runs`, usa `--margin 0` e `--match-type`, atualiza os `aggregate_metrics.json`/`aggregate_metrics.csv` de cada dataset e regenera `analysis/outputs/metrics_total.csv`.

Também é possível limitar a agregação com filtros:

```bash
python analysis/scripts/aggregate_experiment_runs.py \
  --version slither \
  --dataset smartbugs_curated_no_comments_renamed \
  --model llama3.1_8b \
  --margin 0 \
  --match-type
```

Para agregar os três datasets em sequência, use `--dataset all`:

```bash
python analysis/scripts/aggregate_experiment_runs.py \
  --version slither \
  --dataset all \
  --model llama3.1_8b \
  --margin 0 \
  --match-type
```

O agregador salva `metrics_summary.json` dentro de cada run e gera `aggregate_metrics.json`/`aggregate_metrics.csv` com média, desvio padrão amostral, mínimo, máximo e contagem para métricas globais, por tipo de vulnerabilidade e de execução (`error_count`, contratos gerados/faltantes e completude).

Ao final, ele também regenera `analysis/outputs/metrics_total.csv` a partir dos `aggregate_metrics.json` existentes, com uma linha por `modelo/versão/dataset`, `run_count`, médias/desvios das métricas totais e média/desvio de `error_count`.

## Referências

- [LangGraph Docs](https://langchain-ai.github.io/langgraph/)
- [LangChain OpenAI](https://python.langchain.com/docs/integrations/llms/openai)
- [Ollama](https://ollama.ai/)

## Benchmark

Para comparar o desempenho de modelos com diferentes configurações, use o script `benchmark.py`:

```bash
# Benchmark com modelo llama3 (padrão)
python analysis/scripts/benchmark.py

# Com diretório customizado
python analysis/scripts/benchmark.py --output-dir my_results

# Com múltiplos modelos suportados
python analysis/scripts/benchmark.py --models llama3.1:8b,deepseek-coder:6.7b,qwen2.5-coder:7b,mistral-nemo:12b
```

O script executa **4 configurações** de análise para cada modelo:
1. Sem ferramentas, margin=3, sem match-type
2. Sem ferramentas, margin=3, com match-type
3. Sem ferramentas, margin=0, com match-type
4. Com Slither, margin=0, com match-type

Gera:
- `benchmark_summary.json` - resultados em formato JSON
- `benchmark_comparison.html` - relatório visual com tabelas comparativas

Ver [BENCHMARK.md](./BENCHMARK.md) para detalhes completos.
