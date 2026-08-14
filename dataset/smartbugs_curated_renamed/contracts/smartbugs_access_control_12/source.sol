/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-112#proxysol
 * @author: -
 * @vulnerable_at_lines: 19
 */

pragma solidity ^0.4.24;

contract x001 {

  address x005;

  constructor() public {
    x005 = msg.sender;
  }

  function x004(address x003, bytes x002) public {
    // <yes> <report> ACCESS_CONTROL
    require(x003.delegatecall(x002)); //Use delegatecall with caution and make sure to never call into untrusted contracts
  }

}
