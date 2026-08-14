/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/dos_gas_limit/dos_address.sol
 * @author: -
 * @vulnerable_at_lines: 16,17,18
 */

pragma solidity ^0.4.25;

contract x001 {

    address[] x003;
    bool x008 = false;

    function x004() public {
        // <yes> <report> DENIAL_OF_SERVICE
        if(x003.length>1500) {
            x003 = new address[](0);
            x008 = true;
        }
    }

    function x002() public returns (bool) {
        for(uint x005=0;x005<350;x005++) {
          x003.push(msg.sender);
        }
        return true;
    }

    function x006() public view returns (bool) {
        return x008;
    }

    function x007() public view returns (uint) {
        return x003.length;
    }
}
