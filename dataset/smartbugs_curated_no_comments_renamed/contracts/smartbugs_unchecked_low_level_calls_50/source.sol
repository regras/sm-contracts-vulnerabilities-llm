





 pragma solidity ^0.4.18;
 
 contract x001 {

     bool public x002 = false;
     address public x005;
     uint public x004;

     

     function x003() public {
         require(!x002);
         
         x005.send(x004);
         x002 = true;
     }

     function x006() public {
         require(x002);
         
         msg.sender.send(this.balance);
     }
 }
