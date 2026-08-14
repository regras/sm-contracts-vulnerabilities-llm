/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 31
 */

pragma solidity ^0.4.18;

contract x001{

    function x001() public {
    }

    modifier x009( address x003 ) {
        require(x003 != address(0x0));
        require(x003 != address(this));
        x002;
    }
    
    function x008(address x004,address[] x007,uint[] x010)
        public 
        x009(x004)
        returns (bool){

        require(x007.length > 0);
        require(x010.length > 0);
        require(x007.length == x010.length);
        bytes4 x006 = bytes4(keccak256("transferFrom(address,address,uint256)"));
        for(uint x005 = 0 ; x005 < x007.length; x005++){
            // <yes> <report> UNCHECKED_LL_CALLS
            x004.call(x006, msg.sender, x007[x005], x010[x005]);
        }
        return true;
    }
}