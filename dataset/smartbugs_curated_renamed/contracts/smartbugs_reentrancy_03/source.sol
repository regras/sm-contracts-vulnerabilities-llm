
/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 55
 */

pragma solidity ^0.4.19;

contract x001
{
    mapping (address=>uint256) public x023;   
   
    uint public x012 = 1 ether;
    
    x010 x009 = x010(0x0486cF65A2F2F3A392CBEa398AFB7F5f0B72FF46);
    
    bool x024;
    
    function x015(uint x022)
    public
    {
        if(x024)revert();
        x012 = x022;
    }
    
    function x014(address x021)
    public
    {
        if(x024)revert();
        x009 = x010(x021);
    }
    
    function x007()
    public
    {
        x024 = true;
    }
    
    function x005()
    public
    payable
    {
        x023[msg.sender]+= msg.value;
        x009.x002(msg.sender,msg.value,"Put");
    }
    
    function x003(uint x019)
    public
    payable
    {
        if(x023[msg.sender]>=x012 && x023[msg.sender]>=x019)
        {
            // <yes> <report> REENTRANCY
            if(msg.sender.call.value(x019)())
            {
                x023[msg.sender]-=x019;
                x009.x002(msg.sender,x019,"x003");
            }
        }
    }
    
    function() 
    public 
    payable
    {
        x005();
    }
    
}



contract x010
{
    struct x011
    {
        address x013;
        string  x004;
        uint x017;
        uint  x016;
    }
    
    x011[] public x006;
    
    x011 x008;
    
    function x002(address x018,uint x022,string x020)
    public
    {
        x008.x013 = x018;
        x008.x016 = now;
        x008.x017 = x022;
        x008.x004 = x020;
        x006.push(x008);
    }
}