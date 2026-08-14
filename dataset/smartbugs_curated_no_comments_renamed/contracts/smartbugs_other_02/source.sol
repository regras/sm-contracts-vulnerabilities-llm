





pragma solidity ^0.4.15;
contract x002 {

    bool public x011 = false;  

    struct x001 { 
        bytes32 x006;
        address x005;
    }

    mapping(address => x001) public x009; 
    mapping(bytes32 => address) public x010; 

    function x008(bytes32 x004, address x003) public {
        
        
        x001 x007;
        x007.x006 = x004;
        x007.x005 = x003;

        x010[x004] = x003;
        x009[msg.sender] = x007;

        require(x011); 
    }
}
