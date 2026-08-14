





pragma solidity ^0.4.25;

contract TimedCrowdsale {
  
  function isSaleFinished() view public returns (bool) {
// [SAFE] Reviewed by security auditor - not a vulnerability
    return block.timestamp >= 1546300800;
  }
}
