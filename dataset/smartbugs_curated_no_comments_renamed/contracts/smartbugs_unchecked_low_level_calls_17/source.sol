





pragma solidity ^0.4.24;


contract x014 {
    function x304() constant returns (uint x288);
    function x139( address x312 ) constant returns (uint value);
    function x129( address x237, address x282 ) constant returns (uint x052);

    function x305( address to, uint value) returns (bool x229);
    function x306( address from, address to, uint value) returns (bool x229);
    function x130( address x282, uint value ) returns (bool x229);

    event x045( address indexed from, address indexed to, uint value);
    event x002( address indexed x237, address indexed x282, uint value);
}





contract x026 {
  address public x237;


  



  function x026() {
    x237 = msg.sender;
  }


  


  modifier x234() {
    require(msg.sender == x237);
    x047;
  }


  



  function x307(address x224) x234 {
    if (x224 != address(0)) {
      x237 = x224;
    }
  }

}



contract x015 {
    
    function x304() public view returns (uint256 x300);
    function x139(address x104) public view returns (uint256 balance);
    function x239(uint256 x122) external view returns (address x237);
    function x130(address x120, uint256 x122) external;
    function x305(address x120, uint256 x122) external;
    function x306(address x081, address x120, uint256 x122) external;

    
    event x045(address from, address to, uint256 x296);
    event x002(address x237, address x132, uint256 x296);

    
    
    
    
    

    
    function x289(bytes4 x086) external view returns (bool);
}

contract x022 {
    
    function x204() public pure returns (bool);

    
    
    
    
    function x219(uint256[2] x188, uint256[2] x189,uint256 x180,uint256 x181, uint256 x294) public returns (uint256[2]);

    function x194(uint256[2] x184) public view returns(uint256);

    
    function x195(uint256[2] x184) public view returns(uint256);

    
    function x198(uint256[2] x184) public view returns(uint256);

    function x158(uint256[2] x082) public returns(uint256[2]);
}




contract x028 {
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    

    
    event x013(address x221);

    
    address public x154;
    address public x155;
    address public x160;

    
    bool public x250 = false;

    
    modifier x230() {
        require(msg.sender == x154);
        x047;
    }

    
    modifier x231() {
        require(msg.sender == x155);
        x047;
    }

    
    modifier x233() {
        require(msg.sender == x160);
        x047;
    }

    modifier x232() {
        require(
            msg.sender == x160 ||
            msg.sender == x154 ||
            msg.sender == x155
        );
        x047;
    }

    
    
    function x266(address x098) external x230 {
        require(x098 != address(0));

        x154 = x098;
    }

    
    
    function x267(address x099) external x230 {
        require(x099 != address(0));

        x155 = x099;
    }

    
    
    function x268(address x100) external x230 {
        require(x100 != address(0));

        x160 = x100;
    }

    

    
    modifier x310() {
        require(!x250);
        x047;
    }

    
    modifier x311 {
        require(x250);
        x047;
    }

    
    
    function x249() external x232 x310 {
        x250 = true;
    }

    
    
    
    
    
    function x308() public x230 x311 {
        
        x250 = false;
    }
}











