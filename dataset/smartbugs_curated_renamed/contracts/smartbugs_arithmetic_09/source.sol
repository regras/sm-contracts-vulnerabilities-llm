/*
 * @source: https://github.com/ConsenSys/evm-analyzer-benchmark-suite
 * @author: Suhabe Bugrara
 * @vulnerable_at_lines: 25
 */

//Multi-transactional, multi-function
//Arithmetic instruction reachable

pragma solidity ^0.4.23;

contract x001 {
    uint256 private x004 = 0;
    uint256 public x002 = 1;

    function x003() public {
        x004 = 1;
    }

    function x006(uint256 x005) {
        if (x004 == 0) {
            return;
        }
        // <yes> <report> ARITHMETIC
        x002 -= x005;
    }
}
