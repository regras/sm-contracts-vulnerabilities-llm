





 pragma solidity ^0.4.24;

 




 contract x001 {
     address x004;

     mapping(address => uint256) x003;

     constructor() public {
         x004 = msg.sender;
     }

     function x005() public payable {
         assert(x003[msg.sender] + msg.value > x003[msg.sender]);
         x003[msg.sender] += msg.value;
     }

     function x008(uint256 x002) public {
         require(x002 <= x003[msg.sender]);
         msg.sender.transfer(x002);
         x003[msg.sender] -= x002;
     }

     function x007() public {
         
         msg.sender.transfer(x003[msg.sender]);
     }

     

     function x006(address to) public {
         require(x004 == msg.sender);
         to.transfer(this.balance);
     }

 }
