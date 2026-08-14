/*
 * @source: https://github.com/trailofbits/not-so-smart-contracts/blob/master/reentrancy/SpankChain_source_code/SpankChain_Payment.sol
 * @author: -
 * @vulnerable_at_lines: 426,430
 */

 // https://etherscan.io/address/0xf91546835f756da0c10cfa0cda95b15577b84aa7#code

 pragma solidity ^0.4.23;
 // produced by the Solididy File Flattener (c) David Appleton 2018
 // contact : dave@akomba.com
 // released under Apache 2.0 licence
 contract x019 {
     /* This is a slight change to the ERC20 base standard.
     function x151() constant returns (uint256 supply);
     is replaced with:
     uint256 public x151;
     This automatically creates a getter function for the x151.
     This is moved to the base contract since public getter functions are not
     currently recognised as an implementation of the matching abstract
     function by the compiler.
     */
     /// total amount of tokens
     uint256 public x151;

     /// @param x043 The address from which the balance will be retrieved
     /// @return The balance
     function x073(address x043) public constant returns (uint256 balance);

     /// @notice send `x063` x145 to `x057` from `msg.sender`
     /// @param x057 The address of the x130
     /// @param x063 The amount of x145 to be transferred
     /// @return Whether the x153 was successful or not
     function x153(address x057, uint256 x063) public returns (bool x142);

     /// @notice send `x063` x145 to `x057` from `x034` on the condition it is approved by `x034`
     /// @param x034 The address of the sender
     /// @param x057 The address of the x130
     /// @param x063 The amount of x145 to be transferred
     /// @return Whether the x153 was successful or not
     function x154(address x034, address x057, uint256 x063) public returns (bool x142);

     /// @notice `msg.sender` approves `x053` to spend `x063` tokens
     /// @param x053 The address of the account able to x153 the tokens
     /// @param x063 The amount of tokens to be approved for x153
     /// @return Whether the approval was successful or not
     function x068(address x053, uint256 x063) public returns (bool x142);

     /// @param x043 The address of the account owning tokens
     /// @param x053 The address of the account able to x153 the tokens
     /// @return Amount of x133 tokens x067 to spent
     function x066(address x043, address x053) public constant returns (uint256 x133);

     event x020(address indexed x034, address indexed x057, uint256 x063);
     event x001(address indexed x043, address indexed x053, uint256 x063);
 }

 library x012 {

     // @dev Recovers the address which has signed a message
     // @thanks https://gist.github.com/axic/5b33912c6f61ae6fd96d6c4a47afde6d
     function x131(bytes32 x036, string x050) public pure returns (address) {
         require(x036 != 0x00);

         // need this for test RPC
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

     // @dev Verifies if the message is signed by an address
     function x105(bytes32 x036, string x050, address x025) public pure returns (bool) {
         require(x025 != 0x0);

         return x025 == x131(x036, x050);
     }

     // @dev Converts an hexstring to bytes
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

     // @dev Parses a hexchar, like 'a', and returns its hex value, in this case 10
     function x118(string x029) public pure returns (uint) {
         bytes memory x076 = bytes(x029);
         // bool x087 = false;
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

     // @dev Converts a uint to a bytes32
     // @thanks https://ethereum.stackexchange.com/questions/4170/how-to-convert-a-uint-to-bytes-in-solidity
     function x155(uint x061) public pure returns (bytes x070) {
         x070 = new bytes(32);
         assembly {mstore(add(x070, 32), x061)}
     }

     // @dev Hashes the signed message
     // @ref https://github.com/ethereum/go-ethereum/issues/3731#issuecomment-293866868
     function x144(string x042) public pure returns (bytes32) {
         uint x111 = bytes(x042).length;
         require(x111 > 0);
         bytes memory x125 = "\x19Ethereum Signed Message:\n";
         return keccak256(x065.encodePacked(x125, x156(x111), x042));
     }

     // @dev Converts a uint in a string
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


     // @dev extract a x141
     // @thanks https://ethereum.stackexchange.com/questions/31457/x141-in-solidity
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
         //Default assumes x151 can't be over max (2^256 - 1).
         //If your x145 leaves out x151 and can issue more tokens as time goes on, you need to check if it doesn't wrap.
         //Replace the if with this one instead.
         //require(x074[msg.sender] >= x063 && x074[x057] + x063 > x074[x057]);
         require(x074[msg.sender] >= x063);
         x074[msg.sender] -= x063;
         x074[x057] += x063;
         emit x020(msg.sender, x057, x063);
         return true;
     }

     function x154(address x034, address x057, uint256 x063) public returns (bool x142) {
         //same as above. Replace this line with the following if you want to protect against wrapping uints.
         //require(x074[x034] >= x063 && x067[x034][msg.sender] >= x063 && x074[x057] + x063 > x074[x057]);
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

     /* Public variables of the x145 */

     /*
     NOTE:
     The following variables are OPTIONAL vanities. One does not have to include them.
     They allow one to customise the x145 contract & in no way influences the core functionality.
     Some wallets/interfaces might not even bother to look at this information.
     */
     string public x113;                   //fancy x113: eg Simon Bucks
     uint8 public x087;                //How many x087 to show. ie. There could 1000 base units with 3 x087. Meaning 0.980 SBX = 980 base units. It'x135 like comparing 1 wei to 1 ether.
     string public x143;                 //An identifier: eg SBX
     string public x168 = 'H0.1';       //human 0.1 standard. Just an arbitrary versioning scheme.

     constructor(
         uint256 x039,
         string x059,
         uint8 x031,
         string x060
         ) public {
         x074[msg.sender] = x039;               // Give the creator all initial tokens
         x151 = x039;                        // Update total supply
         x113 = x059;                                   // Set the x113 for display purposes
         x087 = x031;                            // Amount of x087 for display purposes
         x143 = x060;                               // Set the x143 for display purposes
     }

     /* Approves and then calls the receiving contract */
     function x069(address x053, uint256 x063, bytes x033) public returns (bool x142) {
         x067[msg.sender][x053] = x063;
         emit x001(msg.sender, x053, x063);

         //call the receiveApproval function on the contract you want to be notified. This crafts the function signature manually so one doesn't have to include a contract in here just for this.
         //receiveApproval(address x034, uint256 x063, address _tokenContract, bytes x033)
         //it is assumed that when does this that the call *should* succeed, otherwise one would use vanilla x068 instead.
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
         //TODO: figure out if it'x135 better just to split arrays by x074/deposits instead of eth/erc20
         address[2] x120; // 0: x119 1: x122
         uint256[4] x092; // 0: x071 1:balanceI 2:depositedA 3:depositedI
         uint256[4] x089; // 0: x071 1:balanceI 2:depositedA 3:depositedI
         uint256[2] x101; // 0: eth 1: tokens
         uint256 x136;
         uint256 x083;
         bytes32 x021;
         uint256 x015;
         uint256 x161; // when update LC times out
         bool x104; // true when both parties have joined
         bool x107;
         uint256 x115;
         x013 x145;
     }

     // virtual-x080 state
     struct x023 {
         bool x102;
         bool x103;
         uint256 x136;
         address x079; // Initiator of challenge
         uint256 x164; // when update VC times out
         // x080 state
         address x119; // VC participant A
         address x121; // VC participant B
         address x122; // LC hub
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
         uint256[2] x027 // [eth, x145]
     )
         public
         payable
     {
         require(x003[x041].x120[0] == address(0), "x002 has already been created.");
         require(x046 != 0x0, "No x122 address provided to LC creation");
         require(x027[0] >= 0 && x027[1] >= 0, "Balances cannot be negative");
         // Set initial ledger x080 state
         // Alice must execute this and we assume the initial state
         // to be signed from this requirement
         // Alternative is to check a sig as in x108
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
         // is close flag, lc state x136, number open vc, vc root hash, x119...
         //x003[x041].stateHash = keccak256(uint256(0), uint256(0), uint256(0), bytes32(0x0), bytes32(msg.sender), bytes32(x046), x071, balanceI);
         x003[x041].x015 = now + x030;
         x003[x041].x101 = x027;

         emit x007(x041, msg.sender, x046, x027[0], x058, x027[1], x003[x041].x015);
     }

     function x014(bytes32 x041) public {
         require(msg.sender == x003[x041].x120[0] && x003[x041].x104 == false);
         require(now > x003[x041].x015);

         if(x003[x041].x101[0] != 0) {
             // <yes> <report> REENTRANCY
             x003[x041].x120[0].x153(x003[x041].x092[0]);
         }
         if(x003[x041].x101[1] != 0) {
             // <yes> <report> REENTRANCY
             require(x003[x041].x145.x153(x003[x041].x120[0], x003[x041].x089[0]),"CreateChannel: x145 x153 failure");
         }

         emit x004(x041, 0, x003[x041].x092[0], x003[x041].x089[0], 0, 0);

         // only safe to delete since no action was taken on this x080
         delete x003[x041];
     }

     function x108(bytes32 x041, uint256[2] x027) public payable {
         // require the x080 is not open yet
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
         // no longer allow joining functions to be called
         x003[x041].x104 = true;
         x114++;

         emit x006(x041, x027[0], x027[1]);
     }


     // additive updates of monetary state
     // TODO check this for attack vectors
     function x088(bytes32 x041, address x130, uint256 x026, bool x106) public payable {
         require(x003[x041].x104 == true, "Tried adding funds to a closed x080");
         require(x130 == x003[x041].x120[0] || x130 == x003[x041].x120[1]);

         //if(x003[x041].x145)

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

     // TODO: Check there are no open virtual channels, the client should have cought this before signing a close LC state update
     function x084(
         bytes32 x041,
         uint256 x049,
         uint256[4] x027, // 0: x090 1:x091 2:x146 3:x147
         string x051,
         string x052
     )
         public
     {
         // assume num open vc is 0 and root hash is 0x0
         //require(x003[x041].x136 < x049);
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

     // Byzantine functions

     function x160(
         bytes32 x041,
         uint256[6] x162, // [x136, x116, x093, x094, x148, x149]
         bytes32 x024,
         string x051,
         string x052
     )
         public
     {
         x002 storage x080 = x003[x041];
         require(x080.x104);
         require(x080.x136 < x162[0]); // do same as vc x136 check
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

         // update LC state
         x080.x136 = x162[0];
         x080.x115 = x162[1];
         x080.x092[0] = x162[2];
         x080.x092[1] = x162[3];
         x080.x089[0] = x162[4];
         x080.x089[1] = x162[5];
         x080.x021 = x024;
         x080.x107 = true;
         x080.x161 = now + x080.x083;

         // make settlement flag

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

     // supply initial state of VC to "prime" the force push game
     function x100(
         bytes32 x041,
         bytes32 x064,
         bytes x047,
         address x044,
         address x045,
         uint256[2] x028,
         uint256[4] x027, // 0: x090 1:x091 2:x146 3:x147
         string x138
     )
         public
     {
         require(x003[x041].x104, "LC is closed.");
         // sub-x080 must be open
         require(!x170[x064].x102, "VC is closed.");
         // Check time has passed on x161 and has not passed the time to store a vc state
         require(x003[x041].x161 < now, "LC timeout not over.");
         // prevent rentry of initializing vc state
         require(x170[x064].x164 == 0);
         // x121 is now Ingrid
         bytes32 x038 = keccak256(
             x065.encodePacked(x064, uint256(0), x044, x045, x028[0], x028[1], x027[0], x027[1], x027[2], x027[3])
         );

         // Make sure Alice has signed initial vc state (A/B in oldState)
         require(x044 == x012.x131(x038, x138));

         // Check the oldState is in the root hash
         require(x040(x038, x047, x003[x041].x021) == true);

         x170[x064].x119 = x044; // VC participant A
         x170[x064].x121 = x045; // VC participant B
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

     //TODO: verify state transition since the hub did not agree to this state
     // make sure the A/B x074 are not beyond ingrids bonds
     // Params: vc init state, vc final balance, vcID
     function x137(
         bytes32 x041,
         bytes32 x064,
         uint256 x163,
         address x044,
         address x045,
         uint256[4] x157, // [ethupdateBalA, ethupdateBalB, tokenupdateBalA, tokenupdateBalB]
         string x138
     )
         public
     {
         require(x003[x041].x104, "LC is closed.");
         // sub-x080 must be open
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
         // Check time has passed on x161 and has not passed the time to store a vc state
         // x170[x064].x164 should be 0 on uninitialized vc state, and this should
         // fail if initVC() isn't called first
         // require(x003[x041].x161 < now && now < x170[x064].x164);
         require(x003[x041].x161 < now); // for testing!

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

         // Make sure Alice has signed a higher x136 new state
         require(x170[x064].x119 == x012.x131(x062, x138));

         // store VC data
         // we may want to record who is initiating on-chain settles
         x170[x064].x079 = msg.sender;
         x170[x064].x136 = x163;

         // x080 state
         x170[x064].x092[0] = x157[0];
         x170[x064].x092[1] = x157[1];
         x170[x064].x089[0] = x157[2];
         x170[x064].x089[1] = x157[3];

         x170[x064].x164 = now + x003[x041].x083;

         emit x011(x041, x064, x163, x157[0], x157[1], msg.sender, x170[x064].x164);
     }

     function x082(bytes32 x041, bytes32 x064) public {
         // require(x161 > now)
         require(x003[x041].x104, "LC is closed.");
         require(x170[x064].x103, "VC is not in settlement state.");
         require(x170[x064].x164 < now, "Update vc timeout has not elapsed.");
         require(!x170[x064].x102, "VC is already closed");
         // reduce the number of open virtual channels stored on LC
         x003[x041].x115--;
         // close vc flags
         x170[x064].x102 = true;
         // re-introduce the x074 back into the LC state from the settled VC
         // decide if this lc is alice or bob in the vc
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


     // todo: allow ethier lc.end-user to nullify the settled LC state and return to off-chain
     function x078(bytes32 x041) public {
         x002 storage x080 = x003[x041];

         // check settlement flag
         require(x080.x104, "x002 is not open");
         require(x080.x107 == true);
         require(x080.x115 == 0);
         require(x080.x161 < now, "LC timeout over.");

         // if off chain state update didnt reblance deposits, just return to x088 owner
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

         // reentrancy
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

     //Struct Getters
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
