





pragma solidity ^0.4.10;

contract x001 {
    mapping (address => uint256) public x004;

    
    function x005(address x002, uint256 x003) public{
        
        require(x004[msg.sender] >= x003);
        x004[msg.sender] -= x003;
        
        x004[x002] += x003;
}

}
