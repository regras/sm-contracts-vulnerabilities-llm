/*
 * @source: https://github.com/ConsenSys/evm-analyzer-benchmark-suite
 * @author: Suhabe Bugrara
 * @vulnerable_at_lines: 22
 */

//Multi-transactional, single function
//Arithmetic instruction reachable

pragma solidity ^0.4.23;

contract x001 {
    uint256 private x003 = 0;
    uint256 public x002 = 1;

    function x005(uint256 x004) public {
        if (x003 == 0) {
            x003 = 1;
            return;
        }
        // <yes> <report> ARITHMETIC
        x002 -= x004;
    }
}
