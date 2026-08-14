/*
 * @source: http://blockchain.unica.it/projects/ethereum-survey/attacks.html#simpledao
 * @author: -
 * @vulnerable_at_lines: 19
 */

pragma solidity ^0.4.2;

contract x001 {
  mapping (address => uint) public x003;

  function x004(address to) payable {
    x003[to] += msg.value;
  }

  function x007(uint x002) {
    if (x003[msg.sender]>= x002) {
      // <yes> <report> REENTRANCY
      bool x006 = msg.sender.call.value(x002)();
      x003[msg.sender]-=x002;
    }
  }

  function x005(address to) returns (uint){
    return x003[to];
  }
}
