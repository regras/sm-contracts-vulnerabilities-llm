# SmartIA — Robustez de LLMs na Detecção de Vulnerabilidades em Contratos Solidity

> **Artefato de pesquisa.** Este repositório é o artefato de suporte do artigo submetido e está
> totalmente funcional para o que se propõe — geração de dataset, análise via LLM e
> validação/métricas, conforme descrito abaixo. O repositório segue sendo ampliado com uma matriz
> mais abrangente de experimentos (modelos e datasets adicionais) e refinado para se qualificar
> plenamente como artefato do congresso. Essa expansão contínua não afeta as reivindicações
> reportadas no artigo.

## 1. Resumo

SmartIA é um pipeline experimental para avaliar **o quanto modelos de linguagem (LLMs) são
robustos na detecção de vulnerabilidades em contratos inteligentes Solidity quando o código-fonte
passa por transformações que preservam a semântica**, como remoção de comentários, renomeação de
identificadores e inserção de comentários adversariais que sugerem (falsamente) que um trecho já
foi revisado e é seguro.

O artefato cobre três frentes conectadas:

1. **Geração de dataset** — variantes do SmartBugs Curated (e, opcionalmente, do
   SolidiFI-benchmark) que preservam numeração de linhas, para que o gabarito (`metadata.json`)
   continue válido após cada transformação.
2. **Análise via LLM** — um workflow determinístico em LangGraph que envia cada contrato a um LLM
   (via Ollama local ou via API cloud OpenAI-compatível, incluindo NVIDIA NIM) e recebe de volta um
   JSON estruturado e validado (Pydantic) com as vulnerabilidades encontradas.
3. **Validação/métricas** — comparação das saídas do LLM contra o gabarito do dataset, com cálculo
   de precisão, recall, F1 e acurácia, agregação estatística (média/desvio-padrão) entre execuções
   repetidas, testes de significância e um dashboard (Streamlit) para exploração dos resultados.

O objetivo científico é isolar a hipótese de que parte do desempenho reportado por LLMs em
detecção de vulnerabilidades vem de "pistas" superficiais no código (nomes de variáveis, comentários)
em vez de raciocínio sobre a lógica do contrato e medir o quanto esse desempenho se sustenta
quando essas pistas são removidas ou adulteradas.

## 2. Estrutura do README.md

Este documento segue a ordem exigida pelas normas de artefatos do SBSEG 2026: resumo, estrutura
do repositório, selos considerados, informações básicas de ambiente, dependências, preocupações
de segurança, instalação, teste mínimo e experimentos completos (com as reivindicações
associadas), seguidos da licença. Abaixo, a organização de diretórios do repositório:

```text
SmartIA/
├── README.md                       # este arquivo
├── LICENSE
├── package.json                    # scripts Node.js da Frente 1 (dataset)
├── app.py                          # dashboard Streamlit sobre analysis/outputs/
├── dataset/                        # 5 variantes do SmartBugs Curated (143 contratos cada)
│   ├── smartbugs_curated/
│   ├── smartbugs_curated_no_comments/
│   ├── smartbugs_curated_no_comments_renamed/
│   ├── smartbugs_curated_renamed/
│   └── smartbugs_curated_adversarial/
├── scripts/dataset-generator/      # Frente 1: geração/transformação do dataset (Node.js)
├── analysis/                       # Frente 2 e 3: análise via LLM + métricas (Python)
│   ├── README.md                   # documentação detalhada de uso e opções de CLI
│   ├── config.py                   # configuração central (provedor LLM, dataset, prompts)
│   ├── core/                       # workflow LangGraph, cliente LLM, schemas, Slither
│   ├── models/                     # notas de configuração por modelo suportado
│   ├── scripts/                    # CLIs: análise única, fila em lote, experimentos, métricas
│   ├── tests/                      # testes automatizados (pytest)
│   └── outputs/                    # resultados por versão/modelo/dataset/execução (gerados localmente)
└── validation/                     # Frente 3: comparação análise vs. gabarito (documentação)
```

Este README cobre a visão geral, instalação, teste mínimo e reprodução dos experimentos. Detalhes
finos de cada CLI (flags, formatos de saída) estão em `analysis/README.md`.


## 5. Informações básicas

Testado em Linux (Ubuntu / WSL2), x86_64. O pipeline não usa nenhuma API específica de sistema
operacional, então também deve funcionar em macOS e Windows (nativo ou WSL).

