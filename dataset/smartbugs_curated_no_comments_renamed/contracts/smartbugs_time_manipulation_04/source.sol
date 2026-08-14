





pragma solidity ^0.4.25;

contract x001 {
    uint public x002; 

    constructor() public payable {} 

    
    function () public payable {
        require(msg.value == 10 ether); 
        
        require(now != x002); 
        
        x002 = now;
        if(now % 15 == 0) { 
            msg.sender.transfer(this.balance);
        }
    }
}
