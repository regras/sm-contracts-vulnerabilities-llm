# Modelos LLM

Documentação dos modelos LLM disponíveis para análise de vulnerabilidades.

## Configuração Geral

Os modelos são executados via Ollama. Configure as seguintes variáveis de ambiente no arquivo `.env` na raiz do projeto:

- `LLM_MODEL`: modelo a usar (padrão: `llama3`)
- `LLM_BASE_URL`: URL do servidor Ollama (padrão: `http://localhost:11434/v1`)
- `LLM_API_KEY`: chave de API, se necessário (padrão: `not-needed`)
- `LLM_TEMPERATURE`: temperatura (0-1, padrão: `0` para determinismo)
- `LLM_REQUEST_TIMEOUT`: timeout em segundos (padrão: `500`)

## Modelos Suportados no Benchmark (Ollama Local)

- [Llama 3.1 8B](./llama3.1-8b.md) - tag: `llama3.1:8b`
- [DeepSeek-Coder 6.7B](./deepseek-coder-6.7b.md) - tag: `deepseek-coder:6.7b`
- [Qwen2.5-Coder 7B](./qwen2.5-coder-7b.md) - tag: `qwen2.5-coder:7b`
- [Mistral-Nemo 12B](./mistral-nemo-12b.md) - tag: `mistral-nemo:12b`

## Compatibilidade Legada

- [llama3](./llama3.md) - tag histórica mantida para execuções antigas

## Como adicionar um novo modelo

1. Criar um novo arquivo .md neste diretório com o nome do modelo.
2. Documentar instalação, configuração e verificação.
3. Registrar o modelo no catálogo central em `analysis/core/model_registry.py`.
4. Adicionar o novo modelo à lista acima.
5. Atualizar esta página sempre que um novo modelo for testado.
