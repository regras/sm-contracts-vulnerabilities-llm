/*
 * @source: https://github.com/sigp/solidity-security-blog
 * @author: -
 * @vulnerable_at_lines: 17
 */

pragma solidity ^0.4.22;

contract x001 {
    bytes32 constant public x002 = 0xb5b5b97fafd9855eec9b41f74dfb6c38f5951141f9a3ecd7f44d5479b630ee0a;

    constructor() public payable {} // load with ether

    function x004(string x003) public {
        // If you can find the pre image of the x002, receive 1000 ether
         // <yes> <report> FRONT_RUNNING
        require(x002 == sha3(x003));
        msg.sender.transfer(1000 ether);
    }
}
