





pragma solidity ^0.4.23;        













   
contract x001 {     

	address public x007 = 0xF85A2E95FA30d005F629cBe6c6d2887D979ffF2A; 
	address public x011 = 0x788c45dd60ae4dbe5055b5ac02384d5dc84677b0;	
	address public x012 = 0x0C6561edad2017c01579Fd346a58197ea01A0Cf3;	
	uint public x006 = 1;	

	uint public x015 = 10**18*1/1000; 	

	
	function() payable {        
	    x016();        
	}

	


    function x016() payable returns (bool) {         
        
        require(x006 > 0);
        require(msg.value >= x015);        

        uint x016 = msg.value*10**18/x015;

        require(x016 > 0);

        if(!x007.call(bytes4(sha3("transferFrom(address,address,uint256)")),x011, msg.sender,x016)){
        	return false;
        }

        uint x014 = msg.value * 3 / 10;           
        
        x012.send(x014);

        return true;
      }     

      
      function x017(uint256 x004) x010 returns (bool x013) {
          uint256 balance;
          balance = this.balance;
          if(x004 > 0) balance = x004;
          
          x011.send(balance);
          return true;
      }

      
      function x009(uint256 x005) x010 returns (bool x013) {
        x015 = x005;
        return true;
      }

      
      function x008(uint256 x003) x010 returns (bool x013) {
        x006 = x003;
        return true;
      }

      
    	modifier x010() {
        if (msg.sender != x011) {
            throw;
        }
        x002;
    }        	


}