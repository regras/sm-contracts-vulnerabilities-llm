/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 33
 */

pragma solidity ^0.4.24;


contract x001 {
    address public x008 = msg.sender;
    uint public x006;
    
    modifier x007 {
        require(msg.sender == x008);
        x002;
    }
    
    function() public payable {
        x006++;
    }
    
    function x011() public x007 {
        x010(address(this).balance);
    }
    
    function x010(uint x005) public x007 {
        msg.sender.transfer(x005);
    }
    
    function x009(address x004, uint x005, bytes x003) public x007 {
        // <yes> <report> UNCHECKED_LL_CALLS
        x004.call.value(x005)(x003);
    }
}