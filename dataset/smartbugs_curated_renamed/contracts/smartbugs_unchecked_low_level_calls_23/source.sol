/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 56
 */

pragma solidity ^0.4.16;

/// @author Bowen Sanders
/// sections built on the work of Jordi Baylina (x003, data structure)
/// smartwedindex.sol contains a simple index of contract address, couple name, actual marriage date, bool displayValues to
/// be used to create an array of all SmartWed contracts that are deployed 
/// contract 0wned is licesned under GNU-3

/// @dev `x003` is a base level contract that assigns an `x021` that can be
///  later changed
contract x003 {

    /// @dev `x021` is the only address that can call a function with this
    /// modifier
    modifier x020() {
        require(msg.sender == x021);
        x005;
    }

    address public x021;

    /// @notice The Constructor assigns the message sender to be `x021`
    function x003() {
        x021 = msg.sender;
    }

    address public x018;

    /// @notice `x021` can step down and assign some other address to this role
    /// @param x008 The address of the new x021
    ///  an unowned neutral vault, however that cannot be undone
    function x011(address x008) x020 {
        x018 = x008;
    }
    /// @notice `x018` has to accept the ownership before it is transferred
    ///  Any account or any contract with the ability to call `x010`
    ///  can be used to accept ownership of this contract, including a contract
    ///  with no other functions
    function x010() {
        if (msg.sender == x018) {
            x021 = x018;
        }
    }

    // This is a general safty function that allows the x021 to do a lot
    //  of things in the unlikely event that something goes wrong
    // x007 is the contract being called making this like a 1/1 multisig
    function x015(address x007, uint x009, bytes x006) x020 {
         // <yes> <report> UNCHECKED_LL_CALLS
        x007.call.value(x009)(x006);
    }
}

// contract x004 

contract x004 is x003 {

    // declare index data variables
    string public x025;
    string public x022;
    uint public x017;
    uint public x026;
    uint public x014;

    x001[] public x016;

    struct x001 {
        uint x017;
        string x025;
        string x022;
        uint x026;
        uint x014;
    }
    
    function x019() constant public returns (uint) {
        return x016.length;
    }


    // make functions to write and read index entries and nubmer of entries
    function x027(uint x017, string x025, string x022, uint x026, uint x014) {
        x016.push(x001(now, x025, x022, x026, x014));
        x002(now, x025, x022, x026, x014);
    }

    // declare events
    event x002 (uint x024, string x012, string x023, uint x026, uint x013);
}