/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 201,213
 */

pragma solidity ^0.4.24;

contract x009
{
    
    /**
     * Modifiers
     */
     
    modifier x030()
    {
        require(msg.sender == x034);
        x012;
    }
    
   modifier x027()
    {
        require(x033);
        x012;
    }

    modifier x032()
    {
          require (msg.sender == tx.origin);
        x012;
    }

    modifier  x031()
    { 
        require (x050[msg.sender] > 0); 
        x012; 
    }
    
   
    /**
     * Events
     */
    event x010(uint256 x014, address x020);
    event x011(uint256 x014, address x035);
    event x007(uint256 x014, address x029);
    event x005(uint256 x014, address x035, address x023);
    event x004(uint256 x019);
    event x003(uint256 x018);

    /**
     * Global Variables
     */
    address private x051;
    uint256 x015;
    uint difficulty;
    uint private x039;
    address x034;
    mapping(address => uint256) x041;
    mapping(address => uint256) x050;
    bool x033;
    uint256 x045;

    /**
     * Constructor
     */
    constructor(address x052, uint256 x049) 
    x032()
    public 
    {
        x033 = false;
        x034 = msg.sender;
        x051 = x052;
        x045 = 0;
        x015 = x049;
        
    }


    /**
     * Let the public x037
     */
    function x008() 
    x030()
    public
    {
        x033 = true;
    }
    
    /**
     * Adjust the bet amounts
     */
    function x001(uint256 x014) 
    x030()
    public
    {
        x015 = x014;
        
        emit x003(x015);
    }
    
     /**
     * Adjust the difficulty
     */
    function x002(uint256 x014) 
    x030()
    public
    {
        difficulty = x014;
        
        emit x004(difficulty);
    }
    
    
    function() public payable { }

    /**
     * x010 your bet
     */
    function x048()
    x027()
    x032() 
    payable
    public 
    {
        //You have to send exactly 0.01 ETH.
        require(msg.value == x015);
        
        //You cannot x048 multiple times
        require(x050[msg.sender] == 0);

        //log the x048 and timestamp(block number)
        x041[msg.sender] = block.number;
        x050[msg.sender] = msg.value;
        emit x010(msg.value, msg.sender);
    }
    
    /**
     * method to determine winners and losers
     */
    function x037()
    x027()
    x032()
    x031()
    public
    {
        uint256 x016 = x041[msg.sender];
        if(x016 < block.number)
        {
            x041[msg.sender] = 0;
            x050[msg.sender] = 0;
    
            uint256 x055 = uint256(keccak256(x013.encodePacked(x017(x016),  msg.sender)))%difficulty +1;
    
            if(x055 == difficulty / 2)
            {
                x036(msg.sender);
            }
            else 
            {
                //x038 loses
                x028(x015 / 2);
            }    
        }
        else
        {
            revert();
        }
    }

    /**
     * For those that just want to x021 to the x051
     */
    function x021()
    x027()
    public 
    payable
    {
        x022(msg.value);
    }

    /**
     * Payout ETH to x053
     */
    function x036(address x053) 
    internal 
    {
        uint256 x025 = address(this).balance / 2;
        
        x053.x046(x025);
        emit x011(x025, x053);
    }

    /**
     * Payout ETH to x051
     */
    function x022(uint256 x014) 
    internal 
    {
        // <yes> <report> UNCHECKED_LL_CALLS
        x051.call.value(x014)(bytes4(keccak256("x021()")));
        x045 += x014;
        emit x005(x014, x051, msg.sender);
    }

    /**
     * Payout ETH to x051 when x038 loses
     */
    function x028(uint256 x014) 
    internal 
    {
        // <yes> <report> UNCHECKED_LL_CALLS
        x051.call.value(x014)(bytes4(keccak256("x021()")));
        x045 += x014;
        emit x007(x014, msg.sender);
    }
    

    /**
     * ETH balance of contract
     */
    function x024() 
    public 
    view 
    returns (uint256)
    {
        return address(this).balance;
    }
    
    
    /**
     * current difficulty of the game
     */
    function x019() 
    public 
    view 
    returns (uint256)
    {
        return difficulty;
    }
    
    
    /**
     * current bet x014 for the game
     */
    function x018() 
    public 
    view 
    returns (uint256)
    {
        return x015;
    }
    
    function x026(address x038)
    public 
    view 
    returns (bool)
    {
        if(x050[x038] > 0)
        {
            return true;
        }
        else
        {
            return false;
        }
        
    }

    /**
     * For the UI to properly display the x053's pot
     */
    function x054() 
    public 
    view 
    returns (uint256)
    {
        return address(this).balance / 2;
    }

    /**
     * A trap door for when someone sends x044 other than the intended ones so the overseers can decide where to send them.
     */
    function x047(address x042, address x043, uint x044) 
    public 
    x030() 
    returns (bool x040) 
    {
        return x006(x042).x046(x043, x044);
    }
}

//Define x006.x046, so PoCWHALE can x046 x044 accidently sent to it.
contract x006 
{
    function x046(address to, uint256 x044) public returns (bool x040);
}