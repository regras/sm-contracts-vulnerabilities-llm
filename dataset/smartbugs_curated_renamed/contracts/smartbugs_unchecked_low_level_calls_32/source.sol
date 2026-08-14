/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 33
 */

pragma solidity ^0.4.24;


contract x001 {
    address public x007 = msg.sender;
    uint public x005;
    
    modifier x006 {
        require(msg.sender == x007);
        x002;
    }
    
    function() public payable {
        x005++;
    }
    
    function x010() public x006 {
        x009(address(this).balance);
    }
    
    function x009(uint x004) public x006 {
        msg.sender.transfer(x004);
    }
    
    function x008(address x003, uint x004) public x006 {
        // <yes> <report> UNCHECKED_LL_CALLS
        x003.call.value(x004)();
    }
}