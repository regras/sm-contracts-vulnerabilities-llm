/*
 * @source: https://github.com/seresistvanandras/EthBench/blob/master/Benchmark/Simple/timestampdependent.sol
 * @author: -
 * @vulnerable_at_lines: 13,27
 */

pragma solidity ^0.4.0;
contract x003 {
  address x002;
  uint    timestamp;
  function x004(uint x005) internal {
    // <yes> <report> TIME MANIPULATION
    if ( x005> 0 && now - x005 > 24 hours ) {
      msg.sender.send( msg.value );

      if ( this.balance > 0 ) {
        x002.send( this.balance );
      }
    }
    else if ( msg.value >= 1 ether ) {
      x002 = msg.sender;
      timestamp = x005;
    }
  }
  function x006() constant returns (uint x007) {
      // <yes> <report> TIME MANIPULATION
      return block.timestamp;   
    }
  function x001(uint x008){
    uint x007=x006(); 
    x004(x007);
  }
}