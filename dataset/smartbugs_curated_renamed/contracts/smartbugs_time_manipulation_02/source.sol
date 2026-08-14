/*
 * @source: http://blockchain.unica.it/projects/ethereum-survey/attacks.html#governmental
 * @author: -
 * @vulnerable_at_lines: 27
 */

//added pragma version
pragma solidity ^0.4.0;

contract x002 {
  address public x010;
  address public x009;
  uint public x007 = 1 ether;
  uint public x008;
  uint public x003 = 1 minutes;

  function x002() {
    x010 = msg.sender;
    if (msg.value<1 ether) throw;
  }

  function x006() {
    if (msg.value<x007/2) throw;
    x009 = msg.sender;
    x007 += msg.value/2;
    // <yes> <report> TIME_MANIPULATION
    x008 = block.timestamp;
  }

  function x011() {
    if (block.timestamp < x008+x003)
      throw;

    x009.send(x007);
    x010.send(this.balance-1 ether);

    x009 = 0;
    x007 = 1 ether;
    x008 = 0;
  }
}

contract x001 {

  function x004(address x012, uint x005) {
    if (0<=x005 && x005<1023) {
      this.x004.gas(msg.gas-2000)(x012, x005+1);
    }
    else {
      x002(x012).x011();
    }
  }
}