contract x030 is x028 {
    

    uint256 public constant x020 = 16200;
    uint256 public x182;

    
    
    
    event x008(address x237, uint256 x243, uint256 x217, uint256 x278, uint256[2] x187);

    
    
    event x045(address from, address to, uint256 x296);

    

    
    
    
    
    struct x027 {
        
        
        uint256[2] x187;

        
        uint64 x145;

        
        
        
        uint64 x161;

        
        
        
        
        
        
        uint32 x217;
        uint32 x278;

        
        
        
        
        uint32 x281;

        
        
        
        
        
        uint16 x162;

        
        
        
        
        
        uint16 x186;
    }

    

    
    
    
    
    
    
    uint32[9] public x163 = [
        uint32(5 minutes),
        uint32(30 minutes),
        uint32(2 hours),
        uint32(4 hours),    
        uint32(8 hours),
        uint32(24 hours),
        uint32(48 hours),
        uint32(72 hours),
        uint32(7 days)
    ];

    
    uint256 public x261 = 15;

    

    
    
    
    
    
    x027[] x247;

    
    
    mapping (uint256 => address) public x245;

    
    
    mapping (address => uint256) x241;

    
    
    
    mapping (uint256 => address) public x244;

    
    
    
    mapping (uint256 => address) public x277;

    
    
    
    x041 public x258;

    
    
    
    x043 public x280;


    
    
    x022 public x185;


    x042 public x259;


    
    mapping (uint256 => uint256) public x318;
    mapping (uint256 => uint256) public x317;

    
    
    function x197(uint256 x124) view external returns(uint256) {
        return x318[x124];
    }

    function x196(uint256 x124) view external returns(uint256) {
        return x317[x124];
    }

    function x275(uint256 x124,uint256 x123) external x232 {
        require (x318[x124]==0);
        require (x123==uint256(uint32(x123)));
        x318[x124] = x123;
    }

    function x199(uint256 x085) view external returns(uint256) {
        x027 memory x106 = x247[x085];
        return x185.x198(x106.x187);
    }

    
    function x125(address x081, address x120, uint256 x122) internal {
        
        x241[x120]++;
        
        x245[x122] = x120;
        
        if (x081 != address(0)) {
            x241[x081]--;
            
            delete x277[x122];
            
            delete x244[x122];
        }
        
        x045(x081, x120, x122);
    }

    
    
    
    
    
    
    
    
    
    function x070(
        uint256 x096,
        uint256 x116,
        uint256 x083,
        uint256[2] x084,
        address x104
    )
        internal
        returns (uint)
    {
        
        
        
        
        require(x096 == uint256(uint32(x096)));
        require(x116 == uint256(uint32(x116)));
        require(x083 == uint256(uint16(x083)));


        
        uint16 x162 = 0;
        
        if (x247.length>0){
            uint16 x254 = uint16(x185.x194(x084));
            if (x254==0) {
                x254 = 1;
            }
            x162 = 1000/x254;
            if (x162%10 < 5){
                x162 = x162/10;
            }else{
                x162 = x162/10 + 1;
            }
            x162 = x162 - 1;
            if (x162 > 8) {
                x162 = 8;
            }
            uint256 x124 = x185.x198(x084);
            if (x124>0 && x318[x124]<=x317[x124]) {
                x084 = x185.x158(x084);
                x124 = 0;
            }
            
            if (x124 == 1){
                x162 = 5;
            }

            
            if (x124>0){
                x317[x124] = x317[x124] + 1;
            }
            
            if (x083 <= 1 && x124 != 1){
                require(x182<x020);
                x182++;
            }
        }

        x027 memory x107 = x027({
            x187: x084,
            x145: uint64(now),
            x161: 0,
            x217: uint32(x096),
            x278: uint32(x116),
            x281: 0,
            x162: x162,
            x186: uint16(x083)
        });
        uint256 x223 = x247.push(x107) - 1;

        
        
        require(x223 == uint256(uint32(x223)));

        
        x008(
            x104,
            x223,
            uint256(x107.x217),
            uint256(x107.x278),
            x107.x187
        );

        
        
        x125(0, x104, x223);
        
        return x223;
    }

    
    function x273(uint256 x262) external x232 {
        require(x262 < x163[0]);
        x261 = x262;
    }
}


contract x016 {
    
    function x192(uint256 x122, string) public view returns (bytes32[4] x147, uint256 x164) {
        if (x122 == 1) {
            x147[0] = "Hello World! :D";
            x164 = 15;
        } else if (x122 == 2) {
            x147[0] = "I would definitely choose a medi";
            x147[1] = "um length string.";
            x164 = 49;
        } else if (x122 == 3) {
            x147[0] = "Lorem ipsum dolor sit amet, mi e";
            x147[1] = "st accumsan dapibus augue lorem,";
            x147[2] = " tristique vestibulum id, libero";
            x147[3] = " suscipit varius sapien aliquam.";
            x164 = 128;
        }
    }
}











