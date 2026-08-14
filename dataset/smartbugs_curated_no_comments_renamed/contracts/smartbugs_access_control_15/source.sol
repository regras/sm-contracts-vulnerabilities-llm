





 pragma solidity ^0.4.15;

 contract x001{
     address private x006;

     modifier x005 {
         require(msg.sender==x006);
         x002;
     }

     function x001()
         public
     {
         x006 = msg.sender;
     }

     
     
     function x004(address x003)
         public
     {
        x006 = x003;
     }

    







 }
