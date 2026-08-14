/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 1152,1496,2467
 */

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
/**
 * @title x026
 * @dev The x026 contract has an x237 address, and provides basic authorization control
 * functions, this simplifies the implementation of "user permissions".
 */
contract x026 {
  address public x237;


  /**
   * @dev The x026 constructor sets the original `x237` of the contract to the sender
   * account.
   */
  function x026() {
    x237 = msg.sender;
  }


  /**
   * @dev Throws if called by any account other than the x237.
   */
  modifier x234() {
    require(msg.sender == x237);
    x047;
  }


  /**
   * @dev Allows the current x237 to x305 control of the contract to a x224.
   * @param x224 The address to x305 ownership to.
   */
  function x307(address x224) x234 {
    if (x224 != address(0)) {
      x237 = x224;
    }
  }

}

/// @title Interface for contracts conforming to ERC-721: Non-Fungible Tokens
/// @author Dieter Shirley <dete@axiomzen.co> (https://github.com/dete)
contract x015 {
    // Required methods
    function x304() public view returns (uint256 x300);
    function x139(address x104) public view returns (uint256 balance);
    function x239(uint256 x122) external view returns (address x237);
    function x130(address x120, uint256 x122) external;
    function x305(address x120, uint256 x122) external;
    function x306(address x081, address x120, uint256 x122) external;

    // Events
    event x045(address from, address to, uint256 x296);
    event x002(address x237, address x132, uint256 x296);

    // Optional
    // function x220() public view returns (string x220);
    // function x293() public view returns (string x293);
    // function x299(address x104) external view returns (uint256[] tokenIds);
    // function tokenMetadata(uint256 x122, string _preferredTransport) public view returns (string infoUrl);

    // ERC-165 Compatibility (https://github.com/ethereum/EIPs/issues/165)
    function x289(bytes4 x086) external view returns (bool);
}

contract x022 {
    /// @dev simply a boolean to indicate this is the contract we expect to be
    function x204() public pure returns (bool);

    /// @dev given x187 of kitten 1 & 2, return a genetic combination - may have a random factor
    /// @param x188 x187 of mom
    /// @param x189 x187 of x276
    /// @return the x187 that are supposed to be passed down the child
    function x219(uint256[2] x188, uint256[2] x189,uint256 x180,uint256 x181, uint256 x294) public returns (uint256[2]);

    function x194(uint256[2] x184) public view returns(uint256);

    /// @dev get sex from x187 0: female 1: male
    function x195(uint256[2] x184) public view returns(uint256);

    /// @dev get wizz type from x184
    function x198(uint256[2] x184) public view returns(uint256);

    function x158(uint256[2] x082) public returns(uint256[2]);
}

/// @title A facet of x032 that manages special access privileges.
/// @author Axiom Zen (https://www.axiomzen.co)
/// @dev See the x032 contract documentation to understand how the various contract facets are arranged.
contract x028 {
    // This facet controls access control for CryptoPandas. There are four roles managed here:
    //
    //     - The CEO: The CEO can reassign other roles and change the addresses of our dependent smart
    //         contracts. It is also the only role that can x308 the smart contract. It is initially
    //         set to the address that created the smart contract in the x032 constructor.
    //
    //     - The CFO: The CFO can withdraw funds from x032 and its x133 contracts.
    //
    //     - The COO: The COO can release gen0 x247 to x133, and mint promo cats.
    //
    // It should be noted that these roles are distinct without overlap in their access abilities, the
    // abilities listed for each role above are exhaustive. In particular, while the CEO can assign any
    // address to any role, the CEO address itself doesn't have the ability to act in those roles. This
    // restriction is intentional so that we aren't tempted to use the CEO address frequently out of
    // convenience. The less we use an address, the less likely it is that we somehow compromise the
    // account.

    /// @dev Emited when contract is upgraded - See README.md for updgrade plan
    event x013(address x221);

    // The addresses of the accounts (or contracts) that can execute actions within each roles.
    address public x154;
    address public x155;
    address public x160;

    // @dev Keeps track whether the contract is x250. When that is true, most actions are blocked
    bool public x250 = false;

    /// @dev Access modifier for CEO-only functionality
    modifier x230() {
        require(msg.sender == x154);
        x047;
    }

    /// @dev Access modifier for CFO-only functionality
    modifier x231() {
        require(msg.sender == x155);
        x047;
    }

    /// @dev Access modifier for COO-only functionality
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

    /// @dev Assigns a new address to act as the CEO. Only available to the current CEO.
    /// @param x098 The address of the new CEO
    function x266(address x098) external x230 {
        require(x098 != address(0));

        x154 = x098;
    }

    /// @dev Assigns a new address to act as the CFO. Only available to the current CEO.
    /// @param x099 The address of the new CFO
    function x267(address x099) external x230 {
        require(x099 != address(0));

        x155 = x099;
    }

    /// @dev Assigns a new address to act as the COO. Only available to the current CEO.
    /// @param x100 The address of the new COO
    function x268(address x100) external x230 {
        require(x100 != address(0));

        x160 = x100;
    }

    /*** x036 functionality adapted from OpenZeppelin ***/

    /// @dev Modifier to allow actions only when the contract IS NOT x250
    modifier x310() {
        require(!x250);
        x047;
    }

    /// @dev Modifier to allow actions only when the contract IS x250
    modifier x311 {
        require(x250);
        x047;
    }

    /// @dev Called by any "C-level" role to x249 the contract. Used only when
    ///  a bug or exploit is detected and we need to limit damage.
    function x249() external x232 x310 {
        x250 = true;
    }

    /// @dev Unpauses the smart contract. Can only be called by the CEO, since
    ///  one reason we may x249 the contract is when CFO or COO accounts are
    ///  compromised.
    /// @notice This is public rather than external so it can be called by
    ///  derived contracts.
    function x308() public x230 x311 {
        // can't x308 if contract was upgraded
        x250 = false;
    }
}








