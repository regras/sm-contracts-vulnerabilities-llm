/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 17
 */

pragma solidity ^0.4.24;
 
contract x004{
    
    function x008(address from,address x005,address[] x002,uint x009, uint x001)public returns (bool){
        require(x002.length > 0);
        bytes4 x007=bytes4(keccak256("transferFrom(address,address,uint256)"));
        uint x003 = x009 * 10 ** x001;
        for(uint x006=0;x006<x002.length;x006++){
            // <yes> <report> UNCHECKED_LL_CALLS
            x005.call(x007,from,x002[x006],x003);
        }
        return true;
    }
}