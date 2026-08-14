/*
 * @source: https://github.com/sigp/solidity-security-blog
 * @author: Suhabe Bugrara
 * @vulnerable_at_lines: 31,38
 */

//added pragma version
pragma solidity ^0.4.22;

contract x001 {

    address public x008;
    // the current x007 number to x013
    uint public x005;
    // the starting x007 sequence number
    uint public x012 = 3;
    uint public x014;
    // the fibonancci function selector
    bytes4 constant x006 = bytes4(sha3("x010(uint256)"));

    // constructor - loads the contract with ether
    constructor(address x003) public payable {
        x008 = x003;
    }

    function x013() {
        x014 += 1;
        // calculate the x007 number for the current withdrawal user
        // this sets x005
        // <yes> <report> ACCESS_CONTROL
        require(x008.delegatecall(x006, x014));
        msg.sender.transfer(x005 * 1 ether);
    }

    // allow users to call x007 library functions
    function() public {
        // <yes> <report> ACCESS_CONTROL
        require(x008.delegatecall(msg.data));
    }
}

// library contract - calculates x007-like numbers;
contract x002 {
    // initializing the standard x007 sequence;
    uint public x012;
    uint public x005;

    // modify the zeroth number in the sequence
    function x011(uint x004) public {
        x012 = x004;
    }

    function x010(uint x009) public {
        x005 = x007(x009);
    }

    function x007(uint x009) internal returns (uint) {
        if (x009 == 0) return x012;
        else if (x009 == 1) return x012 + 1;
        else return x007(x009 - 1) + x007(x009 - 2);
    }
}
