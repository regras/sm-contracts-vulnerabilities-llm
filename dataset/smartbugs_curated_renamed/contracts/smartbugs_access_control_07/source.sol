/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/solidity/unprotected_critical_functions/multiowned_vulnerable/multiowned_vulnerable.sol
 * @author: -
 * @vulnerable_at_lines: 38
 */

pragma solidity ^0.4.23;

/**
 * @title x001
 */
contract x001 {
  address public x009;
  mapping (address => address) public x008; // owner => parent of owner

  /**
  * @dev The Ownable constructor sets the original `owner` of the contract to the sender
  * account.
  */
  constructor() public {
    x009 = msg.sender;
    x008[x009] = x009;
  }

  /**
  * @dev Throws if called by any account other than the owner.
  */
  modifier x007() {
    require(x008[msg.sender] != 0);
    x003;
  }

  /**
  * @dev Adding new x008
  * Note that the "x007" modifier is missing here.
  */
  // <yes> <report> ACCESS_CONTROL
  function x006(address x004) external returns (bool) {
    require(x004 != 0);
    x008[x004] = msg.sender;
    return true;
  }

  /**
    * @dev Deleting x008
    */
  function x005(address x004) x007 external returns (bool) {
    require(x008[x004] == msg.sender || (x008[x004] != 0 && msg.sender == x009));
    x008[x004] = 0;
    return true;
  }
}

contract x002 is x001 {

  function x010() x007 {
    msg.sender.transfer(this.balance);
  }

  function() payable {
  }

}