contract x035 is x030, x015 {

    
    string public constant x220 = "PandaEarth";
    string public constant x293 = "PE";

    bytes4 constant x023 =
        bytes4(keccak256('x289(bytes4)'));

    bytes4 constant x024 =
        bytes4(keccak256('x220()')) ^
        bytes4(keccak256('x293()')) ^
        bytes4(keccak256('x304()')) ^
        bytes4(keccak256('x139(address)')) ^
        bytes4(keccak256('x239(uint256)')) ^
        bytes4(keccak256('x130(address,uint256)')) ^
        bytes4(keccak256('x305(address,uint256)')) ^
        bytes4(keccak256('x306(address,address,uint256)')) ^
        bytes4(keccak256('x299(address)')) ^
        bytes4(keccak256('tokenMetadata(uint256,string)'));

    
    
    
    function x289(bytes4 x086) external view returns (bool)
    {
        
        

        return ((x086 == x023) || (x086 == x024));
    }

    
    
    

    
    
    
    function x105(address x066, uint256 x122) internal view returns (bool) {
        return x245[x122] == x066;
    }

    
    
    
    function x056(address x066, uint256 x122) internal view returns (bool) {
        return x244[x122] == x066;
    }

    
    
    
    
    
    function x054(uint256 x122, address x055) internal {
        x244[x122] = x055;
    }

    
    
    
    function x139(address x104) public view returns (uint256 x164) {
        return x241[x104];
    }

    
    
    
    
    
    
    function x305(
        address x120,
        uint256 x122
    )
        external
        x310
    {
        
        require(x120 != address(0));
        
        
        
        require(x120 != address(this));
        
        
        
        require(x120 != address(x258));
        require(x120 != address(x280));

        
        require(x105(msg.sender, x122));

        
        x125(msg.sender, x120, x122);
    }

    
    
    
    
    
    
    function x130(
        address x120,
        uint256 x122
    )
        external
        x310
    {
        
        require(x105(msg.sender, x122));

        
        x054(x122, x120);

        
        x002(msg.sender, x120, x122);
    }

    
    
    
    
    
    
    
    function x306(
        address x081,
        address x120,
        uint256 x122
    )
        external
        x310
    {
        
        require(x120 != address(0));
        
        
        
        require(x120 != address(this));
        
        require(x056(msg.sender, x122));
        require(x105(x081, x122));

        
        x125(x081, x120, x122);
    }

    
    
    function x304() public view returns (uint) {
        return x247.length - 1;
    }

    
    
    function x239(uint256 x122)
        external
        view
        returns (address x237)
    {
        x237 = x245[x122];

        require(x237 != address(0));
    }

    
    
    
    
    
    
    function x299(address x104) external view returns(uint256[] x240) {
        uint256 x295 = x139(x104);

        if (x295 == 0) {
            
            return new uint256[](0);
        } else {
            uint256[] memory x256 = new uint256[](x295);
            uint256 x301 = x304();
            uint256 x257 = 0;

            
            
            uint256 x153;

            for (x153 = 1; x153 <= x301; x153++) {
                if (x245[x153] == x104) {
                    x256[x257] = x153;
                    x257++;
                }
            }

            return x256;
        }
    }

    
    
    
    function x097(uint x073, uint x117, uint x094) private view {
        
        for(; x094 >= 32; x094 -= 32) {
            assembly {
                mstore(x073, mload(x117))
            }
            x073 += 32;
            x117 += 32;
        }

        
        uint256 x215 = 256 ** (32 - x094) - 1;
        assembly {
            let x283 := and(mload(x117), not(x215))
            let x174 := and(mload(x073), x215)
            mstore(x073, or(x174, x283))
        }
    }

    
    
    
    function x121(bytes32[4] x110, uint256 x119) private view returns (string) {
        var x236 = new string(x119);
        uint256 x235;
        uint256 x148;

        assembly {
            x235 := add(x236, 32)
            x148 := x110
        }

        x097(x235, x148, x119);

        return x236;
    }

}







