






 pragma solidity ^0.4.15;



contract x001 {

    
    uint constant x003 = 10;

    
    uint constant x002 = 1;

    
    address public x004;

    
    uint public x006;

    
    function x001() {
        x004 = msg.sender;
    }

    
    
    function x005() payable {

        
        assert(msg.value == x003);

        
        x006 += msg.value;

        
        
        var x007 = uint(sha3(block.timestamp)) % 2;

        
        if (x007 == 0) {

            
            x004.transfer(x002);

            
            msg.sender.transfer(x006 - x002);

            
            x006 = 0;
        }
    }

}
