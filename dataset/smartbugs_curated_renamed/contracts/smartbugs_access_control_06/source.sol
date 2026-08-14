/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-124#mapping-writesol
 * @author: Suhabe Bugrara
 * @vulnerable_at_lines: 20
 */

 pragma solidity ^0.4.24;

 //This code is derived from the Capture the Ether https://capturetheether.com/challenges/math/mapping/

 contract x001 {
     address public x005;
     uint256[] x004;

     function x006(uint256 x003, uint256 value) public {
         if (x004.length <= x003) {
             x004.length = x003 + 1;
         }
        // <yes> <report> ACCESS_CONTROL
         x004[x003] = value;
     }

     function x002(uint256 x003) public view returns (uint256) {
         return x004[x003];
     }
     function x007() public{
       require(msg.sender == x005);
       msg.sender.transfer(address(this).balance);
     }
 }
