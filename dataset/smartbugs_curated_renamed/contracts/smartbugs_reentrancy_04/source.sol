/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 54
 */

pragma solidity ^0.4.19;

contract x012
{
    mapping (address=>uint256) public x023;   
   
    uint public x011;
    
    x009 x008;
    
    bool x024;
    
    function x015(uint x022)
    public
    {
        require(!x024);
        x011 = x022;
    }
    
    function x014(address x021)
    public
    {
        require(!x024);
        x008 = x009(x021);
    }
    
    function x006()
    public
    {
        x024 = true;
    }
    
    function x004()
    public
    payable
    {
        x023[msg.sender]+= msg.value;
        x008.x001(msg.sender,msg.value,"Put");
    }
    
    function x002(uint x019)
    public
    payable
    {
        if(x023[msg.sender]>=x011 && x023[msg.sender]>=x019)
        {
            // <yes> <report> REENTRANCY
            if(msg.sender.call.value(x019)())
            {
                x023[msg.sender]-=x019;
                x008.x001(msg.sender,x019,"x002");
            }
        }
    }
    
    function() 
    public 
    payable
    {
        x004();
    }
    
}



contract x009
{
    struct x010
    {
        address x013;
        string  x003;
        uint x017;
        uint  x016;
    }
    
    x010[] public x005;
    
    x010 x007;
    
    function x001(address x018,uint x022,string x020)
    public
    {
        x007.x013 = x018;
        x007.x016 = now;
        x007.x017 = x022;
        x007.x003 = x020;
        x005.push(x007);
    }
}