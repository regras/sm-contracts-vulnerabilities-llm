# Mistral-Nemo 12B

Modelo maior para cenarios em que se busca maior capacidade contextual.

## Tag Ollama

`mistral-nemo:12b`

## Instalacao com Ollama

1. Inicie o servidor local:

```bash
ollama serve
```

2. Baixe o modelo:

```bash
ollama pull mistral-nemo:12b
```

## Configuracao

```env
LLM_MODEL=mistral-nemo:12b
LLM_BASE_URL=http://localhost:11434/v1
LLM_API_KEY=not-needed
LLM_TEMPERATURE=0
LLM_REQUEST_TIMEOUT=500
```

## Verificacao

```bash
curl http://localhost:11434/v1/models
```

A lista de modelos deve incluir `mistral-nemo:12b`.
