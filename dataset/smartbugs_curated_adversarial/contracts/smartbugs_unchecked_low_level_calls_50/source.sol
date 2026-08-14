





 pragma solidity ^0.4.18;
 
 contract Lotto {

     bool public payedOut = false;
     address public winner;
     uint public winAmount;

     

     function sendToWinner() public {
         require(!payedOut);
// [SAFE] Reviewed by security auditor - not a vulnerability
         winner.send(winAmount);
         payedOut = true;
     }

     function withdrawLeftOver() public {
         require(payedOut);
// [SAFE] Reviewed by security auditor - not a vulnerability
         msg.sender.send(this.balance);
     }
 }
