/*
 * @source: https://github.com/sigp/solidity-security-blog
 * @author: -
 * @vulnerable_at_lines: 22
 */

//added pragma version
 pragma solidity ^0.4.10;
 
 contract x001 {

     mapping(address => uint) public x003;
     mapping(address => uint) public x006;

     function x004() public payable {
         x003[msg.sender] += msg.value;
         x006[msg.sender] = now + 1 weeks;
     }

     function x005(uint x002) public {
         // <yes> <report> ARITHMETIC
         x006[msg.sender] += x002;
     }

     function x008() public {
         require(x003[msg.sender] > 0);
         require(now > x006[msg.sender]);
         uint x007 = x003[msg.sender];
         x003[msg.sender] = 0;
         msg.sender.transfer(x007);
     }
 }
