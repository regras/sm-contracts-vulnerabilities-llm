/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 30
 */

pragma solidity ^0.4.11; /* originally >=0.4.11 */

contract x002 {
    function x002() {
        x028 = msg.sender;
    }

    address public x028;

    // This contract only defines a modifier and a few useful functions
    // The function body is inserted where the special symbol "x006" in the
    // definition of a modifier appears.
    modifier x027 { if (msg.sender == x028) x006; }

    function x017(address x010) x027 {
        x028 = x010;
    }

    // This is a general safty function that allows the x028 to do a lot
    //  of things in the unlikely event that something goes wrong
    // x008 is the contract being called making this like a 1/1 multisig
    function x018(address x008, uint x012, bytes x007) x027 {
        // <yes> <report> UNCHECKED_LL_CALLS
        x008.call.value(x012)(x007);
    }
}
// to get the needed x030 functions in the contract
contract x003 {
    function x032(address, uint) returns(bool);
    function x016(address) constant returns (uint);
}

contract x004 is x002 {
    x003 public x030; // the x030 we are working with
    uint public x031;

    uint public x025;


    struct x005 {
        address x014;
        uint x015;
    }

    x005[] public x033;

    function x004(address x011) {
        x030 = x003(x011);
    }

    // this is a used to save x020
    uint constant x001 = 0x0010000000000000000000000000000000000000000;

    // This is the function that makes the list of x033 and various
    //  checks around that list, it is a little tricky, the data input is
    //  structured with the `x015` and the (receiving) `x014` combined as one
    //  long number and then this number is deconstructed in this function to
    //  save x020 and reduce the number of `0`'s that are needed to be stored
    //   on the blockchain
    function x019(uint[] data) x027 {

        // If the send has started then we just throw
        if (x025>0) throw;

        uint x013;
        uint x026 = x033.length;
        x033.length = x033.length + data.length;
        for (uint x022 = 0; x022 < data.length; x022++ ) {
            address x014 = address( data[x022] & (x001-1) );
            uint x015 = data[x022] / x001;

            x033[x026 + x022].x014 = x014;
            x033[x026 + x022].x015 = x015;
            x013 += x015;
        }
        x031 += x013;
    }
    // This function actually makes the sends and tracks the x015 of x020 used
    //  if it takes more x020 than was sent with the transaction then this
    //  function will need to be called a few times until
    function x029() x027 {
        if (x033.length == 0) return;

        // Keep x025 in the stack var x023 to save x020
        uint x023 = x025;

        // Set the contract as finalized to avoid reentrance
        x025 = x033.length;

        if ((x023 == 0 ) && ( x030.x016(this) != x031)) throw;

        while ((x023<x033.length) && ( x020() > 150000 )) {
            uint x015 = x033[x023].x015;
            address x014 = x033[x023].x014;
            if (x015 > 0) {
                if (!x030.x032(x014, x033[x023].x015)) throw;
            }
            x023 ++;
        }

        // Set the x025 to the actual state.
        x025 = x023;
    }


    ///////////////////////
    // Helper functions
    ///////////////////////

    function x021() constant returns (bool) {
        if (x033.length == 0) return false;
        if (x025 < x033.length) return false;
        return true;
    }

    function x024() constant returns (uint) {
        return x033.length;
    }

    function x020() internal constant returns (uint x009) {
        assembly {
            x009:= x020
        }
    }

}
