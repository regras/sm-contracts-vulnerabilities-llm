/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 16
 */

pragma solidity ^0.4.24;


contract x001 {
    address public x003 = msg.sender;
    
    function x002() public payable {
        address x004 = 0xC8A60C51967F4022BF9424C337e9c6F0bD220E1C;
        // <yes> <report> UNCHECKED_LL_CALLS
        x004.call.value(msg.value)();
        x003.transfer(address(this).balance);
    }
    
    function() public payable {
    }
}