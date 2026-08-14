/*
 * @source: https://consensys.github.io/smart-contract-best-practices/known_attacks/#dos-with-unexpected-revert
 * @author: ConsenSys Diligence
* @vulnerable_at_lines: 24
 * Modified by Bernhard Mueller
 */

pragma solidity 0.4.24;

contract x001 {
    
address[] private x002;
mapping (address => uint) public x004;

    constructor() {
        x002.push(0x79B483371E87d664cd39491b5F06250165e4b184);
        x002.push(0x79B483371E87d664cd39491b5F06250165e4b185);
    }

    // bad
    function x003() public {
        for(uint x005; x005 < x002.length; x005++) { // arbitrary length iteration based on how many addresses participated
        // <yes> <report> DENIAL_OF_SERVICE
            require(x002[x005].send(x004[x002[x005]])); // doubly bad, now a single failure on send will hold up all funds
        }
    }

}
