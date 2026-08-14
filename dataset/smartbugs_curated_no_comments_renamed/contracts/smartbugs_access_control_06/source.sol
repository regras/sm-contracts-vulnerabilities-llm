





 pragma solidity ^0.4.24;

 

 contract x001 {
     address public x005;
     uint256[] x004;

     function x006(uint256 x003, uint256 value) public {
         if (x004.length <= x003) {
             x004.length = x003 + 1;
         }
        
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
