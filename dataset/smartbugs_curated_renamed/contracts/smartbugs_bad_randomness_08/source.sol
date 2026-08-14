/*
 * @source: https://etherscan.io/address/0x5ace17f87c7391e5792a7683069a8025b83bbd85#code
 * @author: -
 * @vulnerable_at_lines: 523,560,700,702,704,706,708,710,712,714,716,718
 */

pragma solidity ^0.4.13;

library x013 {
  function x136(uint x037, uint x047) internal returns (uint) {
    assert(x047 <= x037);
    return x037 - x047;
  }
  function x038(uint x037, uint x047) internal returns (uint) {
    uint x062 = x037 + x047;
    assert(x062 >= x037);
    return x062;
  }
}

contract x005 {
  uint public x138;
  address public x112; //x112
  address public x044; //x044
  function x048(address x146) constant returns (uint);
  function x139(address to, uint value);
  event x016(address indexed from, address indexed to, uint value);
  function x068(address x146) internal; // pays x127 dividend
}

contract x004 is x005 {
  function x041(address x112, address x135) constant returns (uint);
  function x140(address from, address to, uint value);
  function x046(address x135, uint value);
  event x001(address indexed x112, address indexed x135, uint value);
}

contract x002 is x005 {
  using x013 for uint;
  mapping(address => uint) x049;

  modifier x111(uint x133) {
     assert(msg.data.length >= x133 + 4);
     x018;
  }
  /**
  * @dev x139 token for x037 specified address
  * @param x033 The address to x139 to.
  * @param x034 The x043 to be transferred.
  */
  function x139(address x033, uint x034) x111(2 * 32) {
    x068(msg.sender);
    x049[msg.sender] = x049[msg.sender].x136(x034);
    if(x033 == address(this)) {
        x068(x112);
        x049[x112] = x049[x112].x038(x034);
        x016(msg.sender, x112, x034);
    }
    else {
        x068(x033);
        x049[x033] = x049[x033].x038(x034);
        x016(msg.sender, x033, x034);
    }
  }
  /**
  * @dev Gets the balance of the specified address.
  * @param x028 The address to query the the balance of.
  * @return An uint representing the x043 owned by the passed address.
  */
  function x048(address x028) constant returns (uint balance) {
    return x049[x028];
  }
}

contract x015 is x002, x004 {
  mapping (address => mapping (address => uint)) x042;

  /**
   * @dev x016 tokens from one address to another
   * @param x023 address The address which you want to send tokens from
   * @param x033 address The address which you want to x139 to
   * @param x034 uint the amout of tokens to be transfered
   */
  function x140(address x023, address x033, uint x034) x111(3 * 32) {
    var x019 = x042[x023][msg.sender];
    x068(x023);
    x068(x033);
    x049[x033] = x049[x033].x038(x034);
    x049[x023] = x049[x023].x136(x034);
    x042[x023][msg.sender] = x019.x136(x034);
    x016(x023, x033, x034);
  }
  /**
   * @dev Aprove the passed address to spend the specified x043 of tokens on beahlf of msg.sender.
   * @param x032 The address which will spend the funds.
   * @param x034 The x043 of tokens to be spent.
   */
  function x046(address x032, uint x034) {
    //  https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
    assert(!((x034 != 0) && (x042[msg.sender][x032] != 0)));
    x042[msg.sender][x032] = x034;
    x001(msg.sender, x032, x034);
  }
  /**
   * @dev Function to check the x043 of tokens than an x112 x042 to x037 x135.
   * @param x028 address The address which owns the funds.
   * @param x032 address The address which will spend the funds.
   * @return A uint specifing the x043 of tokens still avaible for the x135.
   */
  function x041(address x028, address x032) constant returns (uint x127) {
    return x042[x028][x032];
  }
}

/**
 * @title x014 contract
 */
