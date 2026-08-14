








pragma solidity ^0.4.23;

contract x001 {
    uint256 private x004 = 0;
    uint256 public x002 = 1;

    function x003() public {
        x004 = 1;
    }

    function x006(uint256 x005) {
        if (x004 == 0) {
            return;
        }
        
        x002 -= x005;
    }
}
