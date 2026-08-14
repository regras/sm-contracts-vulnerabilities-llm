





 pragma solidity ^0.4.25;

 contract x005 {
     uint[] private x006;
     address private x009;

     constructor() public {
         x006 = new uint[](0);
         x009 = msg.sender;
     }

     function () public payable {
     }

     function x003(uint x007) public {
         x006.push(x007);
     }

     function x002() public {
         
         require(0 <= x006.length); 
         x006.length--; 
     }

     function x004(uint x008, uint x007) public {
         require(x008 < x006.length);
         x006[x008] = x007; 
     }

     function x001() public {
         require(msg.sender == x009);
         selfdestruct(msg.sender);
     }
 }
