"""
Simple Slither adapter: runs slither subprocess and extracts findings as structured JSON.

Design: call `slither <file> --json <out>` with timeout, parse JSON and return list of findings.
This module intentionally keeps a minimal dependency surface (uses subprocess + tempfile).
"""

import json
import subprocess
import tempfile
import os
from typing import List, Dict, Any

from analysis import config


class SlitherClient:
    def __init__(self, slither_path: str = None, timeout: int = None):
        self.slither_path = slither_path or config.SLITHER_PATH
        self.timeout = timeout or config.SLITHER_TIMEOUT

    def run(self, source_file: str) -> List[Dict[str, Any]]:
        """Run Slither on a single Solidity source file and return findings list.

        Each finding is normalized into a dict with keys: `type`, `lines`, `description`, `tool`.
        """
        if not os.path.exists(source_file):
            raise FileNotFoundError(f"Source file not found: {source_file}")

        with tempfile.NamedTemporaryFile(
            prefix="slither_out_", suffix=".json", delete=False
        ) as tmp:
            out_path = tmp.name

        cmd = [self.slither_path, source_file, "--json", out_path]

        try:
            subprocess.run(
                cmd,
                check=True,
                timeout=self.timeout,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
            )
        except subprocess.CalledProcessError as e:
            raise RuntimeError(
                f"Slither failed: {e.stderr.decode('utf8', errors='ignore')}"
            )
        except subprocess.TimeoutExpired:
            raise RuntimeError("Slither timed out")

        try:
            with open(out_path, "r", encoding="utf8") as fh:
                raw = json.load(fh)
        finally:
            try:
                os.unlink(out_path)
            except Exception:
                pass

        # Slither JSON schema can vary across versions. We try to coerce into simple findings.
        findings = []
        detector_results = (
            raw.get("results", {}).get("detectors", []) if isinstance(raw, dict) else []
        )

        for det in detector_results:
            name = det.get("check") or det.get("name") or "slither_finding"
            description = det.get("description") or ""
            elements = det.get("elements") or []
            lines = []
            for el in elements:
                if isinstance(el, dict):
                    line = el.get("lines") or el.get("line") or None
                    if isinstance(line, list):
                        lines.extend([int(l) for l in line if isinstance(l, int)])
                    elif isinstance(line, int):
                        lines.append(line)

            findings.append(
                {
                    "type": name,
                    "lines": sorted(list(set(lines))) if lines else None,
                    "description": description,
                    "tool": "slither",
                }
            )

        return findings


def quick_run(file_path: str) -> List[Dict[str, Any]]:
    client = SlitherClient()
    return client.run(file_path)
