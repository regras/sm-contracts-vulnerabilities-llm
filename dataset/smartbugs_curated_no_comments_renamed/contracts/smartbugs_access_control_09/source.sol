
















pragma solidity 0.4.9; 

contract x015 {
  

  
  
  event x001(address x075, bytes32 x074);
  event x010(address x075, bytes32 x074);

  
  event x006(address x071, address x066);
  event x005(address x066);
  event x007(address x071);

  
  event x009(uint x067);

  
  event x003(address x022, uint value);
  
  event x011(address x075, uint value, address to, bytes data, address x043);
  
  event x004(address x075, bytes32 x074, uint value, address to, bytes data, address x043);
  
  event x002(bytes32 x074, address x053, uint value, address to, bytes data);
}

contract x014 {
  
  function x083(bytes32 x027) external;

  
  function x038(address x022, address x031) external;

  function x034(address x028) external;

  function x080(address x028) external;

  function x039(uint x026) external;

  function x054(address x018) constant returns (bool);

  function x047(bytes32 x027, address x028) external constant returns (bool);

  
  function x084(uint x025) external;

  function x044(address x031, uint x032, bytes x020) external returns (bytes32 x069);
  function x041(bytes32 x023) returns (bool x070);
}

contract x016 is x015 {
  

  
  struct x008 {
    uint x088;
    uint x078;
    uint x049;
  }

  
  struct x012 {
    address to;
    uint value;
    bytes data;
  }

  

  
  modifier x073 {
    if (x054(msg.sender))
      x017;
  }
  
  
  
  modifier x072(bytes32 x027) {
    if (x042(x027))
      x017;
  }

  

  
  function() payable {
    
    if (msg.value > 0)
      x003(msg.sender, msg.value);
  }

  
  
  function x051(address[] x029, uint x030) {
    x058 = x029.length + 1;
    x060[1] = uint(msg.sender);
    x059[uint(msg.sender)] = 1;
    for (uint x048 = 0; x048 < x029.length; ++x048)
    {
      x060[2 + x048] = uint(x029[x048]);
      x059[uint(x029[x048])] = 2 + x048;
    }
    x063 = x030;
  }

  
  function x083(bytes32 x027) external {
    uint x076 = x059[uint(msg.sender)];
    
    if (x076 == 0) return;
    uint x077 = 2**x076;
    var x079 = x061[x027];
    if (x079.x078 & x077 > 0) {
      x079.x088++;
      x079.x078 -= x077;
      x010(msg.sender, x027);
    }
  }

  
  function x038(address x022, address x031) x072(sha3(msg.data)) external {
    if (x054(x031)) return;
    uint x076 = x059[uint(x022)];
    if (x076 == 0) return;

    x040();
    x060[x076] = uint(x031);
    x059[uint(x022)] = 0;
    x059[uint(x031)] = x076;
    x006(x022, x031);
  }

  function x034(address x028) x072(sha3(msg.data)) external {
    if (x054(x028)) return;

    x040();
    if (x058 >= x037)
      x081();
    if (x058 >= x037)
      return;
    x058++;
    x060[x058] = uint(x028);
    x059[uint(x028)] = x058;
    x005(x028);
  }

  function x080(address x028) x072(sha3(msg.data)) external {
    uint x076 = x059[uint(x028)];
    if (x076 == 0) return;
    if (x063 > x058 - 1) return;

    x060[x076] = 0;
    x059[uint(x028)] = 0;
    x040();
    x081(); 
    x007(x028);
  }

  function x039(uint x026) x072(sha3(msg.data)) external {
    if (x026 > x058) return;
    x063 = x026;
    x040();
    x009(x026);
  }

  
  function x046(uint x076) external constant returns (address) {
    return address(x060[x076 + 1]);
  }

  function x054(address x018) constant returns (bool) {
    return x059[uint(x018)] > 0;
  }

  function x047(bytes32 x027, address x028) external constant returns (bool) {
    var x079 = x061[x027];
    uint x076 = x059[uint(x028)];

    
    if (x076 == 0) return false;

    
    uint x077 = 2**x076;
    return !(x079.x078 & x077 == 0);
  }

  
  function x050(uint x024) {
    x056 = x024;
    x057 = x086();
  }
  
  function x084(uint x025) x072(sha3(msg.data)) external {
    x056 = x025;
  }
  
  function x082() x072(sha3(msg.data)) external {
    x064 = 0;
  }

  
  
  
  function x052(address[] x029, uint x030, uint x021) {
    x050(x021);
    x051(x029, x030);
  }

  
  function x055(address x031) x072(sha3(msg.data)) external {
    suicide(x031);
  }

  
  
  
  
  function x044(address x031, uint x032, bytes x020) external x073 returns (bytes32 x069) {
    
    if ((x020.length == 0 && x087(x032)) || x063 == 1) {
      
      address x043;
      if (x031 == 0) {
        x043 = create(x032, x020);
      } else {
        if (!x031.call.value(x032)(x020))
          throw;
      }
      x011(msg.sender, x032, x031, x020, x043);
    } else {
      
      x069 = sha3(msg.data, block.number);
      
      if (x065[x069].to == 0 && x065[x069].value == 0 && x065[x069].data.length == 0) {
        x065[x069].to = x031;
        x065[x069].value = x032;
        x065[x069].data = x020;
      }
      if (!x041(x069)) {
        x002(x069, msg.sender, x032, x031, x020);
      }
    }
  }

  function create(uint x032, bytes x019) internal returns (address x068) {
    assembly {
      x068 := create(x032, add(x019, 0x20), mload(x019))
      jumpi(invalidJumpLabel, iszero(extcodesize(x068)))
    }
  }

  
  
  function x041(bytes32 x023) x072(x023) returns (bool x070) {
    if (x065[x023].to != 0 || x065[x023].value != 0 || x065[x023].data.length != 0) {
      address x043;
      if (x065[x023].to == 0) {
        x043 = create(x065[x023].value, x065[x023].data);
      } else {
        if (!x065[x023].to.call.value(x065[x023].value)(x065[x023].data))
          throw;
      }

      x004(msg.sender, x023, x065[x023].value, x065[x023].to, x065[x023].data, x043);
      delete x065[x023];
      return true;
    }
  }

  

  function x042(bytes32 x027) internal returns (bool) {
    
    uint x076 = x059[uint(msg.sender)];
    
    if (x076 == 0) return;

    var x079 = x061[x027];
    
    if (x079.x088 == 0) {
      
      x079.x088 = x063;
      
      x079.x078 = 0;
      x079.x049 = x062.length++;
      x062[x079.x049] = x027;
    }
    
    uint x077 = 2**x076;
    
    if (x079.x078 & x077 == 0) {
      x001(msg.sender, x027);
      
      if (x079.x088 <= 1) {
        
        delete x062[x061[x027].x049];
        delete x061[x027];
        return true;
      }
      else
      {
        
        x079.x088--;
        x079.x078 |= x077;
      }
    }
  }

  function x081() private {
    uint x045 = 1;
    while (x045 < x058)
    {
      while (x045 < x058 && x060[x045] != 0) x045++;
      while (x058 > 1 && x060[x058] == 0) x058--;
      if (x045 < x058 && x060[x058] != 0 && x060[x045] == 0)
      {
        x060[x045] = x060[x058];
        x059[x060[x045]] = x045;
        x060[x058] = 0;
      }
    }
  }

  
  
  function x087(uint x032) internal x073 returns (bool) {
    
    if (x086() > x057) {
      x064 = 0;
      x057 = x086();
    }
    
    
    if (x064 + x032 >= x064 && x064 + x032 <= x056) {
      x064 += x032;
      return true;
    }
    return false;
  }

  
  function x086() private constant returns (uint) { return now / 1 days; }

  function x040() internal {
    uint length = x062.length;

    for (uint x048 = 0; x048 < length; ++x048) {
      delete x065[x062[x048]];

      if (x062[x048] != 0)
        delete x061[x062[x048]];
    }

    delete x062;
  }

  
  address constant x033 = 0xcafecafecafecafecafecafecafecafecafecafe;

  
  uint public x063;
  
  uint public x058;

  uint public x056;
  uint public x064;
  uint public x057;

  
  uint[256] x060;

  uint constant x037 = 250;
  
  mapping(uint => uint) x059;
  
  mapping(bytes32 => x008) x061;
  bytes32[] x062;

  
  mapping (bytes32 => x012) x065;
}