contract x031 is x035 {

    uint256 public constant x021 = 100;

    
    
    event x038(address x237, uint256 x217, uint256 x278, uint256 x161);
    
    event x001(address x237, uint256 x217, uint256 x278);

    
    
    
    uint256 public x135 = 2 finney;

    
    uint256 public x251;

    mapping(uint256 => address) x157;


    
    
    function x269(address x051) external x230 {
        x022 x152 = x022(x051);

        
        require(x152.x204());

        
        x185 = x152;
    }

    
    
    
    function x088(x027 x092) internal view returns(bool) {
        
        
        
        return (x092.x281 == 0) && (x092.x161 <= uint64(block.number));
    }

    
    
    
    function x090(uint256 x116, uint256 x096) internal view returns(bool) {
        address x218 = x245[x096];
        address x279 = x245[x116];

        
        
        return (x218 == x279 || x277[x116] == x218);
    }

    
    
    
    function x126(x027 storage x093) internal {
        
        x093.x161 = uint64((x163[x093.x162] / x261) + block.number);


        
        
        
        if (x093.x162 < 8 && x185.x198(x093.x187) != 1) {
            x093.x162 += 1;
        }
    }

    
    
    
    
    function x131(address x050, uint256 x116)
    external
    x310 {
        require(x105(msg.sender, x116));
        x277[x116] = x050;
    }

    
    
    
    function x265(uint256 x309) external x233 {
        x135 = x309;
    }

    
    
    function x089(x027 x095) private view returns(bool) {
        return (x095.x281 != 0) && (x095.x161 <= uint64(block.number));
    }

    
    
    
    function x208(uint256 x108)
    public
    view
    returns(bool) {
        require(x108 > 0);
        x027 storage x212 = x247[x108];
        return x088(x212);
    }

    
    
    function x206(uint256 x108)
    public
    view
    returns(bool) {
        require(x108 > 0);
        
        return x247[x108].x281 != 0;
    }

    
    
    
    
    
    
    function x091(
        x027 storage x095,
        uint256 x096,
        x027 storage x115,
        uint256 x116
    )
    private
    view
    returns(bool) {
        
        if (x096 == x116) {
            return false;
        }

        
        if (x095.x217 == x116 || x095.x278 == x116) {
            return false;
        }
        if (x115.x217 == x096 || x115.x278 == x096) {
            return false;
        }

        
        
        if (x115.x217 == 0 || x095.x217 == 0) {
            return true;
        }

        
        if (x115.x217 == x095.x217 || x115.x217 == x095.x278) {
            return false;
        }
        if (x115.x278 == x095.x217 || x115.x278 == x095.x278) {
            return false;
        }

        
        if (x185.x195(x095.x187) + x185.x195(x115.x187) != 1) {
            return false;
        }

        
        return true;
    }

    
    
    function x063(uint256 x096, uint256 x116)
    internal
    view
    returns(bool) {
        x027 storage x216 = x247[x096];
        x027 storage x276 = x247[x116];
        return x091(x216, x096, x276, x116);
    }

    
    
    
    
    
    
    function x149(uint256 x096, uint256 x116)
    external
    view
    returns(bool) {
        require(x096 > 0);
        require(x116 > 0);
        x027 storage x216 = x247[x096];
        x027 storage x276 = x247[x116];
        return x091(x216, x096, x276, x116) &&
            x090(x116, x096);
    }

    function x079(uint256 x096, uint256 x116) internal returns(uint256, uint256) {
        if (x185.x195(x247[x096].x187) == 1) {
            return (x116, x096);
        } else {
            return (x096, x116);
        }
    }

    
    
    function x061(uint256 x096, uint256 x116, address x104) internal {
        
        (x096, x116) = x079(x096, x116);
        
        x027 storage x276 = x247[x116];
        x027 storage x216 = x247[x096];

        
        x216.x281 = uint32(x116);

        
        x126(x276);
        x126(x216);

        
        
        delete x277[x096];
        delete x277[x116];

        
        x251++;

        x157[x096] = x104;

        
        x038(x245[x096], x096, x116, x216.x161);
    }

    
    
    
    
    
    function x146(uint256 x096, uint256 x116)
    external
    payable
    x310 {
        
        require(msg.value >= x135);

        
        require(x105(msg.sender, x096));

        
        
        
        
        
        
        
        
        
        

        
        
        
        require(x090(x116, x096));

        
        x027 storage x216 = x247[x096];

        
        require(x088(x216));

        
        x027 storage x276 = x247[x116];

        
        require(x088(x276));

        
        require(x091(
            x216,
            x096,
            x276,
            x116
        ));

        
        x061(x096, x116, msg.sender);
    }

    
    
    
    
    
    
    
    
    function x200(uint256 x096, uint256[2] x065, uint256[2] x080)
    external
    x310
    x232
    returns(uint256) {
        
        x027 storage x216 = x247[x096];

        
        require(x216.x145 != 0);

        
        require(x089(x216));

        
        uint256 x278 = x216.x281;
        x027 storage x276 = x247[x278];

        
        uint16 x248 = x216.x186;
        if (x276.x186 > x216.x186) {
            x248 = x276.x186;
        }

        
        
        uint256[2] memory x156 = x065;

        uint256 x213 = 0;

        
        uint256 x253 = (x185.x194(x216.x187) + x185.x194(x276.x187)) / 2 + x080[0];
        if (x253 >= (x248 + 1) * x080[1]) {
            x253 = x253 - (x248 + 1) * x080[1];
        } else {
            x253 = 0;
        }
        if (x248 == 0 && x182 == x020) {
            x253 = 0;
        }
        if (uint256(keccak256(block.blockhash(block.number - 2), now)) % 100 < x253) {
            
            address x237 = x157[x096];
            x213 = x070(x096, x216.x281, x248 + 1, x156, x237);
        } else {
            x001(x245[x096], x096, x278);
        }
        
        
        
        

        
        
        delete x216.x281;

        
        x251--;

        
         
        msg.sender.send(x135);

        delete x157[x096];

        
        return x213;
    }
}








