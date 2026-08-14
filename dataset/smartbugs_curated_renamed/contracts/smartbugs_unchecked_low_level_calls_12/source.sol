/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 21
 */

pragma solidity ^0.4.13;

contract x001 {

	function x006() returns (bool) {	
		address x004;
		x004 = 0x96a65609a7b84e8842732deb08f56c3e21ac6f8a;
		address x002;		
		address x003;
		uint256 x005;
		x005 = 1;
		
		x003 = 0xaa27f8c1160886aacba64b2319d8d5469ef2af79;	
		// <yes> <report> UNCHECKED_LL_CALLS	
		x004.call("register", "CentraToken");
		if(!x004.call(bytes4(keccak256("x006(address,uint256)")),x003,x005)) return false;

		return true;
	}

}