/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-105#wallet-02-x007-nosubsol
 * @author: -
 * @vulnerable_at_lines: 36
 */

 pragma solidity ^0.4.24;

 /* User can add pay in and x008 Ether.
    Unfortunately the developer forgot set the user's balance to 0 when x007() is called.
    An attacker can pay in a small x002 of Ether and call x007() repeatedly to empty the contract.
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

     function x008(uint256 x002) public {
         require(x002 <= x003[msg.sender]);
         msg.sender.transfer(x002);
         x003[msg.sender] -= x002;
     }

     function x007() public {
         // <yes> <report> ACCESS_CONTROL
         msg.sender.transfer(x003[msg.sender]);
     }

     // In an emergency the owner can migrate  allfunds to a different address.

     function x006(address to) public {
         require(x004 == msg.sender);
         to.transfer(this.balance);
     }

 }
