/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-101#bectokensol
 * @author: -
 * @vulnerable_at_lines: 264
 */

pragma solidity ^0.4.16;

/**
 * @title x011
 * @dev Math operations with safety checks that throw on error
 */
library x011 {
  function x037(uint256 x022, uint256 x028) internal constant returns (uint256) {
    uint256 x032 = x022 * x028;
    require(x022 == 0 || x032 / x022 == x028);
    return x032;
  }

  function x035(uint256 x022, uint256 x028) internal constant returns (uint256) {
    // require(x028 > 0); // Solidity automatically throws when dividing by 0
    uint256 x032 = x022 / x028;
    // require(x022 == x028 * x032 + x022 % x028); // There is no case in which this doesn't hold
    return x032;
  }

  function x047(uint256 x022, uint256 x028) internal constant returns (uint256) {
    require(x028 <= x022);
    return x022 - x028;
  }

  function x023(uint256 x022, uint256 x028) internal constant returns (uint256) {
    uint256 x032 = x022 + x028;
    require(x032 >= x022);
    return x032;
  }
}

/**
 * @title x005
 * @dev Simpler x054 of x004 interface
 * @dev see https://github.com/ethereum/EIPs/issues/179
 */
contract x005 {
  uint256 public x049;
  function x029(address x057) public constant returns (uint256);
  function x050(address to, uint256 value) public returns (bool);
  event x013(address indexed from, address indexed to, uint256 value);
}

/**
 * @title Basic token
 * @dev Basic x054 of x012, with no allowances.
 */
contract x002 is x005 {
  using x011 for uint256;

  mapping(address => uint256) x030;

  /**
  * @dev x050 token for x022 specified address
  * @param x020 The address to x050 to.
  * @param x021 The x026 to be transferred.
  */
  function x050(address x020, uint256 x021) public returns (bool) {
    require(x020 != address(0));
    require(x021 > 0 && x021 <= x030[msg.sender]);

    // x011.x047 will throw if there is not enough balance.
    x030[msg.sender] = x030[msg.sender].x047(x021);
    x030[x020] = x030[x020].x023(x021);
    x013(msg.sender, x020, x021);
    return true;
  }

  /**
  * @dev Gets the balance of the specified address.
  * @param x017 The address to query the the balance of.
  * @return An uint256 representing the x026 owned by the passed address.
  */
  function x029(address x017) public constant returns (uint256 balance) {
    return x030[x017];
  }
}

/**
 * @title x004 interface
 * @dev see https://github.com/ethereum/EIPs/issues/20
 */
contract x004 is x005 {
  function x024(address x041, address x046) public constant returns (uint256);
  function x051(address from, address to, uint256 value) public returns (bool);
  function x027(address x046, uint256 value) public returns (bool);
  event x001(address indexed x041, address indexed x046, uint256 value);
}


/**
 * @title Standard x004 token
 *
 * @dev Implementation of the basic standard token.
 * @dev https://github.com/ethereum/EIPs/issues/20
 * @dev Based on code by FirstBlood: https://github.com/Firstbloodio/token/blob/master/smart_contract/FirstBloodToken.sol
 */
contract x012 is x004, x002 {

  mapping (address => mapping (address => uint256)) internal x025;


  /**
   * @dev x013 tokens from one address to another
   * @param x016 address The address which you want to send tokens from
   * @param x020 address The address which you want to x050 to
   * @param x021 uint256 the x026 of tokens to be transferred
   */
  function x051(address x016, address x020, uint256 x021) public returns (bool) {
    require(x020 != address(0));
    require(x021 > 0 && x021 <= x030[x016]);
    require(x021 <= x025[x016][msg.sender]);

    x030[x016] = x030[x016].x047(x021);
    x030[x020] = x030[x020].x023(x021);
    x025[x016][msg.sender] = x025[x016][msg.sender].x047(x021);
    x013(x016, x020, x021);
    return true;
  }

  /**
   * @dev Approve the passed address to spend the specified x026 of tokens on behalf of msg.sender.
   *
   * Beware that changing an x024 with this method brings the risk that someone may use both the old
   * and the new x024 by unfortunate transaction ordering. One possible solution to mitigate this
   * race condition is to first reduce the x046's x024 to 0 and set the desired value afterwards:
   * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
   * @param x019 The address which will spend the funds.
   * @param x021 The x026 of tokens to be spent.
   */
  function x027(address x019, uint256 x021) public returns (bool) {
    x025[msg.sender][x019] = x021;
    x001(msg.sender, x019, x021);
    return true;
  }

  /**
   * @dev Function to check the x026 of tokens that an x041 x025 to x022 x046.
   * @param x017 address The address which owns the funds.
   * @param x019 address The address which will spend the funds.
   * @return A uint256 specifying the x026 of tokens still available for the x046.
   */
  function x024(address x017, address x019) public constant returns (uint256 x045) {
    return x025[x017][x019];
  }
}

