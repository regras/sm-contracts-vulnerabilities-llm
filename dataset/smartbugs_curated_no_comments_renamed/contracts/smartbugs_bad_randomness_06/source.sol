





pragma solidity ^0.4.24;



contract x001 {

    struct x004{
      uint block;
      bytes32 x004;
    }

    mapping(address => x004) x005;

    constructor() public payable {
        require(msg.value == 1 ether);
    }

    function x007(bytes32 x006) public payable {
        require(x005[msg.sender].block == 0);
        require(msg.value == 1 ether);

        x005[msg.sender].x004 = x006;
        x005[msg.sender].block  = block.number + 1;
    }

    function x008() public {
        require(block.number > x005[msg.sender].block);
        
        bytes32 x002 = x003(x005[msg.sender].block);

        x005[msg.sender].block = 0;
        if (x005[msg.sender].x004 == x002) {
            msg.sender.transfer(2 ether);
        }
    }
}
