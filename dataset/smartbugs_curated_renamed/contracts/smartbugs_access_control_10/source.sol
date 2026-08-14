/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-106#walletlibrarysol
 * @author: -
 * @vulnerable_at_lines: 226,233
 */

//sol Wallet
// Multi-sig, daily-limited account proxy/wallet.
// @authors:
// Gav Wood <g@ethdev.com>
// inheritable "property" contract that enables methods to be protected by requiring the acquiescence of either a
// single, or, crucially, each of a number of, designated owners.
// usage:
// use modifiers x071 (just own owned) or x070(hash), whereby the same hash must be provided by
// some number (specified in constructor) of the set of owners (specified in the constructor, modifiable) before the
// interior is executed.

pragma solidity ^0.4.9;

contract x014 {
  // EVENTS

  // this contract only has six types of events: it can accept a confirmation, in which case
  // we record x073 and x072 (hash) alongside it.
  event x001(address x073, bytes32 x072);
  event x010(address x073, bytes32 x072);

  // some others are in the case of an x073 changing.
  event x006(address x068, address x063);
  event x005(address x063);
  event x007(address x068);

  // the last one is emitted if the required signatures change
  event x009(uint x064);

  // Funds has arrived into the wallet (record how much).
  event x003(address x021, uint value);
  // Single transaction going out of the wallet (record who signed for it, how much, and to whom it's going).
  event x011(address x073, uint value, address to, bytes data, address x040);
  // Multi-sig transaction going out of the wallet (record who signed for it last, the x072 hash, how much, and to whom it's going).
  event x004(address x073, bytes32 x072, uint value, address to, bytes data, address x040);
  // x001 still needed for a transaction.
  event x002(bytes32 x072, address x050, uint value, address to, bytes data);
}

contract x013 {
  // Revokes a prior confirmation of the given x072
  function x081(bytes32 x026) external;

  // Replaces an x073 `x021` with another `x030`.
  function x035(address x021, address x030) external;

  function x033(address x027) external;

  function x078(address x027) external;

  function x036(uint x025) external;

  function x051(address x017) constant returns (bool);

  function x044(bytes32 x026, address x027) external constant returns (bool);

  // (re)sets the daily limit. needs many of the owners to x038. doesn't alter the amount already spent x083.
  function x082(uint x024) external;

  function x041(address x030, uint x031, bytes x019) external returns (bytes32 x066);
  function x038(bytes32 x022) returns (bool x067);
}

