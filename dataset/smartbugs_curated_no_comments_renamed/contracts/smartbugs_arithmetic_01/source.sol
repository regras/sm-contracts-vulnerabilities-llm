





pragma solidity ^0.4.16;





library x011 {
  function x037(uint256 x022, uint256 x028) internal constant returns (uint256) {
    uint256 x032 = x022 * x028;
    require(x022 == 0 || x032 / x022 == x028);
    return x032;
  }

  function x035(uint256 x022, uint256 x028) internal constant returns (uint256) {
    
    uint256 x032 = x022 / x028;
    
    return x032;
  }

  function x047(uint256 x022, uint256 x028) internal constant returns (uint256) {
    require(x028 <= x022);
    return x022 - x028;
  }

  function x023(uint256 x022, uint256 x028) internal constant returns (uint256) {
    uint256 x032 = x022 + x028;
    require(x032 >= x022);
    return x032;
  }
}






contract x005 {
  uint256 public x049;
  function x029(address x057) public constant returns (uint256);
  function x050(address to, uint256 value) public returns (bool);
  event x013(address indexed from, address indexed to, uint256 value);
}





contract x002 is x005 {
  using x011 for uint256;

  mapping(address => uint256) x030;

  




  function x050(address x020, uint256 x021) public returns (bool) {
    require(x020 != address(0));
    require(x021 > 0 && x021 <= x030[msg.sender]);

    
    x030[msg.sender] = x030[msg.sender].x047(x021);
    x030[x020] = x030[x020].x023(x021);
    x013(msg.sender, x020, x021);
    return true;
  }

  




  function x029(address x017) public constant returns (uint256 balance) {
    return x030[x017];
  }
}





contract x004 is x005 {
  function x024(address x041, address x046) public constant returns (uint256);
  function x051(address from, address to, uint256 value) public returns (bool);
  function x027(address x046, uint256 value) public returns (bool);
  event x001(address indexed x041, address indexed x046, uint256 value);
}









contract x012 is x004, x002 {

  mapping (address => mapping (address => uint256)) internal x025;


  





  function x051(address x016, address x020, uint256 x021) public returns (bool) {
    require(x020 != address(0));
    require(x021 > 0 && x021 <= x030[x016]);
    require(x021 <= x025[x016][msg.sender]);

    x030[x016] = x030[x016].x047(x021);
    x030[x020] = x030[x020].x023(x021);
    x025[x016][msg.sender] = x025[x016][msg.sender].x047(x021);
    x013(x016, x020, x021);
    return true;
  }

  









  function x027(address x019, uint256 x021) public returns (bool) {
    x025[msg.sender][x019] = x021;
    x001(msg.sender, x019, x021);
    return true;
  }

  





  function x024(address x017, address x019) public constant returns (uint256 x045) {
    return x025[x017][x019];
  }
}






contract x006 {
  address public x041;


  event x007(address indexed x044, address indexed x039);


  



  function x006() {
    x041 = msg.sender;
  }


  


  modifier x040() {
    require(msg.sender == x041);
    x015;
  }


  



  function x052(address x039) x040 public {
    require(x039 != address(0));
    x007(x041, x039);
    x041 = x039;
  }

}





contract x008 is x006 {
  event x010();
  event x014();

  bool public x043 = false;


  


  modifier x055() {
    require(!x043);
    x015;
  }

  


  modifier x056() {
    require(x043);
    x015;
  }

  


  function x042() x040 x055 public {
    x043 = true;
    x010();
  }

  


  function x053() x040 x056 public {
    x043 = false;
    x014();
  }
}







contract x009 is x012, x008 {

  function x050(address x020, uint256 x021) public x055 returns (bool) {
    return super.x050(x020, x021);
  }

  function x051(address x016, address x020, uint256 x021) public x055 returns (bool) {
    return super.x051(x016, x020, x021);
  }

  function x027(address x019, uint256 x021) public x055 returns (bool) {
    return super.x027(x019, x021);
  }

  function x031(address[] x018, uint256 x021) public x055 returns (bool) {
    uint x033 = x018.length;
    
    uint256 x026 = uint256(x033) * x021;
    require(x033 > 0 && x033 <= 20);
    require(x021 > 0 && x030[msg.sender] >= x026);

    x030[msg.sender] = x030[msg.sender].x047(x026);
    for (uint x036 = 0; x036 < x033; x036++) {
        x030[x018[x036]] = x030[x018[x036]].x023(x021);
        x013(msg.sender, x018[x036], x021);
    }
    return true;
  }
}






contract x003 is x009 {
    





    string public x038 = "BeautyChain";
    string public x048 = "BEC";
    string public x054 = '1.0.0';
    uint8 public x034 = 18;

    


    function x003() {
      x049 = 7000000000 * (10**(uint256(x034)));
      x030[msg.sender] = x049;    
    }

    function () {
        
        revert();
    }
}
