





pragma solidity ^0.4.24;

contract x009
{
    
    


     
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
    
   
    


    event x010(uint256 x014, address x020);
    event x011(uint256 x014, address x035);
    event x007(uint256 x014, address x029);
    event x005(uint256 x014, address x035, address x023);
    event x004(uint256 x019);
    event x003(uint256 x018);

    


    address private x051;
    uint256 x015;
    uint difficulty;
    uint private x039;
    address x034;
    mapping(address => uint256) x041;
    mapping(address => uint256) x050;
    bool x033;
    uint256 x045;

    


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


    


    function x008() 
    x030()
    public
    {
        x033 = true;
    }
    
    


    function x001(uint256 x014) 
    x030()
    public
    {
        x015 = x014;
        
        emit x003(x015);
    }
    
     


    function x002(uint256 x014) 
    x030()
    public
    {
        difficulty = x014;
        
        emit x004(difficulty);
    }
    
    
    function() public payable { }

    


    function x048()
    x027()
    x032() 
    payable
    public 
    {
        
        require(msg.value == x015);
        
        
        require(x050[msg.sender] == 0);

        
        x041[msg.sender] = block.number;
        x050[msg.sender] = msg.value;
        emit x010(msg.value, msg.sender);
    }
    
    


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
                
                x028(x015 / 2);
            }    
        }
        else
        {
            revert();
        }
    }

    


    function x021()
    x027()
    public 
    payable
    {
        x022(msg.value);
    }

    


    function x036(address x053) 
    internal 
    {
        uint256 x025 = address(this).balance / 2;
        
        x053.x046(x025);
        emit x011(x025, x053);
    }

    


    function x022(uint256 x014) 
    internal 
    {
        
        x051.call.value(x014)(bytes4(keccak256("x021()")));
        x045 += x014;
        emit x005(x014, x051, msg.sender);
    }

    


    function x028(uint256 x014) 
    internal 
    {
        
        x051.call.value(x014)(bytes4(keccak256("x021()")));
        x045 += x014;
        emit x007(x014, msg.sender);
    }
    

    


    function x024() 
    public 
    view 
    returns (uint256)
    {
        return address(this).balance;
    }
    
    
    


    function x019() 
    public 
    view 
    returns (uint256)
    {
        return difficulty;
    }
    
    
    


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

    


    function x054() 
    public 
    view 
    returns (uint256)
    {
        return address(this).balance / 2;
    }

    


    function x047(address x042, address x043, uint x044) 
    public 
    x030() 
    returns (bool x040) 
    {
        return x006(x042).x046(x043, x044);
    }
}


contract x006 
{
    function x046(address to, uint256 x044) public returns (bool x040);
}