# Llama 3.1 8B

Modelo recomendado para baseline local no benchmark SmartIA.

## Tag Ollama

`llama3.1:8b`

## Instalacao com Ollama

1. Inicie o servidor local:

```bash
ollama serve
```

2. Baixe o modelo:

```bash
ollama pull llama3.1:8b
```

## Configuracao

```env
LLM_MODEL=llama3.1:8b
LLM_BASE_URL=http://localhost:11434/v1
LLM_API_KEY=not-needed
LLM_TEMPERATURE=0
LLM_REQUEST_TIMEOUT=500
```

## Verificacao

```bash
curl http://localhost:11434/v1/models
```

A lista de modelos deve incluir `llama3.1:8b`.
