






pragma solidity ^0.4.24;

contract x001 {

    address x003;

    function x001() public {
        x003 = msg.sender;
    }

    function x005(address x004, uint x002) public {
        
        require(tx.origin == x003);
        x004.transfer(x002);
    }

}
