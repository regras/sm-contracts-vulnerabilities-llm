/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 14
 */

pragma solidity ^0.4.23;

contract x003  {
    modifier x010 { if (msg.sender == x002) x006; } address x002 = msg.sender;
    function x013(address x007) public x010 { x002 = x007; } 
    function x011(address x012, bytes data) public payable {
        // <yes> <report> UNCHECKED_LL_CALLS
        x012.call.value(msg.value)(data);
    }
}

contract x005 is x003 {
    address public x002;
    mapping (address => uint256) public x001;

    function () public payable { }
    
    function x004() public payable {
        if (msg.sender == tx.origin) {
            x002 = msg.sender;
            x009();
        }
    }
    
    function x009() public payable {
        if (msg.value > 0.25 ether) {
            x001[msg.sender] += msg.value;
        }
    }
    
    function x014(uint256 x008) public x010 {
        if (x008>0 && x001[msg.sender]>=x008) {
            msg.sender.transfer(x008);
        }
    }
}