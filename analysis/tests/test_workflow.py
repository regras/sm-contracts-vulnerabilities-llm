"""Unit tests for analysis workflow."""

import pytest
from analysis.core.vulnerabilities_schema import Vulnerability, AnalysisResult
from analysis.core.workflow import run_analysis


class TestVulnerabilitySchema:
    """Tests for the vulnerability schema."""

    def test_valid_vulnerability(self):
        """Test creation of a valid vulnerability."""
        vuln = Vulnerability(
            type="arithmetic_overflow", line=15, description="Overflow in count -= input"
        )
        assert vuln.type == "arithmetic_overflow"
        assert vuln.line == 15

    def test_empty_analysis_result(self):
        """Test result with empty vulnerability list."""
        result = AnalysisResult(vulnerabilities=[])
        assert len(result.vulnerabilities) == 0

    def test_analysis_result_with_vulnerabilities(self):
        """Test result with vulnerabilities."""
        vulnerabilities = [
            Vulnerability(
                type="arithmetic_overflow", line=15, description="Possible overflow"
            ),
            Vulnerability(
                type="reentrancy", line=28, description="Reentrant transfer"
            ),
        ]
        result = AnalysisResult(vulnerabilities=vulnerabilities)
        assert len(result.vulnerabilities) == 2


class TestWorkflow:
    """Tests for the workflow."""

    def test_workflow_simple_contract(self):
        """Test workflow with a simple contract."""
        contract = """
pragma solidity ^0.4.23;

contract Test {
    uint public value = 0;

    function add(uint x) public {
        value += x;
    }
}
"""
        # This test requires Ollama/LLM configured
        pass  # Skip without LLM configured


if __name__ == "__main__":
    pytest.main([__file__, "-v"])
