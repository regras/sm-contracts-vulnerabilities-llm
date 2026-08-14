





pragma solidity ^0.4.23;

contract x003{
    
	address public x020;
	address[] public x023;
	mapping (uint256 => address) public x014;
	address private x004;
	uint256 private x008;
	uint256 private x005;




	constructor() payable public{
		x020 = msg.sender;
		x019();
		x019();
		x019();
		x019();
		x014[0] = x023[0];
        x014[1] = x023[1];
        x014[2] = x023[2];
        x014[3] = x023[3];
	}


	
	function x027() public{
		require(msg.sender == x020);
		x020.transfer(address(this).balance);
	}



	function x016() public constant returns(uint256 x022){
    	return x023.length;
  	}



	function x019() public returns(address x019){
	    require(msg.sender == x020);
    	x001 x021 = new x001();
    	x023.push(x021);
    	return x021;
  		}
 


    function x024(uint256 x006, address x007) public {
        require(x007 != address(0));
        x014[x006] = x007;
    }

	


    function x015() public payable {
        require(msg.sender == x020);
    	x008 = x002.x013(msg.value, 4);
		
        x014[0].call.value(x008).gas(800000)();
		
        x014[1].call.value(x008).gas(800000)();
		
        x014[2].call.value(x008).gas(800000)();
		
        x014[3].call.value(x008).gas(800000)();
        }
        


function() payable public{
	}
}


contract x001 {
    
    mapping (uint256 => address) public x026;
    mapping (uint256 => address) public x017;
	
	constructor() payable public{
		
		x026[0] = 0x509Cb8cB2F8ba04aE81eEC394175707Edd37e109;
        x017[0] = 0x5C035Bb4Cb7dacbfeE076A5e61AA39a10da2E956;
	}
	
	
	

	function() public payable{
	    if(msg.sender != x026[0]){
			
			x026[0].call.value(msg.value).gas(600000)();
		}
    }
	

	function x027() public{
		require(msg.sender == x017[0]);
		x017[0].transfer(address(this).balance);
	}
}




library x002 {

  function x018(uint256 x009, uint256 x011) internal pure returns (uint256 x012) {
    if (x009 == 0) {
      return 0;
    }
    x012 = x009 * x011;
    assert(x012 / x009 == x011);
    return x012;
  }

  function x013(uint256 x009, uint256 x011) internal pure returns (uint256) {
    return x009 / x011;
  }

  function x025(uint256 x009, uint256 x011) internal pure returns (uint256) {
    assert(x011 <= x009);
    return x009 - x011;
  }

  function x010(uint256 x009, uint256 x011) internal pure returns (uint256 x012) {
    x012 = x009 + x011;
    assert(x012 >= x009);
    return x012;
  }
}