"""LLM client initialization with structured output support."""

import logging
import re
import json
import time
from langchain_openai import ChatOpenAI
from openai import APIConnectionError, APITimeoutError, RateLimitError
import analysis.config as config
from analysis.core.vulnerabilities_schema import AnalysisResult
import httpx

logger = logging.getLogger(__name__)

_cached_client = None


def _extract_last_json(text: str):
    """Scan text and return the last top-level JSON object/array that parses.

    Useful for reasoning/verbose models that emit prose around the JSON without
    fencing it in a code block.
    """
    decoder = json.JSONDecoder()
    candidates = []
    for idx, ch in enumerate(text):
        if ch in "[{":
            try:
                value, _ = decoder.raw_decode(text[idx:])
                candidates.append(value)
            except Exception:
                continue
    if not candidates:
        return None
    # Prefer a dict that already has the vulnerabilities field (last wins),
    # then any list, then the last candidate.
    for value in reversed(candidates):
        if isinstance(value, dict) and (
            "vulnerabilities" in value or "vulnerabilidades" in value
        ):
            return value
    for value in reversed(candidates):
        if isinstance(value, list):
            return value
    return candidates[-1]


def _parse_to_analysis_result(text: str) -> AnalysisResult:
    """Parse LLM response text into an AnalysisResult instance.

    Handles raw JSON, markdown-wrapped JSON, and flexible field mapping.
    Accepts both English and Portuguese field names for backward compatibility.
    """
    try:
        return AnalysisResult.model_validate_json(text)
    except Exception:
        pass

    # Reasoning models (e.g. DeepSeek-R1) wrap chain-of-thought in <think>...</think>.
    # Strip it so it does not interfere with JSON extraction.
    cleaned = re.sub(r"<think>[\s\S]*?</think>", " ", text, flags=re.IGNORECASE)

    json_text = cleaned
    match = re.search(r"```(?:json)?\s*([\s\S]*?)```", cleaned)
    if match:
        json_text = match.group(1).strip()

    obj = None
    try:
        obj = json.loads(json_text)
    except Exception:
        # Fall back to scanning for the last balanced JSON object/array in the text.
        obj = _extract_last_json(cleaned)

    if obj is None:
        raise ValueError(
            "Could not parse response as AnalysisResult.\n"
            f"Resp text start: {text[:400]}"
        )

    if isinstance(obj, list):
        vulns = []
        for item in obj:
            if isinstance(item, dict):
                vuln = {
                    "type": item.get("type") or item.get("tipo"),
                    "line": item.get("line") or item.get("line_number") or item.get("linha") or 0,
                    "description": item.get("description") or item.get("descricao"),
                }
                if vuln["type"] and vuln["description"]:
                    vulns.append(vuln)
        obj = {"vulnerabilities": vulns}

    if "vulnerabilities" not in obj:
        if "vulnerabilidades" in obj:
            obj["vulnerabilities"] = obj.pop("vulnerabilidades")
        else:
            obj["vulnerabilities"] = obj if isinstance(obj, list) else []

    return AnalysisResult.model_validate(obj)


