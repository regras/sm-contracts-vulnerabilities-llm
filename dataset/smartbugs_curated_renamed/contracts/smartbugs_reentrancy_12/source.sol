/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 44
 */

pragma solidity ^0.4.19;

contract x005
{
    mapping (address => uint) public x020;
    
    uint public x010 = 1 ether;
    
    x008 x013;
    
    uint x021;
    
    function x005(address x018)
    public 
    {
        x013 = x008(x018);
    }
    
    function x004()
    public
    payable
    {
        if(msg.value > x010)
        {
            x020[msg.sender]+=msg.value;
            x013.x001(msg.sender,msg.value,"x004");
            x021 = block.number;
        }
    }
    
    function x002(uint x016)
    public
    payable
    {
        if(x016<=x020[msg.sender]&&block.number>x021)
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

contract x008 
{
   
    struct x009
    {
        address x011;
        string  x003;
        uint x014;
        uint  x012;
    }
    
    x009[] public x006;
    
    x009 x007;
    
    function x001(address x015,uint x019,string x017)
    public
    {
        x007.x011 = x015;
        x007.x012 = now;
        x007.x014 = x019;
        x007.x003 = x017;
        x006.push(x007);
    }
}