/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 40
 */

pragma solidity ^0.4.19;

contract x010
{
    mapping (address => uint) public x020;
    
    uint public x009 = 1 ether;
    
    x007 x013;
    
    function x010(address x018)
    {
        x013 = x007(x018);
    }
    
    function x004()
    public
    payable
    {
        if(msg.value > x009)
        {
            x020[msg.sender]+=msg.value;
            x013.x001(msg.sender,msg.value,"x004");
        }
    }
    
    function x002(uint x016)
    public
    payable
    {
        if(x016<=x020[msg.sender])
        {
            // <yes> <report> REENTRANCY
            if(msg.sender.call.value(x016)())
            {
                x020[msg.sender]-=x016;
                x013.x001(msg.sender,x016,"x002");
            }
        }
    }
    
    function() public payable{}    
    
}

contract x007 
{
   
    struct x008
    {
        address x011;
        string  x003;
        uint x014;
        uint  x012;
    }
    
    x008[] public x005;
    
    x008 x006;
    
    function x001(address x015,uint x019,string x017)
    public
    {
        x006.x011 = x015;
        x006.x012 = now;
        x006.x014 = x019;
        x006.x003 = x017;
        x005.push(x006);
    }
}