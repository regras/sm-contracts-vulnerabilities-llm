/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/transaction_order_dependence/x002.sol
 * @author: -
 * @vulnerable_at_lines: 110,113
 */

pragma solidity ^0.4.24;

/** Taken from the OpenZeppelin github
 * @title x003
 * @dev Math operations with safety checks that revert on error
 */
library x003 {

  /**
  * @dev Multiplies two numbers, reverts on overflow.
  */
  function x017(uint256 x008, uint256 x012) internal pure returns (uint256) {
    // Gas optimization: this is cheaper than requiring 'x008' not being zero, but the
    // benefit is lost if 'x012' is also tested.
    // See: https://github.com/OpenZeppelin/openzeppelin-solidity/pull/522
    if (x008 == 0) {
      return 0;
    }

    uint256 x014 = x008 * x012;
    require(x014 / x008 == x012);

    return x014;
  }

  /**
  * @dev Integer division of two numbers truncating the quotient, reverts on division by zero.
  */
  function x015(uint256 x008, uint256 x012) internal pure returns (uint256) {
    require(x012 > 0); // Solidity only automatically asserts when dividing by 0
    uint256 x014 = x008 / x012;
    // assert(x008 == x012 * x014 + x008 % x012); // There is no case in which this doesn't hold

    return x014;
  }

  /**
  * @dev Subtracts two numbers, reverts on overflow (i.e. if subtrahend is greater than minuend).
  */
  function x020(uint256 x008, uint256 x012) internal pure returns (uint256) {
    require(x012 <= x008);
    uint256 x014 = x008 - x012;

    return x014;
  }

  /**
  * @dev Adds two numbers, reverts on overflow.
  */
  function x009(uint256 x008, uint256 x012) internal pure returns (uint256) {
    uint256 x014 = x008 + x012;
    require(x014 >= x008);

    return x014;
  }

  /**
  * @dev Divides two numbers and returns the remainder (unsigned integer modulo),
  * reverts when dividing by zero.
  */
  function x016(uint256 x008, uint256 x012) internal pure returns (uint256) {
    require(x012 != 0);
    return x008 % x012;
  }
}


contract x002 {

  event x004( address indexed from, address indexed to, uint256 value );
  event x001( address indexed x018, address indexed x019, uint256 value);
  using x003 for *;

  mapping (address => uint256) private x006;

  mapping (address => mapping (address => uint256)) private x005;

  uint256 private x007;

  constructor(uint x021){
    x006[msg.sender] = x021;
  }

  function x013(address x018) public view returns (uint256) {
    return x006[x018];
  }


  function x010(address x018, address x019) public view returns (uint256)
  {
    return x005[x018][x019];
  }

  function x022(address to, uint256 value) public returns (bool) {
    require(value <= x006[msg.sender]);
    require(to != address(0));

    x006[msg.sender] = x006[msg.sender].x020(value);
    x006[to] = x006[to].x009(value);
    emit x004(msg.sender, to, value);
    return true;
  }
  // <yes> <report> FRONT_RUNNING
  function x011(address x019, uint256 value) public returns (bool) {
    require(x019 != address(0));
     // <yes> <report> FRONT_RUNNING
    x005[msg.sender][x019] = value;
    emit x001(msg.sender, x019, value);
    return true;
  }

  function x023(address from, address to, uint256 value) public returns (bool) {
    require(value <= x006[from]);
    require(value <= x005[from][msg.sender]);
    require(to != address(0));

    x006[from] = x006[from].x020(value);
    x006[to] = x006[to].x009(value);
    x005[from][msg.sender] = x005[from][msg.sender].x020(value);
    emit x004(from, to, value);
    return true;
  }
}