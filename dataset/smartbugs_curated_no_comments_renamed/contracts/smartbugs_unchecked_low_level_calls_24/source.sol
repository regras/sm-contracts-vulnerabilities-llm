





pragma solidity ^0.4.9;

contract x014 {
    struct x009 { 
        address x044; 
        uint x026; 
        address x016; 
        bytes4 x017; 
        bytes32 x037; 
    }
   
    event x015(address x035);
    event x011(uint x030, uint x034, uint x021); 
    event x010(uint64 x031, uint8 x043, address x044, uint x026, address x016, bytes32 x037, uint timestamp, bytes32[] x041); 
    event x005(uint64 x042, uint x026, uint x029, uint x028, uint x018, bytes32 x037, uint64 x024, bytes32 x047); 
    event x003(uint64 x042, address x022, address x044, uint x026, int x027); 

    address public constant x012 = 0x18513702cCd928F2A3eb63d900aDf03c9cc81593;

    uint public x007 = 5 * 10**10;
    uint public x008 = 30000 * x007; 
    uint public x001 = 25000 * x007; 

    uint public constant x002 = 1;
    uint public constant x004 = 0;
    int public constant x006 = -2 ** 250;
    int public constant x013 = 1;

    bool public x032;

    bool public x025;

    uint64 public x040;
    uint64 public x050;
    x009[2**64] public x045;

    int public x036 = 0;

    
    
    
    
    function () {}

    function x014() public {
        
        
        
        
        x040 = 1;
        x045[0].x044 = msg.sender;
        x032 = false;
        x050 = 0;
        x025 = false;
    }

    function x051(address x035) {
        if (msg.sender == x045[0].x044 && x050 == 0) {
            x036 = -int(x035);
            x032 = true;
            x015(x035);
        }
    }

    function x046(uint x038, uint x033, uint x020) public {
        if (msg.sender == x045[0].x044 && x050 == 0) {
            x007 = x038;
            x008 = x038 * x033;
            x001 = x038 * x020;
            x011(x007, x008, x001);
        }
    }

    function x049() public {
        if (msg.sender == x045[0].x044) {
            x032 = true;
        }
    }

    function x048() public {
        if (msg.sender == x045[0].x044 && x036 == 0) {
            x032 = false;
        }
    }

    function x052() public {
        if (msg.sender == x045[0].x044 && x050 == 0) {
            if (!x045[0].x044.call.value(this.balance)()) {
                throw;
            }
        }
    }

    function x039(uint8 x043, address x016, bytes4 x017, uint timestamp, bytes32[] x041) public payable returns (int) {
        if (x025) {
            throw;
        }

        if (x032) {
            x025 = true;
            if (!msg.sender.call.value(msg.value)()) {
                throw;
            }
            x025 = false;
            return x036;
        }

        if (msg.value < x008) {
            x025 = true;
            
            
            if (!msg.sender.call.value(msg.value)()) {
                throw;
            }
            x025 = false;
            return x006;
        } else {
            
            uint64 x042 = x040;
            x040++;
            x050++;

            bytes32 x037 = sha3(x043, x041);
            x045[x042].x044 = msg.sender;
            x045[x042].x026 = msg.value;
            x045[x042].x016 = x016;
            x045[x042].x017 = x017;
            x045[x042].x037 = x037;

            
            x010(x042, x043, msg.sender, msg.value, x016, x037, timestamp, x041);
            return x042;
        }
    }

    function x023(uint64 x042, bytes32 x037, uint64 x024, bytes32 x047) public {
        if (msg.sender != x012 ||
                x042 <= 0 ||
                x045[x042].x044 == 0 ||
                x045[x042].x026 == x004) {
            
            
            return;
        }

        uint x026 = x045[x042].x026;
        if (x045[x042].x037 != x037) {
            
            
            return;
        } else if (x026 == x002) {
            
            
            
            
            x012.send(x001);
            x045[x042].x026 = x004;
            x050--;
            return;
        }

        x045[x042].x026 = x004;
        x050--;

        if (x024 < 2) {
            
            
            
            x012.send(x026);         
        } else {
            
            x025 = true;
            
            x045[x042].x044.call.gas(2300).value(x026)();
            x025 = false;
        }

        uint x018 = (x026 - x008) / tx.gasprice; 
        x005(x042, x026, tx.gasprice, msg.gas, x018, x037, x024, x047); 
        if (x018 > msg.gas - 5000) {
            x018 = msg.gas - 5000;
        }
        
        x025 = true;
        
        x045[x042].x016.call.gas(x018)(x045[x042].x017, x042, x024, x047); 
        x025 = false;
    }

    function x019(uint64 x042) public returns (int) {
        if (x025) {
            throw;
        }

        if (x032) {
            return 0;
        }

        uint x026 = x045[x042].x026;
        if (x045[x042].x044 == msg.sender && x026 >= x001) {
            
            
            x045[x042].x026 = x002;
            x025 = true;
            if (!msg.sender.call.value(x026 - x001)()) {
                throw;
            }
            x025 = false;
            x003(x042, msg.sender, x045[x042].x044, x045[x042].x026, 1);
            return x013;
        } else {
            x003(x042, msg.sender, x045[x042].x044, x026, -1);
            return x006;
        }
    }
}