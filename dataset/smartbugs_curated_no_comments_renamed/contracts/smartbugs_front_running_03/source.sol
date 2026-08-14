





pragma solidity ^0.4.16;

contract x001 {
    address public x004;
    bool public x003;
    uint public x005;

    function x001() public {
        x004 = msg.sender;
    }

    function x006() public payable {
        require (!x003);

        require(msg.sender == x004);
        
        x004.transfer(x005);
        x005 = msg.value;
    }

    function x002(uint256 x007) {
        require (!x003);
        require(x007 < 10);
        
        msg.sender.transfer(x005);
        x003 = true;
    }
}
