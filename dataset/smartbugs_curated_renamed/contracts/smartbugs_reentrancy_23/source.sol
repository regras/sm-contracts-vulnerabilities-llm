/*
 * @source: https://github.com/SmartContractSecurity/SWC-registry/blob/master/test_cases/reentracy/modifier_reentrancy.sol
 * @author: - 
 * @vulnerable_at_lines: 15
 */

pragma solidity ^0.4.24;

contract x002 {
  mapping (address => uint) public x012;
  string constant x009 = "Nu Token";

  //If a contract has a zero balance and supports the x011 give them some x011
  // <yes> <report> REENTRANCY
  function x005() x008 x010  public{
    x012[msg.sender] += 20;
  }

  //Checks that the contract responds the way we want
  modifier x010() {
    require(keccak256(x004.encodePacked("Nu Token")) == x001(msg.sender).x010());
    x003;
  }
  //Checks that the caller has a zero balance
  modifier x008 {
      require(x012[msg.sender] == 0);
      x003;
  }
}

contract x001{
    function x010() external pure returns(bytes32){
        return(keccak256(x004.encodePacked("Nu Token")));
    }
}

contract x006{ //An example of a contract that breaks the contract above.
    bool x007;
    function x010() external returns(bytes32){
        if(!x007){
            x007 = true;
            x002(msg.sender).x005();
        }
        return(keccak256(x004.encodePacked("Nu Token")));
    }
    function call(address x011) public{
        x002(x011).x005();
    }
}
