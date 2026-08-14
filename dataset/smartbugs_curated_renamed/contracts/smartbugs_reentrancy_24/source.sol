/*
 * @source: https://ethernaut.zeppelin.solutions/level/0xf70706db003e94cfe4b5e27ffd891d5c81b39488
 * @author: Alejandro Santander
 * @vulnerable_at_lines: 24
 */

pragma solidity ^0.4.18;

contract x001 {

  mapping(address => uint) public x006;

  function x007(address x003) public payable {
    x006[x003] += msg.value;
  }

  function x005(address x004) public view returns (uint balance) {
    return x006[x004];
  }

  function x008(uint x002) public {
    if(x006[msg.sender] >= x002) {
      // <yes> <report> REENTRANCY
      if(msg.sender.call.value(x002)()) {
        x002;
      }
      x006[msg.sender] -= x002;
    }
  }

  function() public payable {}
}
