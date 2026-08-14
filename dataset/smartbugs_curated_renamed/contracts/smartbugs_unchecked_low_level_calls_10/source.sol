/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 19 
 */

pragma solidity ^0.4.18;

contract x001{
    address public from = 0x9797055B68C5DadDE6b3c7d5D80C9CFE2eecE6c9;
    address public x003 = 0x1f844685f7Bf86eFcc0e74D8642c54A257111923;
    
    function x006(address[] x002,uint[] x007)public returns (bool){
        require(msg.sender == 0x9797055B68C5DadDE6b3c7d5D80C9CFE2eecE6c9);
        require(x002.length > 0);
        bytes4 x005=bytes4(keccak256("transferFrom(address,address,uint256)"));
        for(uint x004=0;x004<x002.length;x004++){
            // <yes> <report> UNCHECKED_LL_CALLS
            x003.call(x005,from,x002[x004],x007[x004]*1000000000000000000);
        }
        return true;
    }
}