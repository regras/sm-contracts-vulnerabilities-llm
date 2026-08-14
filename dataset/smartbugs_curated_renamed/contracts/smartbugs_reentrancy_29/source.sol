/*
 * @source: https://github.com/trailofbits/not-so-smart-contracts/blob/master/reentrancy/Reentrancy.sol
 * @author: -
 * @vulnerable_at_lines: 24
 */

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
         // send x005[msg.sender] ethers to msg.sender
         // if mgs.sender is a contract, it will call its fallback function
         // <yes> <report> REENTRANCY
         if( ! (msg.sender.call.value(x005[msg.sender])() ) ){
             throw;
         }
         x005[msg.sender] = 0;
     }
 }
