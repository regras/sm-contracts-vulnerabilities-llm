/*
 * @source: https://github.com/seresistvanandras/EthBench/blob/master/Benchmark/Simple/reentrant.sol
 * @author: -
 * @vulnerable_at_lines: 21
 */

pragma solidity ^0.4.0;
contract x001{
    mapping (address => uint) x006;
    function x004(address x005) constant returns(uint) {  
		return x006[x005];
	}

	function x002() {  
		x006[msg.sender] += msg.value;
	}

	function x007() {  
		uint x003 = x006[msg.sender];
        // <yes> <report> REENTRANCY
		if (!(msg.sender.call.value(x003)())) { throw; }
		x006[msg.sender] = 0;
	}    
}