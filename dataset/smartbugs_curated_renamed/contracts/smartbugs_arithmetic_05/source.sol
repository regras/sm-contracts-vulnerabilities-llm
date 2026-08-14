/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/integer_overflow_and_underflow/integer_overflow_benign_1.sol
 * @author: -
 * @vulnerable_at_lines: 17
 */

//Single transaction overflow
//Post-transaction effect: overflow never escapes function

pragma solidity ^0.4.19;

contract x001 {
    uint public x002 = 1;

    function x005(uint256 x003) public {
        // <yes> <report> ARITHMETIC
        uint x004 = x002 - x003;
    }
}
