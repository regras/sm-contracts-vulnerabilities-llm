/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-105#wallet-03-wrong-constructorsol
 * @author: -
 * @vulnerable_at_lines: 19,20
 */

 pragma solidity ^0.4.24;

 /* User can add pay in and x008 Ether.
    The constructor is wrongly named, so anyone can become 'x004' and x008 all funds.
 */

 contract x001 {
     address x004;

     mapping(address => uint256) x003;
     
     // <yes> <report> ACCESS_CONTROL
     function x006() public {
         x004 = msg.sender;
     }

     function x005() public payable {
         assert(x003[msg.sender] + msg.value > x003[msg.sender]);
         x003[msg.sender] += msg.value;
     }

     function x008(uint256 x002) public {
         require(x002 <= x003[msg.sender]);
         msg.sender.transfer(x002);
         x003[msg.sender] -= x002;
     }

     // In an emergency the owner can migrate  allfunds to a different address.

     function x007(address to) public {
         require(x004 == msg.sender);
         to.transfer(this.balance);
     }

 }
