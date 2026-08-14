#!/usr/bin/env python3
"""Tests for audit_missing_results.py"""

import json
import os
import tempfile
import unittest
from pathlib import Path

import sys

# Ensure repo root is on sys.path
repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
if repo_root not in sys.path:
    sys.path.insert(0, repo_root)

from analysis.scripts.audit_missing_results import AuditMissingResults


class TestAuditMissingResults(unittest.TestCase):
    """Test cases for the audit script."""

    def setUp(self):
        """Set up test fixtures."""
        self.temp_dir = tempfile.TemporaryDirectory()
        self.outputs_dir = Path(self.temp_dir.name) / "outputs"
        self.outputs_dir.mkdir(parents=True, exist_ok=True)

        # Create a mock model/dataset output directory structure
        self.model = "test_model"
        self.dataset = "curated"
        self.version = "baseline"
        self.model_output_dir = (
            self.outputs_dir / self.version / self.model / self.dataset
        )
        self.model_output_dir.mkdir(parents=True, exist_ok=True)

    def tearDown(self):
        """Clean up temporary files."""
        self.temp_dir.cleanup()

    def test_audit_with_all_contracts_present(self):
        """Test when all expected contracts have results."""
        # This test mocks the dataset by directly checking file generation logic
        # Create mock analysis JSON files for expected contracts
        test_contracts = [
            "smartbugs_access_control_01",
            "smartbugs_arithmetic_01",
            "smartbugs_reentrancy_01",
        ]

        for contract_id in test_contracts:
            json_filename = f"smartbugs_curated_{contract_id}_analysis.json"
            json_path = self.model_output_dir / json_filename
            json_path.write_text(json.dumps({"contract_id": contract_id}))

        # Verify files exist
        files = list(self.model_output_dir.glob("*_analysis.json"))
        self.assertEqual(len(files), 3)

    def test_audit_with_missing_contracts(self):
        """Test when some contracts are missing."""
        # Create mock analysis JSON files - only 2 out of 3
        created_contracts = [
            "smartbugs_access_control_01",
            "smartbugs_arithmetic_01",
        ]

        for contract_id in created_contracts:
            json_filename = f"smartbugs_curated_{contract_id}_analysis.json"
            json_path = self.model_output_dir / json_filename
            json_path.write_text(json.dumps({"contract_id": contract_id}))

        # Test the filename parsing logic
        auditor = AuditMissingResults(
            self.model, self.dataset, str(self.outputs_dir), version=self.version
        )
        generated = auditor.get_generated_contracts()

        self.assertEqual(len(generated), 2)
        self.assertIn("smartbugs_access_control_01", generated)
        self.assertIn("smartbugs_arithmetic_01", generated)

    def test_audit_ignores_non_analysis_files(self):
        """Test that non-analysis files are ignored."""
        # Create an analysis JSON
        json_filename = "smartbugs_curated_smartbugs_access_control_01_analysis.json"
        json_path = self.model_output_dir / json_filename
        json_path.write_text(json.dumps({"contract_id": "smartbugs_access_control_01"}))

        # Create a debug file (should be ignored)
        debug_file = self.model_output_dir / "debug.txt"
        debug_file.write_text("debug output")

        # Create a non-analysis JSON (should be ignored)
        other_json = self.model_output_dir / "metrics.json"
        other_json.write_text(json.dumps({"metrics": "data"}))

        auditor = AuditMissingResults(
            self.model, self.dataset, str(self.outputs_dir), version=self.version
        )
        generated = auditor.get_generated_contracts()

        # Should only count the analysis JSON
        self.assertEqual(len(generated), 1)
        self.assertIn("smartbugs_access_control_01", generated)

    def test_filename_parsing_with_dataset_prefix_variants(self):
        """Test correct parsing of filenames for different dataset variants."""
        # Test with 'no_comments' variant which has a longer prefix
        dataset = "no_comments"
        model_output_dir = (
            self.outputs_dir / self.version / self.model / dataset
        )
        model_output_dir.mkdir(parents=True, exist_ok=True)

        # Create a no_comments analysis file
        json_filename = (
            "smartbugs_curated_no_comments_smartbugs_access_control_01_analysis.json"
        )
        json_path = model_output_dir / json_filename
        json_path.write_text(json.dumps({"contract_id": "smartbugs_access_control_01"}))

        auditor = AuditMissingResults(
            self.model, dataset, str(self.outputs_dir), version=self.version
        )
        generated = auditor.get_generated_contracts()

        self.assertEqual(len(generated), 1)
        self.assertIn("smartbugs_access_control_01", generated)

    def test_audit_with_empty_output_dir(self):
        """Test when output directory doesn't exist (no results at all)."""
        auditor = AuditMissingResults(self.model, self.dataset, str(self.outputs_dir))
        generated = auditor.get_generated_contracts()

        self.assertEqual(len(generated), 0)

    def test_invalid_dataset_raises_error(self):
        """Test that invalid dataset choice raises ValueError."""
        with self.assertRaises(ValueError):
            AuditMissingResults(self.model, "invalid_dataset", str(self.outputs_dir))

    def test_audit_statistics(self):
        """Test that statistics are calculated correctly."""
        # Create 2 analysis files
        for contract_id in ["smartbugs_access_control_01", "smartbugs_arithmetic_01"]:
            json_filename = f"smartbugs_curated_{contract_id}_analysis.json"
            json_path = self.model_output_dir / json_filename
            json_path.write_text(json.dumps({"contract_id": contract_id}))

        auditor = AuditMissingResults(
            self.model, self.dataset, str(self.outputs_dir), version=self.version
        )
        missing, stats = auditor.audit()

        self.assertEqual(stats["total_generated"], 2)
        self.assertIn("total_expected", stats)
        self.assertIn("total_missing", stats)


if __name__ == "__main__":
    unittest.main()
