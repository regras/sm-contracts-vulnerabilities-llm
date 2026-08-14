/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 439,465
 */

//DAO Polska Token deployment
pragma solidity ^0.4.11;
interface x111 { function x085(address x026, uint256 x033, address x032, bytes x025) public; }


// title Migration Agent interface
contract x014 {
    function x065(address x026, uint256 x033);
}

contract x010 {
  uint public x113;
  function x043(address x120) constant returns (uint);
  function x036(address x082, address x103) constant returns (uint);

  function x114(address to, uint value) returns (bool x078);
  function x115(address from, address to, uint value) returns (bool x078);
  function x039(address x103, uint value) returns (bool x078);
  event x022(address indexed from, address indexed to, uint value);
  event x001(address indexed x082, address indexed x103, uint value);
}



/**
 * Math operations with safety checks
 */
contract x018 {
  function x094(uint x034, uint x042) internal returns (uint) {
    uint x049 = x034 * x042;
    assert(x034 == 0 || x049 / x034 == x042);
    return x049;
  }

  function x093(uint x034, uint x042) internal returns (uint) {
    assert(x042 > 0);
    uint x049 = x034 / x042;
    assert(x034 == x042 * x049 + x034 % x042);
    return x049;
  }

  function x095(uint x034, uint x042) internal returns (uint) {
    assert(x042 <= x034);
    return x034 - x042;
  }

  function x092(uint x034, uint x042) internal returns (uint) {
    uint x049 = x034 + x042;
    assert(x049>=x034 && x049>=x042);
    return x049;
  }

  function x063(uint64 x034, uint64 x042) internal constant returns (uint64) {
    return x034 >= x042 ? x034 : x042;
  }

  function x070(uint64 x034, uint64 x042) internal constant returns (uint64) {
    return x034 < x042 ? x034 : x042;
  }

  function x062(uint256 x034, uint256 x042) internal constant returns (uint256) {
    return x034 >= x042 ? x034 : x042;
  }

  function x069(uint256 x034, uint256 x042) internal constant returns (uint256) {
    return x034 < x042 ? x034 : x042;
  }

  function assert(bool x041) internal {
    if (!x041) {
      throw;
    }
  }
}



/**
 * Standard x010 token with Short Hand Attack and x039() race condition mitigation.
 *
 * Based on code by FirstBlood:
 * https://github.com/Firstbloodio/token/blob/master/smart_contract/FirstBloodToken.sol
 */
contract x019 is x010, x018 {

  /* Token supply got increased and x034 new x082 received these tokens */
  event x015(address x087, uint x038);

  /* Actual x044 of token holders */
  mapping(address => uint) x044;
  // what exaclt ether was sent
  mapping(address => uint) x045;
  /* x039() allowances */
  mapping (address => mapping (address => uint)) x037;

  /* Interface declaration */
  function x061() public constant returns (bool x119) {
    return true;
  }

  function x114(address x031, uint x033) returns (bool x104) {
    x044[msg.sender] = x095(x044[msg.sender], x033);
    x044[x031] = x092(x044[x031], x033);
    x022(msg.sender, x031, x033);
    return true;
  }

  function x115(address x026, address x031, uint x033) returns (bool x104) {
    uint x024 = x037[x026][msg.sender];

    x044[x031] = x092(x044[x031], x033);
    x044[x026] = x095(x044[x026], x033);
    x037[x026][msg.sender] = x095(x024, x033);
    x022(x026, x031, x033);
    return true;
  }

  function x043(address x028) constant returns (uint balance) {
    return x044[x028];
  }

  function x039(address x029, uint x033) returns (bool x104) {

    // To change the x039 x038 you first have to reduce the addresses`
    //  x036 to zero by calling `x039(x029, 0)` if it is not
    //  already 0 to mitigate the race condition described here:
    //  https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
    if ((x033 != 0) && (x037[msg.sender][x029] != 0)) throw;

    x037[msg.sender][x029] = x033;
    x001(msg.sender, x029, x033);
    return true;
  }

  function x036(address x028, address x029) constant returns (uint x091) {
    return x037[x028][x029];
  }

  
  
}


