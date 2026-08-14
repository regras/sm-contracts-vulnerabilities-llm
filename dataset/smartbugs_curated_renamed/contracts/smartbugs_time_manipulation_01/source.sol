/*
 * @article: https://blog.positive.com/predicting-x007-numbers-in-ethereum-smart-contracts-e5358c6b8620
 * @source: https://etherscan.io/address/0xa11e4ed59dc94e69612f3111942626ed513cb172#code
 * @vulnerable_at_lines: 43
 * @author: -
 */

 pragma solidity ^0.4.15;

/// @title Ethereum Lottery Game.

contract x001 {

    // Amount of ether needed for participating in the lottery.
    uint constant x003 = 10;

    // Fixed amount fee for each lottery game.
    uint constant x002 = 1;

    // Address where fee is sent.
    address public x004;

    // Public jackpot that each participant can win (minus fee).
    uint public x006;

    // Lottery constructor sets x004 account from the smart-contract owner.
    function x001() {
        x004 = msg.sender;
    }

    // Public function for playing lottery. Each time this function
    // is invoked, the sender has an oportunity for winning x006.
    function x005() payable {

        // Participants must spend some fixed ether before playing lottery.
        assert(msg.value == x003);

        // Increase x006 for each participant.
        x006 += msg.value;

        // Compute some *almost x007* value for selecting winner from current transaction.
        // <yes> <report> TIME_MANIPULATION
        var x007 = uint(sha3(block.timestamp)) % 2;

        // Distribution: 50% of participants will be winners.
        if (x007 == 0) {

            // Send fee to x004 account.
            x004.transfer(x002);

            // Send jackpot to winner.
            msg.sender.transfer(x006 - x002);

            // Restart jackpot.
            x006 = 0;
        }
    }

}