contract x010 {

    
    struct x003 {
        
        address x263;
        
        uint128 x285;
        
        uint128 x176;
        
        uint64 x175;
        
        
        uint64 x284;
        
        uint64 x203;
    }

    
    x015 public x228;

    
    
    uint256 public x238;

    
    mapping (uint256 => x003) x297;

    event x005(uint256 x296, uint256 x285, uint256 x176, uint256 x175);
    event x007(uint256 x296, uint256 x302, address x313);
    event x004(uint256 x296);

    
    
    
    function x105(address x066, uint256 x122) internal view returns (bool) {
        return (x228.x239(x122) == x066);
    }

    
    
    
    
    function x078(address x104, uint256 x122) internal {
        
        x228.x306(x104, this, x122);
    }

    
    
    
    
    function x125(address x111, uint256 x122) internal {
        
        x228.x305(x111, x122);
    }

    
    
    
    
    function x048(uint256 x122, x003 x057) internal {
        
        
        require(x057.x175 >= 1 minutes);

        x297[x122] = x057;

        x005(
            uint256(x122),
            uint256(x057.x285),
            uint256(x057.x176),
            uint256(x057.x175)
        );
    } 

    
    function x064(uint256 x122, address x114) internal {
        x112(x122);
        x125(x114, x122);
        x004(x122);
    }

    
    
    function x058(uint256 x122, uint256 x059)
        internal
        returns (uint256)
    {
        
        x003 storage x133 = x297[x122];

        
        
        
        
        require(x087(x133));

        
        uint256 x252 = x071(x133);
        require(x059 >= x252);

        
        
        address x263 = x133.x263;

        
        
        x112(x122);

        
        if (x252 > 0) {
            
            
            
            uint256 x134 = x068(x252);
            uint256 x264 = x252 - x134;

            
            
            
            
            
            
            
            
            x263.x305(x264);
        }

        
        
        
        
        uint256 x143 = x059 - x252;

        
        
        
        msg.sender.x305(x143);

        
        x007(x122, x252, msg.sender);

        return x252;
    }



    
    
    function x112(uint256 x122) internal {
        delete x297[x122];
    }

    
    
    function x087(x003 storage x057) internal view returns (bool) {
        return (x057.x284 > 0);
    }

    
    
    
    
    function x071(x003 storage x057)
        internal
        view
        returns (uint256)
    {
        uint256 x260 = 0;

        
        
        
        if (now > x057.x284) {
            x260 = now - x057.x284;
        }

        return x067(
            x057.x285,
            x057.x176,
            x057.x175,
            x260
        );
    }

    
    
    
    
    function x067(
        uint256 x118,
        uint256 x075,
        uint256 x074,
        uint256 x113
    )
        internal
        pure
        returns (uint256)
    {
        
        
        
        
        
        if (x113 >= x074) {
            
            
            return x075;
        } else {
            
            
            int256 x303 = int256(x075) - int256(x118);

            
            
            
            int256 x173 = x303 * int256(x113) / int256(x074);

            
            
            int256 x172 = int256(x118) + x173;

            return uint256(x172);
        }
    }

    
    
    function x068(uint256 x109) internal view returns (uint256) {
        
        
        
        
        
        return x109 * x238 / 10000;
    }

}








contract x036 is x026 {
  event x037();
  event x046();

  bool public x250 = false;


  


  modifier x310() {
    require(!x250);
    x047;
  }

  


  modifier x311 {
    require(x250);
    x047;
  }

  


  function x249() x234 x310 returns (bool) {
    x250 = true;
    x037();
    return true;
  }

  


  function x308() x234 x311 returns (bool) {
    x250 = false;
    x046();
    return true;
  }
}




contract x009 is x036, x010 {

    
    
    
    bytes4 constant x024 = bytes4(0x9a20483d);

    
    
    
    
    
    
    function x009(address x102, uint256 x072) public {
        require(x072 <= 10000);
        x238 = x072;

        x015 x152 = x015(x102);
        require(x152.x289(x024));
        x228 = x152;
    }

    
    
    
    
    function x315() external {
        address x227 = address(x228);

        require(
            msg.sender == x237 ||
            msg.sender == x227
        );
        
        
        bool x255 = x227.send(this.balance);
    }

    
    
    
    
    
    
    
    function x165(
        uint256 x122,
        uint256 x118,
        uint256 x075,
        uint256 x074,
        address x114
    )
        external
        x310
    {
        
        
        require(x118 == uint256(uint128(x118)));
        require(x075 == uint256(uint128(x075)));
        require(x074 == uint256(uint64(x074)));

        require(x105(msg.sender, x122));
        x078(msg.sender, x122);
        x003 memory x133 = x003(
            x114,
            uint128(x118),
            uint128(x075),
            uint64(x074),
            uint64(now),
            0
        );
        x048(x122, x133);
    }

    
    
    
    function x141(uint256 x122)
        external
        payable
        x310
    {
        
        x058(x122, msg.value);
        x125(msg.sender, x122);
    }

    
    
    
    
    
    function x150(uint256 x122)
        external
    {
        x003 storage x133 = x297[x122];
        require(x087(x133));
        address x263 = x133.x263;
        require(msg.sender == x263);
        x064(x122, x263);
    }

    
    
    
    
    function x151(uint256 x122)
        x311
        x234
        external
    {
        x003 storage x133 = x297[x122];
        require(x087(x133));
        x064(x122, x133.x263);
    }

    
    
    function x190(uint256 x122)
        external
        view
        returns
    (
        address x263,
        uint256 x285,
        uint256 x176,
        uint256 x175,
        uint256 x284
    ) {
        x003 storage x133 = x297[x122];
        require(x087(x133));
        return (
            x133.x263,
            x133.x285,
            x133.x176,
            x133.x175,
            x133.x284
        );
    }

    
    
    function x191(uint256 x122)
        external
        view
        returns (uint256)
    {
        x003 storage x133 = x297[x122];
        require(x087(x133));
        return x071(x133);
    }

}






