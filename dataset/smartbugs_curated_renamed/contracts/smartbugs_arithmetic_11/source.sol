/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-101#overflow-simple-addsol
 * @author: -
 * @vulnerable_at_lines: 14
 */

pragma solidity 0.4.25;

contract x001 {
    uint public balance = 1;

    function x002(uint256 x003) public {
        // <yes> <report> ARITHMETIC
        balance += x003;
    }
}
