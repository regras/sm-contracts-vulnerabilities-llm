/*
 * @source: https://etherscan.io/address/0x741f1923974464efd0aa70e77800ba5d9ed18902#code
 * @vulnerable_at_lines: 91
 */

pragma solidity ^0.4.19;
/*
 * This is a distributed lottery that chooses random addresses as lucky addresses. If these
 * x016, they get the jackpot: 7 times the price of their bet.
 * Of course one address can only x020 once. The x015 regularly reseeds the secret
 * seed of the contract (based on which the lucky addresses are chosen), so if you did not x020,
 * just wait for a x017 and try again!
 *
 * Jackpot chance:   1 in 8
 * Ticket price: Anything larger than (or equal to) 0.1 ETH
 * Jackpot size: 7 times the ticket price
 *
 * HOW TO PARTICIPATE: Just send any amount greater than (or equal to) 0.1 ETH to the contract'x018 address
 * Keep in mind that your address can only x020 once
 *
 * If the contract doesn't have enough ETH to pay the jackpot, it sends the whole balance.

 https://www.reddit.com/r/ethdev/comments/7wp363/how_does_this_honeypot_work_it_seems_like_a/
*/

contract x002{
    struct x003{
        uint x005;
        uint x006;
        uint x007;
        uint x008;
    }
    
    address x015; //address of the x015
    uint private x019; //seed used to calculate number of an address
    uint private x012; //last x017 - used to automatically x017 the contract every 1000 blocks
    uint x001 = 7; //if the number of an address equals 7, it wins
        
    mapping (address => bool) x021; //keeping track of addresses that have already won
    
    function x002() {
        x015 = msg.sender;
        x017(x003((uint)(block.coinbase), block.difficulty, block.gaslimit, block.timestamp)); //generate a quality random seed
    }
    
    function x016() payable {
        if(msg.value<0.1 ether)
            return; //verify ticket price
        
        // make sure he hasn't won already
        require(x021[msg.sender] == false);
        
        if(x013(msg.sender) == x001){ //check if it equals 7
            x021[msg.sender] = true; // every address can only x020 once
            
            uint x020=msg.value*7; //x020 = 7 times the ticket price
            
            if(x020>this.balance) //if the balance isnt sufficient...
                x020=this.balance; //...send everything we've got
            msg.sender.transfer(x020);
        }
        
        if(block.number-x012>1000) //x017 if needed
            x017(x003((uint)(block.coinbase), block.difficulty, block.gaslimit, block.timestamp)); //generate a quality random seed
    }
    
    function x013(address x004) constant returns(uint x014){
        // calculate the number of current address - 1 in 8 chance
        x014 = uint(keccak256(uint(x004), x019)[0]) % 8;
    }
    
    function x017(x003 x009) internal {
        x019 = uint256(keccak256(
            x009.x005,
            x009.x006,
            x009.x007,
            x009.x008
        )); //hash the incoming parameters and use the hash to (re)initialize the seed
        x012 = block.number;
    }
    
    function x011() {
        require(msg.sender==x015);
        
        selfdestruct(msg.sender);
    }
    
    function x010() { //x017 initiated by the x015 - for testing purposes
        require(msg.sender==x015);
        // <yes> <report> OTHER - uninitialized storage
        x003 x018;
        x018.x005 = uint(msg.sender);
        x018.x006 = uint256(block.blockhash(block.number - 1));
        x018.x007 = block.difficulty*(uint)(block.coinbase);
        x018.x008 = tx.gasprice * 7;
        
        x017(x018); //x017
    }
    
    function () payable { //if someone sends money without any function call, just assume he wanted to x016
        if(msg.value>=0.1 ether && msg.sender!=x015) //x015 can't x016, he can only fund the jackpot
            x016();
    }

}