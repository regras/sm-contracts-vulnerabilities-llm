/*
 * @source: https://github.com/trailofbits/not-so-smart-contracts/blob/master/unprotected_function/x001.sol
 * @author: -
 * @vulnerable_at_lines: 25
 */

 pragma solidity ^0.4.15;

 contract x001{
     address private x006;

     modifier x005 {
         require(msg.sender==x006);
         x002;
     }

     function x001()
         public
     {
         x006 = msg.sender;
     }

     // This function should be protected
     // <yes> <report> ACCESS_CONTROL
     function x004(address x003)
         public
     {
        x006 = x003;
     }

    /*
    function changeOwner_fixed(address x003)
         public
         x005
     {
        x006 = x003;
     }
     */
 }
