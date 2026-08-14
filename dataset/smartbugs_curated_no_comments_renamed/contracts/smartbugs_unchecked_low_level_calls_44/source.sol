





pragma solidity ^0.4.11; 

contract x002 {
    function x002() {
        x028 = msg.sender;
    }

    address public x028;

    
    
    
    modifier x027 { if (msg.sender == x028) x006; }

    function x017(address x010) x027 {
        x028 = x010;
    }

    
    
    
    function x018(address x008, uint x012, bytes x007) x027 {
        
        x008.call.value(x012)(x007);
    }
}

contract x003 {
    function x032(address, uint) returns(bool);
    function x016(address) constant returns (uint);
}

contract x004 is x002 {
    x003 public x030; 
    uint public x031;

    uint public x025;


    struct x005 {
        address x014;
        uint x015;
    }

    x005[] public x033;

    function x004(address x011) {
        x030 = x003(x011);
    }

    
    uint constant x001 = 0x0010000000000000000000000000000000000000000;

    
    
    
    
    
    
    function x019(uint[] data) x027 {

        
        if (x025>0) throw;

        uint x013;
        uint x026 = x033.length;
        x033.length = x033.length + data.length;
        for (uint x022 = 0; x022 < data.length; x022++ ) {
            address x014 = address( data[x022] & (x001-1) );
            uint x015 = data[x022] / x001;

            x033[x026 + x022].x014 = x014;
            x033[x026 + x022].x015 = x015;
            x013 += x015;
        }
        x031 += x013;
    }
    
    
    
    function x029() x027 {
        if (x033.length == 0) return;

        
        uint x023 = x025;

        
        x025 = x033.length;

        if ((x023 == 0 ) && ( x030.x016(this) != x031)) throw;

        while ((x023<x033.length) && ( x020() > 150000 )) {
            uint x015 = x033[x023].x015;
            address x014 = x033[x023].x014;
            if (x015 > 0) {
                if (!x030.x032(x014, x033[x023].x015)) throw;
            }
            x023 ++;
        }

        
        x025 = x023;
    }


    
    
    

    function x021() constant returns (bool) {
        if (x033.length == 0) return false;
        if (x025 < x033.length) return false;
        return true;
    }

    function x024() constant returns (uint) {
        return x033.length;
    }

    function x020() internal constant returns (uint x009) {
        assembly {
            x009:= x020
        }
    }

}