/// @title Base contract for CryptoPandas. Holds all x159 structs, events and base variables.
/// @author Axiom Zen (https://www.axiomzen.co)
/// @dev See the x032 contract documentation to understand how the various contract facets are arranged.
contract x030 is x028 {
    /*** EVENTS ***/

    uint256 public constant x020 = 16200;
    uint256 public x182;

    /// @dev The x008 event is fired whenever a new kitten comes into existence. This obviously
    ///  includes any time a cat is created through the x200 method, but it is also called
    ///  when a new gen0 cat is created.
    event x008(address x237, uint256 x243, uint256 x217, uint256 x278, uint256[2] x187);

    /// @dev x045 event as defined in current draft of x015. Emitted every time a kitten
    ///  ownership is assigned, including births.
    event x045(address from, address to, uint256 x296);

    /*** DATA TYPES ***/

    /// @dev The main x027 struct. Every cat in CryptoPandas is represented by a copy
    ///  of this structure, so great care was taken to ensure that it fits neatly into
    ///  exactly two 256-bit words. Note that the order of the members in this structure
    ///  Ref: http://solidity.readthedocs.io/en/develop/miscellaneous.html
    struct x027 {
        // The x027's genetic code is packed into these 256-bits, the format is
        // sooper-sekret! A cat's x187 never change.
        uint256[2] x187;

        // The timestamp from the block when this cat came into existence.
        uint64 x145;

        // The minimum timestamp after which this cat can engage in breeding
        // activities again. This same timestamp is used for the pregnancy
        // timer (for matrons) as well as the siring cooldown.
        uint64 x161;

        // The ID of the parents of this panda, set to 0 for gen0 cats.
        // Note that using 32-bit unsigned integers limits us to a "mere"
        // 4 billion cats. This number might seem small until you realize
        // that Ethereum currently has a limit of about 500 million
        // transactions per year! So, this definitely won't be a problem
        // for several years (even as Ethereum learns to scale).
        uint32 x217;
        uint32 x278;

        // Set to the ID of the x276 cat for matrons that are pregnant,
        // zero otherwise. A non-zero value here is how we know a cat
        // is pregnant. Used to retrieve the genetic material for the new
        // kitten when the birth transpires.
        uint32 x281;

        // Set to the index in the cooldown array (see below) that represents
        // the current cooldown x175 for this x027. This starts at zero
        // for gen0 cats, and is initialized to floor(x186/2) for others.
        // Incremented by one for each successful breeding action, regardless
        // of whether this cat is acting as x216 or x276.
        uint16 x162;

        // The "x186 number" of this cat. Cats minted by the CK contract
        // for sale are called "gen0" and have a x186 number of 0. The
        // x186 number of all other cats is the larger of the two x186
        // numbers of their parents, plus one.
        // (x201.e. max(x216.x186, x276.x186) + 1)
        uint16 x186;
    }

    /*** CONSTANTS ***/

    /// @dev A lookup table indicating the cooldown x175 after any successful
    ///  breeding action, called "pregnancy time" for matrons and "siring cooldown"
    ///  for sires. Designed such that the cooldown roughly doubles each time a cat
    ///  is bred, encouraging owners not to just keep breeding the same cat over
    ///  and over again. Caps out at one week (a cat can breed an unbounded number
    ///  of times, and the maximum cooldown is always seven days).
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

    // An approximation of currently how many seconds are in between blocks.
    uint256 public x261 = 15;

    /*** STORAGE ***/

    /// @dev An array containing the x027 struct for all Pandas in existence. The ID
    ///  of each cat is actually an index into this array. Note that ID 0 is a negacat,
    ///  the unPanda, the mythical beast that is the parent of all gen0 cats. A bizarre
    ///  creature that is both x216 and x276... to itself! Has an invalid genetic code.
    ///  In other words, cat ID 0 is invalid... ;-)
    x027[] x247;

    /// @dev A mapping from cat IDs to the address that owns them. All cats have
    ///  some valid x237 address, even gen0 cats are created with a non-zero x237.
    mapping (uint256 => address) public x245;

    // @dev A mapping from x237 address to x164 of tokens that address owns.
    //  Used internally inside x139() to resolve ownership x164.
    mapping (address => uint256) x241;

    /// @dev A mapping from PandaIDs to an address that has been x132 to call
    ///  x306(). Each x027 can only have one x132 address for x305
    ///  at any time. A zero value means no approval is outstanding.
    mapping (uint256 => address) public x244;

    /// @dev A mapping from PandaIDs to an address that has been x132 to use
    ///  this x027 for siring via breedWith(). Each x027 can only have one x132
    ///  address for siring at any time. A zero value means no approval is outstanding.
    mapping (uint256 => address) public x277;

    /// @dev The address of the x009 contract that handles sales of Pandas. This
    ///  same contract handles both peer-to-peer sales as well as the gen0 sales which are
    ///  initiated every 15 minutes.
    x041 public x258;

    /// @dev The address of a custom x009 subclassed contract that handles siring
    ///  auctions. Needs to be separate from x258 because the actions taken on success
    ///  after a sales and siring x133 are quite different.
    x043 public x280;


    /// @dev The address of the sibling contract that is used to implement the sooper-sekret
    ///  genetic combination algorithm.
    x022 public x185;


    x042 public x259;


    // wizz panda x300
    mapping (uint256 => uint256) public x318;
    mapping (uint256 => uint256) public x317;

    
    /// wizz panda control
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

    /// @dev Assigns ownership of a specific x027 to an address.
    function x125(address x081, address x120, uint256 x122) internal {
        // Since the number of kittens is capped to 2^32 we can't overflow this
        x241[x120]++;
        // x305 ownership
        x245[x122] = x120;
        // When creating new kittens x081 is 0x0, but we can't account that address.
        if (x081 != address(0)) {
            x241[x081]--;
            // once the kitten is transferred also clear x276 allowances
            delete x277[x122];
            // clear any previously x132 ownership exchange
            delete x244[x122];
        }
        // Emit the x305 event.
        x045(x081, x120, x122);
    }

    /// @dev An internal method that creates a new panda and stores it. This
    ///  method doesn't do any checking and should only be called when the
    ///  input data is known to be valid. Will generate both a x008 event
    ///  and a x045 event.
    /// @param x096 The panda ID of the x216 of this cat (zero for gen0)
    /// @param x116 The panda ID of the x276 of this cat (zero for gen0)
    /// @param x083 The x186 number of this cat, must be computed by caller.
    /// @param x084 The panda's genetic code.
    /// @param x104 The inital x237 of this cat, must be non-zero (except for the unPanda, ID 0)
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
        // These requires are not strictly necessary, our calling code should make
        // sure that these conditions are never broken. However! x070() is already
        // an expensive call (for storage), and it doesn't hurt to be especially careful
        // to ensure our data structures are always valid.
        require(x096 == uint256(uint32(x096)));
        require(x116 == uint256(uint32(x116)));
        require(x083 == uint256(uint16(x083)));


        // New panda starts with the same cooldown as parent gen/2
        uint16 x162 = 0;
        // when contract creation, x185 ref is null 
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
            // gensis panda x162 should be 24 hours
            if (x124 == 1){
                x162 = 5;
            }

            // increase wizz counter
            if (x124>0){
                x317[x124] = x317[x124] + 1;
            }
            // all gen0&gen1 except gensis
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

        // It's probably never going to happen, 4 billion cats is A LOT, but
        // let's just be 100% sure we never let this happen.
        require(x223 == uint256(uint32(x223)));

        // emit the birth event
        x008(
            x104,
            x223,
            uint256(x107.x217),
            uint256(x107.x278),
            x107.x187
        );

        // This will assign ownership, and also emit the x045 event as
        // per x015 draft
        x125(0, x104, x223);
        
        return x223;
    }

    // Any C-level can fix how many seconds per blocks are currently observed.
    function x273(uint256 x262) external x232 {
        require(x262 < x163[0]);
        x261 = x262;
    }
}
/// @title The external contract that is responsible for generating metadata for the x247,
///  it has one function that will return the data as bytes.
contract x016 {
    /// @dev Given a token Id, returns a byte array that is supposed to be converted into string.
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







/// @title The facet of the CryptoPandas core contract that manages ownership, ERC-721 (draft) compliant.
/// @author Axiom Zen (https://www.axiomzen.co)
/// @dev Ref: https://github.com/ethereum/EIPs/issues/721
///  See the x032 contract documentation to understand how the various contract facets are arranged.
contract x035 is x030, x015 {

    /// @notice Name and x293 of the non fungible token, as defined in x015.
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

    /// @notice Introspection interface as per ERC-165 (https://github.com/ethereum/EIPs/issues/165).
    ///  Returns true for any standardized interfaces implemented by this contract. We implement
    ///  ERC-165 (obviously!) and ERC-721.
    function x289(bytes4 x086) external view returns (bool)
    {
        // DEBUG ONLY
        //require((x023 == 0x01ffc9a7) && (x024 == 0x9a20483d));

        return ((x086 == x023) || (x086 == x024));
    }

    // Internal utility functions: These functions all assume that their input arguments
    // are valid. We leave it to public methods to sanitize their inputs and follow
    // the required logic.

    /// @dev Checks if a given address is the current x237 of a particular x027.
    /// @param x066 the address we are validating against.
    /// @param x122 kitten id, only valid when > 0
    function x105(address x066, uint256 x122) internal view returns (bool) {
        return x245[x122] == x066;
    }

    /// @dev Checks if a given address currently has transferApproval for a particular x027.
    /// @param x066 the address we are confirming kitten is x132 for.
    /// @param x122 kitten id, only valid when > 0
    function x056(address x066, uint256 x122) internal view returns (bool) {
        return x244[x122] == x066;
    }

    /// @dev Marks an address as being x132 for x306(), overwriting any previous
    ///  approval. Setting x055 to address(0) clears all x305 approval.
    ///  NOTE: x054() does NOT send the x002 event. This is intentional because
    ///  x054() and x306() are used together for putting Pandas on x133, and
    ///  there is no value in spamming the log with x002 events in that case.
    function x054(uint256 x122, address x055) internal {
        x244[x122] = x055;
    }

    /// @notice Returns the number of Pandas owned by a specific address.
    /// @param x104 The x237 address to check.
    /// @dev Required for ERC-721 compliance
    function x139(address x104) public view returns (uint256 x164) {
        return x241[x104];
    }

    /// @notice Transfers a x027 to another address. If transferring to a smart
    ///  contract be VERY CAREFUL to ensure that it is aware of ERC-721 (or
    ///  CryptoPandas specifically) or your x027 may be lost forever. Seriously.
    /// @param x120 The address of the recipient, can be a user or contract.
    /// @param x122 The ID of the x027 to x305.
    /// @dev Required for ERC-721 compliance.
    function x305(
        address x120,
        uint256 x122
    )
        external
        x310
    {
        // Safety check to prevent against an unexpected 0x0 default.
        require(x120 != address(0));
        // Disallow transfers to this contract to prevent accidental misuse.
        // The contract should never own any x247 (except very briefly
        // after a gen0 cat is created and before it goes on x133).
        require(x120 != address(this));
        // Disallow transfers to the x133 contracts to prevent accidental
        // misuse. x003 contracts should only take ownership of x247
        // through the allow + x306 flow.
        require(x120 != address(x258));
        require(x120 != address(x280));

        // You can only send your own cat.
        require(x105(msg.sender, x122));

        // Reassign ownership, clear pending approvals, emit x045 event.
        x125(msg.sender, x120, x122);
    }

    /// @notice Grant another address the right to x305 a specific x027 via
    ///  x306(). This is the preferred flow for transfering NFTs to contracts.
    /// @param x120 The address to be granted x305 approval. Pass address(0) to
    ///  clear all approvals.
    /// @param x122 The ID of the x027 that can be transferred if this call succeeds.
    /// @dev Required for ERC-721 compliance.
    function x130(
        address x120,
        uint256 x122
    )
        external
        x310
    {
        // Only an x237 can grant x305 approval.
        require(x105(msg.sender, x122));

        // Register the approval (replacing any previous approval).
        x054(x122, x120);

        // Emit approval event.
        x002(msg.sender, x120, x122);
    }

    /// @notice x045 a x027 owned by another address, for which the calling address
    ///  has previously been granted x305 approval by the x237.
    /// @param x081 The address that owns the x027 to be transfered.
    /// @param x120 The address that should take ownership of the x027. Can be any address,
    ///  including the caller.
    /// @param x122 The ID of the x027 to be transferred.
    /// @dev Required for ERC-721 compliance.
    function x306(
        address x081,
        address x120,
        uint256 x122
    )
        external
        x310
    {
        // Safety check to prevent against an unexpected 0x0 default.
        require(x120 != address(0));
        // Disallow transfers to this contract to prevent accidental misuse.
        // The contract should never own any x247 (except very briefly
        // after a gen0 cat is created and before it goes on x133).
        require(x120 != address(this));
        // Check for approval and valid ownership
        require(x056(msg.sender, x122));
        require(x105(x081, x122));

        // Reassign ownership (also clears pending approvals and emits x045 event).
        x125(x081, x120, x122);
    }

    /// @notice Returns the x300 number of Pandas currently in existence.
    /// @dev Required for ERC-721 compliance.
    function x304() public view returns (uint) {
        return x247.length - 1;
    }

    /// @notice Returns the address currently assigned ownership of a given x027.
    /// @dev Required for ERC-721 compliance.
    function x239(uint256 x122)
        external
        view
        returns (address x237)
    {
        x237 = x245[x122];

        require(x237 != address(0));
    }

    /// @notice Returns a list of all x027 IDs assigned to an address.
    /// @param x104 The x237 whose Pandas we are interested in.
    /// @dev This method MUST NEVER be called by smart contract code. First, it's fairly
    ///  expensive (it walks the entire x027 array looking for cats belonging to x237),
    ///  but it also returns a dynamic array, which is only supported for web3 calls, and
    ///  not contract-to-contract calls.
    function x299(address x104) external view returns(uint256[] x240) {
        uint256 x295 = x139(x104);

        if (x295 == 0) {
            // Return an empty array
            return new uint256[](0);
        } else {
            uint256[] memory x256 = new uint256[](x295);
            uint256 x301 = x304();
            uint256 x257 = 0;

            // We x164 on the fact that all cats have IDs starting at 1 and increasing
            // sequentially up to the totalCat x164.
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

    /// @dev Adapted from memcpy() by @arachnid (Nick Johnson <arachnid@notdot.net>)
    ///  This method is licenced under the Apache License.
    ///  Ref: https://github.com/Arachnid/solidity-stringutils/blob/2f6ca9accb48ae14c66f1437ec50ed19a0616f78/strings.sol
    function x097(uint x073, uint x117, uint x094) private view {
        // Copy word-length chunks while possible
        for(; x094 >= 32; x094 -= 32) {
            assembly {
                mstore(x073, mload(x117))
            }
            x073 += 32;
            x117 += 32;
        }

        // Copy remaining bytes
        uint256 x215 = 256 ** (32 - x094) - 1;
        assembly {
            let x283 := and(mload(x117), not(x215))
            let x174 := and(mload(x073), x215)
            mstore(x073, or(x174, x283))
        }
    }

    /// @dev Adapted from toString(slice) by @arachnid (Nick Johnson <arachnid@notdot.net>)
    ///  This method is licenced under the Apache License.
    ///  Ref: https://github.com/Arachnid/solidity-stringutils/blob/2f6ca9accb48ae14c66f1437ec50ed19a0616f78/strings.sol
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




/// @title A facet of x032 that manages x027 siring, gestation, and birth.
/// @author Axiom Zen (https://www.axiomzen.co)
/// @dev See the x032 contract documentation to understand how the various contract facets are arranged.
contract x031 is x035 {

    uint256 public constant x021 = 100;

    /// @dev The x038 event is fired when two cats successfully breed and the pregnancy
    ///  timer begins for the x216.
    event x038(address x237, uint256 x217, uint256 x278, uint256 x161);
    /// @dev The x001 event is fired when two cats breed failed.
    event x001(address x237, uint256 x217, uint256 x278);

    /// @notice The minimum payment required to use x146(). This fee goes towards
    ///  the gas cost paid by whatever calls x200(), and can be dynamically updated by
    ///  the COO role as the gas x252 changes.
    uint256 public x135 = 2 finney;

    // Keeps track of number of pregnant x247.
    uint256 public x251;

    mapping(uint256 => address) x157;


    /// @dev Update the address of the genetic contract, can only be called by the CEO.
    /// @param x051 An address of a GeneScience contract instance to be used from this point forward.
    function x269(address x051) external x230 {
        x022 x152 = x022(x051);

        // NOTE: verify that a contract is what we expect - https://github.com/Lunyr/crowdsale-contracts/blob/cfadd15986c30521d8ba7d5b6f57b4fefcc7ac38/contracts/LunyrToken.sol#L117
        require(x152.x204());

        // Set the new contract address
        x185 = x152;
    }

    /// @dev Checks that a given kitten is able to breed. Requires that the
    ///  current cooldown is finished (for sires) and also checks that there is
    ///  no pending pregnancy.
    function x088(x027 x092) internal view returns(bool) {
        // In addition to checking the x161, we also need to check to see if
        // the cat has a pending birth; there can be some period of time between the end
        // of the pregnacy timer and the birth event.
        return (x092.x281 == 0) && (x092.x161 <= uint64(block.number));
    }

    /// @dev Check if a x276 has authorized breeding with this x216. True if both x276
    ///  and x216 have the same x237, or if the x276 has given siring permission to
    ///  the x216's x237 (via x131()).
    function x090(uint256 x116, uint256 x096) internal view returns(bool) {
        address x218 = x245[x096];
        address x279 = x245[x116];

        // Siring is okay if they have same x237, or if the x216's x237 was given
        // permission to breed with this x276.
        return (x218 == x279 || x277[x116] == x218);
    }

    /// @dev Set the cooldownEndTime for the given x027, based on its current x162.
    ///  Also increments the x162 (unless it has hit the cap).
    /// @param x093 A reference to the x027 in storage which needs its timer started.
    function x126(x027 storage x093) internal {
        // Compute an estimation of the cooldown time in blocks (based on current x162).
        x093.x161 = uint64((x163[x093.x162] / x261) + block.number);


        // Increment the breeding x164, clamping it at 13, which is the length of the
        // x163 array. We could check the array size dynamically, but hard-coding
        // this as a constant saves gas. Yay, Solidity!
        if (x093.x162 < 8 && x185.x198(x093.x187) != 1) {
            x093.x162 += 1;
        }
    }

    /// @notice Grants approval to another user to x276 with one of your Pandas.
    /// @param x050 The address that will be able to x276 with your x027. Set to
    ///  address(0) to clear all siring approvals for this x027.
    /// @param x116 A x027 that you own that x050 will now be able to x276 with.
    function x131(address x050, uint256 x116)
    external
    x310 {
        require(x105(msg.sender, x116));
        x277[x116] = x050;
    }

    /// @dev Updates the minimum payment required for calling giveBirthAuto(). Can only
    ///  be called by the COO address. (This fee is used to offset the gas cost incurred
    ///  by the autobirth daemon).
    function x265(uint256 x309) external x233 {
        x135 = x309;
    }

    /// @dev Checks to see if a given x027 is pregnant and (if so) if the gestation
    ///  period has passed.
    function x089(x027 x095) private view returns(bool) {
        return (x095.x281 != 0) && (x095.x161 <= uint64(block.number));
    }

    /// @notice Checks that a given kitten is able to breed (x201.e. it is not pregnant or
    ///  in the middle of a siring cooldown).
    /// @param x108 reference the id of the kitten, any user can inquire about it
    function x208(uint256 x108)
    public
    view
    returns(bool) {
        require(x108 > 0);
        x027 storage x212 = x247[x108];
        return x088(x212);
    }

    /// @dev Checks whether a panda is currently pregnant.
    /// @param x108 reference the id of the kitten, any user can inquire about it
    function x206(uint256 x108)
    public
    view
    returns(bool) {
        require(x108 > 0);
        // A panda is pregnant if and only if this field is set
        return x247[x108].x281 != 0;
    }

    /// @dev Internal check to see if a given x276 and x216 are a valid mating pair. DOES NOT
    ///  check ownership permissions (that is up to the caller).
    /// @param x095 A reference to the x027 struct of the potential x216.
    /// @param x096 The x216's ID.
    /// @param x115 A reference to the x027 struct of the potential x276.
    /// @param x116 The x276's ID
    function x091(
        x027 storage x095,
        uint256 x096,
        x027 storage x115,
        uint256 x116
    )
    private
    view
    returns(bool) {
        // A x027 can't breed with itself!
        if (x096 == x116) {
            return false;
        }

        // Pandas can't breed with their parents.
        if (x095.x217 == x116 || x095.x278 == x116) {
            return false;
        }
        if (x115.x217 == x096 || x115.x278 == x096) {
            return false;
        }

        // We can short circuit the sibling check (below) if either cat is
        // gen zero (has a x216 ID of zero).
        if (x115.x217 == 0 || x095.x217 == 0) {
            return true;
        }

        // Pandas can't breed with full or half siblings.
        if (x115.x217 == x095.x217 || x115.x217 == x095.x278) {
            return false;
        }
        if (x115.x278 == x095.x217 || x115.x278 == x095.x278) {
            return false;
        }

        // male should get breed with female
        if (x185.x195(x095.x187) + x185.x195(x115.x187) != 1) {
            return false;
        }

        // Everything seems cool! Let's get DTF.
        return true;
    }

    /// @dev Internal check to see if a given x276 and x216 are a valid mating pair for
    ///  breeding via x133 (x201.e. skips ownership and siring approval checks).
    function x063(uint256 x096, uint256 x116)
    internal
    view
    returns(bool) {
        x027 storage x216 = x247[x096];
        x027 storage x276 = x247[x116];
        return x091(x216, x096, x276, x116);
    }

    /// @notice Checks to see if two cats can breed together, including checks for
    ///  ownership and siring approvals. Does NOT check that both cats are ready for
    ///  breeding (x201.e. breedWith could still fail until the x163 are finished).
    ///  TODO: Shouldn't this check pregnancy and x163?!?
    /// @param x096 The ID of the proposed x216.
    /// @param x116 The ID of the proposed x276.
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

    /// @dev Internal utility function to initiate breeding, assumes that all breeding
    ///  requirements have been checked.
    function x061(uint256 x096, uint256 x116, address x104) internal {
        // make id point real gender
        (x096, x116) = x079(x096, x116);
        // Grab a reference to the Pandas from storage.
        x027 storage x276 = x247[x116];
        x027 storage x216 = x247[x096];

        // Mark the x216 as pregnant, keeping track of x312 the x276 is.
        x216.x281 = uint32(x116);

        // Trigger the cooldown for both parents.
        x126(x276);
        x126(x216);

        // Clear siring permission for both parents. This may not be strictly necessary
        // but it's likely to avoid confusion!
        delete x277[x096];
        delete x277[x116];

        // Every time a panda gets pregnant, counter is incremented.
        x251++;

        x157[x096] = x104;

        // Emit the pregnancy event.
        x038(x245[x096], x096, x116, x216.x161);
    }

    /// @notice Breed a x027 you own (as x216) with a x276 that you own, or for which you
    ///  have previously been given Siring approval. Will either make your cat pregnant, or will
    ///  fail entirely. Requires a pre-payment of the fee given out to the first caller of x200()
    /// @param x096 The ID of the x027 acting as x216 (will end up pregnant if successful)
    /// @param x116 The ID of the x027 acting as x276 (will begin its siring cooldown if successful)
    function x146(uint256 x096, uint256 x116)
    external
    payable
    x310 {
        // Checks for payment.
        require(msg.value >= x135);

        // Caller must own the x216.
        require(x105(msg.sender, x096));

        // Neither x276 nor x216 are allowed to be on x133 during a normal
        // breeding operation, but we don't need to check that explicitly.
        // For x216: The caller of this function can't be the x237 of the x216
        //   because the x237 of a x027 on x133 is the x133 house, and the
        //   x133 house will never call breedWith().
        // For x276: Similarly, a x276 on x133 will be owned by the x133 house
        //   and the act of transferring ownership will have cleared any oustanding
        //   siring approval.
        // Thus we don't need to spend gas explicitly checking to see if either cat
        // is on x133.

        // Check that x216 and x276 are both owned by caller, or that the x276
        // has given siring permission to caller (x201.e. x216's x237).
        // Will fail for x116 = 0
        require(x090(x116, x096));

        // Grab a reference to the potential x216
        x027 storage x216 = x247[x096];

        // Make sure x216 isn't pregnant, or in the middle of a siring cooldown
        require(x088(x216));

        // Grab a reference to the potential x276
        x027 storage x276 = x247[x116];

        // Make sure x276 isn't pregnant, or in the middle of a siring cooldown
        require(x088(x276));

        // Test that these cats are a valid mating pair.
        require(x091(
            x216,
            x096,
            x276,
            x116
        ));

        // All checks passed, panda gets pregnant!
        x061(x096, x116, msg.sender);
    }

    /// @notice Have a pregnant x027 give birth!
    /// @param x096 A x027 ready to give birth.
    /// @return The x027 ID of the new kitten.
    /// @dev Looks at a given x027 and, if pregnant and if the gestation period has passed,
    ///  combines the x187 of the two parents to create a new kitten. The new x027 is assigned
    ///  to the current x237 of the x216. Upon successful completion, both the x216 and the
    ///  new kitten will be ready to breed again. Note that anyone can call this function (if they
    ///  are willing to pay the gas!), but the new kitten always goes to the mother's x237.
    function x200(uint256 x096, uint256[2] x065, uint256[2] x080)
    external
    x310
    x232
    returns(uint256) {
        // Grab a reference to the x216 in storage.
        x027 storage x216 = x247[x096];

        // Check that the x216 is a valid cat.
        require(x216.x145 != 0);

        // Check that the x216 is pregnant, and that its time has come!
        require(x089(x216));

        // Grab a reference to the x276 in storage.
        uint256 x278 = x216.x281;
        x027 storage x276 = x247[x278];

        // Determine the higher x186 number of the two parents
        uint16 x248 = x216.x186;
        if (x276.x186 > x216.x186) {
            x248 = x276.x186;
        }

        // Call the sooper-sekret x184 mixing operation.
        //uint256[2] memory x156 = x185.x219(x216.x187, x276.x187,x216.x186,x276.x186, x216.x161 - 1);
        uint256[2] memory x156 = x065;

        uint256 x213 = 0;

        // birth failed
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
            // Make the new kitten!
            address x237 = x157[x096];
            x213 = x070(x096, x216.x281, x248 + 1, x156, x237);
        } else {
            x001(x245[x096], x096, x278);
        }
        // Make the new kitten!
        //address x237 = x245[x096];
        //address x237 = x157[x096];
        //uint256 x213 = x070(x096, x216.x281, x248 + 1, x156, x237);

        // Clear the reference to x276 from the x216 (REQUIRED! Having x281
        // set is what marks a x216 as being pregnant.)
        delete x216.x281;

        // Every time a panda gives birth counter is decremented.
        x251--;

        // Send the balance fee to the person x312 made birth happen.
         // <yes> <report> UNCHECKED_LL_CALLS
        msg.sender.send(x135);

        delete x157[x096];

        // return the new kitten's ID
        return x213;
    }
}





/// @title x003 Core
/// @dev Contains models, variables, and internal methods for the x133.
/// @notice We omit a fallback function to prevent accidental sends to this contract.
contract x010 {

    // Represents an x133 on an NFT
    struct x003 {
        // Current x237 of NFT
        address x263;
        // Price (in wei) at beginning of x133
        uint128 x285;
        // Price (in wei) at end of x133
        uint128 x176;
        // Duration (in seconds) of x133
        uint64 x175;
        // Time when x133 started
        // NOTE: 0 if this x133 has been concluded
        uint64 x284;
        // is this x133 for gen0 panda
        uint64 x203;
    }

    // Reference to contract tracking NFT ownership
    x015 public x228;

    // Cut x237 takes on each x133, measured in basis points (1/100 of a percent).
    // Values 0-10,000 map to 0%-100%
    uint256 public x238;

    // Map from token ID to their corresponding x133.
    mapping (uint256 => x003) x297;

    event x005(uint256 x296, uint256 x285, uint256 x176, uint256 x175);
    event x007(uint256 x296, uint256 x302, address x313);
    event x004(uint256 x296);

    /// @dev Returns true if the claimant owns the token.
    /// @param x066 - Address claiming to own the token.
    /// @param x122 - ID of token whose ownership to verify.
    function x105(address x066, uint256 x122) internal view returns (bool) {
        return (x228.x239(x122) == x066);
    }

    /// @dev Escrows the NFT, assigning ownership to this contract.
    /// Throws if the escrow fails.
    /// @param x104 - Current x237 address of token to escrow.
    /// @param x122 - ID of token whose approval to verify.
    function x078(address x104, uint256 x122) internal {
        // it will throw if x305 fails
        x228.x306(x104, this, x122);
    }

    /// @dev Transfers an NFT owned by this contract to another address.
    /// Returns true if the x305 succeeds.
    /// @param x111 - Address to x305 NFT to.
    /// @param x122 - ID of token to x305.
    function x125(address x111, uint256 x122) internal {
        // it will throw if x305 fails
        x228.x305(x111, x122);
    }

    /// @dev Adds an x133 to the list of open auctions. Also fires the
    ///  x005 event.
    /// @param x122 The ID of the token to be put on x133.
    /// @param x057 x003 to add.
    function x048(uint256 x122, x003 x057) internal {
        // Require that all auctions have a x175 of
        // at least one minute. (Keeps our math from getting hairy!)
        require(x057.x175 >= 1 minutes);

        x297[x122] = x057;

        x005(
            uint256(x122),
            uint256(x057.x285),
            uint256(x057.x176),
            uint256(x057.x175)
        );
    } 

    /// @dev Cancels an x133 unconditionally.
    function x064(uint256 x122, address x114) internal {
        x112(x122);
        x125(x114, x122);
        x004(x122);
    }

    /// @dev Computes the x252 and transfers winnings.
    /// Does NOT x305 ownership of token.
    function x058(uint256 x122, uint256 x059)
        internal
        returns (uint256)
    {
        // Get a reference to the x133 struct
        x003 storage x133 = x297[x122];

        // Explicitly check that this x133 is currently live.
        // (Because of how Ethereum mappings work, we can't just x164
        // on the lookup above failing. An invalid x122 will just
        // return an x133 object that is all zeros.)
        require(x087(x133));

        // Check that the x141 is greater than or equal to the current x252
        uint256 x252 = x071(x133);
        require(x059 >= x252);

        // Grab a reference to the x263 before the x133 struct
        // gets deleted.
        address x263 = x133.x263;

        // The x141 is good! Remove the x133 before sending the fees
        // to the sender so we can't have a reentrancy attack.
        x112(x122);

        // x045 proceeds to x263 (if there are any!)
        if (x252 > 0) {
            // Calculate the auctioneer's cut.
            // (NOTE: x068() is guaranteed to return a
            // value <= x252, so this subtraction can't go negative.)
            uint256 x134 = x068(x252);
            uint256 x264 = x252 - x134;

            // NOTE: Doing a x305() in the middle of a complex
            // method like this is generally discouraged because of
            // reentrancy attacks and DoS attacks if the x263 is
            // a contract with an invalid fallback function. We explicitly
            // guard against reentrancy attacks by removing the x133
            // before calling x305(), and the only thing the x263
            // can DoS is the sale of their own asset! (And if it's an
            // accident, they can call x150(). )
            x263.x305(x264);
        }

        // Calculate any excess funds included with the x141. If the excess
        // is anything worth worrying about, x305 it back to bidder.
        // NOTE: We checked above that the x141 amount is greater than or
        // equal to the x252 so this cannot underflow.
        uint256 x143 = x059 - x252;

        // Return the funds. Similar to the previous x305, this is
        // not susceptible to a re-entry attack because the x133 is
        // removed before any transfers occur.
        msg.sender.x305(x143);

        // Tell the world!
        x007(x122, x252, msg.sender);

        return x252;
    }



    /// @dev Removes an x133 from the list of open auctions.
    /// @param x122 - ID of NFT on x133.
    function x112(uint256 x122) internal {
        delete x297[x122];
    }

    /// @dev Returns true if the NFT is on x133.
    /// @param x057 - x003 to check.
    function x087(x003 storage x057) internal view returns (bool) {
        return (x057.x284 > 0);
    }

    /// @dev Returns current x252 of an NFT on x133. Broken into two
    ///  functions (this one, that computes the x175 from the x133
    ///  structure, and the other that does the x252 computation) so we
    ///  can easily test that the x252 computation works correctly.
    function x071(x003 storage x057)
        internal
        view
        returns (uint256)
    {
        uint256 x260 = 0;

        // A bit of insurance against negative values (or wraparound).
        // Probably not necessary (since Ethereum guarnatees that the
        // now variable doesn't ever go backwards).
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

    /// @dev Computes the current x252 of an x133. Factored out
    ///  from x071 so we can run extensive unit tests.
    ///  When testing, make this function public and turn on
    ///  `Current x252 computation` test suite.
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
        // NOTE: We don't use SafeMath (or similar) in this function because
        //  all of our public functions carefully cap the maximum values for
        //  time (at 64-bits) and currency (at 128-bits). x074 is
        //  also known to be non-zero (see the require() statement in
        //  x048())
        if (x113 >= x074) {
            // We've reached the end of the dynamic pricing portion
            // of the x133, just return the end x252.
            return x075;
        } else {
            // Starting x252 can be higher than ending x252 (and often is!), so
            // this delta can be negative.
            int256 x303 = int256(x075) - int256(x118);

            // This multiplication can't overflow, x113 will easily fit within
            // 64-bits, and x303 will easily fit within 128-bits, their product
            // will always fit within 256-bits.
            int256 x173 = x303 * int256(x113) / int256(x074);

            // x173 can be negative, but if so, will have a magnitude
            // less that x118. Thus, this x256 will always end up positive.
            int256 x172 = int256(x118) + x173;

            return uint256(x172);
        }
    }

    /// @dev Computes x237's cut of a sale.
    /// @param x109 - Sale x252 of NFT.
    function x068(uint256 x109) internal view returns (uint256) {
        // NOTE: We don't use SafeMath (or similar) in this function because
        //  all of our entry functions carefully cap the maximum values for
        //  currency (at 128-bits), and x238 <= 10000 (see the require()
        //  statement in the x009 constructor). The x256 of this
        //  function is always guaranteed to be <= x109.
        return x109 * x238 / 10000;
    }

}




/**
 * @title x036
 * @dev Base contract which allows children to implement an emergency stop mechanism.
 */
contract x036 is x026 {
  event x037();
  event x046();

  bool public x250 = false;


  /**
   * @dev modifier to allow actions only when the contract IS x250
   */
  modifier x310() {
    require(!x250);
    x047;
  }

  /**
   * @dev modifier to allow actions only when the contract IS NOT x250
   */
  modifier x311 {
    require(x250);
    x047;
  }

  /**
   * @dev called by the x237 to x249, triggers stopped state
   */
  function x249() x234 x310 returns (bool) {
    x250 = true;
    x037();
    return true;
  }

  /**
   * @dev called by the x237 to x308, returns to normal state
   */
  function x308() x234 x311 returns (bool) {
    x250 = false;
    x046();
    return true;
  }
}


/// @title Clock x133 for non-fungible tokens.
/// @notice We omit a fallback function to prevent accidental sends to this contract.
contract x009 is x036, x010 {

    /// @dev The ERC-165 interface signature for ERC-721.
    ///  Ref: https://github.com/ethereum/EIPs/issues/165
    ///  Ref: https://github.com/ethereum/EIPs/issues/721
    bytes4 constant x024 = bytes4(0x9a20483d);

    /// @dev Constructor creates a reference to the NFT ownership contract
    ///  and verifies the x237 cut is in the valid range.
    /// @param x102 - address of a deployed contract implementing
    ///  the Nonfungible Interface.
    /// @param x072 - percent cut the x237 takes on each x133, must be
    ///  between 0-10,000.
    function x009(address x102, uint256 x072) public {
        require(x072 <= 10000);
        x238 = x072;

        x015 x152 = x015(x102);
        require(x152.x289(x024));
        x228 = x152;
    }

    /// @dev Remove all Ether from the contract, which is the x237's cuts
    ///  as well as any Ether sent directly to the contract address.
    ///  Always transfers to the NFT contract, but can be called either by
    ///  the x237 or the NFT contract.
    function x315() external {
        address x227 = address(x228);

        require(
            msg.sender == x237 ||
            msg.sender == x227
        );
        // We are using this boolean method to make sure that even if one fails it will still work
        // <yes> <report> UNCHECKED_LL_CALLS
        bool x255 = x227.send(this.balance);
    }

    /// @dev Creates and begins a new x133.
    /// @param x122 - ID of token to x133, sender must be x237.
    /// @param x118 - Price of item (in wei) at beginning of x133.
    /// @param x075 - Price of item (in wei) at end of x133.
    /// @param x074 - Length of time to move between starting
    ///  x252 and ending x252 (in seconds).
    /// @param x114 - Seller, if not the message sender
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
        // Sanity check that no inputs overflow how many bits we've allocated
        // to store them in the x133 struct.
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

    /// @dev Bids on an open x133, completing the x133 and transferring
    ///  ownership of the NFT if enough Ether is supplied.
    /// @param x122 - ID of token to x141 on.
    function x141(uint256 x122)
        external
        payable
        x310
    {
        // x058 will throw if the x141 or funds x305 fails
        x058(x122, msg.value);
        x125(msg.sender, x122);
    }

    /// @dev Cancels an x133 that hasn't been won yet.
    ///  Returns the NFT to original x237.
    /// @notice This is a state-modifying function that can
    ///  be called while the contract is x250.
    /// @param x122 - ID of token on x133
    function x150(uint256 x122)
        external
    {
        x003 storage x133 = x297[x122];
        require(x087(x133));
        address x263 = x133.x263;
        require(msg.sender == x263);
        x064(x122, x263);
    }

    /// @dev Cancels an x133 when the contract is x250.
    ///  Only the x237 may do this, and NFTs are returned to
    ///  the x263. This should only be used in emergencies.
    /// @param x122 - ID of the NFT on x133 to cancel.
    function x151(uint256 x122)
        x311
        x234
        external
    {
        x003 storage x133 = x297[x122];
        require(x087(x133));
        x064(x122, x133.x263);
    }

    /// @dev Returns x133 info for an NFT on x133.
    /// @param x122 - ID of NFT on x133.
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

    /// @dev Returns the current x252 of an x133.
    /// @param x122 - ID of the token x252 we are checking.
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




/// @title Reverse x133 modified for siring
/// @notice We omit a fallback function to prevent accidental sends to this contract.
contract x043 is x009 {

    // @dev Sanity check that allows us to ensure that we are pointing to the
    //  right x133 in our x274() call.
    bool public x211 = true;

    // Delegate constructor
    function x043(address x101, uint256 x072) public
        x009(x101, x072) {}

    /// @dev Creates and begins a new x133. Since this function is wrapped,
    /// require sender to be x032 contract.
    /// @param x122 - ID of token to x133, sender must be x237.
    /// @param x118 - Price of item (in wei) at beginning of x133.
    /// @param x075 - Price of item (in wei) at end of x133.
    /// @param x074 - Length of x133 (in seconds).
    /// @param x114 - Seller, if not the message sender
    function x165(
        uint256 x122,
        uint256 x118,
        uint256 x075,
        uint256 x074,
        address x114
    )
        external
    {
        // Sanity check that no inputs overflow how many bits we've allocated
        // to store them in the x133 struct.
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

    /// @dev Places a x141 for siring. Requires the sender
    /// is the x032 contract because all x141 methods
    /// should be wrapped. Also returns the panda to the
    /// x263 rather than the x313.
    function x141(uint256 x122)
        external
        payable
    {
        require(msg.sender == address(x228));
        address x263 = x297[x122].x263;
        // x058 checks that token ID is valid and will throw if x141 fails
        x058(x122, msg.value);
        // We x305 the panda back to the x263, the x313 will get
        // the offspring
        x125(x263, x122);
    }

}




/// @title Clock x133 modified for sale of x247
/// @notice We omit a fallback function to prevent accidental sends to this contract.
contract x041 is x009 {

    // @dev Sanity check that allows us to ensure that we are pointing to the
    //  right x133 in our x271() call.
    bool public x209 = true;

    // Tracks last 5 sale x252 of gen0 panda sales
    uint256 public x183;
    uint256[5] public x214;
    uint256 public constant x044 = 10 finney;

    uint256[] x011;
    uint256[] x039;
    uint256   x012;
    uint256   x040;

    // Delegate constructor
    function x041(address x101, uint256 x072) public
        x009(x101, x072) {
            x012 = 1;
            x040   = 1;
    }

    /// @dev Creates and begins a new x133.
    /// @param x122 - ID of token to x133, sender must be x237.
    /// @param x118 - Price of item (in wei) at beginning of x133.
    /// @param x075 - Price of item (in wei) at end of x133.
    /// @param x074 - Length of x133 (in seconds).
    /// @param x114 - Seller, if not the message sender
    function x165(
        uint256 x122,
        uint256 x118,
        uint256 x075,
        uint256 x074,
        address x114
    )
        external
    {
        // Sanity check that no inputs overflow how many bits we've allocated
        // to store them in the x133 struct.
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
        // Sanity check that no inputs overflow how many bits we've allocated
        // to store them in the x133 struct.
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

    /// @dev Updates lastSalePrice if x263 is the nft contract
    /// Otherwise, works the same as default x141 method.
    function x141(uint256 x122)
        external
        payable
    {
        // x058 verifies token ID size
        uint64 x203 = x297[x122].x203;
        uint256 x252 = x058(x122, msg.value);
        x125(msg.sender, x122);

        // If not a gen0 x133, exit
        if (x203 == 1) {
            // Track gen0 sale prices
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



/// @title Clock x133 modified for sale of x247
/// @notice We omit a fallback function to prevent accidental sends to this contract.
contract x042 is x009 {


    event x006(uint256 x296, uint256 x285, uint256 x176, uint256 x175, address x177);

    // @dev Sanity check that allows us to ensure that we are pointing to the
    //  right x133 in our x271() call.
    bool public x210 = true;

    mapping (uint256 => address) public x298;

    mapping (address => uint256) public x179;

    mapping (address => uint256) public x140;
    
    // Delegate constructor
    function x042(address x101, uint256 x072) public
        x009(x101, x072) {}

    function x178(address x077, uint256 x103) external{
        require (msg.sender == address(x228));

        require (x077 != address(0));

        x179[x077] = x103;
    }
    /// @dev Creates and begins a new x133.
    /// @param x122 - ID of token to x133, sender must be x237.
    /// @param x118 - Price of item (in wei) at beginning of x133.
    /// @param x075 - Price of item (in wei) at end of x133.
    /// @param x074 - Length of x133 (in seconds).
    /// @param x114 - Seller, if not the message sender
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
        // Sanity check that no inputs overflow how many bits we've allocated
        // to store them in the x133 struct.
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

    /// @dev Adds an x133 to the list of open auctions. Also fires the
    ///  x005 event.
    /// @param x122 The ID of the token to be put on x133.
    /// @param x057 x003 to add.
    function x049(uint256 x122, x003 x057, address x077) internal {
        // Require that all auctions have a x175 of
        // at least one minute. (Keeps our math from getting hairy!)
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
            // do nothing
    }

    /// @dev Updates lastSalePrice if x263 is the nft contract
    /// Otherwise, works the same as default x141 method.
    function x142(uint256 x122,uint256 x053)
        external
    {
        // x058 verifies token ID size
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
    
    /// @dev Computes the x252 and transfers winnings.
    /// Does NOT x305 ownership of token.
    function x060(address x076,address x062, uint256 x122, uint256 x059)
        internal
        returns (uint256)
    {
        // Get a reference to the x133 struct
        x003 storage x133 = x297[x122];

        // Explicitly check that this x133 is currently live.
        // (Because of how Ethereum mappings work, we can't just x164
        // on the lookup above failing. An invalid x122 will just
        // return an x133 object that is all zeros.)
        require(x087(x133));


        require (x076 != address(0) && x076 == x298[x122]);
        

        // Check that the x141 is greater than or equal to the current x252
        uint256 x252 = x071(x133);
        require(x059 >= x252);

        // Grab a reference to the x263 before the x133 struct
        // gets deleted.
        address x263 = x133.x263;

        // The x141 is good! Remove the x133 before sending the fees
        // to the sender so we can't have a reentrancy attack.
        x112(x122);

        // x045 proceeds to x263 (if there are any!)
        if (x252 > 0) {
            // Calculate the auctioneer's cut.
            // (NOTE: x068() is guaranteed to return a
            // value <= x252, so this subtraction can't go negative.)
            uint256 x134 = x068(x252);
            uint256 x264 = x252 - x134;

            // Send Erc20 Token to x263 should call Erc20 contract
            // Reference to contract
            require(x014(x076).x306(x062,x263,x264));
            if (x134 > 0){
                require(x014(x076).x306(x062,address(this),x134));
                x140[x076] += x134;
            }
        }

        // Tell the world!
        x007(x122, x252, msg.sender);

        return x252;
    }
}


/// @title Handles creating auctions for sale and siring of x247.
///  This wrapper of ReverseAuction exists only so that users can create
///  auctions with only one transaction.
contract x029 is x031 {

    // @notice The x133 contract variables are defined in x030 to allow
    //  us to refer to them in x035 to prevent accidental transfers.
    // `x258` refers to the x133 for gen0 and p2p sale of x247.
    // `x280` refers to the x133 for siring rights of x247.

    /// @dev Sets the reference to the sale x133.
    /// @param x051 - Address of sale contract.
    function x271(address x051) external x230 {
        x041 x152 = x041(x051);

        // NOTE: verify that a contract is what we expect - https://github.com/Lunyr/crowdsale-contracts/blob/cfadd15986c30521d8ba7d5b6f57b4fefcc7ac38/contracts/LunyrToken.sol#L117
        require(x152.x209());

        // Set the new contract address
        x258 = x152;
    }

    function x272(address x051) external x230 {
        x042 x152 = x042(x051);

        // NOTE: verify that a contract is what we expect - https://github.com/Lunyr/crowdsale-contracts/blob/cfadd15986c30521d8ba7d5b6f57b4fefcc7ac38/contracts/LunyrToken.sol#L117
        require(x152.x210());

        // Set the new contract address
        x259 = x152;
    }

    /// @dev Sets the reference to the siring x133.
    /// @param x051 - Address of siring contract.
    function x274(address x051) external x230 {
        x043 x152 = x043(x051);

        // NOTE: verify that a contract is what we expect - https://github.com/Lunyr/crowdsale-contracts/blob/cfadd15986c30521d8ba7d5b6f57b4fefcc7ac38/contracts/LunyrToken.sol#L117
        require(x152.x211());

        // Set the new contract address
        x280 = x152;
    }

    /// @dev Put a panda up for x133.
    ///  Does some ownership trickery to create auctions in one tx.
    function x168(
        uint256 x108,
        uint256 x118,
        uint256 x075,
        uint256 x074
    )
        external
        x310
    {
        // x003 contract checks input sizes
        // If panda is already on any x133, this will throw
        // because it will be owned by the x133 contract.
        require(x105(msg.sender, x108));
        // Ensure the panda is not pregnant to prevent the x133
        // contract accidentally receiving ownership of the child.
        // NOTE: the panda IS allowed to be in a cooldown.
        require(!x206(x108));
        x054(x108, x258);
        // Sale x133 throws if inputs are invalid and clears
        // x305 and x276 approval after escrowing the panda.
        x258.x165(
            x108,
            x118,
            x075,
            x074,
            msg.sender
        );
    }

    /// @dev Put a panda up for x133.
    ///  Does some ownership trickery to create auctions in one tx.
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
        // x003 contract checks input sizes
        // If panda is already on any x133, this will throw
        // because it will be owned by the x133 contract.
        require(x105(msg.sender, x108));
        // Ensure the panda is not pregnant to prevent the x133
        // contract accidentally receiving ownership of the child.
        // NOTE: the panda IS allowed to be in a cooldown.
        require(!x206(x108));
        x054(x108, x259);
        // Sale x133 throws if inputs are invalid and clears
        // x305 and x276 approval after escrowing the panda.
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


    /// @dev Put a panda up for x133 to be x276.
    ///  Performs checks to ensure the panda can be sired, then
    ///  delegates to reverse x133.
    function x170(
        uint256 x108,
        uint256 x118,
        uint256 x075,
        uint256 x074
    )
        external
        x310
    {
        // x003 contract checks input sizes
        // If panda is already on any x133, this will throw
        // because it will be owned by the x133 contract.
        require(x105(msg.sender, x108));
        require(x208(x108));
        x054(x108, x280);
        // Siring x133 throws if inputs are invalid and clears
        // x305 and x276 approval after escrowing the panda.
        x280.x165(
            x108,
            x118,
            x075,
            x074,
            msg.sender
        );
    }

    /// @dev Completes a siring x133 by bidding.
    ///  Immediately breeds the winning x216 with the x276 on x133.
    /// @param x116 - ID of the x276 on x133.
    /// @param x096 - ID of the x216 owned by the bidder.
    function x144(
        uint256 x116,
        uint256 x096
    )
        external
        payable
        x310
    {
        // x003 contract checks input sizes
        require(x105(msg.sender, x096));
        require(x208(x096));
        require(x063(x096, x116));

        // Define the current x252 of the x133.
        uint256 x172 = x280.x191(x116);
        require(msg.value >= x172 + x135);

        // Siring x133 will throw if the x141 fails.
        x280.x141.value(msg.value - x135)(x116);
        x061(uint32(x096), uint32(x116), msg.sender);
    }

    /// @dev Transfers the balance of the sale x133 contract
    /// to the x032 contract. We use two-step withdrawal to
    /// prevent two x305 calls in the x133 x141 function.
    function x314() external x232 {
        x258.x315();
        x280.x315();
    }


    function x316(address x076, address x120) external x232 {
        require(x259 != address(0));
        x259.x316(x076,x120);
    }    
}





/// @title all functions related to creating kittens
contract x034 is x029 {

    // Limits the number of cats the contract x237 can ever create.
    //uint256 public constant PROMO_CREATION_LIMIT = 5000;
    uint256 public constant x018 = 45000;


    // Constants for gen0 auctions.
    uint256 public constant x019 = 100 finney;
    uint256 public constant x017 = 1 days;
    uint256 public constant x025 = 10 finney;


    // Counts the number of cats the contract x237 has created.
    //uint256 public promoCreatedCount;


    /// @dev we can create promo kittens, up to a limit. Only callable by COO
    /// @param x084 the encoded x187 of the kitten to be created, any value is accepted
    /// @param x104 the future x237 of the created kittens. Default to contract COO
    function x171(uint256[2] x084, uint256 x083, address x104) external x233 {
        address x246 = x104;
        if (x246 == address(0)) {
            x246 = x160;
        }

        x070(0, 0, x083, x084, x246);
    }

    /// @dev create pandaWithGenes
    /// @param x084 panda x187
    /// @param x127  0 x159 1 rare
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

    //function buyPandaERC20(address x076, address x062, uint256 _pandaID, uint256 x053)
    //external
    //x233
    //x310 {
    //    x259.x141(x076, x062, _pandaID, x053);
    //}

    /// @dev Creates a new gen0 panda with the given x187 and
    ///  creates an x133 for it.
    //function x166(uint256[2] x084) external x233 {
    //    require(x182 < x018);
    //
    //    uint256 x243 = x070(0, 0, 0, x084, address(this));
    //    x054(x243, x258);
    //
    //    x258.x165(
    //        x243,
    //        x069(),
    //        0,
    //        x017,
    //        address(this)
    //    );
    //
    //    x182++;
    //}

    function x166(uint256 x108) external x233 {
        require(x105(msg.sender, x108));
        //require(x247[x108].x186==1);

        x054(x108, x258);

        x258.x166(
            x108,
            x069(),
            0,
            x017,
            msg.sender
        );
    }

    /// @dev Computes the next gen0 x133 starting x252, given
    ///  the average of the past 5 prices + 50%.
    function x069() internal view returns(uint256) {
        uint256 x136 = x258.x137();

        // Sanity check to ensure we don't overflow arithmetic
        require(x136 == uint256(uint128(x136)));

        uint256 x226 = x136 + (x136 / 2);

        // We never x133 for less than starting x252
        if (x226 < x019) {
            x226 = x019;
        }

        return x226;
    }
}



/// @title CryptoPandas: Collectible, breedable, and oh-so-adorable cats on the Ethereum blockchain.
/// @author Axiom Zen (https://www.axiomzen.co)
/// @dev The main CryptoPandas contract, keeps track of kittens so they don't wander around and get lost.
contract x032 is x034 {

    // This is the main CryptoPandas contract. In order to keep our code seperated into logical sections,
    // we've broken it up in two ways. First, we have several seperately-instantiated sibling contracts
    // that handle auctions and our super-top-secret genetic combination algorithm. The auctions are
    // seperate since their logic is somewhat complex and there's always a risk of subtle bugs. By keeping
    // them in their own contracts, we can upgrade them without disrupting the main contract that tracks
    // panda ownership. The genetic combination algorithm is kept seperate so we can open-source all of
    // the rest of our code without making it _too_ easy for folks to figure out how the genetics work.
    // Don't worry, I'm sure someone will reverse engineer it soon enough!
    //
    // Secondly, we break the core contract into multiple files using inheritence, one for each major
    // facet of functionality of CK. This allows us to keep related code bundled together while still
    // avoiding a single giant file with everything in it. The breakdown is as follows:
    //
    //      - x030: This is where we define the most fundamental code shared throughout the core
    //             functionality. This includes our main data storage, constants and data types, plus
    //             internal functions for managing these items.
    //
    //      - x028: This contract manages the various addresses and constraints for operations
    //             that can be executed only by specific roles. Namely CEO, CFO and COO.
    //
    //      - x035: This provides the methods required for basic non-fungible token
    //             transactions, following the draft ERC-721 spec (https://github.com/ethereum/EIPs/issues/721).
    //
    //      - x031: This file contains the methods necessary to breed cats together, including
    //             keeping track of siring offers, and relies on an external genetic combination contract.
    //
    //      - PandaAuctions: Here we have the public methods for auctioning or bidding on cats or siring
    //             services. The actual x133 functionality is handled in two sibling contracts (one
    //             for sales and one for siring), while x133 creation and bidding is mostly mediated
    //             through this facet of the core contract.
    //
    //      - x034: This final facet contains the functionality we use for creating new gen0 cats.
    //             the community is new), and all others can only be created and then immediately put up
    //             for x133 via an algorithmically determined starting x252. Regardless of how they
    //             are created, there is a hard limit of 50k gen0 cats. After that, it's all up to the
    //             community to breed, breed, breed!

    // Set in case the core contract is broken and an upgrade is required
    address public x222;


    /// @notice Creates the main CryptoPandas smart contract instance.
    function x032() public {
        // Starts x250.
        x250 = true;

        // the creator of the contract is the initial CEO
        x154 = msg.sender;

        // the creator of the contract is also the initial COO
        x160 = msg.sender;

        // move these code to x202(), so we not excceed gas limit
        //uint256[2] memory x084 = [uint256(-1),uint256(-1)];

        //x318[1] = 100;

        //x070(0, 0, 0, x084, address(0));
    }

    /// x202 contract
    function x202() external x230 x311 {
        // make sure x202() only run once
        require(x247.length == 0);
        // start with the mythical kitten 0 - so we don't have x186-0 parent issues
        uint256[2] memory x084 = [uint256(-1),uint256(-1)];

        x318[1] = 100;
       x070(0, 0, 0, x084, address(0));
    }

    /// @dev Used to mark the smart contract as upgraded, in case there is a serious
    ///  breaking bug. This method does nothing but keep track of the new contract and
    ///  emit a message indicating that the new address is set. It's up to clients of this
    ///  contract to update to the new contract address in that case. (This contract will
    ///  be x250 indefinitely if such an upgrade takes place.)
    /// @param x128 new address
    function x270(address x128) external x230 x311 {
        // See README.md for updgrade plan
        x222 = x128;
        x013(x128);
    }
    

    /// @notice No tipping!
    /// @dev Reject all Ether from being sent here, unless it's from one of the
    ///  two x133 contracts. (Hopefully, we can prevent user accidents.)
    function() external payable {
        require(
            msg.sender == address(x258) ||
            msg.sender == address(x280)
        );
    }

    /// @notice Returns all the relevant information about a specific panda.
    /// @param x085 The ID of the panda of interest.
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

        // if this variable is 0 then it's not gestating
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

    /// @dev Override x308 so it requires all external contract addresses
    ///  to be set before contract can be unpaused. Also, we can't have
    ///  x222 set either, because then the contract was upgraded.
    /// @notice This is public rather than external so we can call super.x308
    ///  without using an expensive CALL.
    function x308() public x230 x311 {
        require(x258 != address(0));
        require(x280 != address(0));
        require(x185 != address(0));
        require(x222 == address(0));

        // Actually x308 the contract.
        super.x308();
    }

    // @dev Allows the CFO to capture the balance available to the contract.
    function x315() external x231 {
        uint256 balance = this.balance;
        // Subtract all the currently pregnant kittens we have, plus 1 of margin.
        uint256 x286 = (x251 + 1) * x135;

        if (balance > x286) {
             // <yes> <report> UNCHECKED_LL_CALLS
            x155.send(balance - x286);
        }
    }
}