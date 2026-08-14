






















pragma solidity ^0.4.0;

contract x001 {

    struct x002 {
        
        address x014;
        
        
        string x017;
        
        uint x006;
        
        uint x011;
    }

    
    
    address x030;

    
    modifier x021 { if (msg.sender == x030) x004; }

    
    uint constant x024 = 100 finney;

    
    
    
    uint constant x008 = 3;
    uint constant x007 = 2;

    
    
    
    uint constant x033 = 1;
    uint constant x032 = 100;

    
    uint public x012;

    
    x002 public x013;

    
    x002[] public x022;

    
    
    function x001() {
        x030 = msg.sender;
        x012 = x024;
        x013 = x002(
            x030,
            "[Vacant]",
            0,
            block.timestamp
        );
    }

    function x020() constant returns (uint x016) {
        return x022.length;
    }

    
    
    event x003(
        address x027,
        string x028,
        uint x018
    );

    
    
    function() {
        x009(string(msg.data));
    }

    
    function x009(string x017) {

        uint x029 = msg.value;

        
        if (x029 < x012) {
            
            msg.sender.send(x029);
            return;
        }

        
        if (x029 > x012) {
            uint x015 = x029 - x012;
            
            msg.sender.send(x015);
            x029 = x029 - x015;
        }

        
        
        

        uint x031 = (x029 * x033) / x032;

        uint x010 = x029 - x031;

        if (x013.x014 != x030) {
            
            x013.x014.send(x010);
        } else {
            
        }

        
        x022.push(x013);
        x013 = x002(
            msg.sender,
            x017,
            x029,
            block.timestamp
        );

        
        
        uint x023 = x012 * x008 / x007;
        if (x023 < 10 finney) {
            x012 = x023;
        } else if (x023 < 100 finney) {
            x012 = 100 szabo * (x023 / 100 szabo);
        } else if (x023 < 1 ether) {
            x012 = 1 finney * (x023 / 1 finney);
        } else if (x023 < 10 ether) {
            x012 = 10 finney * (x023 / 10 finney);
        } else if (x023 < 100 ether) {
            x012 = 100 finney * (x023 / 100 finney);
        } else if (x023 < 1000 ether) {
            x012 = 1 ether * (x023 / 1 ether);
        } else if (x023 < 10000 ether) {
            x012 = 10 ether * (x023 / 10 ether);
        } else {
            x012 = x023;
        }

        
        x003(x013.x014, x013.x017, x012);
    }

    
    function x025(uint x005) x021 {
        
        x030.send(x005);
    }

    
    function x026(address x019) x021 {
        x030 = x019;
    }

}