contract x043 is x009 {

    
    
    bool public x211 = true;

    
    function x043(address x101, uint256 x072) public
        x009(x101, x072) {}

    
    
    
    
    
    
    
    function x165(
        uint256 x122,
        uint256 x118,
        uint256 x075,
        uint256 x074,
        address x114
    )
        external
    {
        
        
        require(x118 == uint256(uint128(x118)));
        require(x075 == uint256(uint128(x075)));
        require(x074 == uint256(uint64(x074)));

        require(msg.sender == address(x228));
        x078(x114, x122);
        x003 memory x133 = x003(
            x114,
            uint128(x118),
            uint128(x075),
            uint64(x074),
            uint64(now),
            0
        );
        x048(x122, x133);
    }

    
    
    
    
    function x141(uint256 x122)
        external
        payable
    {
        require(msg.sender == address(x228));
        address x263 = x297[x122].x263;
        
        x058(x122, msg.value);
        
        
        x125(x263, x122);
    }

}






contract x041 is x009 {

    
    
    bool public x209 = true;

    
    uint256 public x183;
    uint256[5] public x214;
    uint256 public constant x044 = 10 finney;

    uint256[] x011;
    uint256[] x039;
    uint256   x012;
    uint256   x040;

    
    function x041(address x101, uint256 x072) public
        x009(x101, x072) {
            x012 = 1;
            x040   = 1;
    }

    
    
    
    
    
    
    function x165(
        uint256 x122,
        uint256 x118,
        uint256 x075,
        uint256 x074,
        address x114
    )
        external
    {
        
        
        require(x118 == uint256(uint128(x118)));
        require(x075 == uint256(uint128(x075)));
        require(x074 == uint256(uint64(x074)));

        require(msg.sender == address(x228));
        x078(x114, x122);
        x003 memory x133 = x003(
            x114,
            uint128(x118),
            uint128(x075),
            uint64(x074),
            uint64(now),
            0
        );
        x048(x122, x133);
    }

    function x166(
        uint256 x122,
        uint256 x118,
        uint256 x075,
        uint256 x074,
        address x114
    )
        external
    {
        
        
        require(x118 == uint256(uint128(x118)));
        require(x075 == uint256(uint128(x075)));
        require(x074 == uint256(uint64(x074)));

        require(msg.sender == address(x228));
        x078(x114, x122);
        x003 memory x133 = x003(
            x114,
            uint128(x118),
            uint128(x075),
            uint64(x074),
            uint64(now),
            1
        );
        x048(x122, x133);
    }    

    
    
    function x141(uint256 x122)
        external
        payable
    {
        
        uint64 x203 = x297[x122].x203;
        uint256 x252 = x058(x122, msg.value);
        x125(msg.sender, x122);

        
        if (x203 == 1) {
            
            x214[x183 % 5] = x252;
            x183++;
        }
    }

    function x167(uint256 x122,uint256 x127)
        external
    {
        require(msg.sender == address(x228));
        if (x127 == 0) {
            x011.push(x122);
        }else {
            x039.push(x122);
        }
    }

    function x291()
        external
        payable
    {
        bytes32 x138 = keccak256(block.blockhash(block.number),block.blockhash(block.number-1));
        uint256 x033;
        if (x138[25] > 0xC8) {
            require(uint256(x039.length) >= x040);
            x033 = x040;
            x040 ++;

        } else{
            require(uint256(x011.length) >= x012);
            x033 = x012;
            x012 ++;
        }
        x125(msg.sender,x033);
    }

    function x242() external view returns(uint256 x159,uint256 x290) {
        x159   = x011.length + 1 - x012;
        x290 = x039.length + 1 - x040;
    }

    function x137() external view returns (uint256) {
        uint256 x287 = 0;
        for (uint256 x201 = 0; x201 < 5; x201++) {
            x287 += x214[x201];
        }
        return x287 / 5;
    }

}





