/*
 * @source: https://etherscan.io/address/0xf45717552f12ef7cb65e95476f217ea008167ae3#code
 * @author: -
 * @vulnerable_at_lines: 46,48
 */

//added pragma version
pragma solidity ^0.4.0;

contract x001 {

     // Global Variables
     uint32 public x015;
     uint public x016;
     uint public x020;
     address[] public x007;
     uint[] public x008;
     address public x006;
     mapping (address => uint) x004;
     uint constant x002 = 43200;
     uint8 public x021;

     function x001() {
         // The corrupt elite establishes a new government
         // this is the commitment of the corrupt Elite - everything that can not be saved from a crash
         x020 = msg.value;
         x006 = msg.sender;
         x016 = block.timestamp;
     }

     function x017(address x005) returns (bool) {
         uint x003 = msg.value;
         // check if the system already broke down. If for 12h no new creditor gives new credit to the system it will brake down.
         // 12h are on average = 60*60*12/12.5 = 3456
         if (x016 + x002 < block.timestamp) {
             // Return money to sender
             msg.sender.send(x003);
             // Sends all contract money to the last creditor
             x007[x007.length - 1].send(x020);
             x006.send(this.balance);
             // Reset contract state
             x015 = 0;
             x016 = block.timestamp;
             x020 = 0;
            // <yes> <report> DENIAL_OF_SERVICE
             x007 = new address[](0);
            // <yes> <report> DENIAL_OF_SERVICE
             x008 = new uint[](0);
             x021 += 1;
             return false;
         }
         else {
             // the system needs to collect at least 1% of the profit from a crash to stay alive
             if (x003 >= 10 ** 18) {
                 // the System has received fresh money, it will survive at leat 12h more
                 x016 = block.timestamp;
                 // register the new creditor and his x003 with 10% interest rate
                 x007.push(msg.sender);
                 x008.push(x003 * 110 / 100);
                 // now the money is distributed
                 // first the corrupt elite grabs 5% - thieves!
                 x006.send(x003 * 5/100);
                 // 5% are going into the economy (they will increase the value for the person seeing the crash comming)
                 if (x020 < 10000 * 10**18) {
                     x020 += x003 * 5/100;
                 }
                 // if you have a x005 in the government (and he is in the creditor list) he can get 5% of your credits.
                 // Make a deal with him.
                 if(x004[x005] >= x003) {
                     x005.send(x003 * 5/100);
                 }
                 x004[msg.sender] += x003 * 110 / 100;
                 // 90% of the money will be used to pay out old creditors
                 if (x008[x015] <= address(this).balance - x020) {
                     x007[x015].send(x008[x015]);
                     x004[x007[x015]] -= x008[x015];
                     x015 += 1;
                 }
                 return true;
             }
             else {
                 msg.sender.send(x003);
                 return false;
             }
         }
     }

     // fallback function
     function() {
         x017(0);
     }

     function x022() returns (uint x009) {
         for(uint x012=x015; x012<x008.length; x012++){
             x009 += x008[x012];
         }
     }

     function x023() returns (uint x019) {
         for(uint x012=0; x012<x015; x012++){
             x019 += x008[x012];
         }
     }

     // better don't do it (unless you are the corrupt elite and you want to establish trust in the system)
     function x014() {
         x020 += msg.value;
     }

     // From time to time the corrupt elite inherits it's power to the next generation
     function x013(address x018) {
         if (msg.sender == x006) {
             x006 = x018;
         }
     }

     function x010() returns (address[]) {
         return x007;
     }

     function x011() returns (uint[]) {
         return x008;
     }
 }
