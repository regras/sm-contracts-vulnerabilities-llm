#!/usr/bin/env python3
"""Driver that runs the full experiment matrix against NVIDIA NIM.

It shells out to ``run_experiment.py`` once per (phase-version, dataset, model),
setting the environment variables that each configuration requires. Every call
uses ``--retry-missing`` and a cumulative ``--target-runs``, so the matrix is
fully resumable: interrupt it (rate limit, network blip) and re-run the same
command to continue where it stopped.

Prerequisites (on your machine, with real network access):
  * A NVIDIA NIM API key exported as NVIDIA_API_KEY (or LLM_API_KEY).
  * `pip install -r analysis/requirements.txt`.
  * For the SolidiFI datasets: run scripts/dataset-generator/ingest_solidifi.py first.
  * For the mitigation phase with Slither: slither + solc-select installed.

Examples:
  # Core result (recommended first): main robustness matrix, SmartBugs only
  python analysis/scripts/run_nim_matrix.py --phase main --datasets smartbugs --runs 5

  # Add the second dataset once ingested
  python analysis/scripts/run_nim_matrix.py --phase main --datasets solidifi --runs 5

  # Alternative-hypothesis controls (prompt sensitivity + adversarial comments)
  python analysis/scripts/run_nim_matrix.py --phase controls --runs 5

  # Mitigation (line-prefix; add slither with --with-slither) on the two large models
  python analysis/scripts/run_nim_matrix.py --phase mitigation --runs 5
"""

from __future__ import annotations

import argparse
import os
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
RUN_EXPERIMENT = REPO_ROOT / "analysis" / "scripts" / "run_experiment.py"

# Models spanning sizes/paradigms, all available on NVIDIA NIM.
DEFAULT_MODELS = [
    "meta/llama-3.1-8b-instruct",       # small (matches prior local baseline)
    "qwen/qwen2.5-coder-32b-instruct",  # mid, code-specialised
    "meta/llama-3.3-70b-instruct",      # large, general
    "deepseek-ai/deepseek-r1",          # large, reasoning
]
# Two representative models for the (heavier) mitigation phase.
MITIGATION_MODELS = [
    "meta/llama-3.3-70b-instruct",
    "deepseek-ai/deepseek-r1",
]

SMARTBUGS_VARIANTS = ["curated", "no_comments", "smartbugs_curated_no_comments_renamed"]
SOLIDIFI_VARIANTS = [
    "solidifi_curated",
    "solidifi_no_comments",
    "solidifi_no_comments_renamed",
]

# version dir -> environment overrides (line prefixing / tools)
VERSION_ENV = {
    "baseline": {"ENABLE_LINE_PREFIXING": "false"},
    "prefix": {"ENABLE_LINE_PREFIXING": "true"},
    "slither": {"ENABLE_LINE_PREFIXING": "false", "ENABLED_TOOLS": "slither"},
    "prefix_slither": {"ENABLE_LINE_PREFIXING": "true", "ENABLED_TOOLS": "slither"},
    "adversarial": {"ENABLE_LINE_PREFIXING": "false"},
}


def base_env() -> dict:
    env = os.environ.copy()
    env["LLM_PROVIDER"] = "nvidia"
    # Default NIM pacing (~37 req/min) unless the user overrides it.
    env.setdefault("LLM_MIN_INTERVAL_S", "1.6")
    env.setdefault("LLM_REQUEST_TIMEOUT", "600")
    env.setdefault("LOG_PROMPTS", "true")
    if not (env.get("NVIDIA_API_KEY") or env.get("LLM_API_KEY")):
        sys.exit("ERROR: set NVIDIA_API_KEY (or LLM_API_KEY) before running.")
    return env


def call(version: str, dataset: str, model: str, runs: int, extra_env: dict,
         dry_run: bool) -> int:
    env = base_env()
    env.update(VERSION_ENV.get(version, {}))
    env.update(extra_env)
    env["LLM_MODEL"] = model
    tools = env.get("ENABLED_TOOLS", "")
    cmd = [
        sys.executable, str(RUN_EXPERIMENT),
        "--version", version,
        "--dataset", dataset,
        "--model", model,
        "--target-runs", str(runs),
        "--retry-missing",
    ]
    if tools:
        cmd += ["--tools", tools]
    label = f"[{version}] {model} x {dataset} (runs={runs}) variant={env.get('PROMPT_VARIANT','default')}"
    print("=" * 88)
    print("RUN:", label)
    print("CMD:", " ".join(cmd))
    if dry_run:
        return 0
    return subprocess.call(cmd, env=env, cwd=str(REPO_ROOT))


def phase_main(models, datasets_sel, runs, dry_run) -> int:
    rc = 0
    variants = []
    if datasets_sel in ("smartbugs", "both"):
        variants += SMARTBUGS_VARIANTS
    if datasets_sel in ("solidifi", "both"):
        variants += SOLIDIFI_VARIANTS
    for model in models:
        for dataset in variants:
            rc |= call("baseline", dataset, model, runs, {}, dry_run)
    return rc


def phase_controls(models, runs, dry_run) -> int:
    """Alternative-hypothesis controls on the original (curated) dataset."""
    rc = 0
    # Prompt sensitivity: same code, different prompt phrasing.
    for variant, version in (("minimal", "prompt_minimal"), ("cot", "prompt_cot")):
        for model in models:
            rc |= call(version, "curated", model, runs,
                       {"PROMPT_VARIANT": variant}, dry_run)
    # Adversarial (misleading "[SAFE]" comments) on the original contracts.
    for model in models:
        rc |= call("adversarial", "smartbugs_curated_adversarial", model, runs,
                   {}, dry_run)
    return rc


def phase_mitigation(models, runs, with_slither, dry_run) -> int:
    rc = 0
    versions = ["prefix"]
    if with_slither:
        versions += ["slither", "prefix_slither"]
    for model in models:
        for version in versions:
            for dataset in SMARTBUGS_VARIANTS:
                rc |= call(version, dataset, model, runs, {}, dry_run)
    return rc


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--phase", required=True,
                    choices=["main", "controls", "mitigation"])
    ap.add_argument("--datasets", default="smartbugs",
                    choices=["smartbugs", "solidifi", "both"],
                    help="Which dataset family for --phase main.")
    ap.add_argument("--runs", type=int, default=5,
                    help="Cumulative target runs per configuration.")
    ap.add_argument("--models", nargs="*", default=None,
                    help="Override the model list.")
    ap.add_argument("--with-slither", action="store_true",
                    help="Include Slither configs in the mitigation phase.")
    ap.add_argument("--dry-run", action="store_true",
                    help="Print the commands without executing them.")
    args = ap.parse_args()

    models = args.models or DEFAULT_MODELS
    if args.phase == "main":
        return phase_main(models, args.datasets, args.runs, args.dry_run)
    if args.phase == "controls":
        return phase_controls(models, args.runs, args.dry_run)
    if args.phase == "mitigation":
        mit_models = args.models or MITIGATION_MODELS
        return phase_mitigation(mit_models, args.runs, args.with_slither, args.dry_run)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
