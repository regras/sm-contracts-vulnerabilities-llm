/*
 * @source: https://github.com/ConsenSys/evm-analyzer-benchmark-suite
 * @author: Suhabe Bugrara
 * @vulnerable_at_lines: 18,24,30,36,42,48
 */

//Single transaction overflow
//Post-transaction effect: overflow escapes to publicly-readable storage

pragma solidity ^0.4.23;

contract x001 {
    uint public x002 = 1;

    // ADD overflow with result stored in state variable.
    function x004(uint256 x003) public {
        // <yes> <report> ARITHMETIC
        x002 += x003;
    }

    // MUL overflow with result stored in state variable.
    function x007(uint256 x003) public {
        // <yes> <report> ARITHMETIC
        x002 *= x003;
    }

    // Underflow with result stored in state variable.
    function x010(uint256 x003) public {
        // <yes> <report> ARITHMETIC
        x002 -= x003;
    }

    // ADD Overflow, no effect on state.
    function x005(uint256 x003) public {
        // <yes> <report> ARITHMETIC
        uint x008 = x002 + x003;
    }

    // MUL Overflow, no effect on state.
    function x006(uint256 x003) public {
        // <yes> <report> ARITHMETIC
        uint x008 = x002 * x003;
    }

    // Underflow, no effect on state.
    function x009(uint256 x003) public {
        // <yes> <report> ARITHMETIC
       	uint x008 = x002 - x003;
    }

}
