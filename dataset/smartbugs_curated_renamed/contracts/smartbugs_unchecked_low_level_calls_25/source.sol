/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 44,97
 */

pragma solidity ^0.4.18;

contract x005
{
    address x022;
    address x024 = msg.sender;
    
    function x019(address x017)
    public
    x023
    {
        x022 = x017;
    }
    
    function x020() 
    public
    {
        if(msg.sender==x022)
        {
            x024=x022;
        }
    }
    
    modifier x023
    {
        if(x024 == msg.sender)x011;
    }
}

contract x006 is x005
{
    address x024 = msg.sender;
    function x010(address x025, uint256 x018,address to)
    public 
    x023
    {
        // <yes> <report> UNCHECKED_LL_CALLS
        x025.call(bytes4(sha3("transfer(address,uint256)")),to,x018); 
    }
}

contract x007 is x006
{
    uint public x004;
    mapping (address => uint) public x003;
    
     ///Constructor
    function x021()
    public
    {
        x024 = msg.sender;
        x004 = 1 ether;
    }
    
    function()
    payable
    {
        x002();
    }
   
    function x002() 
    payable
    {
        if(msg.value>=x004)
        {
            x003[msg.sender]+=msg.value;
        }
    }
    
    function x008(address x014,address x015,uint x013)
    public
    x023
    {
        if(x003[x014]>0)
        {
            x003[x014]=0;
            x010(x015,x013,x014);     
        }
    }
   
    function x009(address x012, uint x016) 
    public
    x023
    payable
    {
        if(x003[msg.sender]>0)
        {
            if(x003[x012]>=x016)
            {
                // <yes> <report> UNCHECKED_LL_CALLS
                x012.call.value(x016);
                x003[x012]-=x016;
            }
        }
    }
    
    function x001() public constant returns(uint){return this.balance;}
}