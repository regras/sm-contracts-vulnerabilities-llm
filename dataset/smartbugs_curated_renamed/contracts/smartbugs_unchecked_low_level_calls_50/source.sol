/*
 * @source: https://github.com/sigp/solidity-security-blog
 * @author: Suhabe Bugrara
 * @vulnerable_at_lines: 20,27
 */

 pragma solidity ^0.4.18;
 
 contract x001 {

     bool public x002 = false;
     address public x005;
     uint public x004;

     // ... extra functionality here

     function x003() public {
         require(!x002);
         // <yes> <report> UNCHECKED_LL_CALLS
         x005.send(x004);
         x002 = true;
     }

     function x006() public {
         require(x002);
         // <yes> <report> UNCHECKED_LL_CALLS
         msg.sender.send(this.balance);
     }
 }
