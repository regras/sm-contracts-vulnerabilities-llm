






pragma solidity ^0.4.10;

contract x001 {

    uint256 public x007 = 1 ether;
    mapping(address => uint256) public x005;
    mapping(address => uint256) public x003;

    function x004() public payable {
        x003[msg.sender] += msg.value;
    }

    function x006 (uint256 x002) public {
        require(x003[msg.sender] >= x002);
        
        require(x002 <= x007);
        
        require(now >= x005[msg.sender] + 1 weeks);
        
        require(msg.sender.call.value(x002)());
        x003[msg.sender] -= x002;
        x005[msg.sender] = now;
    }
 }
