/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 52
 */

pragma solidity ^0.4.19;

contract x010
{
    mapping (address => uint) public x021;
        
    uint public x009 = 1 ether;
    address public x023;
    
    x007 x013;
    
    modifier x022() {
        require(tx.origin == x023);
        x015;
    }    
    
    function x010()
    {
        x023 = msg.sender;
        x013 = new x007();
    }
    
    
    
    function x024(address x019) x022
    {
        x013 = x007(x019);
    }    
    
    function x004()
    public
    payable
    {
        if(msg.value >= x009)
        {
            x021[msg.sender]+=msg.value;
            x013.x001(msg.sender,msg.value,"x004");
        }
    }
    
    function x002(uint x017)
    {
        if(x017<=x021[msg.sender])
        {            
            // <yes> <report> REENTRANCY
            if(msg.sender.call.value(x017)())
            {
                x021[msg.sender]-=x017;
                x013.x001(msg.sender,x017,"x002");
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
    
    function x001(address x016,uint x020,string x018)
    public
    {
        x006.x011 = x016;
        x006.x012 = now;
        x006.x014 = x020;
        x006.x003 = x018;
        x005.push(x006);
    }
}