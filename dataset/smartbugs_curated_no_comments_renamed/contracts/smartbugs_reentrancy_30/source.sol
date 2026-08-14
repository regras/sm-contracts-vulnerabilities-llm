





pragma solidity ^0.4.2;

contract x001 {
  mapping (address => uint) public x003;

  function x004(address to) payable {
    x003[to] += msg.value;
  }

  function x007(uint x002) {
    if (x003[msg.sender]>= x002) {
      
      bool x006 = msg.sender.call.value(x002)();
      x003[msg.sender]-=x002;
    }
  }

  function x005(address to) returns (uint){
    return x003[to];
  }
}