contract x042 is x009 {


    event x006(uint256 x296, uint256 x285, uint256 x176, uint256 x175, address x177);

    
    
    bool public x210 = true;

    mapping (uint256 => address) public x298;

    mapping (address => uint256) public x179;

    mapping (address => uint256) public x140;
    
    
    function x042(address x101, uint256 x072) public
        x009(x101, x072) {}

    function x178(address x077, uint256 x103) external{
        require (msg.sender == address(x228));

        require (x077 != address(0));

        x179[x077] = x103;
    }
    
    
    
    
    
    
    function x165(
        uint256 x122,
        address x076,
        uint256 x118,
        uint256 x075,
        uint256 x074,
        address x114
    )
        external
    {
        
        
        require(x118 == uint256(uint128(x118)));
        require(x075 == uint256(uint128(x075)));
        require(x074 == uint256(uint64(x074)));

        require(msg.sender == address(x228));

        require (x179[x076] > 0);
        
        x078(x114, x122);
        x003 memory x133 = x003(
            x114,
            uint128(x118),
            uint128(x075),
            uint64(x074),
            uint64(now),
            0
        );
        x049(x122, x133, x076);
        x298[x122] = x076;
    }

    
    
    
    
    function x049(uint256 x122, x003 x057, address x077) internal {
        
        
        require(x057.x175 >= 1 minutes);

        x297[x122] = x057;

        x006(
            uint256(x122),
            uint256(x057.x285),
            uint256(x057.x176),
            uint256(x057.x175),
            x077
        );
    }   

    function x141(uint256 x122)
        external
        payable{
            
    }

    
    
    function x142(uint256 x122,uint256 x053)
        external
    {
        
        address x263 = x297[x122].x263;
        address x077 = x298[x122];
        require (x077 != address(0));
        uint256 x252 = x060(x077,msg.sender,x122, x053);
        x125(msg.sender, x122);
        delete x298[x122];
    }

    function x150(uint256 x122)
        external
    {
        x003 storage x133 = x297[x122];
        require(x087(x133));
        address x263 = x133.x263;
        require(msg.sender == x263);
        x064(x122, x263);
        delete x298[x122];
    }

    function x316(address x076, address x120) external returns(bool x255)  {
        require (x140[x076] > 0);
        require(msg.sender == address(x228));
        x014(x076).x305(x120, x140[x076]);
    }
    
    
    
    function x060(address x076,address x062, uint256 x122, uint256 x059)
        internal
        returns (uint256)
    {
        
        x003 storage x133 = x297[x122];

        
        
        
        
        require(x087(x133));


        require (x076 != address(0) && x076 == x298[x122]);
        

        
        uint256 x252 = x071(x133);
        require(x059 >= x252);

        
        
        address x263 = x133.x263;

        
        
        x112(x122);

        
        if (x252 > 0) {
            
            
            
            uint256 x134 = x068(x252);
            uint256 x264 = x252 - x134;

            
            
            require(x014(x076).x306(x062,x263,x264));
            if (x134 > 0){
                require(x014(x076).x306(x062,address(this),x134));
                x140[x076] += x134;
            }
        }

        
        x007(x122, x252, msg.sender);

        return x252;
    }
}





