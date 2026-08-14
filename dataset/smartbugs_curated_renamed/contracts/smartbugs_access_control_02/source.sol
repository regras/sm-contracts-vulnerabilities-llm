/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-124#arbitrary-location-write-simplesol
 * @author: Suhabe Bugrara
 * @vulnerable_at_lines: 27
 */

 pragma solidity ^0.4.25;

 contract x005 {
     uint[] private x006;
     address private x009;

     constructor() public {
         x006 = new uint[](0);
         x009 = msg.sender;
     }

     function () public payable {
     }

     function x003(uint x007) public {
         x006.push(x007);
     }

     function x002() public {
         // <yes> <report> ACCESS_CONTROL
         require(0 <= x006.length); // this condition is always true since array lengths are unsigned
         x006.length--; // an underflow can be caused here
     }

     function x004(uint x008, uint x007) public {
         require(x008 < x006.length);
         x006[x008] = x007; // write to any index less than x006.length
     }

     function x001() public {
         require(msg.sender == x009);
         selfdestruct(msg.sender);
     }
 }
