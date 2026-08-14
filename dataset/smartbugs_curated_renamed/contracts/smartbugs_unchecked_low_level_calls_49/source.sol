/*
 * @source: https://github.com/kieranelby/x001/blob/v0.4.0/contracts/x001.sol
 * @author: -
 * @vulnerable_at_lines: 110,118,132,174
 */

// A chain-game contract that maintains a 'throne' which agents may pay to rule.
// See www.kingoftheether.com & https://github.com/kieranelby/x001 .
// (c) Kieran Elby 2016. All rights reserved.
// v0.4.0.
// Inspired by ethereumpyramid.com and the (now-gone?) "magnificent bitcoin gem".

// This contract lives on the blockchain at 0xb336a86e2feb1e87a328fcb7dd4d04de3df254d0
// and was compiled (using optimization) with:
// Solidity version: 0.2.1-fad2d4df/.-Emscripten/clang/int linked to libethereum

// For future versions it would be nice to ...
// TODO - enforce time-limit on reign (can contracts do that without external action)?
// TODO - add a random reset?
// TODO - add bitcoin bridge so agents can pay in bitcoin?
// TODO - maybe allow different return payment address?

//added pragma version
pragma solidity ^0.4.0;

contract x001 {

    struct x002 {
        // Address to which their x010 will be sent.
        address x014;
        // A x017 by which they wish to be known.
        // NB: Unfortunately "string" seems to expose some bugs in web3.
        string x017;
        // How much did they pay to become monarch?
        uint x006;
        // When did their rule start (based on block.timestamp)?
        uint x011;
    }

    // The wizard is the hidden power behind the throne; they
    // occupy the throne during gaps in succession and collect fees.
    address x030;

    // Used to ensure only the wizard can do some things.
    modifier x021 { if (msg.sender == x030) x004; }

    // How much must the first monarch pay?
    uint constant x024 = 100 finney;

    // The next x006 is calculated from the previous claimFee
    // by multiplying by claimFeeAdjustNum and dividing by claimFeeAdjustDen -
    // for example, num=3 and den=2 would cause a 50% increase.
    uint constant x008 = 3;
    uint constant x007 = 2;

    // How much of each claimFee goes to the wizard (expressed as a fraction)?
    // e.g. num=1 and den=100 would deduct 1% for the wizard, leaving 99% as
    // the x010 fee for the usurped monarch.
    uint constant x033 = 1;
    uint constant x032 = 100;

    // How much must an agent pay now to become the monarch?
    uint public x012;

    // The King (or Queen) of the Ether.
    x002 public x013;

    // Earliest-first list of previous throne holders.
    x002[] public x022;

    // Create a new throne, with the creator as wizard and first ruler.
    // Sets up some hopefully sensible defaults.
    function x001() {
        x030 = msg.sender;
        x012 = x024;
        x013 = x002(
            x030,
            "[Vacant]",
            0,
            block.timestamp
        );
    }

    function x020() constant returns (uint x016) {
        return x022.length;
    }

    // Fired when the throne is claimed.
    // In theory can be used to help build a front-end.
    event x003(
        address x027,
        string x028,
        uint x018
    );

    // Fallback function - simple transactions trigger this.
    // Assume the message data is their desired x017.
    function() {
        x009(string(msg.data));
    }

    // Claim the throne for the given x017 by paying the currentClaimFee.
    function x009(string x017) {

        uint x029 = msg.value;

        // If they paid too little, reject claim and refund their money.
        if (x029 < x012) {
            // <yes> <report> UNCHECKED_LL_CALLS
            msg.sender.send(x029);
            return;
        }

        // If they paid too much, continue with claim but refund the excess.
        if (x029 > x012) {
            uint x015 = x029 - x012;
            // <yes> <report> UNCHECKED_LL_CALLS
            msg.sender.send(x015);
            x029 = x029 - x015;
        }

        // The claim price payment goes to the current monarch as x010
        // (with a commission held back for the wizard). We let the wizard's
        // payments accumulate to avoid wasting gas sending small fees.

        uint x031 = (x029 * x033) / x032;

        uint x010 = x029 - x031;

        if (x013.x014 != x030) {
            // <yes> <report> UNCHECKED_LL_CALLS
            x013.x014.send(x010);
        } else {
            // When the throne is vacant, the fee accumulates for the wizard.
        }

        // Usurp the current monarch, replacing them with the new one.
        x022.push(x013);
        x013 = x002(
            msg.sender,
            x017,
            x029,
            block.timestamp
        );

        // Increase the claim fee for next time.
        // Stop number of trailing decimals getting silly - we round it a bit.
        uint x023 = x012 * x008 / x007;
        if (x023 < 10 finney) {
            x012 = x023;
        } else if (x023 < 100 finney) {
            x012 = 100 szabo * (x023 / 100 szabo);
        } else if (x023 < 1 ether) {
            x012 = 1 finney * (x023 / 1 finney);
        } else if (x023 < 10 ether) {
            x012 = 10 finney * (x023 / 10 finney);
        } else if (x023 < 100 ether) {
            x012 = 100 finney * (x023 / 100 finney);
        } else if (x023 < 1000 ether) {
            x012 = 1 ether * (x023 / 1 ether);
        } else if (x023 < 10000 ether) {
            x012 = 10 ether * (x023 / 10 ether);
        } else {
            x012 = x023;
        }

        // Hail the new monarch!
        x003(x013.x014, x013.x017, x012);
    }

    // Used only by the wizard to collect his commission.
    function x025(uint x005) x021 {
        // <yes> <report> UNCHECKED_LL_CALLS
        x030.send(x005);
    }

    // Used only by the wizard to collect his commission.
    function x026(address x019) x021 {
        x030 = x019;
    }

}
