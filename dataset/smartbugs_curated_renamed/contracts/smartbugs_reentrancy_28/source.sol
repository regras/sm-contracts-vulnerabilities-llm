/*
 * @source: https://consensys.github.io/smart-contract-best-practices/known_attacks/
 * @author: consensys
 * @vulnerable_at_lines: 17
 */

pragma solidity ^0.5.0;

contract x001 {

    // INSECURE
    mapping (address => uint) private x004;

    function x005() public {
        uint x002 = x004[msg.sender];
        // <yes> <report> REENTRANCY
        (bool x003, ) = msg.sender.call.value(x002)(""); // At this point, the caller's code is executed, and can call x005 again
        require(x003);
        x004[msg.sender] = 0;
    }
}
