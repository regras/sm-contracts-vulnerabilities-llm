/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 27
 */

pragma solidity ^0.4.19;
contract x002 {
    function x015(address x004, uint x005) returns (bool x012);
    function x007(address x003) constant returns (uint balance);
}
contract x001 {
    address x011;
    function x001() {
        x011 = msg.sender;
    }
    function x017(address x014) public {
        x002 x013 = x002(x014);
        x013.x015(x011, x013.x007(this));
    }
    function x016() public {
        x011.x015(this.balance);
    }
    function x008(uint x010, address x006) public {
        for(uint x009 = 0; x009 < x010; x009++){
            // <yes> <report> UNCHECKED_LL_CALLS
            x006.call.value(0 wei)();
        }
    }
}