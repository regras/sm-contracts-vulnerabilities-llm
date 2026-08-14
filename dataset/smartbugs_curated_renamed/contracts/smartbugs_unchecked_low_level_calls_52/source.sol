/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-104#unchecked-return-valuesol
 * @author: -
 * @vulnerable_at_lines: 17
 */

pragma solidity 0.4.25;

contract x001 {

  function x002(address x003) public {
    require(x003.call());
  }

  function x004(address x003) public {
     // <yes> <report> UNCHECKED_LL_CALLS
    x003.call();
  }
}
