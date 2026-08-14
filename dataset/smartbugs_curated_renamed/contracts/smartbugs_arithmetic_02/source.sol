/*
 * @source: https://consensys.github.io/smart-contract-best-practices/known_attacks/#front-running-aka-transaction-ordering-dependence
 * @author: consensys
 * @vulnerable_at_lines: 18
 */

pragma solidity ^0.4.10;

contract x001 {
    mapping (address => uint256) public x004;

    // INSECURE
    function x005(address x002, uint256 x003) public{
        /* Check if sender has balance */
        require(x004[msg.sender] >= x003);
        x004[msg.sender] -= x003;
        // <yes> <report> ARITHMETIC
        x004[x002] += x003;
}

}
