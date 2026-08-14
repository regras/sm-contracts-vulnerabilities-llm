





pragma solidity ^0.4.22;

contract x001 {
    bytes32 constant public x002 = 0xb5b5b97fafd9855eec9b41f74dfb6c38f5951141f9a3ecd7f44d5479b630ee0a;

    constructor() public payable {} 

    function x004(string x003) public {
        
         
        require(x002 == sha3(x003));
        msg.sender.transfer(1000 ether);
    }
}
