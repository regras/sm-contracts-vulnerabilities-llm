# DeepSeek-Coder 6.7B

Modelo focado em geracao e analise de codigo.

## Tag Ollama

`deepseek-coder:6.7b`

## Instalacao com Ollama

1. Inicie o servidor local:

```bash
ollama serve
```

2. Baixe o modelo:

```bash
ollama pull deepseek-coder:6.7b
```

## Configuracao

```env
LLM_MODEL=deepseek-coder:6.7b
LLM_BASE_URL=http://localhost:11434/v1
LLM_API_KEY=not-needed
LLM_TEMPERATURE=0
LLM_REQUEST_TIMEOUT=500
```

## Verificacao

```bash
curl http://localhost:11434/v1/models
```

A lista de modelos deve incluir `deepseek-coder:6.7b`.
