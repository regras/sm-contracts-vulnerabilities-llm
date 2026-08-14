/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 29
 */

 pragma solidity ^0.4.18;

contract x002
{
    address public x003 = msg.sender;
   
    function() public payable{}
   
    function x006()
    payable
    public
    {
        require(msg.sender == x003);
        x003.transfer(this.balance);
    }
    
    function x001(address x004,bytes data)
    payable
    public
    {
        require(msg.sender == x003);
        // <yes> <report> UNCHECKED_LL_CALLS
        x004.call.value(msg.value)(data);
    }
    
    function x005(address x004)
    public
    payable
    {
        if(msg.value>=this.balance)
        {        
            x004.transfer(this.balance+msg.value);
        }
    }
}