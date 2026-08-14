/*
 * @source: etherscan.io 
 * @author: -
 * @vulnerable_at_lines: 162,175,180,192
 */

pragma solidity ^0.4.9;

contract x014 {
    struct x009 { // the data structure for each x039
        address x044; // the address of the x044
        uint x026; // the amount of wei the x044 pays for the x039
        address x016; // the address of the contract to call for delivering response
        bytes4 x017; // the specification of the callback function
        bytes32 x037; // the hash of the x039 parameters
    }
   
    event x015(address x035);
    event x011(uint x030, uint x034, uint x021); 
    event x010(uint64 x031, uint8 x043, address x044, uint x026, address x016, bytes32 x037, uint timestamp, bytes32[] x041); // log of x045, the Town Crier server watches this event and processes x045
    event x005(uint64 x042, uint x026, uint x029, uint x028, uint x018, bytes32 x037, uint64 x024, bytes32 x047); // log of responses
    event x003(uint64 x042, address x022, address x044, uint x026, int x027); // log of cancellations

    address public constant x012 = 0x18513702cCd928F2A3eb63d900aDf03c9cc81593;// address of the SGX account

    uint public x007 = 5 * 10**10;
    uint public x008 = 30000 * x007; // minimum x026 required for the x044 to pay such that SGX could call x023() to send a response
    uint public x001 = 25000 * x007; // charged when the x044 cancels a x039 that is not responded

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

    // Contracts that receive Ether but do not define a fallback function throw
    // an exception, sending back the Ether (this was different before Solidity
    // v0.4.0). So if you want your contract to receive Ether, you have to
    // implement a fallback function.
    function () {}

    function x014() public {
        // Start x039 IDs at 1 for two reasons:
        //   1. We can use 0 to denote an invalid x039 (ids are unsigned)
        //   2. Storage is more expensive when changing something from zero to non-zero,
        //      so this means the first x039 isn't randomly more expensive.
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
            // If the amount of ether sent by the x044 is too little or 
            // too much, refund the x044 and discard the x039.
            if (!msg.sender.call.value(msg.value)()) {
                throw;
            }
            x025 = false;
            return x006;
        } else {
            // Record the x039.
            uint64 x042 = x040;
            x040++;
            x050++;

            bytes32 x037 = sha3(x043, x041);
            x045[x042].x044 = msg.sender;
            x045[x042].x026 = msg.value;
            x045[x042].x016 = x016;
            x045[x042].x017 = x017;
            x045[x042].x037 = x037;

            // Log the x039 for the Town Crier server to process.
            x010(x042, x043, msg.sender, msg.value, x016, x037, timestamp, x041);
            return x042;
        }
    }

    function x023(uint64 x042, bytes32 x037, uint64 x024, bytes32 x047) public {
        if (msg.sender != x012 ||
                x042 <= 0 ||
                x045[x042].x044 == 0 ||
                x045[x042].x026 == x004) {
            // If the response is not delivered by the SGX account or the 
            // x039 has already been responded to, discard the response.
            return;
        }

        uint x026 = x045[x042].x026;
        if (x045[x042].x037 != x037) {
            // If the hash of x039 parameters in the response is not 
            // correct, discard the response for security concern.
            return;
        } else if (x026 == x002) {
            // If the x039 is cancelled by the x044, cancellation 
            // x026 goes to the SGX account and set the x039 as having
            // been responded to.
            // <yes> <report> UNCHECKED_LL_CALLS
            x012.send(x001);
            x045[x042].x026 = x004;
            x050--;
            return;
        }

        x045[x042].x026 = x004;
        x050--;

        if (x024 < 2) {
            // Either no x024 occurs, or the x044 sent an invalid query.
            // Send the x026 to the SGX account for its delivering.
            // <yes> <report> UNCHECKED_LL_CALLS
            x012.send(x026);         
        } else {
            // Error in TC, refund the x044.
            x025 = true;
            // <yes> <report> UNCHECKED_LL_CALLS
            x045[x042].x044.call.gas(2300).value(x026)();
            x025 = false;
        }

        uint x018 = (x026 - x008) / tx.gasprice; // gas left for the callback function
        x005(x042, x026, tx.gasprice, msg.gas, x018, x037, x024, x047); // log the response information
        if (x018 > msg.gas - 5000) {
            x018 = msg.gas - 5000;
        }
        
        x025 = true;
        // <yes> <report> UNCHECKED_LL_CALLS
        x045[x042].x016.call.gas(x018)(x045[x042].x017, x042, x024, x047); // call the callback function in the application contract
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
            // If the x039 was sent by this user and has money left on it,
            // then x019 it.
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