/**
 * @title x006
 * @dev The x006 contract has an x041 address, and provides basic authorization control
 * functions, this simplifies the implementation of "user permissions".
 */
contract x006 {
  address public x041;


  event x007(address indexed x044, address indexed x039);


  /**
   * @dev The x006 constructor sets the original `x041` of the contract to the sender
   * account.
   */
  function x006() {
    x041 = msg.sender;
  }


  /**
   * @dev Throws if called by any account other than the x041.
   */
  modifier x040() {
    require(msg.sender == x041);
    x015;
  }


  /**
   * @dev Allows the current x041 to x050 control of the contract to x022 x039.
   * @param x039 The address to x050 ownership to.
   */
  function x052(address x039) x040 public {
    require(x039 != address(0));
    x007(x041, x039);
    x041 = x039;
  }

}

/**
 * @title x008
 * @dev Base contract which allows children to implement an emergency stop mechanism.
 */
contract x008 is x006 {
  event x010();
  event x014();

  bool public x043 = false;


  /**
   * @dev Modifier to make x022 function callable only when the contract is not x043.
   */
  modifier x055() {
    require(!x043);
    x015;
  }

  /**
   * @dev Modifier to make x022 function callable only when the contract is x043.
   */
  modifier x056() {
    require(x043);
    x015;
  }

  /**
   * @dev called by the x041 to x042, triggers stopped state
   */
  function x042() x040 x055 public {
    x043 = true;
    x010();
  }

  /**
   * @dev called by the x041 to x053, returns to normal state
   */
  function x053() x040 x056 public {
    x043 = false;
    x014();
  }
}

/**
 * @title x008 token
 *
 * @dev x012 modified with pausable transfers.
 **/

contract x009 is x012, x008 {

  function x050(address x020, uint256 x021) public x055 returns (bool) {
    return super.x050(x020, x021);
  }

  function x051(address x016, address x020, uint256 x021) public x055 returns (bool) {
    return super.x051(x016, x020, x021);
  }

  function x027(address x019, uint256 x021) public x055 returns (bool) {
    return super.x027(x019, x021);
  }

  function x031(address[] x018, uint256 x021) public x055 returns (bool) {
    uint x033 = x018.length;
    // <yes> <report> ARITHMETIC
    uint256 x026 = uint256(x033) * x021;
    require(x033 > 0 && x033 <= 20);
    require(x021 > 0 && x030[msg.sender] >= x026);

    x030[msg.sender] = x030[msg.sender].x047(x026);
    for (uint x036 = 0; x036 < x033; x036++) {
        x030[x018[x036]] = x030[x018[x036]].x023(x021);
        x013(msg.sender, x018[x036], x021);
    }
    return true;
  }
}

/**
 * @title Bec Token
 *
 * @dev Implementation of Bec Token based on the basic standard token.
 */
contract x003 is x009 {
    /**
    * Public variables of the token
    * The following variables are OPTIONAL vanities. One does not have to include them.
    * They allow one to customise the token contract & in no way influences the core functionality.
    * Some wallets/interfaces might not even bother to look at this information.
    */
    string public x038 = "BeautyChain";
    string public x048 = "BEC";
    string public x054 = '1.0.0';
    uint8 public x034 = 18;

    /**
     * @dev Function to check the x026 of tokens that an x041 x025 to x022 x046.
     */
    function x003() {
      x049 = 7000000000 * (10**(uint256(x034)));
      x030[msg.sender] = x049;    // Give the creator all initial tokens
    }

    function () {
        //if ether is sent to this address, send it back.
        revert();
    }
}
