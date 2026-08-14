





pragma solidity ^0.4.16;









contract x003 {

    
    
    modifier x020() {
        require(msg.sender == x021);
        x005;
    }

    address public x021;

    
    function x003() {
        x021 = msg.sender;
    }

    address public x018;

    
    
    
    function x011(address x008) x020 {
        x018 = x008;
    }
    
    
    
    
    function x010() {
        if (msg.sender == x018) {
            x021 = x018;
        }
    }

    
    
    
    function x015(address x007, uint x009, bytes x006) x020 {
         
        x007.call.value(x009)(x006);
    }
}



contract x004 is x003 {

    
    string public x025;
    string public x022;
    uint public x017;
    uint public x026;
    uint public x014;

    x001[] public x016;

    struct x001 {
        uint x017;
        string x025;
        string x022;
        uint x026;
        uint x014;
    }
    
    function x019() constant public returns (uint) {
        return x016.length;
    }


    
    function x027(uint x017, string x025, string x022, uint x026, uint x014) {
        x016.push(x001(now, x025, x022, x026, x014));
        x002(now, x025, x022, x026, x014);
    }

    
    event x002 (uint x024, string x012, string x023, uint x026, uint x013);
}