# Dataset Observations

Important notes and known discrepancies across dataset variants.

## Vulnerability Comment Format

The original dataset (`smartbugs_curated`) uses inline comments to mark vulnerable lines:

```solidity
// <yes> <report> VULNERABILITY_TYPE
```

Observed vulnerability type labels:

| Label | Category |
|-------|----------|
| `ACCESS_CONTROL` | access_control |
| `ARITHMETIC` | arithmetic |
| `BAD_RANDOMNESS` | bad_randomness |
| `DENIAL_OF_SERVICE` | denial_of_service |
| `FRONT_RUNNING` | front_running |
| `REENTRANCY` | reentrancy |
| `SHORT_ADDRESSES` | short_addresses |
| `TIME_MANIPULATION` | time_manipulation |
| `TIME MANIPULATION` | time_manipulation (variant with space) |
| `UNCHECKED_LL_CALLS` | unchecked_low_level_calls |
| `OTHER - uninitialized storage` | other |

Note: `TIME MANIPULATION` (space) and `TIME_MANIPULATION` (underscore) appear in different contracts but map to the same category. The adversarial script uses `// <yes>` as prefix to match all variants.

## Metadata vs Source Annotation Discrepancy

### `smartbugs_bad_randomness_05`

**Source:** 1 `// <yes>` comment on line 126, marking the `rand()` function as a whole.

**Metadata:** 2 vulnerability entries splitting the same function:
- Entry 1: lines `[127, 128, 129, 130]` (computation body)
- Entry 2: line `[132]` (return statement)

Total metadata entries across all 143 contracts: **207**
Total `// <yes>` comments across all source files: **206**

The metadata author chose to split one logical vulnerability into two entries. This means `metadata.vulnerabilities[].lines` may reference lines that do not have a corresponding `// <yes>` comment in the source.

### Impact on Adversarial Dataset

The adversarial dataset replaces only lines that contain `// <yes>` comments. In the case of `smartbugs_bad_randomness_05`, line 126 receives the adversarial comment, while lines 127-130 and 132 (vulnerable per metadata) remain unmarked. This is consistent with the approach of annotating where the original marker was placed.

If future scripts need to target all vulnerable lines from metadata (not just annotated ones), this discrepancy must be handled.
