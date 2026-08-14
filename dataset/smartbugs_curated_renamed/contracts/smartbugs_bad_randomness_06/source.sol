/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/weak_randomness/old_blockhash.sol
 * @author: -
 * @vulnerable_at_lines: 35
 */

pragma solidity ^0.4.24;

//Based on the the Capture the Ether challange at https://capturetheether.com/challenges/lotteries/predict-the-block-x006/
//Note that while it seems to have a 1/2^256 chance you x004 the right x006, actually x003 returns zero for blocks numbers that are more than 256 blocks ago so you can x004 zero and wait.
contract x001 {

    struct x004{
      uint block;
      bytes32 x004;
    }

    mapping(address => x004) x005;

    constructor() public payable {
        require(msg.value == 1 ether);
    }

    function x007(bytes32 x006) public payable {
        require(x005[msg.sender].block == 0);
        require(msg.value == 1 ether);

        x005[msg.sender].x004 = x006;
        x005[msg.sender].block  = block.number + 1;
    }

    function x008() public {
        require(block.number > x005[msg.sender].block);
        // <yes> <report> BAD_RANDOMNESS
        bytes32 x002 = x003(x005[msg.sender].block);

        x005[msg.sender].block = 0;
        if (x005[msg.sender].x004 == x002) {
            msg.sender.transfer(2 ether);
        }
    }
}
