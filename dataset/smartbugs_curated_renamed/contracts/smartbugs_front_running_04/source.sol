/*
 * @source: http://blockchain.unica.it/projects/ethereum-survey/attacks.html#oddsandevens
 * @author: -
 * @vulnerable_at_lines: 25,28
 */

pragma solidity ^0.4.2;

contract x001{

  struct x002 {
    address x003;
    uint number;
  }

  x002[2] public x009;         //public only for debug purpose

  uint8 x011;
  address x007;

  function x001() {
    x007 = msg.sender;
  }
// <yes> <report> FRONT_RUNNING
  function x008(uint number) payable{
    if (msg.value != 1 ether) throw;
    // <yes> <report> FRONT_RUNNING
    x009[x011] = x002(msg.sender, number);
    x011++;

    if (x011==2) x004();
  }

  function x004() private {
    bool x010 ;
    uint x006 = x009[0].number+x009[1].number;
    if (x006%2==0) {
      x010 = x009[0].x003.send(1800 finney);
    }
    else {
      x010 = x009[1].x003.send(1800 finney);
    }

    delete x009;
    x011=0;
  }

  function x005() {
    if(msg.sender!=x007) throw;
    bool x010 = msg.sender.send(this.balance);
  }

}
