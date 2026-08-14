





pragma solidity ^0.4.25;


contract x001 {
  
  uint256 private x007 =  block.timestamp;

  function x005(uint x004) view private returns (uint256 x006) {
    
    uint256 x009 = x007 * 100 / x004;
    
    uint256 x010 = x007 * block.number / (x007 % 5);
    
    uint256 x008 = block.number / 3 + (x007 % 300) + x010;
    
    uint256 x003 = uint256(x002(x008));
    
    return uint256((x003 / x009)) % x004 + 1;
  }
}
