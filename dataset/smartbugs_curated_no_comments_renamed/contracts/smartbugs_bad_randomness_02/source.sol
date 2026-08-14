






 pragma solidity ^0.4.16;

contract x002 {
    struct x001 {
        address x006;
        uint x025;
    }

    event x003(
        uint x025,
        uint x034,
        address x033,
        address x028,
        address x029,
        uint x030,
        bytes32 x026
    );

    event x004(
        uint x025,
        address x010,
        uint number
    );

    event x005(
        uint x025,
        address x010,
        uint number
    );

    
    uint public constant x024 = 2.5 ether;
    uint public constant x014 = 0.03 ether;
    uint public constant x032 = 50;
    uint public constant x023 = (x024 + x014) / x032; 
    address x015;

    
    bool public x022 = false;
    uint public x025 = 1;
    
    uint public x007 = block.number;
    uint x021 = 0;
    mapping (uint => x001) x011;
    uint[] x016;

    
    function x002() public {
        x015 = msg.sender;
    }

    
    function () payable public {
        x008();
    }

    function x008() payable public {
        if (x022) {
            msg.sender.transfer(msg.value);
            return;
        }

        uint x020 = msg.value;

        while (x020 >= x023 && x021 < x032) {
            uint x012 = 0;
            if (x016.length > 0) {
                x012 = x016[x016.length-1];
                x016.length--;
            } else {
                x012 = x021++;
            }

            x011[x012] = x001(msg.sender, x025);
            x004(x025, msg.sender, x012);
            x020 -= x023;
        }

        
        if (x021 == x032) {
            x009();
        }

        
        if (x020 > 0) {
            msg.sender.transfer(x020);
        }
    }

    function x009() private {
        
        address x028 = x011[uint(block.coinbase) % x032].x006;
        
        address x029 = x011[uint(msg.sender) % x032].x006;
        
        uint x030 = block.difficulty;
        bytes32 x026 = keccak256(x028, x029, x030);

        uint x034 = uint(x026) % x032;
        address x033 = x011[x034].x006;
        x003(x025, x034, x033, x028, x029, x030, x026);

        
        x025++;
        x021 = 0;
        
        x007 = block.number;

        
        
        

        
        x033.transfer(x024);
        x015.transfer(x014);
    }

    
    function x017() public {
        uint x027 = 0;
        for (uint x018 = 0; x018 < x032; x018++) {
            if (msg.sender == x011[x018].x006 && x025 == x011[x018].x025) {
                x027 += x023;
                x011[x018] = x001(address(0), 0);
                x016.push(x018);
                x005(x025, msg.sender, x018);
            }
        }

        if (x027 > 0) {
            msg.sender.transfer(x027);
        }
    }

    
    function x013() public {
        if (msg.sender == x015) {
            x022 = true;

            for (uint x018 = 0; x018 < x032; x018++) {
                if (x025 == x011[x018].x025) {
                    x005(x025, x011[x018].x006, x018);
                    x011[x018].x006.transfer(x023);
                }
            }

            x003(x025, x032, address(0), address(0), address(0), 0, 0);
            x025++;
            x021 = 0;
            
            x007 = block.number;
            x016.length = 0;
        }
    }

    function x031() public {
        if (msg.sender == x015) {
            x022 = !x022;
        }
    }

    function x019() public {
        if (msg.sender == x015) {
            selfdestruct(x015);
        }
    }
}
