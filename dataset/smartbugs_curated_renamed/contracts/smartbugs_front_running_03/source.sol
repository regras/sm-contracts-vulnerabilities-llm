/*
 * @source: https://github.com/ConsenSys/evm-analyzer-benchmark-suite
 * @author: Suhabe Bugrara
 * @vulnerable_at_lines: 23,31
 */

pragma solidity ^0.4.16;

contract x001 {
    address public x004;
    bool public x003;
    uint public x005;

    function x001() public {
        x004 = msg.sender;
    }

    function x006() public payable {
        require (!x003);

        require(msg.sender == x004);
        // <yes> <report> FRONT_RUNNING
        x004.transfer(x005);
        x005 = msg.value;
    }

    function x002(uint256 x007) {
        require (!x003);
        require(x007 < 10);
        // <yes> <report> FRONT_RUNNING
        msg.sender.transfer(x005);
        x003 = true;
    }
}
