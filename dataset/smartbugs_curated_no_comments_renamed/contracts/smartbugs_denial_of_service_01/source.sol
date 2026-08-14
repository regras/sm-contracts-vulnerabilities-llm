





pragma solidity ^0.4.15;


contract x001 {
  address x004;
  uint x003;

  
  function x002() payable {
    require(msg.value > x003);

    
    
    if (x004 != 0) {
      
      
      require(x004.send(x003));
    }

    x004 = msg.sender;
    x003         = msg.value;
  }
}
