import pytest

from analysis.core.model_registry import (
    list_supported_models,
    resolve_model_name,
    validate_supported_model,
)


def test_supported_models_contains_requested_models():
    supported = list_supported_models()

    assert "llama3.1:8b" in supported
    assert "deepseek-coder:6.7b" in supported
    assert "qwen2.5-coder:7b" in supported
    assert "mistral-nemo:12b" in supported


def test_validate_supported_model_case_insensitive():
    assert validate_supported_model("DeepSeek-Coder:6.7B") == "deepseek-coder:6.7b"


def test_validate_supported_model_with_alias():
    assert validate_supported_model("qwen25") == "qwen2.5-coder:7b"


def test_validate_supported_model_rejects_unknown():
    with pytest.raises(ValueError):
        validate_supported_model("modelo-inexistente")


def test_resolve_model_name_keeps_custom_unknown_model():
    assert resolve_model_name("my-custom-local-model") == "my-custom-local-model"
