/*
 * @source: https://ericrafaloff.com/analyzing-the-erc20-short-address-attack/
 * @author: -
 * @vulnerable_at_lines: 18
 */

 pragma solidity ^0.4.11;

 contract x001 {
     mapping (address => uint) x008;

     event x002(address indexed x003, address indexed x004, uint256 x005);

     function x001() {
         x008[tx.origin] = 10000;
     }
     // <yes> <report> SHORT_ADDRESSES
     function x010(address to, uint x007) returns(bool x011) {
         if (x008[msg.sender] < x007) return false;
         x008[msg.sender] -= x007;
         x008[to] += x007;
         x002(msg.sender, to, x007);
         return true;
     }

     function x009(address x006) constant returns(uint) {
         return x008[x006];
     }
 }
