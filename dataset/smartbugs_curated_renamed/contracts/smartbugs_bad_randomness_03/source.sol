/*
 * @source: https://capturetheether.com/challenges/lotteries/x003-the-random-number/
 * @author: Steve Marx
 * @vulnerable_at_lines: 15
 */

pragma solidity ^0.4.21;

contract x001 {
    uint8 x002;

    function x001() public payable {
        require(msg.value == 1 ether);
        // <yes> <report> BAD_RANDOMNESS
        x002 = uint8(keccak256(block.blockhash(block.number - 1), now));
    }

    function x004() public view returns (bool) {
        return address(this).balance == 0;
    }

    function x003(uint8 x005) public payable {
        require(msg.value == 1 ether);

        if (x005 == x002) {
            msg.sender.transfer(2 ether);
        }
    }
}
