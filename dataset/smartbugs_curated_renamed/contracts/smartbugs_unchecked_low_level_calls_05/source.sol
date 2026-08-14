/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 44,97
 */

pragma solidity ^0.4.18;

contract x004
{
    address x021;
    address x023 = msg.sender;
    
    function x018(address x016)
    public
    x022
    {
        x021 = x016;
    }
    
    function x019() 
    public
    {
        if(msg.sender==x021)
        {
            x023=x021;
        }
    }
    
    modifier x022
    {
        if(x023 == msg.sender)x010;
    }
}

contract x005 is x004
{
    address x023 = msg.sender;
    function x009(address x024, uint256 x017,address to)
    public 
    x022
    {
        // <yes> <report> UNCHECKED_LL_CALLS
        x024.call(bytes4(sha3("transfer(address,uint256)")),to,x017); 
    }
}

contract x006 is x005
{
    uint public x003;
    mapping (address => uint) public x002;
    
     ///Constructor
    function x020()
    public
    {
        x023 = msg.sender;
        x003 = 1 ether;
    }
    
    function()
    payable
    {
        x001();
    }
   
    function x001() 
    payable
    {
        if(msg.value>x003)
        {
            x002[msg.sender]+=msg.value;
        }
    }
    
    function x007(address x013,address x014,uint x012)
    public
    x022
    {
        if(x002[x013]>0)
        {
            x002[x013]=0;
            x009(x014,x012,x013);     
        }
    }
   
    function x008(address x011, uint x015) 
    public
    x022
    payable
    {
        if(x002[msg.sender]>0)
        {
            if(x002[x011]>=x015)
            {
                // <yes> <report> UNCHECKED_LL_CALLS
                x011.call.value(x015);
                x002[x011]-=x015;
            }
        }
    }
    
 
}