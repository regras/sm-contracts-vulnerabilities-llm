/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 16
 */

pragma solidity ^0.4.18;

contract x001{
    
    function x006(address from,address x003,address[] x002,uint[] x007)public returns (bool){
        require(x002.length > 0);
        bytes4 x005=bytes4(keccak256("transferFrom(address,address,uint256)"));
        for(uint x004=0;x004<x002.length;x004++){
            // <yes> <report> UNCHECKED_LL_CALLS
            x003.call(x005,from,x002[x004],x007[x004]);
        }
        return true;
    }
}