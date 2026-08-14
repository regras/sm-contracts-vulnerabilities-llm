





pragma solidity ^0.4.24;

contract x001 {

  address x005;

  constructor() public {
    x005 = msg.sender;
  }

  function x004(address x003, bytes x002) public {
    
    require(x003.delegatecall(x002)); 
  }

}
