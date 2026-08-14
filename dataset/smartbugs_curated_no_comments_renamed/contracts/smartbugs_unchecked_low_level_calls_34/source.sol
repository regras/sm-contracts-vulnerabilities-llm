





pragma solidity ^0.4.23;








contract x002 {
    mapping(address => uint256) public x001;
    
    function () payable public {
        x001[msg.sender] += msg.value;
    }
    
    function x003() public {
        
        msg.sender.call.value(x001[msg.sender])();
        x001[msg.sender] = 0;
    }
}