def create_llm_client():
    """Create an LLM client with structured (JSON) output via Pydantic.

    Returns:
        Client with structured_output configured for AnalysisResult
    """
    global _cached_client
    if _cached_client is not None:
        return _cached_client

    try:
        # If configured, use Ollama native API wrapper to allow native fields
        if getattr(config, "LLM_USE_OLLAMA_NATIVE", False):

            class OllamaClient:
                def __init__(self):
                    self.base = config.LLM_OLLAMA_BASE.rstrip("/")
                    self.last_usage = None

                def invoke(self, prompt: str):
                    self.last_usage = None
                    url = f"{self.base}/api/generate"
                    payload = {
                        "model": config.MODEL,
                        "prompt": prompt,
                        "num_predict": config.LLM_NUM_PREDICT,
                        "temperature": config.TEMPERATURE,
                    }
                    last_exc = None
                    for attempt in range(2):
                        try:
                            with httpx.Client(timeout=config.REQUEST_TIMEOUT) as client:
                                resp = client.post(url, json=payload)
                                resp.raise_for_status()

                                text = None

                                # Try NDJSON first (most common for /api/generate)
                                try:
                                    response_text = ""
                                    total_duration_ns = 0
                                    for line in resp.text.strip().split("\n"):
                                        if line.strip():
                                            chunk = json.loads(line)
                                            if isinstance(chunk, dict):
                                                response_text += chunk.get("response", "")
                                                if chunk.get("done"):
                                                    total_duration_ns = chunk.get("total_duration", 0)

                                    if response_text:
                                        text = response_text
                                        if total_duration_ns:
                                            self.last_usage = {
                                                "total_duration_ms": round(total_duration_ns / 1e6),
                                            }
                                        logger.debug(
                                            f"Parsed NDJSON response, concatenated length: {len(text)}"
                                        )
                                except Exception as ndjson_err:
                                    logger.debug(f"NDJSON parsing failed: {ndjson_err}")
                                    pass

                                # Fallback: try single JSON object
                                if text is None:
                                    try:
                                        body = resp.json()
                                        if isinstance(body, dict):
                                            text = body.get("text") or body.get(
                                                "generated_text"
                                            )
                                    except Exception:
                                        pass

                                # Last resort: raw response text
                                if text is None:
                                    text = resp.text

                                # Parse as AnalysisResult (should be JSON)
                                try:
                                    return AnalysisResult.parse_raw(text)
                                except Exception:
                                    json_text = text
                                    try:
                                        match = re.search(
                                            r"```(?:json)?\s*([\s\S]*?)```", text
                                        )
                                        if match:
                                            json_text = match.group(1).strip()
                                            logger.debug(
                                                "Extracted JSON from markdown code block"
                                            )
                                    except Exception:
                                        pass

                                    try:
                                        obj = json.loads(json_text)

                                        if isinstance(obj, list):
                                            vulns = []
                                            for item in obj:
                                                if isinstance(item, dict):
                                                    vuln = {
                                                        "type": item.get("type")
                                                        or item.get("tipo"),
                                                        "line": item.get("line")
                                                        or item.get("line_number")
                                                        or item.get("linha")
                                                        or 0,
                                                        "description": item.get("description")
                                                        or item.get("descricao"),
                                                    }
                                                    if vuln["type"] and vuln["description"]:
                                                        vulns.append(vuln)
                                            obj = {"vulnerabilities": vulns}

                                        if "vulnerabilities" not in obj:
                                            if "vulnerabilidades" in obj:
                                                obj["vulnerabilities"] = obj.pop("vulnerabilidades")
                                            else:
                                                obj = {
                                                    "vulnerabilities": (
                                                        obj if isinstance(obj, list) else []
                                                    )
                                                }

                                        return AnalysisResult.parse_obj(obj)
                                    except Exception as e:
                                        raise ValueError(
                                            f"Could not parse Ollama response as AnalysisResult: {e}\nResp text start: {text[:400]}"
                                        )
                        except httpx.HTTPStatusError as exc:
                            last_exc = exc
                            if exc.response.status_code == 429 and attempt == 0:
                                pause = getattr(config, "LLM_RATE_LIMIT_PAUSE_S", 30)
                                logger.warning(
                                    "Ollama 429 Too Many Requests – pausando %.1fs antes de retry",
                                    pause,
                                )
                                time.sleep(pause)
                                continue
                            raise
                        except Exception:
                            raise
                    raise last_exc

            _cached_client = OllamaClient()
            return _cached_client

        # Default: use OpenAI-compatible ChatOpenAI
        # max_retries=0: desabilitamos retries automáticos do SDK para evitar
        # requests rápidos em sequência sobre 429 (rate limit). O retry manual
        # com pausa longa é feito no FallbackStructuredLLM.invoke().
        llm = ChatOpenAI(
            model=config.MODEL,
            base_url=config.BASE_URL,
            api_key=config.API_KEY,
            temperature=config.TEMPERATURE,
            timeout=config.REQUEST_TIMEOUT,
            max_retries=0,
            max_tokens=16384,
        )

        class FallbackStructuredLLM:
            def __init__(self, base_llm):
                self._base = base_llm
                self._structured = base_llm.with_structured_output(AnalysisResult)
                self._skip_structured = False
                self.last_usage = None

            def invoke(self, prompt):
                self.last_usage = None
                last_exc = None
                # 1ª tentativa normal; se 429, pausa 30s e tenta mais 1x.
                for attempt in range(2):
                    try:
                        if not self._skip_structured:
                            try:
                                return self._structured.invoke(prompt)
                            except Exception as e:
                                logger.warning(
                                    "Structured output failed (%s), falling back to manual parse",
                                    e,
                                )
                                self._skip_structured = True
                        raw = self._base.invoke(prompt)
                        if hasattr(raw, "response_metadata"):
                            usage = raw.response_metadata.get("token_usage") or raw.response_metadata.get("usage")
                            if usage:
                                self.last_usage = {
                                    "prompt_tokens": usage.get("prompt_tokens"),
                                    "completion_tokens": usage.get("completion_tokens"),
                                    "total_tokens": usage.get("total_tokens"),
                                }
                        content = raw.content if hasattr(raw, "content") else str(raw)
                        return _parse_to_analysis_result(content)
                    except RateLimitError as exc:
                        last_exc = exc
                        if attempt == 0:
                            pause = getattr(config, "LLM_RATE_LIMIT_PAUSE_S", 30)
                            logger.warning(
                                "429 Too Many Requests – pausando %.1fs antes de retry",
                                pause,
                            )
                            time.sleep(pause)
                            continue
                        raise
                    except (APIConnectionError, APITimeoutError) as exc:
                        last_exc = exc
                        if attempt < config.LLM_MAX_RETRIES:
                            logger.warning(
                                "LLM connection/timeout error (%s), retry %d/%d",
                                type(exc).__name__,
                                attempt + 1,
                                config.LLM_MAX_RETRIES,
                            )
                            continue
                        raise
                raise last_exc

        _cached_client = FallbackStructuredLLM(llm)
        return _cached_client
    except (APIConnectionError, APITimeoutError) as e:
        logger.debug(f"LLM connection/timeout error: {type(e).__name__}")
        raise
    except RateLimitError as e:
        logger.debug(f"LLM rate limit error (429): {e}")
        raise
