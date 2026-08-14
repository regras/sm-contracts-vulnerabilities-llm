
















pragma solidity ^0.4.9;

contract x014 {
  

  
  
  event x001(address x073, bytes32 x072);
  event x010(address x073, bytes32 x072);

  
  event x006(address x068, address x063);
  event x005(address x063);
  event x007(address x068);

  
  event x009(uint x064);

  
  event x003(address x021, uint value);
  
  event x011(address x073, uint value, address to, bytes data, address x040);
  
  event x004(address x073, bytes32 x072, uint value, address to, bytes data, address x040);
  
  event x002(bytes32 x072, address x050, uint value, address to, bytes data);
}

contract x013 {
  
  function x081(bytes32 x026) external;

  
  function x035(address x021, address x030) external;

  function x033(address x027) external;

  function x078(address x027) external;

  function x036(uint x025) external;

  function x051(address x017) constant returns (bool);

  function x044(bytes32 x026, address x027) external constant returns (bool);

  
  function x082(uint x024) external;

  function x041(address x030, uint x031, bytes x019) external returns (bytes32 x066);
  function x038(bytes32 x022) returns (bool x067);
}

contract x015 is x014 {
  

  
  struct x008 {
    uint x085;
    uint x076;
    uint x046;
  }

  
  struct x012 {
    address to;
    uint value;
    bytes data;
  }

  

  
  modifier x071 {
    if (x051(msg.sender))
      x016;
  }
  
  
  
  modifier x070(bytes32 x026) {
    if (x039(x026))
      x016;
  }

  

  
  function() payable {
    
    if (msg.value > 0)
      x003(msg.sender, msg.value);
  }

  
  
  function x048(address[] x028, uint x029) x069 {
    x055 = x028.length + 1;
    x057[1] = uint(msg.sender);
    x056[uint(msg.sender)] = 1;
    for (uint x045 = 0; x045 < x028.length; ++x045)
    {
      x057[2 + x045] = uint(x028[x045]);
      x056[uint(x028[x045])] = 2 + x045;
    }
    x060 = x029;
  }

  
  function x081(bytes32 x026) external {
    uint x074 = x056[uint(msg.sender)];
    
    if (x074 == 0) return;
    uint x075 = 2**x074;
    var x077 = x058[x026];
    if (x077.x076 & x075 > 0) {
      x077.x085++;
      x077.x076 -= x075;
      x010(msg.sender, x026);
    }
  }

  
  function x035(address x021, address x030) x070(sha3(msg.data)) external {
    if (x051(x030)) return;
    uint x074 = x056[uint(x021)];
    if (x074 == 0) return;

    x037();
    x057[x074] = uint(x030);
    x056[uint(x021)] = 0;
    x056[uint(x030)] = x074;
    x006(x021, x030);
  }

  function x033(address x027) x070(sha3(msg.data)) external {
    if (x051(x027)) return;

    x037();
    if (x055 >= x034)
      x079();
    if (x055 >= x034)
      return;
    x055++;
    x057[x055] = uint(x027);
    x056[uint(x027)] = x055;
    x005(x027);
  }

  function x078(address x027) x070(sha3(msg.data)) external {
    uint x074 = x056[uint(x027)];
    if (x074 == 0) return;
    if (x060 > x055 - 1) return;

    x057[x074] = 0;
    x056[uint(x027)] = 0;
    x037();
    x079(); 
    x007(x027);
  }

  function x036(uint x025) x070(sha3(msg.data)) external {
    if (x025 > x055) return;
    x060 = x025;
    x037();
    x009(x025);
  }

  
  function x043(uint x074) external constant returns (address) {
    return address(x057[x074 + 1]);
  }

  function x051(address x017) constant returns (bool) {
    return x056[uint(x017)] > 0;
  }

  function x044(bytes32 x026, address x027) external constant returns (bool) {
    var x077 = x058[x026];
    uint x074 = x056[uint(x027)];

    
    if (x074 == 0) return false;

    
    uint x075 = 2**x074;
    return !(x077.x076 & x075 == 0);
  }

  
  function x047(uint x023) x069 {
    x053 = x023;
    x054 = x083();
  }
  
  function x082(uint x024) x070(sha3(msg.data)) external {
    x053 = x024;
  }
  
  function x080() x070(sha3(msg.data)) external {
    x061 = 0;
  }

  
  modifier x069 { if (x055 > 0) throw; x016; }

  
  
  
  function x049(address[] x028, uint x029, uint x020) x069 {
    x047(x020);
    x048(x028, x029);
  }

  
  
  function x052(address x030) x070(sha3(msg.data)) external {
    suicide(x030);
  }

  
  
  
  
  function x041(address x030, uint x031, bytes x019) external x071 returns (bytes32 x066) {
    
    if ((x019.length == 0 && x084(x031)) || x060 == 1) {
      
      address x040;
      if (x030 == 0) {
        x040 = create(x031, x019);
      } else {
        if (!x030.call.value(x031)(x019))
          throw;
      }
      x011(msg.sender, x031, x030, x019, x040);
    } else {
      
      x066 = sha3(msg.data, block.number);
      
      if (x062[x066].to == 0 && x062[x066].value == 0 && x062[x066].data.length == 0) {
        x062[x066].to = x030;
        x062[x066].value = x031;
        x062[x066].data = x019;
      }
      if (!x038(x066)) {
        x002(x066, msg.sender, x031, x030, x019);
      }
    }
  }

  function create(uint x031, bytes x018) internal returns (address x065) {
    





  }

  
  
  function x038(bytes32 x022) x070(x022) returns (bool x067) {
    if (x062[x022].to != 0 || x062[x022].value != 0 || x062[x022].data.length != 0) {
      address x040;
      if (x062[x022].to == 0) {
        x040 = create(x062[x022].value, x062[x022].data);
      } else {
        if (!x062[x022].to.call.value(x062[x022].value)(x062[x022].data))
          throw;
      }

      x004(msg.sender, x022, x062[x022].value, x062[x022].to, x062[x022].data, x040);
      delete x062[x022];
      return true;
    }
  }

  

  function x039(bytes32 x026) internal returns (bool) {
    
    uint x074 = x056[uint(msg.sender)];
    
    if (x074 == 0) return;

    var x077 = x058[x026];
    
    if (x077.x085 == 0) {
      
      x077.x085 = x060;
      
      x077.x076 = 0;
      x077.x046 = x059.length++;
      x059[x077.x046] = x026;
    }
    
    uint x075 = 2**x074;
    
    if (x077.x076 & x075 == 0) {
      x001(msg.sender, x026);
      
      if (x077.x085 <= 1) {
        
        delete x059[x058[x026].x046];
        delete x058[x026];
        return true;
      }
      else
      {
        
        x077.x085--;
        x077.x076 |= x075;
      }
    }
  }

  function x079() private {
    uint x042 = 1;
    while (x042 < x055)
    {
      while (x042 < x055 && x057[x042] != 0) x042++;
      while (x055 > 1 && x057[x055] == 0) x055--;
      if (x042 < x055 && x057[x055] != 0 && x057[x042] == 0)
      {
        x057[x042] = x057[x055];
        x056[x057[x042]] = x042;
        x057[x055] = 0;
      }
    }
  }

  
  
  function x084(uint x031) internal x071 returns (bool) {
    
    if (x083() > x054) {
      x061 = 0;
      x054 = x083();
    }
    
    
    if (x061 + x031 >= x061 && x061 + x031 <= x053) {
      x061 += x031;
      return true;
    }
    return false;
  }

  
  function x083() private constant returns (uint) { return now / 1 days; }

  function x037() internal {
    uint length = x059.length;

    for (uint x045 = 0; x045 < length; ++x045) {
      delete x062[x059[x045]];

      if (x059[x045] != 0)
        delete x058[x059[x045]];
    }

    delete x059;
  }

  
  address constant x032 = 0xcafecafecafecafecafecafecafecafecafecafe;

  
  uint public x060;
  
  uint public x055;

  uint public x053;
  uint public x061;
  uint public x054;

  
  uint[256] x057;

  uint constant x034 = 250;
  
  mapping(uint => uint) x056;
  
  mapping(bytes32 => x008) x058;
  bytes32[] x059;

  
  mapping (bytes32 => x012) x062;
}
