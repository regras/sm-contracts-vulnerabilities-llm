# Llama3

Modelo LLM testado para análise de vulnerabilidades em contratos Solidity.

## Instalação com Ollama

1. Instale o Ollama seguindo as instruções oficiais.
2. Inicie o servidor local:

```bash
ollama serve
```

3. Baixe ou instale o modelo llama3:

```bash
ollama pull llama3
```

O servidor ficará disponível em http://localhost:11434/v1.

## Configuração

Crie um arquivo .env na raiz do projeto com as variáveis abaixo:

```env
LLM_MODEL=llama3
LLM_BASE_URL=http://localhost:11434/v1
LLM_API_KEY=not-needed
LLM_TEMPERATURE=0
LLM_REQUEST_TIMEOUT=500
```

## Verificação

Verifique se o serviço está listando o modelo:

```bash
curl http://localhost:11434/v1/models
```

A resposta deve incluir llama3.

## Observações

- Use temperatura 0 para manter o comportamento determinístico.
- Quando novos modelos forem testados, crie uma nova página neste diretório e atualize o índice em README.md.
