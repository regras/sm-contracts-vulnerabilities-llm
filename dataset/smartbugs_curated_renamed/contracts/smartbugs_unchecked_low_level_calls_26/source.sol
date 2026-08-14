/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 55
 */

pragma solidity ^0.4.16;

/// @author Jordi Baylina
/// Auditors: Griff Green & psdev
/// @notice Based on http://hudsonjameson.com/ethereummarriage/
/// License: GNU-3

/// @dev `x006` is a base level contract that assigns an `x033` that can be
///  later changed
contract x006 {

    /// @dev `x033` is the only address that can call a function with this
    /// modifier
    modifier x032() {
        require(msg.sender == x033);
        x007;
    }

    address public x033;

    /// @notice The Constructor assigns the message sender to be `x033`
    function x006() {
        x033 = msg.sender;
    }

    address public x029;

    /// @notice `x033` can step down and assign some other address to this role
    /// @param x010 The address of the new x033
    ///  an unowned neutral vault, however that cannot be undone
    function x018(address x010) x032 {
        x029 = x010;
    }
    /// @notice `x029` has to accept the ownership before it is transferred
    ///  Any account or any contract with the ability to call `x016`
    ///  can be used to accept ownership of this contract, including a contract
    ///  with no other functions
    function x016() {
        if (msg.sender == x029) {
            x033 = x029;
        }
    }

    // This is a general safty function that allows the x033 to do a lot
    //  of things in the unlikely event that something goes wrong
    // x009 is the contract being called making this like a 1/1 multisig
    function x022(address x009, uint x014, bytes x008) x032 {
         // <yes> <report> UNCHECKED_LL_CALLS
        x009.call.value(x014)(x008);
    }
}


contract x003 is x006
{
    // x003 data variables
    string public x034;
    string public x035;
    uint public x024;
    string public x025;
    string public x042;

    x001[] public x023;
    x004[] public x026;

    struct x001 {
        uint x020;
        string x027;
        string x021;
        string x041;
    }

    struct x004 {
        uint x020;
        string x028;
        string x040;
        string x041;
        uint value;
    }

    modifier x017 {
        require(sha3(x025) == sha3("Married"));
        x007;
    }

    //Set Owner
    function x003(address x011) {
        x033 = x011;
    }

    function x030() constant public returns (uint) {
        return x023.length;
    }

    function x031() constant public returns (uint) {
        return x026.length;
    }

    // Create initial marriage contract
    function x019(
        string x012,
        string x013,
        string x015,
        string x041) x032
    {
        require(x023.length == 0);
        x034 = x012;
        x035 = x013;
        x024 = now;
        x042 = x015;
        x025 = "Married";
        x023.push(x001(now, "x003", x042, x041));
        x002("Marrigage", x042, x041);
    }

    // Set the marriage x039 if it changes
    function x038(string x039, string x041) x032
    {
        x025 = x039;
        x037("Changed Status", x039, x041);
    }

    // Set the IPFS hash of the image of the couple
    function x037(string x027, string x021, string x041) x032 x017
    {
        x023.push(x001(now, x027, x021, x041));
        x002(x027, x021, x041);
    }

    function x036(string x028, string x040, string x041) payable x017 {
        if (msg.value > 0) {
            x033.transfer(this.balance);
        }
        x026.push(x004(now, x028, x040, x041, msg.value));
        x005(x028, x040, x041, msg.value);
    }


    // Declare event structure
    event x002(string x027, string x021, string x041);
    event x005(string x027, string x021, string x041, uint value);
}