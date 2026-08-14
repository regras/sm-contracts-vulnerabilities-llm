/*
 * @article: https://blog.positive.com/predicting-random-numbers-in-ethereum-smart-contracts-e5358c6b8620
 * @source: https://etherscan.io/address/0x80ddae5251047d6ceb29765f38fed1c0013004b7#code
 * @vulnerable_at_lines: 38,42
 * @author: -
 */

 //added pragma version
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

     // Create a new lottery with numOfBets supported x005.
     function x003() {
         x011 = msg.sender;
     }

     // Fallback function returns ether
     function() {
         throw;
     }

     // Make a bet
     function x010() {
         // Won if block number is even
         // (note: this is a terrible source of randomness, please don't use this with real money)
         // <yes> <report> BAD_RANDOMNESS
         bool x012 = (block.number % 2) == 0;

         // Record the bet with an event
         // <yes> <report> BAD_RANDOMNESS
         x005.push(x001(msg.value, block.number, x012));

         // Payout if the user x012, otherwise take their money
         if(x012) {
             if(!msg.sender.send(msg.value)) {
                 // Return ether to sender
                 throw;
             }
         }
     }

     // Get all x005 that have been made
     function x008() {
         if(msg.sender != x011) { throw; }

         for (uint x009 = 0; x009 < x005.length; x009++) {
             x002(x005[x009].x004, x005[x009].x006, x005[x009].x012);
         }
     }

     // Suicide :(
     function x007() {
         if(msg.sender != x011) { throw; }

         suicide(x011);
     }
 }
