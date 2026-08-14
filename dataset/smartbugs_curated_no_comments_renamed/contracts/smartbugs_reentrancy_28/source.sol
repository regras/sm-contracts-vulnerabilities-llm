





pragma solidity ^0.5.0;

contract x001 {

    
    mapping (address => uint) private x004;

    function x005() public {
        uint x002 = x004[msg.sender];
        
        (bool x003, ) = msg.sender.call.value(x002)(""); 
        require(x003);
        x004[msg.sender] = 0;
    }
}
