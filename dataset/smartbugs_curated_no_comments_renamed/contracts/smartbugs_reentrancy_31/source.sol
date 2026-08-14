





 

 pragma solidity ^0.4.23;
 
 
 
 contract x019 {
     








     
     uint256 public x151;

     
     
     function x073(address x043) public constant returns (uint256 balance);

     
     
     
     
     function x153(address x057, uint256 x063) public returns (bool x142);

     
     
     
     
     
     function x154(address x034, address x057, uint256 x063) public returns (bool x142);

     
     
     
     
     function x068(address x053, uint256 x063) public returns (bool x142);

     
     
     
     function x066(address x043, address x053) public constant returns (uint256 x133);

     event x020(address indexed x034, address indexed x057, uint256 x063);
     event x001(address indexed x043, address indexed x053, uint256 x063);
 }

 library x012 {

     
     
     function x131(bytes32 x036, string x050) public pure returns (address) {
         require(x036 != 0x00);

         
         bytes memory x125 = "\x19Ethereum Signed Message:\n32";
         bytes32 x126 = keccak256(x065.encodePacked(x125, x036));

         if (bytes(x050).length != 132) {
             return 0x0;
         }
         bytes32 x129;
         bytes32 x135;
         uint8 x165;
         bytes memory sig = x097(x141(x050, 2, 132));
         assembly {
             x129 := mload(add(sig, 32))
             x135 := mload(add(sig, 64))
             x165 := byte(0, mload(add(sig, 96)))
         }
         if (x165 < 27) {
             x165 += 27;
         }
         if (x165 < 27 || x165 > 28) {
             return 0x0;
         }
         return ecrecover(x126, x165, x129, x135);
     }

     
     function x105(bytes32 x036, string x050, address x025) public pure returns (bool) {
         require(x025 != 0x0);

         return x025 == x131(x036, x050);
     }

     
     function x097(string x037) public pure returns (bytes) {
         uint x111 = bytes(x037).length;
         require(x111 % 2 == 0);

         bytes memory x077 = bytes(new string(x111 / 2));
         uint x109 = 0;
         string memory x135;
         string memory x129;
         for (uint x098 = 0; x098 < x111; x098 += 2) {
             x135 = x141(x037, x098, x098 + 1);
             x129 = x141(x037, x098 + 1, x098 + 2);
             uint x117 = x118(x135) * 16 + x118(x129);
             x077[x109++] = x155(x117)[31];
         }
         return x077;
     }

     
     function x118(string x029) public pure returns (uint) {
         bytes memory x076 = bytes(x029);
         
         if ((x076[0] >= 48) && (x076[0] <= 57)) {
             return uint(x076[0]) - 48;
         } else if ((x076[0] >= 65) && (x076[0] <= 70)) {
             return uint(x076[0]) - 55;
         } else if ((x076[0] >= 97) && (x076[0] <= 102)) {
             return uint(x076[0]) - 87;
         } else {
             revert();
         }
     }

     
     
     function x155(uint x061) public pure returns (bytes x070) {
         x070 = new bytes(32);
         assembly {mstore(add(x070, 32), x061)}
     }

     
     
     function x144(string x042) public pure returns (bytes32) {
         uint x111 = bytes(x042).length;
         require(x111 > 0);
         bytes memory x125 = "\x19Ethereum Signed Message:\n";
         return keccak256(x065.encodePacked(x125, x156(x111), x042));
     }

     
     function x156(uint x061) public pure returns (string x139) {
         uint x111 = 0;
         uint x112 = x061 + 0;
         while (x112 != 0) {
             x111++;
             x112 /= 10;
         }
         bytes memory x070 = new bytes(x111);
         uint x098 = x111 - 1;
         while (x061 != 0) {
             uint x132 = x061 % 10;
             x061 = x061 / 10;
             x070[x098--] = byte(48 + x132);
         }
         x139 = string(x070);
     }


     
     
     function x141(string x056, uint x054, uint x032) public pure returns (string) {
         bytes memory x140 = bytes(x056);
         require(x054 <= x032);
         require(x054 >= 0);
         require(x032 <= x140.length);

         bytes memory x134 = new bytes(x032 - x054);
         for (uint x098 = x054; x098 < x032; x098++) {
             x134[x098 - x054] = x140[x098];
         }
         return string(x134);
     }
 }
 contract x018 is x019 {

     function x153(address x057, uint256 x063) public returns (bool x142) {
         
         
         
         
         require(x074[msg.sender] >= x063);
         x074[msg.sender] -= x063;
         x074[x057] += x063;
         emit x020(msg.sender, x057, x063);
         return true;
     }

     function x154(address x034, address x057, uint256 x063) public returns (bool x142) {
         
         
         require(x074[x034] >= x063 && x067[x034][msg.sender] >= x063);
         x074[x057] += x063;
         x074[x034] -= x063;
         x067[x034][msg.sender] -= x063;
         emit x020(x034, x057, x063);
         return true;
     }

     function x073(address x043) public constant returns (uint256 balance) {
         return x074[x043];
     }

     function x068(address x053, uint256 x063) public returns (bool x142) {
         x067[msg.sender][x053] = x063;
         emit x001(msg.sender, x053, x063);
         return true;
     }

     function x066(address x043, address x053) public constant returns (uint256 x133) {
       return x067[x043][x053];
     }

     mapping (address => uint256) x074;
     mapping (address => mapping (address => uint256)) x067;
 }

 contract x013 is x018 {

     

     





     string public x113;                   
     uint8 public x087;                
     string public x143;                 
     string public x168 = 'H0.1';       

     constructor(
         uint256 x039,
         string x059,
         uint8 x031,
         string x060
         ) public {
         x074[msg.sender] = x039;               
         x151 = x039;                        
         x113 = x059;                                   
         x087 = x031;                            
         x143 = x060;                               
     }

     
     function x069(address x053, uint256 x063, bytes x033) public returns (bool x142) {
         x067[msg.sender][x053] = x063;
         emit x001(msg.sender, x053, x063);

         
         
         
         require(x053.call(bytes4(bytes32(keccak256("receiveApproval(address,uint256,address,bytes)"))), msg.sender, x063, this, x033));
         return true;
     }
 }

 contract x016 {

     string public constant x017 = "Ledger x002";
     string public constant x022 = "0.0.1";

     uint256 public x114 = 0;

     event x007 (
         bytes32 indexed x081,
         address indexed x119,
         address indexed x122,
         uint256 x090,
         address x145,
         uint256 x146,
         uint256 x015
     );

     event x006 (
         bytes32 indexed x081,
         uint256 x091,
         uint256 x147
     );

     event x005 (
         bytes32 indexed x081,
         address indexed x130,
         uint256 x088,
         bool x106
     );

     event x008 (
         bytes32 indexed x081,
         uint256 x136,
         uint256 x116,
         uint256 x090,
         uint256 x146,
         uint256 x091,
         uint256 x147,
         bytes32 x167,
         uint256 x161
     );

     event x004 (
         bytes32 indexed x081,
         uint256 x136,
         uint256 x090,
         uint256 x146,
         uint256 x091,
         uint256 x147
     );

     event x010 (
         bytes32 indexed x110,
         bytes32 indexed x166,
         bytes x127,
         uint256 x136,
         address x119,
         address x121,
         uint256 x071,
         uint256 x072
     );

     event x011 (
         bytes32 indexed x110,
         bytes32 indexed x166,
         uint256 x163,
         uint256 x158,
         uint256 x159,
         address x079,
         uint256 x164
     );

     event x009(
         bytes32 indexed x110,
         bytes32 indexed x166,
         uint256 x071,
         uint256 x072
     );

     struct x002 {
         
         address[2] x120; 
         uint256[4] x092; 
         uint256[4] x089; 
         uint256[2] x101; 
         uint256 x136;
         uint256 x083;
         bytes32 x021;
         uint256 x015;
         uint256 x161; 
         bool x104; 
         bool x107;
         uint256 x115;
         x013 x145;
     }

     
     struct x023 {
         bool x102;
         bool x103;
         uint256 x136;
         address x079; 
         uint256 x164; 
         
         address x119; 
         address x121; 
         address x122; 
         uint256[2] x092;
         uint256[2] x089;
         uint256[2] x075;
         x013 x145;
     }

     mapping(bytes32 => x023) public x170;
     mapping(bytes32 => x002) public x003;

     function x085(
         bytes32 x041,
         address x046,
         uint256 x030,
         address x058,
         uint256[2] x027 
     )
         public
         payable
     {
         require(x003[x041].x120[0] == address(0), "x002 has already been created.");
         require(x046 != 0x0, "No x122 address provided to LC creation");
         require(x027[0] >= 0 && x027[1] >= 0, "Balances cannot be negative");
         
         
         
         
         x003[x041].x120[0] = msg.sender;
         x003[x041].x120[1] = x046;

         if(x027[0] != 0) {
             require(msg.value == x027[0], "Eth balance does not match sent value");
             x003[x041].x092[0] = msg.value;
         }
         if(x027[1] != 0) {
             x003[x041].x145 = x013(x058);
             require(x003[x041].x145.x154(msg.sender, this, x027[1]),"CreateChannel: x145 x153 failure");
             x003[x041].x089[0] = x027[1];
         }

         x003[x041].x136 = 0;
         x003[x041].x083 = x030;
         
         
         x003[x041].x015 = now + x030;
         x003[x041].x101 = x027;

         emit x007(x041, msg.sender, x046, x027[0], x058, x027[1], x003[x041].x015);
     }

     function x014(bytes32 x041) public {
         require(msg.sender == x003[x041].x120[0] && x003[x041].x104 == false);
         require(now > x003[x041].x015);

         if(x003[x041].x101[0] != 0) {
             
             x003[x041].x120[0].x153(x003[x041].x092[0]);
         }
         if(x003[x041].x101[1] != 0) {
             
             require(x003[x041].x145.x153(x003[x041].x120[0], x003[x041].x089[0]),"CreateChannel: x145 x153 failure");
         }

         emit x004(x041, 0, x003[x041].x092[0], x003[x041].x089[0], 0, 0);

         
         delete x003[x041];
     }

     function x108(bytes32 x041, uint256[2] x027) public payable {
         
         require(x003[x041].x104 == false);
         require(msg.sender == x003[x041].x120[1]);

         if(x027[0] != 0) {
             require(msg.value == x027[0], "state balance does not match sent value");
             x003[x041].x092[1] = msg.value;
         }
         if(x027[1] != 0) {
             require(x003[x041].x145.x154(msg.sender, this, x027[1]),"x108: x145 x153 failure");
             x003[x041].x089[1] = x027[1];
         }

         x003[x041].x101[0]+=x027[0];
         x003[x041].x101[1]+=x027[1];
         
         x003[x041].x104 = true;
         x114++;

         emit x006(x041, x027[0], x027[1]);
     }


     
     
     function x088(bytes32 x041, address x130, uint256 x026, bool x106) public payable {
         require(x003[x041].x104 == true, "Tried adding funds to a closed x080");
         require(x130 == x003[x041].x120[0] || x130 == x003[x041].x120[1]);

         

         if (x003[x041].x120[0] == x130) {
             if(x106) {
                 require(x003[x041].x145.x154(msg.sender, this, x026),"x088: x145 x153 failure");
                 x003[x041].x089[2] += x026;
             } else {
                 require(msg.value == x026, "state balance does not match sent value");
                 x003[x041].x092[2] += msg.value;
             }
         }

         if (x003[x041].x120[1] == x130) {
             if(x106) {
                 require(x003[x041].x145.x154(msg.sender, this, x026),"x088: x145 x153 failure");
                 x003[x041].x089[3] += x026;
             } else {
                 require(msg.value == x026, "state balance does not match sent value");
                 x003[x041].x092[3] += msg.value;
             }
         }

         emit x005(x041, x130, x026, x106);
     }

     
     function x084(
         bytes32 x041,
         uint256 x049,
         uint256[4] x027, 
         string x051,
         string x052
     )
         public
     {
         
         
         require(x003[x041].x104 == true);
         uint256 x150 = x003[x041].x101[0] + x003[x041].x092[2] + x003[x041].x092[3];
         uint256 x152 = x003[x041].x101[1] + x003[x041].x089[2] + x003[x041].x089[3];
         require(x150 == x027[0] + x027[1]);
         require(x152 == x027[2] + x027[3]);

         bytes32 x055 = keccak256(
             x065.encodePacked(
                 x041,
                 true,
                 x049,
                 uint256(0),
                 bytes32(0x0),
                 x003[x041].x120[0],
                 x003[x041].x120[1],
                 x027[0],
                 x027[1],
                 x027[2],
                 x027[3]
             )
         );

         require(x003[x041].x120[0] == x012.x131(x055, x051));
         require(x003[x041].x120[1] == x012.x131(x055, x052));

         x003[x041].x104 = false;

         if(x027[0] != 0 || x027[1] != 0) {
             x003[x041].x120[0].x153(x027[0]);
             x003[x041].x120[1].x153(x027[1]);
         }

         if(x027[2] != 0 || x027[3] != 0) {
             require(x003[x041].x145.x153(x003[x041].x120[0], x027[2]),"happyCloseChannel: x145 x153 failure");
             require(x003[x041].x145.x153(x003[x041].x120[1], x027[3]),"happyCloseChannel: x145 x153 failure");
         }

         x114--;

         emit x004(x041, x049, x027[0], x027[1], x027[2], x027[3]);
     }

     

     function x160(
         bytes32 x041,
         uint256[6] x162, 
         bytes32 x024,
         string x051,
         string x052
     )
         public
     {
         x002 storage x080 = x003[x041];
         require(x080.x104);
         require(x080.x136 < x162[0]); 
         require(x080.x092[0] + x080.x092[1] >= x162[2] + x162[3]);
         require(x080.x089[0] + x080.x089[1] >= x162[4] + x162[5]);

         if(x080.x107 == true) {
             require(x080.x161 > now);
         }

         bytes32 x055 = keccak256(
             x065.encodePacked(
                 x041,
                 false,
                 x162[0],
                 x162[1],
                 x024,
                 x080.x120[0],
                 x080.x120[1],
                 x162[2],
                 x162[3],
                 x162[4],
                 x162[5]
             )
         );

         require(x080.x120[0] == x012.x131(x055, x051));
         require(x080.x120[1] == x012.x131(x055, x052));

         
         x080.x136 = x162[0];
         x080.x115 = x162[1];
         x080.x092[0] = x162[2];
         x080.x092[1] = x162[3];
         x080.x089[0] = x162[4];
         x080.x089[1] = x162[5];
         x080.x021 = x024;
         x080.x107 = true;
         x080.x161 = now + x080.x083;

         

         emit x008 (
             x041,
             x162[0],
             x162[1],
             x162[2],
             x162[3],
             x162[4],
             x162[5],
             x024,
             x080.x161
         );
     }

     
     function x100(
         bytes32 x041,
         bytes32 x064,
         bytes x047,
         address x044,
         address x045,
         uint256[2] x028,
         uint256[4] x027, 
         string x138
     )
         public
     {
         require(x003[x041].x104, "LC is closed.");
         
         require(!x170[x064].x102, "VC is closed.");
         
         require(x003[x041].x161 < now, "LC timeout not over.");
         
         require(x170[x064].x164 == 0);
         
         bytes32 x038 = keccak256(
             x065.encodePacked(x064, uint256(0), x044, x045, x028[0], x028[1], x027[0], x027[1], x027[2], x027[3])
         );

         
         require(x044 == x012.x131(x038, x138));

         
         require(x040(x038, x047, x003[x041].x021) == true);

         x170[x064].x119 = x044; 
         x170[x064].x121 = x045; 
         x170[x064].x136 = uint256(0);
         x170[x064].x092[0] = x027[0];
         x170[x064].x092[1] = x027[1];
         x170[x064].x089[0] = x027[2];
         x170[x064].x089[1] = x027[3];
         x170[x064].x075 = x028;
         x170[x064].x164 = now + x003[x041].x083;
         x170[x064].x103 = true;

         emit x010(x041, x064, x047, uint256(0), x044, x045, x027[0], x027[1]);
     }

     
     
     
     function x137(
         bytes32 x041,
         bytes32 x064,
         uint256 x163,
         address x044,
         address x045,
         uint256[4] x157, 
         string x138
     )
         public
     {
         require(x003[x041].x104, "LC is closed.");
         
         require(!x170[x064].x102, "VC is closed.");
         require(x170[x064].x136 < x163, "VC x136 is higher than update x136.");
         require(
             x170[x064].x092[1] < x157[1] && x170[x064].x089[1] < x157[3],
             "State updates may only increase x130 balance."
         );
         require(
             x170[x064].x075[0] == x157[0] + x157[1] &&
             x170[x064].x075[1] == x157[2] + x157[3],
             "Incorrect x074 for bonded amount");
         
         
         
         
         require(x003[x041].x161 < now); 

         bytes32 x062 = keccak256(
             x065.encodePacked(
                 x064,
                 x163,
                 x044,
                 x045,
                 x170[x064].x075[0],
                 x170[x064].x075[1],
                 x157[0],
                 x157[1],
                 x157[2],
                 x157[3]
             )
         );

         
         require(x170[x064].x119 == x012.x131(x062, x138));

         
         
         x170[x064].x079 = msg.sender;
         x170[x064].x136 = x163;

         
         x170[x064].x092[0] = x157[0];
         x170[x064].x092[1] = x157[1];
         x170[x064].x089[0] = x157[2];
         x170[x064].x089[1] = x157[3];

         x170[x064].x164 = now + x003[x041].x083;

         emit x011(x041, x064, x163, x157[0], x157[1], msg.sender, x170[x064].x164);
     }

     function x082(bytes32 x041, bytes32 x064) public {
         
         require(x003[x041].x104, "LC is closed.");
         require(x170[x064].x103, "VC is not in settlement state.");
         require(x170[x064].x164 < now, "Update vc timeout has not elapsed.");
         require(!x170[x064].x102, "VC is already closed");
         
         x003[x041].x115--;
         
         x170[x064].x102 = true;
         
         
         if(x170[x064].x119 == x003[x041].x120[0]) {
             x003[x041].x092[0] += x170[x064].x092[0];
             x003[x041].x092[1] += x170[x064].x092[1];

             x003[x041].x089[0] += x170[x064].x089[0];
             x003[x041].x089[1] += x170[x064].x089[1];
         } else if (x170[x064].x121 == x003[x041].x120[0]) {
             x003[x041].x092[0] += x170[x064].x092[1];
             x003[x041].x092[1] += x170[x064].x092[0];

             x003[x041].x089[0] += x170[x064].x089[1];
             x003[x041].x089[1] += x170[x064].x089[0];
         }

         emit x009(x041, x064, x170[x064].x089[0], x170[x064].x089[1]);
     }


     
     function x078(bytes32 x041) public {
         x002 storage x080 = x003[x041];

         
         require(x080.x104, "x002 is not open");
         require(x080.x107 == true);
         require(x080.x115 == 0);
         require(x080.x161 < now, "LC timeout over.");

         
         uint256 x150 = x080.x101[0] + x080.x092[2] + x080.x092[3];
         uint256 x152 = x080.x101[1] + x080.x089[2] + x080.x089[3];

         uint256 x123 = x080.x092[0] + x080.x092[1];
         uint256 x124 = x080.x089[0] + x080.x089[1];

         if(x123 < x150) {
             x080.x092[0]+=x080.x092[2];
             x080.x092[1]+=x080.x092[3];
         } else {
             require(x123 == x150);
         }

         if(x124 < x152) {
             x080.x089[0]+=x080.x089[2];
             x080.x089[1]+=x080.x089[3];
         } else {
             require(x124 == x152);
         }

         
         uint256 x093 = x080.x092[0];
         uint256 x094 = x080.x092[1];
         uint256 x148 = x080.x089[0];
         uint256 x149 = x080.x089[1];

         x080.x092[0] = 0;
         x080.x092[1] = 0;
         x080.x089[0] = 0;
         x080.x089[1] = 0;

         if(x093 != 0 || x094 != 0) {
             x080.x120[0].x153(x093);
             x080.x120[1].x153(x094);
         }

         if(x148 != 0 || x149 != 0) {
             require(
                 x080.x145.x153(x080.x120[0], x148),
                 "x078: x145 x153 failure"
             );
             require(
                 x080.x145.x153(x080.x120[1], x149),
                 "x078: x145 x153 failure"
             );
         }

         x080.x104 = false;
         x114--;

         emit x004(x041, x080.x136, x093, x094, x148, x149);
     }

     function x040(bytes32 x035, bytes x047, bytes32 x048) internal pure returns (bool) {
         bytes32 x086 = x035;
         bytes32 x128;

         for (uint256 x098 = 64; x098 <= x047.length; x098 += 32) {
             assembly { x128 := mload(add(x047, x098)) }

             if (x086 < x128) {
                 x086 = keccak256(x065.encodePacked(x086, x128));
             } else {
                 x086 = keccak256(x065.encodePacked(x128, x086));
             }
         }

         return x086 == x048;
     }

     
     function x095(bytes32 x099) public view returns (
         address[2],
         uint256[4],
         uint256[4],
         uint256[2],
         uint256,
         uint256,
         bytes32,
         uint256,
         uint256,
         bool,
         bool,
         uint256
     ) {
         x002 memory x080 = x003[x099];
         return (
             x080.x120,
             x080.x092,
             x080.x089,
             x080.x101,
             x080.x136,
             x080.x083,
             x080.x021,
             x080.x015,
             x080.x161,
             x080.x104,
             x080.x107,
             x080.x115
         );
     }

     function x096(bytes32 x099) public view returns(
         bool,
         bool,
         uint256,
         address,
         uint256,
         address,
         address,
         address,
         uint256[2],
         uint256[2],
         uint256[2]
     ) {
         x023 memory x169 = x170[x099];
         return(
             x169.x102,
             x169.x103,
             x169.x136,
             x169.x079,
             x169.x164,
             x169.x119,
             x169.x121,
             x169.x122,
             x169.x092,
             x169.x089,
             x169.x075
         );
     }
 }
