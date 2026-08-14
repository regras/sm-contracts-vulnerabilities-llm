#!/usr/bin/env python3
"""Audit script to identify contracts without analysis results.

This script compares expected contracts from a dataset variant with actual
analysis JSON files in the outputs directory. It reports which contracts
are missing results without re-running any analyses.

Usage example:
  python analysis/scripts/audit_missing_results.py --model llama3.1_8b --dataset curated
  python analysis/scripts/audit_missing_results.py --model deepseek-coder_6.7b --dataset curated --version prefix
  python analysis/scripts/audit_missing_results.py --model qwen2.5-coder_7b --dataset curated --version baseline --outputs-dir analysis/outputs
"""

from __future__ import annotations

import argparse
import json
import os
import sys
from pathlib import Path
from typing import Dict, List, Set, Tuple

# Ensure repo root is on sys.path so we can import `analysis.config`
repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
if repo_root not in sys.path:
    sys.path.insert(0, repo_root)

from analysis import config


class AuditMissingResults:
    """Audits missing analysis results for a given model and dataset."""

    def __init__(self, model: str, dataset: str, outputs_dir: str, version: str = "baseline"):
        """
        Initialize the audit.

        Args:
            model: Model name (e.g., 'llama3.1_8b', 'deepseek-coder_6.7b')
            dataset: Dataset variant ('curated', 'no_comments', 'renamed')
            outputs_dir: Root outputs directory (e.g., 'analysis/outputs')
            version: Test version (default: 'baseline'). Path becomes analysis/outputs/<version>/<model>/<dataset>/
        """
        self.model = model
        self.dataset = dataset
        self.version = version
        self.outputs_dir = Path(outputs_dir)

        # Validate dataset
        if dataset not in config.DATASET_VARIANTS:
            raise ValueError(
                f"Invalid dataset: {dataset}. Choose from: {list(config.DATASET_VARIANTS.keys())}"
            )

        self.dataset_path = Path(config.DATASET_VARIANTS[dataset])
        self.contracts_dir = self.dataset_path / "contracts"

        if not self.contracts_dir.exists():
            raise FileNotFoundError(
                f"Dataset contracts directory not found: {self.contracts_dir}"
            )

        # Model-specific output directory: analysis/outputs/<version>/<model>/<dataset>/
        self.model_output_dir = (
            self.outputs_dir / self.version / self.model / self.dataset
        )

        # Dataset prefix used in output filenames
        # e.g., 'smartbugs_curated', 'smartbugs_curated_no_comments', 'smartbugs_curated_no_comments_renamed'
        self.dataset_prefix_map = {
            "curated": "smartbugs_curated",
            "no_comments": "smartbugs_curated_no_comments",
            "smartbugs_curated_no_comments_renamed": "smartbugs_curated_no_comments_renamed",
            "smartbugs_curated_renamed": "smartbugs_curated_renamed",
            "smartbugs_curated_adversarial": "smartbugs_curated_adversarial",
        }
        self.dataset_prefix = self.dataset_prefix_map[dataset]

    def get_expected_contracts(self) -> List[str]:
        """
        Get list of expected contract IDs from the dataset directory.

        Returns:
            Sorted list of contract IDs (e.g., ['smartbugs_access_control_01', ...])
        """
        if not self.contracts_dir.exists():
            return []

        contracts = sorted(
            [
                d.name
                for d in self.contracts_dir.iterdir()
                if d.is_dir() and d.name.startswith("smartbugs_")
            ]
        )
        return contracts

    def get_generated_contracts(self) -> Set[str]:
        """
        Get set of contract IDs that have generated JSON results.

        Returns:
            Set of contract IDs (e.g., {'smartbugs_access_control_01', ...})
        """
        if not self.model_output_dir.exists():
            return set()

        generated = set()
        for json_file in self.model_output_dir.glob("*_analysis.json"):
            # Parse filename: {dataset_prefix}_{contract_id}_analysis.json
            # e.g., 'smartbugs_curated_smartbugs_access_control_01_analysis.json'
            filename = json_file.name
            if not filename.endswith("_analysis.json"):
                continue

            # Remove the '.json' extension
            stem = filename[:-5]

            # Remove '_analysis' suffix
            if not stem.endswith("_analysis"):
                continue
            stem = stem[:-9]

            # Remove dataset prefix and the trailing underscore
            expected_prefix = self.dataset_prefix + "_"
            if stem.startswith(expected_prefix):
                contract_id = stem[len(expected_prefix) :]
                generated.add(contract_id)

        return generated

    def audit(self) -> Tuple[List[str], Dict[str, int]]:
        """
        Perform the audit and return missing contracts and statistics.

        Returns:
            Tuple of (missing_contracts_list, stats_dict)
            Stats include: total_expected, total_generated, total_missing
        """
        expected = self.get_expected_contracts()
        generated = self.get_generated_contracts()

        expected_set = set(expected)
        missing = sorted(list(expected_set - generated))

        stats = {
            "total_expected": len(expected),
            "total_generated": len(generated),
            "total_missing": len(missing),
        }

        return missing, stats

    def print_report(self):
        """Print a human-readable audit report."""
        missing, stats = self.audit()

        print("=" * 70)
        print(f"AUDIT: Missing Analysis Results")
        print("=" * 70)
        print(f"Model:   {self.model}")
        print(f"Dataset: {self.dataset}")
        print(f"Output:  {self.model_output_dir}")
        print("-" * 70)
        print(f"Total expected:  {stats['total_expected']}")
        print(f"Total generated: {stats['total_generated']}")
        print(f"Total missing:   {stats['total_missing']}")
        print("-" * 70)

        if missing:
            print(f"\nContracts WITHOUT results ({len(missing)}):")
            for contract_id in missing:
                print(f"  - {contract_id}")
        else:
            print("\nAll contracts have results!")

        print("=" * 70)

        return missing, stats


def main():
    parser = argparse.ArgumentParser(
        description="Audit missing analysis results for a model+dataset combination"
    )
    parser.add_argument(
        "--model",
        required=True,
        help="Model name (e.g., llama3.1_8b, deepseek-coder_6.7b, qwen2.5-coder_7b)",
    )
    parser.add_argument(
        "--dataset",
        default="curated",
        choices=list(config.DATASET_VARIANTS.keys()),
        help="Dataset variant (default: curated)",
    )
    parser.add_argument(
        "--version",
        default="baseline",
        help="Test version (default: baseline). Affects path: analysis/outputs/<version>/<model>/<dataset>/",
    )
    parser.add_argument(
        "--outputs-dir",
        default=config.OUTPUT_DIR,
        help=f"Outputs directory (default: {config.OUTPUT_DIR})",
    )
    parser.add_argument(
        "--json",
        default=None,
        help="Output results as JSON to this file",
    )

    args = parser.parse_args()

    try:
        auditor = AuditMissingResults(
            args.model, args.dataset, args.outputs_dir, args.version
        )
        missing, stats = auditor.audit()

        # Print human-readable report
        auditor.print_report()

        # Optionally save as JSON
        if args.json:
            output_data = {
                "model": args.model,
                "dataset": args.dataset,
                "stats": stats,
                "missing": missing,
            }
            with open(args.json, "w", encoding="utf-8") as f:
                json.dump(output_data, f, indent=2, ensure_ascii=False)
            print(f"\nJSON report saved to: {args.json}")

        # Exit with code 0 if all present, 1 if some missing
        sys.exit(0 if stats["total_missing"] == 0 else 1)

    except (ValueError, FileNotFoundError) as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