//  x054
contract x054{

    string public x071 = "DAO POLSKA TOKEN version 1";
    string public x108 = "DPL";
    uint8 public constant x055 = 18;  // 18 decimal places, the same as ETC/ETH/HEE.

    // Receives 
    address public x082;
    address public x068;	
    // The current total token supply.

    uint256 public x081 =1.0 ether;
    uint256 public x106      = 10000.0 ether;
	//x113   
   uint256 public  x113      = 0.0 ether;
	//chains:
	address public x003 = 0x0;
	address public x004 = 0x0;
	address public x005 = 0x0;
	address public x006 = 0x0;

	address public x067=0x8585D5A25b1FA2A0E6c3BcfC098195bac9789BE2;
    uint256 public x112;


    event x013(address indexed x026, address indexed x031, uint256 x033);
    event x017(address indexed x026, uint256 x033);

	
	struct x097{
		x019 x052;
		uint x038;
		address x088;
	}
	mapping(uint => x097) x116;
	uint x077=0;
	
  mapping (address => uint256) x044;
mapping (address => uint256) x045;
  mapping (address => mapping (address => uint256)) x037;

	event x023(string x072, string x074);	
 
    event x022(address indexed x026, address indexed x031, uint256 x033);
	event x086(address indexed x026,uint256 x033);
  event x001(address indexed x028, address indexed x029, uint256 x033);

      // This notifies clients about the x038 burnt
    event x002(address indexed from, uint256 value);
  //tokenCreationCap
  bool public x107 = false;
  bool public x080 = false;
   
  function x054() {
x082=msg.sender;
x068=msg.sender;
}

function  x100(uint256 x105) public {
    	   if (msg.sender != x082) {
      throw;
    }
		    	   if (x107 != false) {
      throw;
    }
	x107 = true;
  
	x106 = x105 ** uint256(x055);
//x044[x082]=x106;
  } 
function x102(uint256 x105) public {
    	   if (msg.sender != x082) {
      throw;
    }
	    	   if (x107 != false) {
      throw;
    }

	x080 = true;
	x081 = x105 ** uint256(x055);
	
  } 
    /**
     * Set x036 for other address and notify
     *
     * Allows `x029` to spend no more than `x033` tokens on your behalf, and then ping the contract about it
     *
     * @param x029 The address authorized to spend
     * @param x033 the max x038 they can spend
     * @param x025 some extra information to send to the approved contract
     */
    function x040(address x029, uint256 x033, bytes x025)
        public
        returns (bool x104) {
        x111 x103 = x111(x029);
        if (x039(x029, x033)) {
            x103.x085(msg.sender, x033, this, x025);
            return true;
        }
    }

    /**
     * Destroy tokens
     *
     * Remove `x033` tokens from the system irreversibly
     *
     * @param x033 the x038 of money to x047
     */
    function x047(uint256 x033) public returns (bool x104) {
        require(x044[msg.sender] >= x033);   // Check if the sender has enough
        x044[msg.sender] -= x033;            // Subtract from the sender
        x113 -= x033;                      // Updates x113
        x002(msg.sender, x033);
        return true;
    }

    /**
     * Destroy tokens from other account
     *
     * Remove `x033` tokens from the system irreversibly on behalf of `x026`.
     *
     * @param x026 the address of the sender
     * @param x033 the x038 of money to x047
     */
    function x048(address x026, uint256 x033) public returns (bool x104) {
        require(x044[x026] >= x033);                // Check if the targeted balance is enough
        require(x033 <= x037[x026][msg.sender]);    // Check x036
        x044[x026] -= x033;                         // Subtract from the targeted balance
        x037[x026][msg.sender] -= x033;             // Subtract from the sender's x036
        x113 -= x033;                              // Update x113
        x002(x026, x033);
        return true;
    }
  
  function x114(address x031, uint256 x033) returns (bool x104) {
    //Default assumes x113 can'x109 be over max (2^256 - 1).
    //If your token leaves out x113 and can issue more tokens as time goes on, you need to check if it doesn'x109 wrap.
    //Replace the if with this one instead.
    if (x044[msg.sender] >= x033 && x044[x031] + x033 > x044[x031]) {
    //if (x044[msg.sender] >= x033 && x033 > 0) {
      x044[msg.sender] -= x033;
      x044[x031] += x033;
      x022(msg.sender, x031, x033);
      return true;
    } else { return false; }
  }

  function x115(address x026, address x031, uint256 x033) returns (bool x104) {
    //same as above. Replace this line with the following if you want to protect against wrapping uints.
    if (x044[x026] >= x033 && x037[x026][msg.sender] >= x033 && x044[x031] + x033 > x044[x031]) {
    //if (x044[x026] >= x033 && x037[x026][msg.sender] >= x033 && x033 > 0) {
      x044[x031] += x033;
      x044[x026] -= x033;
      x037[x026][msg.sender] -= x033;
      x022(x026, x031, x033);
      return true;
    } else { return false; }
  }

  function x043(address x028) constant returns (uint256 balance) {
    return x044[x028];
  }

  function x039(address x029, uint256 x033) returns (bool x104) {
    x037[msg.sender][x029] = x033;
    x001(msg.sender, x029, x033);
    return true;
  }

  function x036(address x028, address x029) constant returns (uint256 x091) {
    return x037[x028][x029];
  }


	
	    function () payable  public {
		 if(x057){ 
        x086(msg.sender, msg.value);
		x044[msg.sender]=x044[msg.sender]+msg.value;
		} else throw;
		
    }
   



	
  function x101(string x027, string x030) {
    
	   if (msg.sender != x082) {
      throw;
    }
	x071 = x027;
    x108 = x030;

    x023(x071, x108);
  }

function x099(address x050, int x051) {
    
	   if (msg.sender != x082) {
      throw;
    }
	if(x051==1){x003=x050;}
	if(x051==2){x004=x050;}
	if(x051==3){x005=x050;}
	if(x051==4){x006=x050;}		
  } 

  function x009() external returns(string x121) {
	return 'Regulations of preICO and ICO are present at website  DAO Polska Token.network and by using this smartcontract and blockchains you commit that you accept and will follow those rules';
}
// if accidentally other token was donated to Project Dev


	function x096(address x020, address x087, uint x038){
		if (msg.sender != x082) {
		throw;
		}
		x097 x109 = x116[x077];
		x109.x052 = x019(x020);
		x109.x038 = x038;
		x109.x088 = x087;
		x109.x052.x114(x087, x038);
		x077++;
	}

     // Crowdfunding:
uint public x110=1000;
uint public x046=1000;
uint public x007=1761;
   uint256 public constant x079 = 36000;
uint256 public x058 = 5433616;
bool public x057 = true;
bool public x090 = false;
bool public x066= false;
        function x053(address x060) payable {

        if (!x057) throw;

        // Do not allow creating 0 or more than the cap tokens.
        if (msg.value == 0) throw;
		// check the maximum token creation cap
        if (msg.value > (x106 - x113) / x007)
          throw;
		
		//bonus structure
// in early stage there is about 100% more details in ico regulations on website
// price and converstion rate in tabled to PLN not ether, and is updated daily



	 var x076 = msg.value;

        var x075 = msg.value * x007;
        x113 += x075;

        // Assign new tokens to the sender
        x044[x060] += x075;
        x045[x060] += x076;
        // Log token creation event
        x022(0, x060, x075);
		
		// Create additional Dao Tokens for the community and developers around 12%
        uint256 x083 = 12;
        uint256 x035 = 	x075 * x083 / (100);

        x113 += x035;

        x044[x068] += x035;
        x022(0, x068, x035);
	
	}
	function x098(uint x073){
	if(msg.sender == x082) {
	x046=x073;
	x007=x110+x046;
	}
	}

    function x012() external {
	if(x057==true) throw;
		 	if (!x082.send(this.balance)) throw;
    }
	
    function x016(uint x021) external {
	      if (msg.sender != x082) throw;
        // <yes> <report> UNCHECKED_LL_CALLS
        x082.send(this.balance - x021);
	}
	function x118() external {
	      if (msg.sender != x082) throw;
	x090=!x090;
        }
		
			function x059() external {
	      if (msg.sender != x082) throw;
	x057=!x057;
        }
    function x117() external {
	      if (msg.sender != x068) throw;
	x066=!x066;
}

    // notice Finalize crowdfunding clossing x057 options
	
function x056() external {
        if (block.number <= x058+8*x079) throw;
        // Switch to Operational state. This is the only place this can happen.
        x057 = false;	
		x090=!x090;
        // x022 ETH to theDAO Polska Token network Storage address.
        if (msg.sender==x082)
        // <yes> <report> UNCHECKED_LL_CALLS
		x082.send(this.balance);
    }
    function x064(uint256 x033) external {
        // Abort if not in Operational Migration state.
        if (x066) throw;


        // Validate input value.
        if (x033 == 0) throw;
        if (x033 > x044[msg.sender]) throw;

        x044[msg.sender] -= x033;
        x113 -= x033;
        x112 += x033;
        x014(x067).x065(msg.sender, x033);
        x013(msg.sender, x067, x033);
    }
	
function x089() external {
        // Abort if not in Funding Failure state.
        if (x057) throw;
        if (!x090) throw;

        var x008 = x044[msg.sender];
        var x011 = x045[msg.sender];
        if (x011 == 0) throw;
        x045[msg.sender] = 0;
        x113 -= x008;
         
        x017(msg.sender, x011);
        msg.sender.x114(x011);
}

function x084() external returns(string x121) {
	return 'Regulations of preICO are present at website  daopolska.pl and by using this smartcontract you commit that you accept and will follow those rules';
}


}


//------------------------------------------------------