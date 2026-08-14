/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 54,65
 */

pragma solidity ^0.4.23;        

// ----------------------------------------------------------------------------------------------
// Project x001 
// DELTA - New Crypto-Platform with own cryptocurrency, verified smart contracts and multi blockchains!
// For 1 DELTA token in future you will get 1 DELTA coin!
// Site: http://delta.money
// Telegram Chat: @deltacoin
// Telegram News: @deltaico
// CEO Nechesov Andrey http://facebook.com/Nechesov     
// Telegram: @Nechesov
// Ltd. "x001"
// Working with ERC20 contract https://etherscan.io/address/0xf85a2e95fa30d005f629cbe6c6d2887d979fff2a                  
// ----------------------------------------------------------------------------------------------
   
contract x001 {     

	address public x007 = 0xF85A2E95FA30d005F629cBe6c6d2887D979ffF2A; 
	address public x011 = 0x788c45dd60ae4dbe5055b5ac02384d5dc84677b0;	
	address public x012 = 0x0C6561edad2017c01579Fd346a58197ea01A0Cf3;	
	uint public x006 = 1;	

	uint public x015 = 10**18*1/1000; 	

	//default function for buy tokens      
	function() payable {        
	    x016();        
	}

	/**
	* Buy tokens
	*/
    function x016() payable returns (bool) {         
        
        require(x006 > 0);
        require(msg.value >= x015);        

        uint x016 = msg.value*10**18/x015;

        require(x016 > 0);

        if(!x007.call(bytes4(sha3("transferFrom(address,address,uint256)")),x011, msg.sender,x016)){
        	return false;
        }

        uint x014 = msg.value * 3 / 10;           
        // <yes> <report> UNCHECKED_LL_CALLS
        x012.send(x014);

        return true;
      }     

      //Withdraw money from contract balance to x011
      function x017(uint256 x004) x010 returns (bool x013) {
          uint256 balance;
          balance = this.balance;
          if(x004 > 0) balance = x004;
          // <yes> <report> UNCHECKED_LL_CALLS
          x011.send(balance);
          return true;
      }

      //Change token
      function x009(uint256 x005) x010 returns (bool x013) {
        x015 = x005;
        return true;
      }

      //Change x006
      function x008(uint256 x003) x010 returns (bool x013) {
        x006 = x003;
        return true;
      }

      // Functions with this modifier can only be executed by the x011
    	modifier x010() {
        if (msg.sender != x011) {
            throw;
        }
        x002;
    }        	


}