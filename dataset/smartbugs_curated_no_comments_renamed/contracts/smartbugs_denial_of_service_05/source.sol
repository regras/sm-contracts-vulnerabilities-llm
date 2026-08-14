






pragma solidity ^0.4.0;

contract x001 {

     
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
         
         
         x020 = msg.value;
         x006 = msg.sender;
         x016 = block.timestamp;
     }

     function x017(address x005) returns (bool) {
         uint x003 = msg.value;
         
         
         if (x016 + x002 < block.timestamp) {
             
             msg.sender.send(x003);
             
             x007[x007.length - 1].send(x020);
             x006.send(this.balance);
             
             x015 = 0;
             x016 = block.timestamp;
             x020 = 0;
            
             x007 = new address[](0);
            
             x008 = new uint[](0);
             x021 += 1;
             return false;
         }
         else {
             
             if (x003 >= 10 ** 18) {
                 
                 x016 = block.timestamp;
                 
                 x007.push(msg.sender);
                 x008.push(x003 * 110 / 100);
                 
                 
                 x006.send(x003 * 5/100);
                 
                 if (x020 < 10000 * 10**18) {
                     x020 += x003 * 5/100;
                 }
                 
                 
                 if(x004[x005] >= x003) {
                     x005.send(x003 * 5/100);
                 }
                 x004[msg.sender] += x003 * 110 / 100;
                 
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

     
     function x014() {
         x020 += msg.value;
     }

     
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
