/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 16
 */

pragma solidity ^0.4.24;
 
contract x002{
    
    function x006(address from,address x003,address[] x001,uint x007)public returns (bool){
        require(x001.length > 0);
        bytes4 x005=bytes4(keccak256("transferFrom(address,address,uint256)"));
        for(uint x004=0;x004<x001.length;x004++){
             // <yes> <report> UNCHECKED_LL_CALLS
            x003.call(x005,from,x001[x004],x007);
        }
        return true;
    }
}