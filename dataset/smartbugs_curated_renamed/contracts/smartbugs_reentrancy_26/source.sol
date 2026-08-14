/*
 * @source: https://consensys.github.io/smart-contract-best-practices/known_attacks/
 * @author: consensys
 * @vulnerable_at_lines: 24
 */

pragma solidity ^0.4.24;

contract x001 {

    // INSECURE
    mapping (address => uint) private x006;

    function x005(address to, uint x002) {
        if (x006[msg.sender] >= x002) {
            x006[to] += x002;
            x006[msg.sender] -= x002;
        }
    }

    function x007() public {
        uint x003 = x006[msg.sender];
        // <yes> <report> REENTRANCY
        (bool x004, ) = msg.sender.call.value(x003)(""); // At this point, the caller's code is executed, and can call x005()
        require(x004);
        x006[msg.sender] = 0;
    }
}
