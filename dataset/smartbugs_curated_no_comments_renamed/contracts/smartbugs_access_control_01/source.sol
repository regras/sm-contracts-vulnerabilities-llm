






pragma solidity ^0.4.22;

contract x001 {

    address public x008;
    
    uint public x005;
    
    uint public x012 = 3;
    uint public x014;
    
    bytes4 constant x006 = bytes4(sha3("x010(uint256)"));

    
    constructor(address x003) public payable {
        x008 = x003;
    }

    function x013() {
        x014 += 1;
        
        
        
        require(x008.delegatecall(x006, x014));
        msg.sender.transfer(x005 * 1 ether);
    }

    
    function() public {
        
        require(x008.delegatecall(msg.data));
    }
}


contract x002 {
    
    uint public x012;
    uint public x005;

    
    function x011(uint x004) public {
        x012 = x004;
    }

    function x010(uint x009) public {
        x005 = x007(x009);
    }

    function x007(uint x009) internal returns (uint) {
        if (x009 == 0) return x012;
        else if (x009 == 1) return x012 + 1;
        else return x007(x009 - 1) + x007(x009 - 2);
    }
}
