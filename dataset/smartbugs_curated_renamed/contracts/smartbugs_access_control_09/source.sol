/*
 * @source: https://github.com/paritytech/parity-ethereum/blob/4d08e7b0aec46443bf26547b17d10cb302672835/js/src/contracts/snippets/enhanced-wallet.sol#L216
 * @author: parity
 * @vulnerable_at_lines: 223,437
 */

//sol x013
// Multi-sig, daily-limited account proxy/wallet.
// @authors:
// Gav Wood <g@ethdev.com>
// inheritable "property" contract that enables methods to be protected by requiring the acquiescence of either a
// single, or, crucially, each of a number of, designated owners.
// usage:
// use modifiers x073 (just own owned) or x072(hash), whereby the same hash must be provided by
// some number (specified in constructor) of the set of owners (specified in the constructor, modifiable) before the
// interior is executed.

pragma solidity 0.4.9; /* originally ^0.4.9, but doesn't compile with ^0.4.11 */

contract x015 {
  // EVENTS

  // this contract only has six types of events: it can accept a confirmation, in which case
  // we record x075 and x074 (hash) alongside it.
  event x001(address x075, bytes32 x074);
  event x010(address x075, bytes32 x074);

  // some others are in the case of an x075 changing.
  event x006(address x071, address x066);
  event x005(address x066);
  event x007(address x071);

  // the last one is emitted if the required signatures change
  event x009(uint x067);

  // Funds has arrived into the wallet (record how much).
  event x003(address x022, uint value);
  // Single transaction going out of the wallet (record who signed for it, how much, and to whom it's going).
  event x011(address x075, uint value, address to, bytes data, address x043);
  // Multi-sig transaction going out of the wallet (record who signed for it last, the x074 hash, how much, and to whom it's going).
  event x004(address x075, bytes32 x074, uint value, address to, bytes data, address x043);
  // x001 still needed for a transaction.
  event x002(bytes32 x074, address x053, uint value, address to, bytes data);
}

contract x014 {
  // Revokes a prior confirmation of the given x074
  function x083(bytes32 x027) external;

  // Replaces an x075 `x022` with another `x031`.
  function x038(address x022, address x031) external;

  function x034(address x028) external;

  function x080(address x028) external;

  function x039(uint x026) external;

  function x054(address x018) constant returns (bool);

  function x047(bytes32 x027, address x028) external constant returns (bool);

  // (re)sets the daily limit. needs many of the owners to x041. doesn't alter the amount already spent x086.
  function x084(uint x025) external;

  function x044(address x031, uint x032, bytes x020) external returns (bytes32 x069);
  function x041(bytes32 x023) returns (bool x070);
}

