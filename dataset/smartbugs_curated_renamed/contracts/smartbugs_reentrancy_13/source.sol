/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 63
 */

pragma solidity ^0.4.19;

contract x013  
{
    struct x006   
    {
        uint x028;
        uint balance;
    }
    
    mapping (address => x006) public x001;
    
    uint public x012;
    
    x010 x009;
    
    bool x027;
    
    function x017(uint x025)
    public
    {
        if(x027)throw;
        x012 = x025;
    }
    
    function x016(address x024)
    public
    {
        if(x027)throw;
        x009 = x010(x024);
    }
    
    function x007()
    public
    {
        x027 = true;
    }
    
    function x014(uint x023)
    public
    payable
    {
        var x026 = x001[msg.sender];
        x026.balance += msg.value;
        if(now+x023>x026.x028)x026.x028=now+x023;
        x009.x002(msg.sender,msg.value,"x014");
    }
    
    function x003(uint x021)
    public
    payable
    {
        var x026 = x001[msg.sender];
        if( x026.balance>=x012 && x026.balance>=x021 && now>x026.x028)
        {
            // <yes> <report> REENTRANCY
            if(msg.sender.call.value(x021)())
            {
                x026.balance-=x021;
                x009.x002(msg.sender,x021,"x003");
            }
        }
    }
    
    function() 
    public 
    payable
    {
        x014(0);
    }
    
}


contract x010
{
    struct x011
    {
        address x015;
        string  x004;
        uint x019;
        uint  x018;
    }
    
    x011[] public x005;
    
    x011 x008;
    
    function x002(address x020,uint x025,string x022)
    public
    {
        x008.x015 = x020;
        x008.x018 = now;
        x008.x019 = x025;
        x008.x004 = x022;
        x005.push(x008);
    }
}