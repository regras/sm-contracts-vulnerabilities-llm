import analysis.core.llm_client as llm_client
from analysis.core.vulnerabilities_schema import AnalysisResult


def test_create_llm_client_passes_max_retries(monkeypatch):
    captured = {}
    sentinel_client = object()

    class FakeChatOpenAI:
        def __init__(self, **kwargs):
            captured.update(kwargs)

        def with_structured_output(self, schema):
            captured["schema"] = schema
            return sentinel_client

    monkeypatch.setattr(llm_client, "ChatOpenAI", FakeChatOpenAI)
    monkeypatch.setattr(llm_client.config, "LLM_PROVIDER", "openai")
    monkeypatch.setattr(llm_client.config, "LLM_USE_OLLAMA_NATIVE", False)
    monkeypatch.setattr(llm_client.config, "MODEL", "llama3.1:8b")
    monkeypatch.setattr(llm_client.config, "BASE_URL", "http://localhost:11434/v1")
    monkeypatch.setattr(llm_client.config, "API_KEY", "not-needed")
    monkeypatch.setattr(llm_client.config, "TEMPERATURE", 0.0)
    monkeypatch.setattr(llm_client.config, "REQUEST_TIMEOUT", 30)
    monkeypatch.setattr(llm_client.config, "LLM_MAX_RETRIES", 0)

    client = llm_client.create_llm_client()

    assert hasattr(client, "invoke")
    assert client._structured is sentinel_client
    assert captured["max_retries"] == 0
    assert captured["timeout"] == 30
    assert captured["schema"] is AnalysisResult
