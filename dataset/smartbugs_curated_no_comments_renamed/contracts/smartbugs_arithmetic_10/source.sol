








pragma solidity ^0.4.23;

contract x001 {
    uint256 private x003 = 0;
    uint256 public x002 = 1;

    function x005(uint256 x004) public {
        if (x003 == 0) {
            x003 = 1;
            return;
        }
        
        x002 -= x004;
    }
}
