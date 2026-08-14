/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 12
 */

pragma solidity ^0.4.10;

contract x001 {
    function x003(address x002) {
        // <yes> <report> UNCHECKED_LL_CALLS
        x002.call();
    }
}