contract x014 is x015 {

    // metadata
    string public constant x106 = "x014 Token";
    string public constant x137 = "PLAY";
    uint public constant x070 = 0;

    // contract state
    struct x017 {
        uint208 balance; // current balance of user
    	uint16 x100; // x099 processed dividend x118 of user's tokens
    	uint32 x107; // next withdrawal possible after this block number
    }
    mapping (address => x017) x145;
    struct x003 {
        uint192 value; // bet x133
        uint32 x051; // selected numbers
        uint32 x059; // x061 when lottery runs
    }
    mapping (address => x003) x057;

    uint public x141 = 0; // sum of funds in x145

    // investment parameters
    uint public x095 = 1; // investment start block, 0: closed, 1: preparation
    uint public x092 = 0; // funding from investors
    uint public x093 = 200000 ether; // maximum funding
    uint public x073 = 1;
    uint[] public x074; // dividens collected per x118, growing array

    // betting parameters
    uint public x103 = 0; // maximum x124 x147
    uint public x081 = 0; // start time of building x084 database
    uint public x082 = 0; // x099 saved block of x084
    uint public x083 = 0; // next available bet block.number
    uint public x080 = 0; // used bet volume of next block
    uint public x079 = 5 ether; // maximum bet x133 per block
    uint[] public x084; // space for storing lottery results

    // constants
    //uint public constant x086 = 1024 ; // DEBUG ONLY !!!
    uint public constant x086 = 16384 ; // 30 days of blocks
    uint public x067 = 0 ; // block of x099 cold store x139

    // events
    event x006(address indexed x122, uint x056, uint x061, uint x058);
    event x010(address indexed x122, uint x056, uint x078);
    event x012(address indexed x122, uint x056, uint x078, uint x124);
    event x008(address indexed x097, address indexed x114, uint x043);
    event x011(address indexed x122, uint x043);
    event x009(address indexed x122,uint x123,uint x069);
    event x007(address indexed x097, uint x043, uint x118);

    modifier x110() {
        assert(msg.sender == x112);
        x018;
    }

    modifier x109() {
        assert(msg.sender == x044);
        x018;
    }

    // constructor
    function x014() {
        x112 = msg.sender;
        x044 = msg.sender;
        x145[x112].x100 = uint16(x073);
        x074.push(0); // not used
        x074.push(0); // current dividend
    }

/* getters */

    /**
     * @dev Show length of allocated swap space
     */
    function x085() constant external returns (uint) {
        return uint(x084.length);
    }

    /**
     * @dev Show balance of wallet
     * @param x028 The address of the account.
     */
    function x142(address x028) constant external returns (uint) {
        return uint(x145[x028].balance);
    }

    /**
     * @dev Show x099 dividend x118 processed
     * @param x028 The address of the account.
     */
    function x144(address x028) constant external returns (uint) {
        return uint(x145[x028].x100);
    }

    /**
     * @dev Show block number when withdraw can continue
     * @param x028 The address of the account.
     */
    function x143(address x028) constant external returns (uint) {
        return uint(x145[x028].x107);
    }

    /**
     * @dev Show bet x133.
     * @param x028 The address of the x122.
     */
    function x055(address x028) constant external returns (uint) {
        return uint(x057[x028].value);
    }

    /**
     * @dev Show block number of lottery run for the bet.
     * @param x028 The address of the x122.
     */
    function x052(address x028) constant external returns (uint) {
        return uint(x057[x028].x051);
    }

    /**
     * @dev Show block number of lottery run for the bet.
     * @param x028 The address of the x122.
     */
    function x050(address x028) constant external returns (uint) {
        return uint(x057[x028].x059);
    }

    /**
     * @dev Print number of block till next expected dividend payment
     */
    function x075() constant external returns (uint) {
        if(x095 > 0) {
            return(0);
        }
        uint x118 = (block.number - x081) / (10 * x086);
        if(x118 > x073) {
            return(0);
        }
        return((10 * x086) - ((block.number - x081) % (10 * x086)));
    }

/* administrative functions */

    /**
     * @dev Change x112.
     * @param x036 The address of new x112.
     */
    function x065(address x036) external x110 {
        assert(x036 != address(0));
        x068(msg.sender);
        x068(x036);
        x112 = x036;
    }

    /**
     * @dev Change x044.
     * @param x036 The address of new x044.
     */
    function x064(address x036) external x109 {
        assert(x036 != address(0));
        x068(msg.sender);
        x068(x036);
        x044 = x036;
    }

    /**
     * @dev Set ICO Start block.
     * @param x035 The block number of the ICO.
     */
    function x131(uint x035) external x110 {
        require(x095 == 1 && x081 > 0 && block.number < x035);
        x095 = x035;
    }

    /**
     * @dev Set maximum bet x133 per block
     * @param x026 The maximum bet x133 in wei.
     */
    function x130(uint x026) external x110 {
        x079 = x026;
    }

    /**
     * @dev Reset bet x133 accounting, to increase bet volume above safe limits
     */
    function x128() external x110 {
        x083 = block.number + 3;
        x080 = 0;
    }

    /**
     * @dev Move funds to cold storage
     * @dev x092 and x141 is protected from withdraw by x112
     * @dev if funding is > 50% admin can withdraw only 0.25% of balance weakly
     * @param x020 The x043 of wei to move to cold storage
     */
    function x066(uint x020) external x110 {
        x089();
        require(x020 > 0 && this.balance >= (x092 * 9 / 10) + x141 + x020);
        if(x092 >= x093 / 2){ // additional jackpot protection
            require((x020 <= this.balance / 400) && x067 + 4 * 60 * 24 * 7 <= block.number);
        }
        msg.sender.x139(x020);
        x067 = block.number;
    }

    /**
     * @dev Move funds to contract jackpot
     */
    function x088() payable external {
        x089();
    }

/* housekeeping functions */

    /**
     * @dev Update accounting
     */
    function x089() public {
        if(x095 > 1 && block.number >= x095 + (x086 * 5)){ // ca. 14 days
            x095 = 0; // start dividend payments
        }
        else {
            if(x081 > 0){
		        uint x118 = (block.number - x081) / (10 * x086 );
                if(x118 > x074.length - 2) {
                    x074.push(0);
                }
                if(x118 > x073 && x095 == 0 && x073 < x074.length - 1) {
                    x073++;
                }
            }
        }
    }

/* payments */

    /**
     * @dev Pay balance from wallet
     */
    function x117() public {
        if(x145[msg.sender].balance > 0 && x145[msg.sender].x107 <= block.number){
            uint balance = x145[msg.sender].balance;
            x145[msg.sender].balance = 0;
            x141 -= balance;
            x115(balance);
        }
    }

    function x115(uint x020) private {
        uint x104 = this.balance / 2;
        if(x104 >= x020) {
            msg.sender.x139(x020);
            if(x020 > 1 finney) {
                x089();
            }
        }
        else {
            uint x098 = x020 - x104;
            x141 += x098;
            x145[msg.sender].balance += uint208(x098);
            x145[msg.sender].x107 = uint32(block.number + 4 * 60 * 24 * 30); // wait 1 month for more funds
            msg.sender.x139(x104);
        }
    }

/* investment functions */

    /**
     * @dev Buy tokens
     */
    function x094() payable external {
        x091(x112);
    }

    /**
     * @dev Buy tokens with affiliate x114
     * @param x029 Affiliate x114
     */
    function x091(address x029) payable public {
        //require(fromUSA()==false); // fromUSA() not yet implemented :-(
        require(x095 > 1 && block.number < x095 + (x086 * 5) && x092 < x093);
        uint x096 = msg.value;
        if(x096 > x093 - x092) {
            x096 = x093 - x092;
            x092 = x093;
            x095 = 0; // close investment round
            msg.sender.x139(msg.value.x136(x096)); // send back funds immediately
        }
        else{
            x092 += x096;
        }
        if(x029 == address(0) || x029 == x112){
            x141 += x096 / 10;
            x145[x112].balance += uint208(x096 / 10);} // 10% for marketing if no affiliates
        else{
            x141 += (x096 * 5 / 100) * 2;
            x145[x112].balance += uint208(x096 * 5 / 100); // 5% initial marketing funds
            x145[x029].balance += uint208(x096 * 5 / 100);} // 5% for affiliates
        x145[msg.sender].x100 = uint16(x073); // assert(x073 == 1);
        uint x129 = x096 / 10**15;
        uint x113 = x096 * 16 / 10**17  ;
        uint x045 = x096 * 10 / 10**17  ;
        x049[msg.sender] += x129;
        x049[x112] += x113 ; // 13% of shares go to developers
        x049[x044] += x045 ; // 8% of shares go to x044
        x138 += x129 + x113 + x045;
        x016(address(0),msg.sender,x129); // for etherscan
        x016(address(0),x112,x113); // for etherscan
        x016(address(0),x044,x045); // for etherscan
        x008(msg.sender,x029,x096);
    }

    /**
     * @dev Delete all tokens owned by sender and return unpaid x074 and 90% of initial investment
     */
    function x072() external {
        require(x095 == 0);
        x068(msg.sender);
        uint x090 = x049[msg.sender] * 10**15;
        x016(msg.sender,address(0),x049[msg.sender]); // for etherscan
        delete x049[msg.sender]; // x138 stays the same, x092 is reduced
        x092 -= x090;
        x145[msg.sender].balance += uint208(x090 * 9 / 10);
        x117();
    }

    /**
     * @dev Pay unpaid x074
     */
    function x116() external {
        require(x095 == 0);
        x068(msg.sender);
        x117();
    }

    /**
     * @dev Commit x127 x074 before x139 of tokens
     */
    function x068(address x036) internal {
        uint x099 = x145[x036].x100;
        if((x049[x036]==0) || (x099==0)){
            x145[x036].x100=uint16(x073);
            return;
        }
        if(x099==x073) {
            return;
        }
        uint x132 = x049[x036] * 0xffffffff / x138;
        uint balance = 0;
        for(;x099<x073;x099++) {
            balance += x132 * x074[x099];
        }
        balance = (balance / 0xffffffff);
        x141 += balance;
        x145[x036].balance += uint208(balance);
        x145[x036].x100 = uint16(x099);
        x007(x036,balance,x099);
    }

/* lottery functions */

    function x054(x003 x030, uint24 x024) constant private returns (uint) { // house x076 13.85%
        uint24 x056 = uint24(x030.x051);
        uint24 x087 = x056 ^ x024;
        uint24 x102 =
            ((x087 & 0xF) == 0 ? 1 : 0 ) +
            ((x087 & 0xF0) == 0 ? 1 : 0 ) +
            ((x087 & 0xF00) == 0 ? 1 : 0 ) +
            ((x087 & 0xF000) == 0 ? 1 : 0 ) +
            ((x087 & 0xF0000) == 0 ? 1 : 0 ) +
            ((x087 & 0xF00000) == 0 ? 1 : 0 );
        if(x102 == 6){
            return(uint(x030.value) * 7000000);
        }
        if(x102 == 5){
            return(uint(x030.value) * 20000);
        }
        if(x102 == 4){
            return(uint(x030.value) * 500);
        }
        if(x102 == 3){
            return(uint(x030.value) * 25);
        }
        if(x102 == 2){
            return(uint(x030.value) * 3);
        }
        return(0);
    }

    /**
     * @dev Check if x147 in lottery
     */
    function x053(address x036) constant external returns (uint)  {
        x003 memory x122 = x057[x036];
        if( (x122.value==0) ||
            (x122.x059<=1) ||
            (block.number<x122.x059) ||
            (block.number>=x122.x059 + (10 * x086))){
            return(0);
        }
        if(block.number<x122.x059+256){
            // <yes> <report> BAD_RANDOMNESS
            return(x054(x122,uint24(block.blockhash(x122.x059))));
        }
        if(x081>0){
            uint32 x078 = x077(x122.x059);
            if(x078 == 0x1000000) { // load x078 failed :-(, return funds
                return(uint(x122.value));
            }
            else{
                return(x054(x122,uint24(x078)));
            }
	}
        return(0);
    }

    /**
     * @dev Check if x147 in lottery
     */
    function x147() public {
        x003 memory x122 = x057[msg.sender];
        if(x122.x059==0){ // create x037 new x122
            x057[msg.sender] = x003({value: 0, x051: 0, x059: 1});
            return;
        }
        if((x122.value==0) || (x122.x059==1)){
            x117();
            return;
        }
        require(block.number>x122.x059); // if there is an active bet, throw()
        if(x122.x059 + (10 * x086) <= block.number){ // x099 bet too long ago, lost !
            x009(msg.sender,x122.x059,block.number);
            x057[msg.sender] = x003({value: 0, x051: 0, x059: 1});
            return;
        }
        uint x124 = 0;
        uint32 x078 = 0;
        if(block.number<x122.x059+256){
            // <yes> <report> BAD_RANDOMNESS
            x078 = uint24(block.blockhash(x122.x059));
            x124 = x054(x122,uint24(x078));
        }
        else {
            if(x081>0){ // lottery is open even before swap space (x084) is ready, but x122 must collect results within 256 blocks after run
                x078 = x077(x122.x059);
                if(x078 == 0x1000000) { // load x078 failed :-(, return funds
                    x124 = uint(x122.value);
                }
                else{
                    x124 = x054(x122,uint24(x078));
                }
	    }
            else{
                x009(msg.sender,x122.x059,block.number);
                x057[msg.sender] = x003({value: 0, x051: 0, x059: 1});
                return();
            }
        }
        x057[msg.sender] = x003({value: 0, x051: 0, x059: 1});
        if(x124>0) {
            x012(msg.sender,uint(x122.x051),uint(x078),x124);
            if(x124 > x103){
                x103 = x124;
                x011(msg.sender,x124);
            }
            x115(x124);
        }
        else{
            x010(msg.sender,uint(x122.x051),uint(x078));
        }
    }

    /**
     * @dev Send ether to buy tokens during ICO
     * @dev or send less than 1 ether to contract to x119
     * @dev or send 0 to collect x124
     */
    function () payable external {
        if(msg.value > 0){
            if(x095>1){ // during ICO payment to the contract is treated as investment
                x091(x112);
            }
            else{ // if not ICO running payment to contract is treated as x119
                x119();
            }
            return;
        }
        //check for x074 and other assets
        if(x095 == 0 && x049[msg.sender]>0){
            x068(msg.sender);}
        x147(); // will run x117() if nothing else available
    }

    /**
     * @dev Play in lottery
     */
    function x119() payable public returns (uint) {
        return x121(uint(sha3(msg.sender,block.number)), address(0));
    }

    /**
     * @dev Play in lottery with random numbers
     * @param x029 Affiliate x114
     */
    function x120(address x029) payable public returns (uint) {
        return x121(uint(sha3(msg.sender,block.number)), x029);
    }

    /**
     * @dev Play in lottery with own numbers
     * @param x029 Affiliate x114
     */
    function x121(uint x024, address x029) payable public returns (uint) {
        x147(); // check if x122 did not win
        uint24 x056 = uint24(x024);
        require(msg.value <= 1 ether && msg.value < x079);
        if(msg.value > 0){
            if(x095==0) { // x074 only after investment finished
                x074[x073] += msg.value / 20; // 5% dividend
            }
            if(x029 != address(0)) {
                uint x076 = msg.value / 100;
                x141 += x076;
                x145[x029].balance += uint208(x076); // 1% for affiliates
            }
            if(x083 < block.number + 3) {
                x083 = block.number + 3;
                x080 = msg.value;
            }
            else{
                if(x080 > x079) {
                    x083++;
                    x080 = msg.value;
                }
                else{
                    x080 += msg.value;
                }
            }
            x057[msg.sender] = x003({value: uint192(msg.value), x051: uint32(x056), x059: uint32(x083)});
            x006(msg.sender,uint(x056),x083,msg.value);
        }
        x125(); // players help collecing data
        return(x083);
    }

/* database functions */

    /**
     * @dev Create x078 data swap space
     * @param x031 Number of x084 to x038 (<=256)
     */
    function x039(uint x031) public returns (uint) {
        require(x081 == 0 && x031 > 0 && x031 <= x086);
        uint x105 = x084.length;
        if(x105 + x031 > x086){
            x084.length = x086;
        }
        else{
            x084.length += x031;
        }
        for(;x105<x084.length;x105++){ // make sure to burn gas
            x084[x105] = 1;
        }
        if(x084.length>=x086) { // assume block.number > 10
            x081 = block.number - ( block.number % 10);
            x082 = x081;
        }
        return(x084.length);
    }

    /**
     * @dev Create x078 data swap space, x038 128 x084
     */
    function x040() external returns (uint) {
        return(x039(128));
    }

    function x063(uint32 x025, uint32 x022) constant private returns (uint) {
        // <yes> <report> BAD_RANDOMNESS
        return( ( uint(block.blockhash(x025  )) & 0xFFFFFF )
        // <yes> <report> BAD_RANDOMNESS
            | ( ( uint(block.blockhash(x025+1)) & 0xFFFFFF ) << 24 )
            // <yes> <report> BAD_RANDOMNESS
            | ( ( uint(block.blockhash(x025+2)) & 0xFFFFFF ) << 48 )
            // <yes> <report> BAD_RANDOMNESS
            | ( ( uint(block.blockhash(x025+3)) & 0xFFFFFF ) << 72 )
            // <yes> <report> BAD_RANDOMNESS
            | ( ( uint(block.blockhash(x025+4)) & 0xFFFFFF ) << 96 )
            // <yes> <report> BAD_RANDOMNESS
            | ( ( uint(block.blockhash(x025+5)) & 0xFFFFFF ) << 120 )
            // <yes> <report> BAD_RANDOMNESS
            | ( ( uint(block.blockhash(x025+6)) & 0xFFFFFF ) << 144 )
            // <yes> <report> BAD_RANDOMNESS
            | ( ( uint(block.blockhash(x025+7)) & 0xFFFFFF ) << 168 )
            // <yes> <report> BAD_RANDOMNESS
            | ( ( uint(block.blockhash(x025+8)) & 0xFFFFFF ) << 192 )
            // <yes> <report> BAD_RANDOMNESS
            | ( ( uint(block.blockhash(x025+9)) & 0xFFFFFF ) << 216 )
            | ( ( uint(x022) / x086) << 240));
    }

    function x077(uint x021) constant private returns (uint32) {
        uint x071 = (x021 - x081) / 10;
        uint x078 = x084[x071 % x086];
        if(x071 / x086 != x078 >> 240) {
            return(0x1000000); // load failed, incorrect data in x084
        }
        uint x134 = (x021 - x081) % 10;
        return(uint32((x078 >> (24 * x134)) & 0xFFFFFF));
    }

    /**
     * @dev Fill x078 data
     */
    function x125() public returns (bool) {
        uint x101 = x082;
        if(x101 == 0 || block.number <= x101 + 10) {
            return(false);
        }
        uint x060;
        if(block.number<256) { // useless test for testnet :-(
            x060 = 0;
        }
        else{
            x060 = block.number - 256;
        }
        if(x101 < x060) {
            uint x108 = x060;
            x108 += x108 % 10;
            x101 = x108;
        }
        uint x071 = (x101 - x081) / 10;
        x084[x071 % x086] = x063(uint32(x101),uint32(x071));
        x082 = x101 + 10;
        return(true);
    }

    /**
     * @dev Fill x078 data many times
     * @param x027 Number of iterations
     */
    function x126(uint x027) external {
        uint x105=0;
        for(;x105<x027;x105++){
            if(!x125()){
                return;
            }
        }
    }

}
