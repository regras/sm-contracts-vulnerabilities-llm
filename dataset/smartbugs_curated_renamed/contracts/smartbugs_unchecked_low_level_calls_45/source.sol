/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 18
 */

pragma solidity ^0.4.16;

contract x001 {
    address x002 = 0xc63e7b1DEcE63A77eD7E4Aeef5efb3b05C81438D;
    
    // this can make OVER 9,000 OLD FUCKS
    // (just pass in 129)
    function x004(uint32 number) {
        uint32 x003;
        for (x003 = 0; x003 < number; x003++) {
            // <yes> <report> UNCHECKED_LL_CALLS
            x002.call(bytes4(sha3("giveBlockReward()")));
        }
    }
}