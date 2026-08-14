"""Pydantic models for vulnerability analysis output structure."""

from typing import List, Optional
from pydantic import BaseModel, Field


class Vulnerability(BaseModel):
    """Represents a single vulnerability found in the contract."""

    type: str = Field(
        description="Vulnerability type (e.g. arithmetic, reentrancy, access_control)"
    )
    line: int = Field(description="Line number in the contract (1-indexed)")
    description: str = Field(description="Brief explanation of the vulnerability")
    source: Optional[str] = Field(
        default=None, description="Origin of the finding (llm, slither, ...), optional"
    )

    class Config:
        json_schema_extra = {
            "example": {
                "type": "arithmetic_overflow",
                "line": 15,
                "description": "Possible overflow in subtraction without input validation",
            }
        }


class AnalysisResult(BaseModel):
    """Complete result of a contract analysis."""

    vulnerabilities: List[Vulnerability] = Field(
        default=[], description="List of vulnerabilities found"
    )

    class Config:
        json_schema_extra = {
            "example": {
                "vulnerabilities": [
                    {
                        "type": "arithmetic_overflow",
                        "line": 15,
                        "description": "Overflow possible in count -= input",
                    }
                ]
            }
        }
