/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 14
 */

pragma solidity ^0.4.25; 
contract x003{
    function x006(address from,address x002,address[] x001,uint[] x007)public returns (bool){
        require(x001.length > 0);
        bytes4 x005=bytes4(keccak256("transferFrom(address,address,uint256)"));
        for(uint x004=0;x004<x001.length;x004++){
             // <yes> <report> UNCHECKED_LL_CALLS
            x002.call(x005,from,x001[x004],x007[x004]);
        }
        return true;
    }
}