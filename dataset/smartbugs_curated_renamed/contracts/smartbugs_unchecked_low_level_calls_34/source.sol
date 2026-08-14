/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 25
 */

pragma solidity ^0.4.23;

/*
!!! THIS CONTRACT IS EXPLOITABLE AND FOR EDUCATIONAL PURPOSES ONLY !!!

This smart contract allows a user to (insecurely) store funds
in this smart contract and x003 them at any later point in time
*/

contract x002 {
    mapping(address => uint256) public x001;
    
    function () payable public {
        x001[msg.sender] += msg.value;
    }
    
    function x003() public {
        // <yes> <report> UNCHECKED_LL_CALLS
        msg.sender.call.value(x001[msg.sender])();
        x001[msg.sender] = 0;
    }
}