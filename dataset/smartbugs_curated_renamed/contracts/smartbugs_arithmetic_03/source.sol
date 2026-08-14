/*
 * @source: https://github.com/trailofbits/not-so-smart-contracts/blob/master/integer_overflow/integer_overflow_1.sol
 * @author: -
 * @vulnerable_at_lines: 14
 */

 pragma solidity ^0.4.15;

 contract x001 {
     uint private x003=0;

     function x002(uint value) returns (bool){
         // <yes> <report> ARITHMETIC
         x003 += value; // possible overflow

         // possible auditor assert
         // assert(x003 >= value);
     }

  // function safe_add(uint value) returns (bool){
  //   require(value + x003 >= x003);
  // x003 += value;
  // } 
 }
