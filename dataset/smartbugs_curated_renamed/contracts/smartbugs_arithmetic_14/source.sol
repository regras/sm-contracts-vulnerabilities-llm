/*
 * @source: https://github.com/sigp/solidity-security-blog
 * @author: Steve Marx
 * @vulnerable_at_lines: 20,22
 */

 pragma solidity ^0.4.18;

 contract x001 {

   mapping(address => uint) x007;
   uint public x008;

   function x001(uint x002) {
     x007[msg.sender] = x008 = x002;
   }

   function x009(address x004, uint x005) public returns (bool) {
     // <yes> <report> ARITHMETIC
     require(x007[msg.sender] - x005 >= 0);
     // <yes> <report> ARITHMETIC
     x007[msg.sender] -= x005;
     x007[x004] += x005;
     return true;
   }

   function x006(address x003) public constant returns (uint balance) {
     return x007[x003];
   }
 }