contract x013 is x015 {

  
  
  function x013(address[] x029, uint x030, uint x021) {
    
    bytes4 sig = bytes4(sha3("x052(address[],uint256,uint256)"));
    address x085 = x033;

    
    
    
    uint x035 = (2 + x029.length);
    uint x036 = (2 + x035) * 32;

    assembly {
      
      mstore(0x0, sig)
      
      
      codecopy(0x4,  sub(codesize, x036), x036)
      
      delegatecall(sub(gas, 10000), x085, 0x0, add(x036, 0x4), 0x0, 0x0)
    }
  }

  

  
  function() payable {
    
    if (msg.value > 0)
      x003(msg.sender, msg.value);
    else if (msg.data.length > 0)
     
      x033.delegatecall(msg.data); 
  }

  
  function x046(uint x076) constant returns (address) {
    return address(x060[x076 + 1]);
  }

  

  function x047(bytes32 x027, address x028) external constant returns (bool) {
    return x033.delegatecall(msg.data);
  }

  function x054(address x018) constant returns (bool) {
    return x033.delegatecall(msg.data);
  }

  
  address constant x033 = 0xcafecafecafecafecafecafecafecafecafecafe;

  
  uint public x063;
  
  uint public x058;

  uint public x056;
  uint public x064;
  uint public x057;

  
  uint[256] x060;
}
