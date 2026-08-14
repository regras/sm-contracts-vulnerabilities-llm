/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 100,106,133
 */

// by nightman
// x037 gets the contract balance
// 0.02 to play


pragma solidity ^0.4.23;

contract x001 {

//constants

address public x037 = 0x0;
address public x028;
address public x018 = 0x461ec7309F187dd4650EE6b4D25D93c922d7D56b;
address public x030 = 0x1C3E062c77f09fC61550703bDd1D59842C22c766;
address[] public x029;

mapping(address=>bool) x011;

uint256 public x031;
uint256[] public x032 = [951828771,158769871220];
uint256[] public balance;

//constructor

function x002() public payable{
	x028 = msg.sender;
}

//modifiers

modifier x025() {
    require(msg.sender == x028);
    x003;
}

modifier x027() {
    require(msg.sender == x037);
    x003;
}

modifier x026() {
    require(x011[msg.sender]);
    x003;
}

//functions

function x019() public constant returns(uint256) {
	return x032.length;
}

function x033(uint256 x006) public payable x025{
	x031 = x006;
}

function x020() public constant returns(uint256) {
	return x029.length;
}

function x021() public constant returns(uint256) {
	return address(this).balance;
}

function x012() public payable{
	require(msg.value >= 0.02 ether);
	x029.push(msg.sender);
	x011[msg.sender]=true;
}

function x024() public payable x026{
	require (msg.value >= 0.01 ether);
	if(msg.sender!=x028 || x035()){
	    uint256 x010 = 0;
        msg.sender.transfer(x010);
	}
}

function x035() private returns(bool){
    bytes32 x023 = keccak256(x013(block.number-1));
    uint256 x031 = uint256(x023);
        if(x031%5==0){
            x037 = msg.sender;
            return true;
        }
        else{
            return false;
        }
    }

function x014 () public payable x026 {
	require (msg.value >= 0.005 ether);
	// <yes> <report> UNCHECKED_LL_CALLS
	x018.call.value(msg.value)();
}

function x015 () public payable x026 {
	require (msg.value >= 0.005 ether);
	// <yes> <report> UNCHECKED_LL_CALLS
	x030.call.value(msg.value)();
}

function x034 (uint256 x005, uint256 x008) public payable x026 {
	x032[x005] = x008;
}
	
function x009 (uint256 x004) public payable x026 {
	x032.length = x004;
}

function x022 (uint256 x007) public payable x026 returns(uint256) {
	return (x007 / (x032[0]*x032[1]));
	if((x007 / (x032[0]*x032[1])) == x031) {
		x028 = x037;
	}
}

function x016 () public payable x026 returns(bool) {
    require(msg.value >= 0.01 ether);
    if(msg.value == x031){
        return true;
    }
}

function x036() public payable x025 {
	// <yes> <report> UNCHECKED_LL_CALLS
	x028.call.value(1 wei)();
}

function x017() public payable x027 {
	x037.transfer(address(this).balance);
}

//fallback function

function() public payable{
	}
}