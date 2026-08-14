






 
  pragma solidity ^0.4.0;
  
 contract x003 {
     event x002(uint x004, uint x006, bool x012);

     struct x001 {
         uint x004;
         uint x006;
         bool x012;
     }

     address private x011;
     x001[] private x005;

     
     function x003() {
         x011 = msg.sender;
     }

     
     function() {
         throw;
     }

     
     function x010() {
         
         
         
         bool x012 = (block.number % 2) == 0;

         
         
         x005.push(x001(msg.value, block.number, x012));

         
         if(x012) {
             if(!msg.sender.send(msg.value)) {
                 
                 throw;
             }
         }
     }

     
     function x008() {
         if(msg.sender != x011) { throw; }

         for (uint x009 = 0; x009 < x005.length; x009++) {
             x002(x005[x009].x004, x005[x009].x006, x005[x009].x012);
         }
     }

     
     function x007() {
         if(msg.sender != x011) { throw; }

         suicide(x011);
     }
 }
