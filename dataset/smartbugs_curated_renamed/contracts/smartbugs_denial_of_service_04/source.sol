/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/dos_gas_limit/dos_simple.sol
 * @author: -
 * @vulnerable_at_lines: 17,18
 */


pragma solidity ^0.4.25;

contract x001 {

    address[] x004;

    function x003() public returns (bool){
        if(x004.length<1500) {
            // <yes> <report> DENIAL_OF_SERVICE
            for(uint x002=0;x002<350;x002++) {
                x004.push(msg.sender);
            }
            return true;

        } else {
            x004 = new address[](0);
            return false;
        }
    }
}
