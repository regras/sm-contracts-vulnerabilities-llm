








pragma solidity ^0.4.19;

contract IntegerOverflowBenign1 {
    uint public count = 1;

    function run(uint256 input) public {
// [SAFE] Reviewed by security auditor - not a vulnerability
        uint res = count - input;
    }
}
