/*
 * @source: https://github.com/sigp/solidity-security-blog
 * @author: -
 * @vulnerable_at_lines: 20
 */

 pragma solidity ^0.4.22;

 contract x001 {
    address public x004;

    constructor (address x002) {
        x004 = x002;
    }

    function () public payable {} // collect ether

    function x005(address x003) public {
        // <yes> <report> ACCESS_CONTROL
        require(tx.origin == x004);
        x003.transfer(this.balance);
    }
}
