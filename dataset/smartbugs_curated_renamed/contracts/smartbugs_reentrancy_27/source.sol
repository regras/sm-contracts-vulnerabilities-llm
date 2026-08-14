/*
 * @source: https://github.com/ConsenSys/evm-analyzer-benchmark-suite
 * @author: Suhabe Bugrara
 * @vulnerable_at_lines: 18
 */

pragma solidity ^0.4.19;

contract x001 {
    mapping (address => uint) x003;
    uint balance;

    function x006() public {
        uint x005 = x003[msg.sender];
        if (x005 > 0) {
            balance -= x005;
            // <yes> <report> REENTRANCY
            bool x002 = msg.sender.call.value(x005)();
            require (x002);
            x003[msg.sender] = 0;
        }
    }

    function x004() public payable {
        x003[msg.sender] += msg.value;
        balance += msg.value;
    }
}
