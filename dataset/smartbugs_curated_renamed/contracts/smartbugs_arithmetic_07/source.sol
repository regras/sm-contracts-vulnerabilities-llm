/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/integer_overflow_and_underflow/integer_overflow_minimal.sol
 * @author: -
 * @vulnerable_at_lines: 17
 */

//Single transaction overflow
//Post-transaction effect: overflow escapes to publicly-readable storage

pragma solidity ^0.4.19;

contract x001 {
    uint public x002 = 1;

    function x004(uint256 x003) public {
        // <yes> <report> ARITHMETIC
        x002 -= x003;
    }
}
