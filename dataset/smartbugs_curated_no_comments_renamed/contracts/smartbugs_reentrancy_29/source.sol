





 pragma solidity ^0.4.15;

 contract x001 {
     mapping (address => uint) x005;

     function x003(address x004) constant returns(uint){
         return x005[x004];
     }

     function x002() payable{
         x005[msg.sender] += msg.value;
     }

     function x006(){
         
         
         
         if( ! (msg.sender.call.value(x005[msg.sender])() ) ){
             throw;
         }
         x005[msg.sender] = 0;
     }
 }
