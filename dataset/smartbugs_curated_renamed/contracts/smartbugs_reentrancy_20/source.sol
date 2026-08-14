/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 29
 */

pragma solidity ^0.4.25;

contract x010
{
    function x013(uint x020)
    public
    payable
    {
        var x022 = x001[msg.sender];
        x022.balance += msg.value;
        x022.x024 = x020>now?x020:now;
        x009.x002(msg.sender,msg.value,"x013");
    }

    function x003(uint x018)
    public
    payable
    {
        var x022 = x001[msg.sender];
        if( x022.balance>=x012 && x022.balance>=x018 && now>x022.x024)
        {
            // <yes> <report> REENTRANCY
            if(msg.sender.call.value(x018)())
            {
                x022.balance-=x018;
                x009.x002(msg.sender,x018,"x003");
            }
        }
    }

    function() 
    public 
    payable
    {
        x013(0);
    }

    struct x006   
    {
        uint x024;
        uint balance;
    }

    mapping (address => x006) public x001;

    x008 x009;

    uint public x012 = 1 ether;    

    function x010(address x023) public{
        x009 = x008(x023);
    }
}


contract x008 
{
    struct x011
    {
        address x014;
        string  x004;
        uint x016;
        uint  x015;
    }

    x011[] public x005;

    x011 x007;

    function x002(address x017,uint x021,string x019)
    public
    {
        x007.x014 = x017;
        x007.x015 = now;
        x007.x016 = x021;
        x007.x004 = x019;
        x005.push(x007);
    }
}