contract x016 is x015 {
  // TYPES

  // struct for the status of a x079 x074.
  struct x008 {
    uint x088;
    uint x078;
    uint x049;
  }

  // x012 structure to remember details of transaction lest it need be saved for a later call.
  struct x012 {
    address to;
    uint value;
    bytes data;
  }

  // MODIFIERS

  // simple single-sig function modifier.
  modifier x073 {
    if (x054(msg.sender))
      x017;
  }
  // multi-sig function modifier: the x074 must have an intrinsic hash in order
  // that later attempts can be realised as the same underlying x074 and
  // thus count as confirmations.
  modifier x072(bytes32 x027) {
    if (x042(x027))
      x017;
  }

  // METHODS

  // gets called when no other function matches
  function() payable {
    // just being sent some cash?
    if (msg.value > 0)
      x003(msg.sender, msg.value);
  }

  // constructor is given number of sigs required to do protected "x072" transactions
  // as well as the selection of addresses capable of confirming them.
  function x051(address[] x029, uint x030) {
    x058 = x029.length + 1;
    x060[1] = uint(msg.sender);
    x059[uint(msg.sender)] = 1;
    for (uint x048 = 0; x048 < x029.length; ++x048)
    {
      x060[2 + x048] = uint(x029[x048]);
      x059[uint(x029[x048])] = 2 + x048;
    }
    x063 = x030;
  }

  // Revokes a prior confirmation of the given x074
  function x083(bytes32 x027) external {
    uint x076 = x059[uint(msg.sender)];
    // make sure they're an x075
    if (x076 == 0) return;
    uint x077 = 2**x076;
    var x079 = x061[x027];
    if (x079.x078 & x077 > 0) {
      x079.x088++;
      x079.x078 -= x077;
      x010(msg.sender, x027);
    }
  }

  // Replaces an x075 `x022` with another `x031`.
  function x038(address x022, address x031) x072(sha3(msg.data)) external {
    if (x054(x031)) return;
    uint x076 = x059[uint(x022)];
    if (x076 == 0) return;

    x040();
    x060[x076] = uint(x031);
    x059[uint(x022)] = 0;
    x059[uint(x031)] = x076;
    x006(x022, x031);
  }

  function x034(address x028) x072(sha3(msg.data)) external {
    if (x054(x028)) return;

    x040();
    if (x058 >= x037)
      x081();
    if (x058 >= x037)
      return;
    x058++;
    x060[x058] = uint(x028);
    x059[uint(x028)] = x058;
    x005(x028);
  }

  function x080(address x028) x072(sha3(msg.data)) external {
    uint x076 = x059[uint(x028)];
    if (x076 == 0) return;
    if (x063 > x058 - 1) return;

    x060[x076] = 0;
    x059[uint(x028)] = 0;
    x040();
    x081(); //make sure m_numOwner is equal to the number of owners and always points to the optimal x045 slot
    x007(x028);
  }

  function x039(uint x026) x072(sha3(msg.data)) external {
    if (x026 > x058) return;
    x063 = x026;
    x040();
    x009(x026);
  }

  // Gets an x075 by 0-indexed position (using numOwners as the count)
  function x046(uint x076) external constant returns (address) {
    return address(x060[x076 + 1]);
  }

  function x054(address x018) constant returns (bool) {
    return x059[uint(x018)] > 0;
  }

  function x047(bytes32 x027, address x028) external constant returns (bool) {
    var x079 = x061[x027];
    uint x076 = x059[uint(x028)];

    // make sure they're an x075
    if (x076 == 0) return false;

    // determine the bit to set for this x075.
    uint x077 = 2**x076;
    return !(x079.x078 & x077 == 0);
  }

  // constructor - stores initial daily limit and records the present day's x049.
  function x050(uint x024) {
    x056 = x024;
    x057 = x086();
  }
  // (re)sets the daily limit. needs many of the owners to x041. doesn't alter the amount already spent x086.
  function x084(uint x025) x072(sha3(msg.data)) external {
    x056 = x025;
  }
  // resets the amount already spent x086. needs many of the owners to x041.
  function x082() x072(sha3(msg.data)) external {
    x064 = 0;
  }

  // constructor - just pass on the x075 array to the multiowned and
  // the limit to daylimit
  // <yes> <report> ACCESS_CONTROL
  function x052(address[] x029, uint x030, uint x021) {
    x050(x021);
    x051(x029, x030);
  }

  // kills the contract sending everything to `x031`.
  function x055(address x031) x072(sha3(msg.data)) external {
    suicide(x031);
  }

  // Outside-visible transact entry point. Executes transaction immediately if below daily spend limit.
  // If not, goes into multisig process. We provide a hash on return to allow the sender to provide
  // shortcuts for the other confirmations (allowing them to avoid replicating the x031, x032
  // and x020 arguments). They still get the option of using them if they want, anyways.
  function x044(address x031, uint x032, bytes x020) external x073 returns (bytes32 x069) {
    // first, take the opportunity to check that we're under the daily limit.
    if ((x020.length == 0 && x087(x032)) || x063 == 1) {
      // yes - just x044 the call.
      address x043;
      if (x031 == 0) {
        x043 = create(x032, x020);
      } else {
        if (!x031.call.value(x032)(x020))
          throw;
      }
      x011(msg.sender, x032, x031, x020, x043);
    } else {
      // determine our x074 hash.
      x069 = sha3(msg.data, block.number);
      // store if it's new
      if (x065[x069].to == 0 && x065[x069].value == 0 && x065[x069].data.length == 0) {
        x065[x069].to = x031;
        x065[x069].value = x032;
        x065[x069].data = x020;
      }
      if (!x041(x069)) {
        x002(x069, msg.sender, x032, x031, x020);
      }
    }
  }

  function create(uint x032, bytes x019) internal returns (address x068) {
    assembly {
      x068 := create(x032, add(x019, 0x20), mload(x019))
      jumpi(invalidJumpLabel, iszero(extcodesize(x068)))
    }
  }

  // x041 a transaction through just the hash. we use the previous transactions map, x065, in order
  // to determine the body of the transaction from the hash provided.
  function x041(bytes32 x023) x072(x023) returns (bool x070) {
    if (x065[x023].to != 0 || x065[x023].value != 0 || x065[x023].data.length != 0) {
      address x043;
      if (x065[x023].to == 0) {
        x043 = create(x065[x023].value, x065[x023].data);
      } else {
        if (!x065[x023].to.call.value(x065[x023].value)(x065[x023].data))
          throw;
      }

      x004(msg.sender, x023, x065[x023].value, x065[x023].to, x065[x023].data, x043);
      delete x065[x023];
      return true;
    }
  }

  // INTERNAL METHODS

  function x042(bytes32 x027) internal returns (bool) {
    // determine what x049 the present sender is:
    uint x076 = x059[uint(msg.sender)];
    // make sure they're an x075
    if (x076 == 0) return;

    var x079 = x061[x027];
    // if we're not yet working on this x074, switch over and reset the confirmation status.
    if (x079.x088 == 0) {
      // reset count of confirmations needed.
      x079.x088 = x063;
      // reset which owners have confirmed (none) - set our bitmap to 0.
      x079.x078 = 0;
      x079.x049 = x062.length++;
      x062[x079.x049] = x027;
    }
    // determine the bit to set for this x075.
    uint x077 = 2**x076;
    // make sure we (the message sender) haven't confirmed this x074 previously.
    if (x079.x078 & x077 == 0) {
      x001(msg.sender, x027);
      // ok - check if count is enough to go ahead.
      if (x079.x088 <= 1) {
        // enough confirmations: reset and run interior.
        delete x062[x061[x027].x049];
        delete x061[x027];
        return true;
      }
      else
      {
        // not enough: record that this x075 in particular confirmed.
        x079.x088--;
        x079.x078 |= x077;
      }
    }
  }

  function x081() private {
    uint x045 = 1;
    while (x045 < x058)
    {
      while (x045 < x058 && x060[x045] != 0) x045++;
      while (x058 > 1 && x060[x058] == 0) x058--;
      if (x045 < x058 && x060[x058] != 0 && x060[x045] == 0)
      {
        x060[x045] = x060[x058];
        x059[x060[x045]] = x045;
        x060[x058] = 0;
      }
    }
  }

  // checks to see if there is at least `x032` left from the daily limit x086. if there is, subtracts it and
  // returns true. otherwise just returns false.
  function x087(uint x032) internal x073 returns (bool) {
    // reset the spend limit if we're on a different day to last time.
    if (x086() > x057) {
      x064 = 0;
      x057 = x086();
    }
    // check to see if there's enough left - if so, subtract and return true.
    // overflow protection                    // dailyLimit check
    if (x064 + x032 >= x064 && x064 + x032 <= x056) {
      x064 += x032;
      return true;
    }
    return false;
  }

  // determines x086's x049.
  function x086() private constant returns (uint) { return now / 1 days; }

  function x040() internal {
    uint length = x062.length;

    for (uint x048 = 0; x048 < length; ++x048) {
      delete x065[x062[x048]];

      if (x062[x048] != 0)
        delete x061[x062[x048]];
    }

    delete x062;
  }

  // FIELDS
  address constant x033 = 0xcafecafecafecafecafecafecafecafecafecafe;

  // the number of owners that must x041 the same x074 before it is run.
  uint public x063;
  // pointer used to find a x045 slot in x060
  uint public x058;

  uint public x056;
  uint public x064;
  uint public x057;

  // list of owners
  uint[256] x060;

  uint constant x037 = 250;
  // x049 on the list of owners to allow reverse lookup
  mapping(uint => uint) x059;
  // the ongoing operations.
  mapping(bytes32 => x008) x061;
  bytes32[] x062;

  // x079 transactions we have at present.
  mapping (bytes32 => x012) x065;
}

