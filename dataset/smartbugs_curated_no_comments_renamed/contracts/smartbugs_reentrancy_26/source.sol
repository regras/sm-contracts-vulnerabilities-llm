





pragma solidity ^0.4.24;

contract x001 {

    
    mapping (address => uint) private x006;

    function x005(address to, uint x002) {
        if (x006[msg.sender] >= x002) {
            x006[to] += x002;
            x006[msg.sender] -= x002;
        }
    }

    function x007() public {
        uint x003 = x006[msg.sender];
        
        (bool x004, ) = msg.sender.call.value(x003)(""); 
        require(x004);
        x006[msg.sender] = 0;
    }
}
