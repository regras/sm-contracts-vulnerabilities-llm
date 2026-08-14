/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/weak_randomness/random_number_generator.sol
 * @author: -
 * @vulnerable_at_lines: 12,18,20,22
 */

pragma solidity ^0.4.25;

// Based on TheRun contract deployed at 0xcac337492149bDB66b088bf5914beDfBf78cCC18.
contract x001 {
  // <yes> <report> BAD_RANDOMNESS
  uint256 private x007 =  block.timestamp;

  function x005(uint x004) view private returns (uint256 x006) {
    // Get the best x008 for randomness
    uint256 x009 = x007 * 100 / x004;
    // <yes> <report> BAD_RANDOMNESS
    uint256 x010 = x007 * block.number / (x007 % 5);
    // <yes> <report> BAD_RANDOMNESS
    uint256 x008 = block.number / 3 + (x007 % 300) + x010;
    // <yes> <report> BAD_RANDOMNESS
    uint256 x003 = uint256(x002(x008));
    // Random number between 1 and x004
    return uint256((x003 / x009)) % x004 + 1;
  }
}
