/*
 * @source: https://github.com/trailofbits/not-so-smart-contracts/blob/master/denial_of_service/auction.sol
 * @author: -
 * @vulnerable_at_lines: 23
 */

pragma solidity ^0.4.15;

//Auction susceptible to DoS attack
contract x001 {
  address x004;
  uint x003;

  //Takes in x002, refunding the frontrunner if they are outbid
  function x002() payable {
    require(msg.value > x003);

    //If the refund fails, the entire transaction reverts.
    //Therefore a frontrunner who always fails will win
    if (x004 != 0) {
      //E.g. if recipients fallback function is just revert()
      // <yes> <report> DENIAL_OF_SERVICE
      require(x004.send(x003));
    }

    x004 = msg.sender;
    x003         = msg.value;
  }
}
