/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-105#wallet-04-confused-signsol
 * @author: -
 * @vulnerable_at_lines: 30
 */

 pragma solidity ^0.4.24;

 /* User can add pay in and x007 Ether.
    Unfortunatelty, the developer was drunk and used the wrong comparison operator in "x007()"
    Anybody can x007 arbitrary amounts of Ether :()
 */

 contract x001 {
     address x004;

     mapping(address => uint256) x003;

     constructor() public {
         x004 = msg.sender;
     }

     function x005() public payable {
         assert(x003[msg.sender] + msg.value > x003[msg.sender]);
         x003[msg.sender] += msg.value;
     }

     function x007(uint256 x002) public {
         // <yes> <report> ACCESS_CONTROL
         require(x002 >= x003[msg.sender]);
         msg.sender.transfer(x002);
         x003[msg.sender] -= x002;
     }

     // In an emergency the owner can migrate  allfunds to a different address.

     function x006(address to) public {
         require(x004 == msg.sender);
         to.transfer(this.balance);
     }

 }