contract x013 is x015 {

  // WALLET CONSTRUCTOR
  //   calls the `x052` method of the Library in this context
  function x013(address[] x029, uint x030, uint x021) {
    // Signature of the x013 Library's init function
    bytes4 sig = bytes4(sha3("x052(address[],uint256,uint256)"));
    address x085 = x033;

    // Compute the size of the call data : arrays has 2
    // 32bytes for offset and length, plus 32bytes per element ;
    // plus 2 32bytes for each uint
    uint x035 = (2 + x029.length);
    uint x036 = (2 + x035) * 32;

    assembly {
      // Add the signature first to memory
      mstore(0x0, sig)
      // Add the call data, which is at the end of the
      // code
      codecopy(0x4,  sub(codesize, x036), x036)
      // Delegate call to the library
      delegatecall(sub(gas, 10000), x085, 0x0, add(x036, 0x4), 0x0, 0x0)
    }
  }

  // METHODS

  // gets called when no other function matches
  function() payable {
    // just being sent some cash?
    if (msg.value > 0)
      x003(msg.sender, msg.value);
    else if (msg.data.length > 0)
     // <yes> <report> ACCESS_CONTROL
      x033.delegatecall(msg.data); //it should have whitelisted specific methods that the user is allowed to call
  }

  // Gets an x075 by 0-indexed position (using numOwners as the count)
  function x046(uint x076) constant returns (address) {
    return address(x060[x076 + 1]);
  }

  // As return statement unavailable in fallback, explicit the method here

  function x047(bytes32 x027, address x028) external constant returns (bool) {
    return x033.delegatecall(msg.data);
  }

  function x054(address x018) constant returns (bool) {
    return x033.delegatecall(msg.data);
  }

  // FIELDS
  address constant x033 = 0xcafecafecafecafecafecafecafecafecafecafe;

  // the number of owners that must x041 the same x074 before it is run.
  uint public x063;
  // pointer used to find a x045 slot in x060
  uint public x058;

  uint public x056;
  uint public x064;
  uint public x057;

  // list of owners
  uint[256] x060;
}