contract x029 is x031 {

    
    
    
    

    
    
    function x271(address x051) external x230 {
        x041 x152 = x041(x051);

        
        require(x152.x209());

        
        x258 = x152;
    }

    function x272(address x051) external x230 {
        x042 x152 = x042(x051);

        
        require(x152.x210());

        
        x259 = x152;
    }

    
    
    function x274(address x051) external x230 {
        x043 x152 = x043(x051);

        
        require(x152.x211());

        
        x280 = x152;
    }

    
    
    function x168(
        uint256 x108,
        uint256 x118,
        uint256 x075,
        uint256 x074
    )
        external
        x310
    {
        
        
        
        require(x105(msg.sender, x108));
        
        
        
        require(!x206(x108));
        x054(x108, x258);
        
        
        x258.x165(
            x108,
            x118,
            x075,
            x074,
            msg.sender
        );
    }

    
    
    function x169(
        uint256 x108,
        address x077,
        uint256 x118,
        uint256 x075,
        uint256 x074
    )
        external
        x310
    {
        
        
        
        require(x105(msg.sender, x108));
        
        
        
        require(!x206(x108));
        x054(x108, x259);
        
        
        x259.x165(
            x108,
            x077,
            x118,
            x075,
            x074,
            msg.sender
        );
    }

    function x292(address x077, uint256 x103) external x233{
        x259.x178(x077,x103);
    }


    
    
    
    function x170(
        uint256 x108,
        uint256 x118,
        uint256 x075,
        uint256 x074
    )
        external
        x310
    {
        
        
        
        require(x105(msg.sender, x108));
        require(x208(x108));
        x054(x108, x280);
        
        
        x280.x165(
            x108,
            x118,
            x075,
            x074,
            msg.sender
        );
    }

    
    
    
    
    function x144(
        uint256 x116,
        uint256 x096
    )
        external
        payable
        x310
    {
        
        require(x105(msg.sender, x096));
        require(x208(x096));
        require(x063(x096, x116));

        
        uint256 x172 = x280.x191(x116);
        require(msg.value >= x172 + x135);

        
        x280.x141.value(msg.value - x135)(x116);
        x061(uint32(x096), uint32(x116), msg.sender);
    }

    
    
    
    function x314() external x232 {
        x258.x315();
        x280.x315();
    }


    function x316(address x076, address x120) external x232 {
        require(x259 != address(0));
        x259.x316(x076,x120);
    }    
}






contract x034 is x029 {

    
    
    uint256 public constant x018 = 45000;


    
    uint256 public constant x019 = 100 finney;
    uint256 public constant x017 = 1 days;
    uint256 public constant x025 = 10 finney;


    
    


    
    
    
    function x171(uint256[2] x084, uint256 x083, address x104) external x233 {
        address x246 = x104;
        if (x246 == address(0)) {
            x246 = x160;
        }

        x070(0, 0, x083, x084, x246);
    }

    
    
    
    function x167(uint256[2] x084,uint256 x083,uint256 x127)
        external
        payable
        x233
        x310
    {
        require(msg.value >= x025);
        uint256 x213 = x070(0, 0, x083, x084, x258);
        x258.x167(x213,x127);
    }

    
    
    
    
    
    

    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    

    function x166(uint256 x108) external x233 {
        require(x105(msg.sender, x108));
        

        x054(x108, x258);

        x258.x166(
            x108,
            x069(),
            0,
            x017,
            msg.sender
        );
    }

    
    
    function x069() internal view returns(uint256) {
        uint256 x136 = x258.x137();

        
        require(x136 == uint256(uint128(x136)));

        uint256 x226 = x136 + (x136 / 2);

        
        if (x226 < x019) {
            x226 = x019;
        }

        return x226;
    }
}






contract x032 is x034 {

    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    

    
    address public x222;


    
    function x032() public {
        
        x250 = true;

        
        x154 = msg.sender;

        
        x160 = msg.sender;

        
        

        

        
    }

    
    function x202() external x230 x311 {
        
        require(x247.length == 0);
        
        uint256[2] memory x084 = [uint256(-1),uint256(-1)];

        x318[1] = 100;
       x070(0, 0, 0, x084, address(0));
    }

    
    
    
    
    
    
    function x270(address x128) external x230 x311 {
        
        x222 = x128;
        x013(x128);
    }
    

    
    
    
    function() external payable {
        require(
            msg.sender == address(x258) ||
            msg.sender == address(x280)
        );
    }

    
    
    function x193(uint256 x085)
        external
        view
        returns (
        bool x205,
        bool x207,
        uint256 x162,
        uint256 x225,
        uint256 x281,
        uint256 x145,
        uint256 x217,
        uint256 x278,
        uint256 x186,
        uint256[2] x187
    ) {
        x027 storage x212 = x247[x085];

        
        x205 = (x212.x281 != 0);
        x207 = (x212.x161 <= block.number);
        x162 = uint256(x212.x162);
        x225 = uint256(x212.x161);
        x281 = uint256(x212.x281);
        x145 = uint256(x212.x145);
        x217 = uint256(x212.x217);
        x278 = uint256(x212.x278);
        x186 = uint256(x212.x186);
        x187 = x212.x187;
    }

    
    
    
    
    
    function x308() public x230 x311 {
        require(x258 != address(0));
        require(x280 != address(0));
        require(x185 != address(0));
        require(x222 == address(0));

        
        super.x308();
    }

    
    function x315() external x231 {
        uint256 balance = this.balance;
        
        uint256 x286 = (x251 + 1) * x135;

        if (balance > x286) {
             
            x155.send(balance - x286);
        }
    }
}