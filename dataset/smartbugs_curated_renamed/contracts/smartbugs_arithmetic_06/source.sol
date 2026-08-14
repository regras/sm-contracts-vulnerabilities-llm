/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/integer_overflow_and_underflow/integer_overflow_mapping_sym_1.sol
 * @author: -
 * @vulnerable_at_lines: 16
 */

//Single transaction overflow

pragma solidity ^0.4.11;

contract x001 {
    mapping(uint256 => uint256) x004;

    function x002(uint256 x003, uint256 x005) public {
        // <yes> <report> ARITHMETIC
        x004[x003] -= x005;
    }
}
