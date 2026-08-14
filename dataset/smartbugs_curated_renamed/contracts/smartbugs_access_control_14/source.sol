/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/unprotected_critical_functions/simple_suicide.sol
 * @author: -
 * @vulnerable_at_lines: 12,13
 */

//added prgma version
pragma solidity ^0.4.0;

contract x001 {
  // <yes> <report> ACCESS_CONTROL
  function x002() {
    selfdestruct(msg.sender);
  }

}
