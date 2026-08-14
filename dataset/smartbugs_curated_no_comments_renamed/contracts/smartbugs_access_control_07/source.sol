





pragma solidity ^0.4.23;




contract x001 {
  address public x009;
  mapping (address => address) public x008; 

  



  constructor() public {
    x009 = msg.sender;
    x008[x009] = x009;
  }

  


  modifier x007() {
    require(x008[msg.sender] != 0);
    x003;
  }

  



  
  function x006(address x004) external returns (bool) {
    require(x004 != 0);
    x008[x004] = msg.sender;
    return true;
  }

  


  function x005(address x004) x007 external returns (bool) {
    require(x008[x004] == msg.sender || (x008[x004] != 0 && msg.sender == x009));
    x008[x004] = 0;
    return true;
  }
}

contract x002 is x001 {

  function x010() x007 {
    msg.sender.transfer(this.balance);
  }

  function() payable {
  }

}