contract x015 is x014 {
  // TYPES

  // struct for the status of a x077 x072.
  struct x008 {
    uint x085;
    uint x076;
    uint x046;
  }

  // x012 structure to remember details of transaction lest it need be saved for a later call.
  struct x012 {
    address to;
    uint value;
    bytes data;
  }

  // MODIFIERS

  // simple single-sig function modifier.
  modifier x071 {
    if (x051(msg.sender))
      x016;
  }
  // multi-sig function modifier: the x072 must have an intrinsic hash in order
  // that later attempts can be realised as the same underlying x072 and
  // thus count as confirmations.
  modifier x070(bytes32 x026) {
    if (x039(x026))
      x016;
  }

  // METHODS

  // gets called when no other function matches
  function() payable {
    // just being sent some cash?
    if (msg.value > 0)
      x003(msg.sender, msg.value);
  }

  // constructor is given number of sigs required to do protected "x070" transactions
  // as well as the selection of addresses capable of confirming them.
  function x048(address[] x028, uint x029) x069 {
    x055 = x028.length + 1;
    x057[1] = uint(msg.sender);
    x056[uint(msg.sender)] = 1;
    for (uint x045 = 0; x045 < x028.length; ++x045)
    {
      x057[2 + x045] = uint(x028[x045]);
      x056[uint(x028[x045])] = 2 + x045;
    }
    x060 = x029;
  }

  // Revokes a prior confirmation of the given x072
  function x081(bytes32 x026) external {
    uint x074 = x056[uint(msg.sender)];
    // make sure they're an x073
    if (x074 == 0) return;
    uint x075 = 2**x074;
    var x077 = x058[x026];
    if (x077.x076 & x075 > 0) {
      x077.x085++;
      x077.x076 -= x075;
      x010(msg.sender, x026);
    }
  }

  // Replaces an x073 `x021` with another `x030`.
  function x035(address x021, address x030) x070(sha3(msg.data)) external {
    if (x051(x030)) return;
    uint x074 = x056[uint(x021)];
    if (x074 == 0) return;

    x037();
    x057[x074] = uint(x030);
    x056[uint(x021)] = 0;
    x056[uint(x030)] = x074;
    x006(x021, x030);
  }

  function x033(address x027) x070(sha3(msg.data)) external {
    if (x051(x027)) return;

    x037();
    if (x055 >= x034)
      x079();
    if (x055 >= x034)
      return;
    x055++;
    x057[x055] = uint(x027);
    x056[uint(x027)] = x055;
    x005(x027);
  }

  function x078(address x027) x070(sha3(msg.data)) external {
    uint x074 = x056[uint(x027)];
    if (x074 == 0) return;
    if (x060 > x055 - 1) return;

    x057[x074] = 0;
    x056[uint(x027)] = 0;
    x037();
    x079(); //make sure m_numOwner is equal to the number of owners and always points to the optimal x042 slot
    x007(x027);
  }

  function x036(uint x025) x070(sha3(msg.data)) external {
    if (x025 > x055) return;
    x060 = x025;
    x037();
    x009(x025);
  }

  // Gets an x073 by 0-indexed position (using numOwners as the count)
  function x043(uint x074) external constant returns (address) {
    return address(x057[x074 + 1]);
  }

  function x051(address x017) constant returns (bool) {
    return x056[uint(x017)] > 0;
  }

  function x044(bytes32 x026, address x027) external constant returns (bool) {
    var x077 = x058[x026];
    uint x074 = x056[uint(x027)];

    // make sure they're an x073
    if (x074 == 0) return false;

    // determine the bit to set for this x073.
    uint x075 = 2**x074;
    return !(x077.x076 & x075 == 0);
  }

  // constructor - stores initial daily limit and records the present day's x046.
  function x047(uint x023) x069 {
    x053 = x023;
    x054 = x083();
  }
  // (re)sets the daily limit. needs many of the owners to x038. doesn't alter the amount already spent x083.
  function x082(uint x024) x070(sha3(msg.data)) external {
    x053 = x024;
  }
  // resets the amount already spent x083. needs many of the owners to x038.
  function x080() x070(sha3(msg.data)) external {
    x061 = 0;
  }

  // throw unless the contract is not yet initialized.
  modifier x069 { if (x055 > 0) throw; x016; }

  // constructor - just pass on the x073 array to the multiowned and
  // the limit to daylimit
  // <yes> <report> ACCESS_CONTROL
  function x049(address[] x028, uint x029, uint x020) x069 {
    x047(x020);
    x048(x028, x029);
  }

  // kills the contract sending everything to `x030`.
  // <yes> <report> ACCESS_CONTROL
  function x052(address x030) x070(sha3(msg.data)) external {
    suicide(x030);
  }

  // Outside-visible transact entry point. Executes transaction immediately if below daily spend limit.
  // If not, goes into multisig process. We provide a hash on return to allow the sender to provide
  // shortcuts for the other confirmations (allowing them to avoid replicating the x030, x031
  // and x019 arguments). They still get the option of using them if they want, anyways.
  function x041(address x030, uint x031, bytes x019) external x071 returns (bytes32 x066) {
    // first, take the opportunity to check that we're under the daily limit.
    if ((x019.length == 0 && x084(x031)) || x060 == 1) {
      // yes - just x041 the call.
      address x040;
      if (x030 == 0) {
        x040 = create(x031, x019);
      } else {
        if (!x030.call.value(x031)(x019))
          throw;
      }
      x011(msg.sender, x031, x030, x019, x040);
    } else {
      // determine our x072 hash.
      x066 = sha3(msg.data, block.number);
      // store if it's new
      if (x062[x066].to == 0 && x062[x066].value == 0 && x062[x066].data.length == 0) {
        x062[x066].to = x030;
        x062[x066].value = x031;
        x062[x066].data = x019;
      }
      if (!x038(x066)) {
        x002(x066, msg.sender, x031, x030, x019);
      }
    }
  }

  function create(uint x031, bytes x018) internal returns (address x065) {
    /*
    assembly {
      x065 := create(x031, add(x018, 0x20), mload(x018))
      jumpi(invalidJumpLabel, iszero(extcodesize(x065)))
    }
    */
  }

  // x038 a transaction through just the hash. we use the previous transactions map, x062, in order
  // to determine the body of the transaction from the hash provided.
  function x038(bytes32 x022) x070(x022) returns (bool x067) {
    if (x062[x022].to != 0 || x062[x022].value != 0 || x062[x022].data.length != 0) {
      address x040;
      if (x062[x022].to == 0) {
        x040 = create(x062[x022].value, x062[x022].data);
      } else {
        if (!x062[x022].to.call.value(x062[x022].value)(x062[x022].data))
          throw;
      }

      x004(msg.sender, x022, x062[x022].value, x062[x022].to, x062[x022].data, x040);
      delete x062[x022];
      return true;
    }
  }

  // INTERNAL METHODS

  function x039(bytes32 x026) internal returns (bool) {
    // determine what x046 the present sender is:
    uint x074 = x056[uint(msg.sender)];
    // make sure they're an x073
    if (x074 == 0) return;

    var x077 = x058[x026];
    // if we're not yet working on this x072, switch over and reset the confirmation status.
    if (x077.x085 == 0) {
      // reset count of confirmations needed.
      x077.x085 = x060;
      // reset which owners have confirmed (none) - set our bitmap to 0.
      x077.x076 = 0;
      x077.x046 = x059.length++;
      x059[x077.x046] = x026;
    }
    // determine the bit to set for this x073.
    uint x075 = 2**x074;
    // make sure we (the message sender) haven't confirmed this x072 previously.
    if (x077.x076 & x075 == 0) {
      x001(msg.sender, x026);
      // ok - check if count is enough to go ahead.
      if (x077.x085 <= 1) {
        // enough confirmations: reset and run interior.
        delete x059[x058[x026].x046];
        delete x058[x026];
        return true;
      }
      else
      {
        // not enough: record that this x073 in particular confirmed.
        x077.x085--;
        x077.x076 |= x075;
      }
    }
  }

  function x079() private {
    uint x042 = 1;
    while (x042 < x055)
    {
      while (x042 < x055 && x057[x042] != 0) x042++;
      while (x055 > 1 && x057[x055] == 0) x055--;
      if (x042 < x055 && x057[x055] != 0 && x057[x042] == 0)
      {
        x057[x042] = x057[x055];
        x056[x057[x042]] = x042;
        x057[x055] = 0;
      }
    }
  }

  // checks to see if there is at least `x031` left from the daily limit x083. if there is, subtracts it and
  // returns true. otherwise just returns false.
  function x084(uint x031) internal x071 returns (bool) {
    // reset the spend limit if we're on a different day to last time.
    if (x083() > x054) {
      x061 = 0;
      x054 = x083();
    }
    // check to see if there's enough left - if so, subtract and return true.
    // overflow protection                    // dailyLimit check
    if (x061 + x031 >= x061 && x061 + x031 <= x053) {
      x061 += x031;
      return true;
    }
    return false;
  }

  // determines x083's x046.
  function x083() private constant returns (uint) { return now / 1 days; }

  function x037() internal {
    uint length = x059.length;

    for (uint x045 = 0; x045 < length; ++x045) {
      delete x062[x059[x045]];

      if (x059[x045] != 0)
        delete x058[x059[x045]];
    }

    delete x059;
  }

  // FIELDS
  address constant x032 = 0xcafecafecafecafecafecafecafecafecafecafe;

  // the number of owners that must x038 the same x072 before it is run.
  uint public x060;
  // pointer used to find a x042 slot in x057
  uint public x055;

  uint public x053;
  uint public x061;
  uint public x054;

  // list of owners
  uint[256] x057;

  uint constant x034 = 250;
  // x046 on the list of owners to allow reverse lookup
  mapping(uint => uint) x056;
  // the ongoing operations.
  mapping(bytes32 => x008) x058;
  bytes32[] x059;

  // x077 transactions we have at present.
  mapping (bytes32 => x012) x062;
}