Software necessário:

- **Python 3.9+** (desenvolvido e testado com 3.11)
- **Node.js 14+** (testado com 18.x) — apenas para os scripts de transformação do dataset


Hardware: **não é necessária GPU**. Existem dois caminhos possíveis para rodar os LLMs, e ambos são
suportados pelo mesmo código (apenas variáveis de ambiente mudam):

| Caminho | Requisito | Observações |
|---|---|---|
| **A — API cloud (recomendado)** | CPU + acesso à internet | Usa a NVIDIA NIM (endpoint OpenAI-compatível), com chave gratuita (`build.nvidia.com`), free tier ≈ 40 req/min. Não precisa de GPU local. |
| **B — LLM local via Ollama** | CPU (lento) ou GPU com ~8–16 GB de VRAM (recomendado) | Necessário instalar o [Ollama](https://ollama.ai/) e baixar os modelos desejados (ex.: `ollama pull llama3.1:8b`). |

Espaço em disco: o dataset ocupa ~11 MB; o histórico de resultados em `analysis/outputs/`,
continuamente ampliado conforme a matriz de experimentos avança, pode chegar a ~200 MB; o
ambiente virtual Python com as dependências ocupa ~700 MB–1 GB.

## 6. Dependências

### Bibliotecas Python (`analysis/requirements.txt`)

| Pacote | Versão | Uso |
|---|---|---|
| `langgraph` | `==1.1.10` | orquestração do workflow de análise |
| `langchain-openai` | `==1.2.1` | cliente LLM (endpoint OpenAI-compatível / Ollama) |
| `langchain-nvidia-ai-endpoints` | `>=0.3.0` | integração opcional com NVIDIA NIM |
| `pydantic` | `==2.13.3` | validação do schema de saída (vulnerabilidades) |
| `python-dotenv` | `==1.0.0` | carregamento de `.env` |
| `tenacity` | `==8.2.3` | retries |
| `requests` | `==2.31.0` | chamadas HTTP auxiliares |
| `numpy` | `>=1.26` | estatística/agregação |
| `pandas` | `>=2.0` | agregação de métricas, CSVs |
| `streamlit` | `>=1.38.0` | dashboard |
| `plotly` | `>=5.18.0` | gráficos do dashboard e das figuras estatísticas |

Versões exatas usadas nos experimentos reportados estão fixadas em
`analysis/requirements-freeze.txt`.

### Dependências Node.js (`package.json`)

- `@solidity-parser/parser` `^0.16.1` — parsing/transformação de contratos Solidity preservando
  linhas.

### Benchmarks/datasets de terceiros

- **SmartBugs Curated** — 143 contratos Solidity anotados por categoria de vulnerabilidade,
  já incluídos em `dataset/smartbugs_curated/` (fonte primária deste artefato).
- **SolidiFI-benchmark** (opcional, para o experimento de generalização) — repositório externo,
  não incluído neste repositório; deve ser clonado separadamente
  (`git clone https://github.com/DependableSystemsLab/SolidiFI-benchmark`) e processado com
  `scripts/dataset-generator/ingest_solidifi.py` (ver seção [Experimentos](#9-experimentos)).

### Acesso a recursos externos

- **NVIDIA NIM** (opcional, Caminho A): requer uma chave de API gratuita obtida em
  <https://build.nvidia.com> (NVIDIA Developer Program). O free tier tem limite de ~40
  requisições/minuto.
- **Ollama** (opcional, Caminho B): requer instalação local e download dos modelos usados
  (`llama3.1:8b`, `deepseek-coder:6.7b`, `qwen2.5-coder:7b`, `mistral-nemo:12b`, entre outros
  listados em `analysis/core/model_registry.py`).
- **Slither** (opcional, apenas para as variantes de experimento com ferramenta estática):
  `pip install slither-analyzer` + [`solc-select`](https://github.com/crytic/solc-select) para
  gerenciar a versão do compilador Solidity.

## 7. Preocupações com segurança

- O artefato faz chamadas a uma **API de terceiros** (NVIDIA NIM) usando uma chave de API
  informada pelo próprio avaliador em `.env` (nunca commitada — o arquivo está no
  `.gitignore`). Não há custo além do que a NVIDIA cobra pelo free tier (gratuito no momento
  desta escrita).
- Quando habilitado, o **Slither** executa análise estática *localmente* sobre os arquivos
  `.sol` do dataset. Os contratos **não são compilados para deploy nem executados em nenhuma
  rede/blockchain** — são apenas lidos como texto/AST por um analisador estático. Não há,
  portanto, risco de interação on-chain ou de execução de código malicioso proveniente dos
  contratos.
- As saídas do LLM são tratadas exclusivamente como texto/JSON (validado por schema Pydantic);
  em nenhum momento o pipeline executa código gerado pelo modelo.
- O pipeline não realiza operações destrutivas no sistema de arquivos do avaliador além de
  escrever dentro de `analysis/outputs/` e `analysis/outputs/stats/`.

## 8. Instalação

```bash
git clone <url-deste-repositorio>
cd SmartIA

# Ambiente Python
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r analysis/requirements.txt

# Ambiente Node.js (apenas necessário para regenerar/alterar o dataset)
npm install

# Credenciais / configuração
cp .env.example .env
```

Edite o `.env` conforme o caminho de execução escolhido (ver seção 4):

- **Caminho A (NIM, recomendado):** o `.env.example` já vem pré-configurado para
  `LLM_PROVIDER=nvidia`; basta colar sua chave gratuita em `NVIDIA_API_KEY=nvapi-...`.
- **Caminho B (Ollama local):** defina `LLM_PROVIDER=openai`, `LLM_BASE_URL=http://localhost:11434/v1`
  e `LLM_MODEL=<modelo puxado no Ollama>` (ex.: `llama3.1:8b`), e garanta que o Ollama esteja
  rodando (`ollama serve`) com o modelo baixado (`ollama pull llama3.1:8b`).

## 9. Teste mínimo

O passo 1 abaixo roda **sem exigir chave de API nem GPU**; o passo 2 demonstra o pipeline fim-a-fim
com uma execução real e requer o Caminho A ou B configurado (seção 4).

**1. Testes automatizados do núcleo de análise (schemas, workflow, cliente LLM, catálogo de
modelos, cálculo de métricas):**

```bash
source .venv/bin/activate
python -m pytest analysis/tests/test_model_registry.py analysis/tests/test_workflow.py \
  analysis/tests/test_compute_metrics.py analysis/tests/test_llm_client.py -v
```

Saída esperada: todos os testes passam (nenhuma chamada de rede é feita — o cliente LLM é
testado com dublês, e o cálculo de métricas é validado com dados sintéticos gerados no próprio
teste). Os testes em `analysis/tests/test_experiment_runs.py` cobrem o orquestrador de matriz de
experimentos, uma parte do código em evolução ativa, e podem apresentar falhas pontuais nesta
fase da pesquisa; eles não afetam o pipeline central de detecção/validação.

**2. Pipeline fim-a-fim (análise + métricas), gerando uma execução real:**

```bash
python analysis/scripts/run_analysis.py \
  dataset/smartbugs_curated_no_comments_renamed/contracts/smartbugs_arithmetic_10/source.sol
```

Deve imprimir um JSON com a chave `vulnerabilities`, cada item contendo `type`, `line` e
`description`.

Para ver o cálculo de métricas sobre uma execução real, rode a matriz (ou um subconjunto dela,
seção 9.2) e aponte `compute_metrics.py` para o diretório de saída gerado:

```bash
python analysis/scripts/compute_metrics.py \
  --outputs-dir analysis/outputs/<versão>/<modelo>/<dataset>/runs/<run> \
  --match-type
```

Saída esperada: um resumo com `TP`, `FP`, `FN`, `Precision`, `Recall`, `F1` e `Accuracy`,
calculado comparando as previsões do LLM contra o gabarito em
`dataset/*/contracts/*/metadata.json`.

## 10. Experimentos

Esta seção reproduz o estudo completo: construção dos datasets, execução da matriz de modelos e
geração das métricas/figuras finais. Todos os comandos abaixo são executados a partir da raiz do
repositório, com o ambiente virtual ativado.

### 10.1. Datasets

As variantes derivadas do SmartBugs Curated (`smartbugs_curated`, `smartbugs_curated_no_comments`,
`smartbugs_curated_no_comments_renamed`, `smartbugs_curated_renamed`,
`smartbugs_curated_adversarial`) já estão incluídas no repositório em `dataset/` — não é preciso
regenerá-las para reproduzir as métricas já publicadas. Para regenerá-las do zero (ex.: para
validar o próprio processo de transformação) ou para adicionar o segundo dataset de
generalização (SolidiFI-benchmark, usado apenas em experimentos de generalização):

```bash
npm run rename:test         # smoke test do parser/transformador
npm run rename:validate     # valida preservação de linhas e consistência
npm run create-no-comments  # gera a variante sem comentários
npm run create-adversarial  # gera a variante com comentários adversariais
npm run rename               # gera a variante com identificadores renomeados

# Opcional: segundo dataset (SolidiFI), para o experimento de generalização (AINDA EM ESTUDO)
git clone https://github.com/DependableSystemsLab/SolidiFI-benchmark ../SolidiFI-benchmark
python scripts/dataset-generator/ingest_solidifi.py \
  --solidifi-root ../SolidiFI-benchmark --sample-per-type 10 --line-mode loc
node scripts/dataset-generator/create_no_comments.js \
  --source dataset/solidifi_curated --target dataset/solidifi_no_comments
cp -r dataset/solidifi_no_comments dataset/solidifi_no_comments_renamed
node scripts/dataset-generator/rename_contracts.js dataset/solidifi_no_comments_renamed
```

Tempo esperado: poucos minutos (operações locais em 143 arquivos por variante).

### 10.2. Execução da matriz de modelos

Cada execução chama um LLM uma vez por contrato (143 contratos no SmartBugs Curated). Com o
provedor NIM (Caminho A) e o limite gratuito de ~40 requisições/minuto, nao sendo o gargalo pois em nossos testes o execucão em um unico contrato leva mais de 5 min na maioria dos casos. A matriz completa (vários modelos × datasets × 5 repetições) tipicamente leva semanas de execução e é resiliente a
interrupções (retoma de onde parou).

```bash
# Robustez entre tamanhos de modelo, SmartBugs
python analysis/scripts/run_nim_matrix.py --phase main --datasets smartbugs --runs 5

# Generalização: mesma matriz no SolidiFI
python analysis/scripts/run_nim_matrix.py --phase main --datasets solidifi --runs 5

# Controles de hipótese alternativa: sensibilidade a prompt + comentários adversariais
python analysis/scripts/run_nim_matrix.py --phase controls --runs 5

# Mitigação (prefixação de linhas), nos dois maiores modelos
python analysis/scripts/run_nim_matrix.py --phase mitigation --runs 5
# com Slither também (requer slither + solc-select instalados):
# python analysis/scripts/run_nim_matrix.py --phase mitigation --runs 5 --with-slither
```

Use `--dry-run` em qualquer comando acima para pré-visualizar o plano de execução sem chamar a
API, e `--models` para restringir a lista de modelos (por padrão: `meta/llama-3.1-8b-instruct`,
`qwen/qwen2.5-coder-32b-instruct`, `meta/llama-3.3-70b-instruct`, `deepseek-ai/deepseek-r1`).

Para reproduzir uma combinação específica de versão/modelo/dataset diretamente:

```bash
python analysis/scripts/run_experiment.py \
  --version slither --dataset smartbugs_curated_no_comments_renamed \
  --model llama3.1:8b --target-runs 3
```

### 10.3. Métricas, estatística e figuras

```bash
python analysis/scripts/compute_metrics.py                 # métricas por combinação (auto-discover)
python analysis/scripts/aggregate_experiment_runs.py       # média/desvio-padrão entre execuções
python analysis/scripts/export_metrics_total_csv.py        # analysis/outputs/metrics_total.csv
python analysis/scripts/statistical_analysis.py            # intervalos de confiança + Wilcoxon pareado + figuras
python analysis/scripts/audit_missing_results.py --model llama3.1_8b --dataset smartbugs_curated_no_comments_renamed  # diagnóstico de execuções incompletas
```

Saídas geradas: `aggregate_metrics.json`/`.csv` por combinação versão/modelo/dataset,
`analysis/outputs/metrics_total.csv` consolidado, e `analysis/outputs/stats/{per_condition.csv,
paired_tests.csv,figures/}`.

Para explorar os resultados interativamente:

```bash
streamlit run app.py
```

### 10.4. Reivindicações e como verificá-las

TODO

## 11. Licença

Este projeto está licenciado sob os termos da licença **MIT** — veja o arquivo [LICENSE](LICENSE)
para o texto completo.
