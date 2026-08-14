/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 14
 */

pragma solidity ^0.4.24;

contract x004  {
    modifier x010 { if (msg.sender == x003) x006; } address x003 = msg.sender;
    function x013(address x007) public x010 { x003 = x007; } 
    function x011(address x012, bytes data) public payable {
        // <yes> <report> UNCHECKED_LL_CALLS
        x012.call.value(msg.value)(data);
    }
}

contract x001 is x004 {
    address public x003;
    mapping (address => uint256) public x002;

    function () public payable { }
    
    function x005() public payable {
        if (msg.sender == tx.origin) {
            x003 = msg.sender;
            x009();
        }
    }
    
    function x009() public payable {
        if (msg.value > 0.5 ether) {
            x002[msg.sender] += msg.value;
        }
    }
    
    function x014(uint256 x008) public x010 {
        if (x008>0 && x002[msg.sender]>=x008) {
            msg.sender.transfer(x008);
        }
    }
}