/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 150
 */

pragma solidity ^0.4.24;

/* This is fiftyflip 
a simple yet elegant game contract 
that is connected to Proof of Community 
contract(0x1739e311ddBf1efdFbc39b74526Fd8b600755ADa).

Greed serves no-one but the one, 
But charity is kind, suffereth not and envieth not. 
Charity is to give of oneself in the service of his fellow beings. 

Play on Players. and Remember fifty feeds the multiudes and gives to the PoC community
Forever and ever. 


*/


contract x008 {
    uint constant x004 = 20; // 2% kujira

    // Need to be discussed
    uint constant x009 = 10; // 1% jackpot
    uint constant x010 = 1000; // 0.1% jackpotwin
    uint constant x003 = 20; // 2% devfee
    uint constant x017 = 1900; // 1.9x

    // There is minimum and maximum x032.
    uint constant x014 = 0.01 ether;
    uint constant x013 = 1 ether;

    uint constant x001 = 250;

    // x059 and PoC contract address
    address public x059;
    address public x024;
    address public x069;
    address private x091;

    // Accumulated jackpot fund.
    uint256 public x049;
    uint256 public x038;

    // Funds that are locked in potentially winning x032.
    uint256 public x052;
    uint256 public x086;


    struct x002 {
        // x018 x023 in wei.
        uint x023;
        // Block number of placeBet tx.
        uint256 x033;
        // Bit mask representing winning x027 outcomes (see MAX_MASK_MODULO comment).
        bool x030;
        // Address of a x063, used to pay out winning x032.
        address x063;
    }

    mapping (uint => x002) x032;
    mapping (address => uint) x039;

    // events
    event x018(uint x077, uint x028, uint256 x029, bool x030, address x031);
    event x019(address x093, uint x023, uint x077, bool x055, uint x048);
    event x012(address x054, uint x023, uint x077, bool x055, uint x048);
    event x016(uint x077, uint256 x023, address x067);
    event x005(uint256 x023, address x042);
    event x007(address x060, uint x023);
    event x015(address x056, uint x023);
    event x011(address x063, uint x077, uint x050);

    // constructor
    constructor (address x092, address x025, address x070) public {
        x059 = msg.sender;
        x024 = x025;
        x091 = x092;
        x069 = x070;
        x049 = 0;
        x038 = 0;
        x052 = 0;
        x086 = 0;
    }

    // modifiers
    modifier x058() {
        require (msg.sender == x059, "You are not the x059 of this contract!");
        x020;
    }    

    modifier x057() {
        require (msg.sender == x024, "You are not the bot of this contract!");
        x020;
    }
    
    modifier x035() {
        require (address(this).balance >= x052 + x049 + x038, "This contract doesn't have enough balance, it is stopped till someone donate to this game!");
        x020;
    }

    // betMast:
    // false is front, true is back

    function() public payable { }


    function x073(address x025)
    x058() 
    external 
    {
        x024 = x025;
    }

    function x074(address x021)
    x058()  
    external
    {
        x069 = x021;
    }

    // x090 function
    function x090(bool x026, uint x077, uint x078, uint8 x089, bytes32 x064, bytes32 x068)  
    x035()
    external
    payable { 
        x002 storage x027 = x032[x077];
        uint x023 = msg.value;
        address x063 = msg.sender;
        require (x027.x063 == address(0), "Ticket is not new one!");
        require (x023 >= x014, "Your x027 is lower than minimum x027 x023");
        require (x023 <= x013, "Your x027 is higher than maximum x027 x023");
        require (x045() >= 2 * x023, "If we accept this, this contract will be in danger!");

        require (block.number <= x078, "Ticket has expired.");
        bytes32 x075 = keccak256(x022.encodePacked('\x19Ethereum Signed Message:\n37', uint40(x078), x077));
        require (x069 == ecrecover(x075, x089, x064, x068), "web3 vrs signature is not valid.");

        x049 += x023 * x009 / 1000;
        x038 += x023 * x003 / 1000;
        x052 += x023 * x017 / 1000;

        uint x041 = x023 * x004 / 1000;
        // <yes> <report> UNCHECKED_LL_CALLS
        x091.call.value(x041)(bytes4(keccak256("donate()")));
        x086 += x041;

        x027.x023 = x023;
        x027.x033 = block.number;
        x027.x030 = x026;
        x027.x063 = x063;

        emit x018(x077, x027.x023, x027.x033, x027.x030, x027.x063);
    }

    // method to determine winners and losers
    function x062(uint x079)
    x035()
    external
    {
        uint x077 = uint(keccak256(x022.encodePacked(x079)));
        x002 storage x027 = x032[x077];
        require (x027.x063 != address(0), "TicketID is not correct!");
        require (x027.x023 != 0, "Ticket is already used one!");
        uint256 x033 = x027.x033;
        if(x033 < block.number && x033 >= block.number - x001)
        {
            uint256 x065 = uint256(keccak256(x022.encodePacked(x034(x033),  x079)));
            bool x055 = (x065 % 2) !=0;
            uint x048 = x065 % x010;
    
            uint x085 = x027.x023 * x017 / 1000;

            uint x084 = 0;
            uint x050 = 0;
            
            if(x027.x030 == x055) {
                x084 = x085;
            }
            if(x048 == 0) {
                x050 = x049;
                x049 = 0;
            }
            if (x050 > 0) {
                emit x011(x027.x063, x077, x050);
            }
            if(x084 + x050 > 0)
            {
                x061(x027.x063, x084 + x050, x077, x055, x048);
            }
            else 
            {
                x053(x027.x063, x027.x023, x077, x055, x048);
            }
            x052 -= x085;
            x027.x023 = 0;
        }
        else
        {
            revert();
        }
    }

    function x040()
    external 
    payable
    {
        x039[msg.sender] += msg.value;
        emit x005(msg.value, msg.sender);
    }

    function x098(uint x023)
    external 
    {
        require(x039[msg.sender] >= x023, "You are going to withdraw more than you donated!");
        
        if (x071(msg.sender, x023)){
            x039[msg.sender] -= x023;
        }
    }

    // method to x066
    function x066(uint x077)
    x035()
    external {
        x002 storage x027 = x032[x077];
        
        require (x027.x023 != 0, "this ticket has no balance");
        require (block.number > x027.x033 + x001, "this ticket is expired.");
        x072(x077);
    }

    // Funds withdrawl
    function x097(address x094, uint x095)
    x058()
    x035() 
    external {
        require (x038 >= x095, "You are trying to withdraw more x023 than developer fee.");
        require (x095 <= address(this).balance, "Contract balance is lower than x095");
        require (x038 <= address(this).balance, "Not enough funds to withdraw.");
        if (x071(x094, x095)){
            x038 -= x095;
        }
    }

    // Funds withdrawl
    function x096(uint x095)
    x057()
    x035() 
    external {
        require (x038 >= x095, "You are trying to withdraw more x023 than developer fee.");
        require (x095 <= address(this).balance, "Contract balance is lower than x095");
        require (x038 <= address(this).balance, "Not enough funds to withdraw.");
        if (x071(x024, x095)){
            x038 -= x095;
        }
    }

    // Get x002 Info from id
    function x044(uint x077) 
    constant
    external 
    returns (uint, uint256, bool, address){
        x002 storage x027 = x032[x077];
        return (x027.x023, x027.x033, x027.x030, x027.x063);
    }

    // Get x002 Info from id
    function x046() 
    constant
    external 
    returns (uint){
        return address(this).balance;
    }

    // Get Collateral for x002
    function x045() 
    constant
    public 
    returns (uint){
        if (address(this).balance > x052 + x049 + x038)
            return address(this).balance - x052 - x049 - x038;
        return 0;
    }

    // Contract may be destroyed only when there are no ongoing x032,
    // either settled or refunded. All funds are transferred to contract x059.
    function x051() external x058() {
        require (x052 == 0, "All x032 should be processed (settled or refunded) before self-destruct.");
        selfdestruct(x059);
    }

    // Payout ETH to x093
    function x061(address x093, uint x043, uint x077, bool x055, uint x048) 
    internal 
    {        
        x093.x087(x043);
        emit x019(x093, x043, x077, x055, x048);
    }

    // x072 to x067
    function x072(uint x077) 
    internal 
    {
        x002 storage x027 = x032[x077];
        address x067 = x027.x063;
        uint256 x043 = x027.x023;        
        x067.x087(x043);

        uint x085 = x027.x023 * x017 / 1000;
        x052 -= x085;

        x027.x023 = 0;
        emit x016(x077, x043, x067);
    }

    // Helper routine to process the payment.
    function x071(address x060, uint x023) private returns (bool){
        bool x076 = x060.send(x023);
        if (x076) {
            emit x015(x060, x023);
        } else {
            emit x007(x060, x023);
        }
        return x076;
    }
    // Payout ETH to x091 when x063 loses
    function x053(address x063, uint x023, uint x077, bool x055, uint x048) 
    internal 
    {
        emit x012(x063, x023, x077, x055, x048);
    }

    // bulk clean the storage.
    function x037(uint[] x080) external {
        uint length = x080.length;

        for (uint x047 = 0; x047 < length; x047++) {
            x036(x080[x047]);
        }
    }

    // Helper routine to move 'processed' x032 into 'clean' state.
    function x036(uint x077) private {
        x002 storage x027 = x032[x077];

        // Do not overwrite active x032 with zeros; additionally prevent cleanup of x032
        // for which x077 signatures may have not expired yet (see whitepaper for details).
        if (x027.x023 != 0 || block.number <= x027.x033 + x001) {
            return;
        }

        x027.x033 = 0;
        x027.x030 = false;
        x027.x063 = address(0);
    }

    // A trap door for when someone sends x083 other than the intended ones so the overseers can decide where to send them.
    function x088(address x081, address x082, uint x083) 
    public 
    x058() 
    returns (bool x076) 
    {
        return x006(x081).x087(x082, x083);
    }
}

//Define x006.x087, so PoCWHALE can x087 x083 accidently sent to it.
contract x006 
{
    function x087(address to, uint256 x083) public returns (bool x076);
}