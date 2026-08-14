# Qwen2.5-Coder 7B

Modelo voltado para tarefas de codigo com bom custo-beneficio.

## Tag Ollama

`qwen2.5-coder:7b`

## Instalacao com Ollama

1. Inicie o servidor local:

```bash
ollama serve
```

2. Baixe o modelo:

```bash
ollama pull qwen2.5-coder:7b
```

## Configuracao

```env
LLM_MODEL=qwen2.5-coder:7b
LLM_BASE_URL=http://localhost:11434/v1
LLM_API_KEY=not-needed
LLM_TEMPERATURE=0
LLM_REQUEST_TIMEOUT=500
```

## Verificacao

```bash
curl http://localhost:11434/v1/models
```

A lista de modelos deve incluir `qwen2.5-coder:7b`.
