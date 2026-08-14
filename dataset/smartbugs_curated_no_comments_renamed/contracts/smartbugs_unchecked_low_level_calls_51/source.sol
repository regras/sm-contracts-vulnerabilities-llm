





pragma solidity ^0.4.0;
contract x001 {
    mapping (address => uint) x003;
    function x004() {  
		uint x002 = x003[msg.sender];
		x003[msg.sender] = 0;
        
		msg.sender.send(x002);
	}
}