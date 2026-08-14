/*
 * @article: https://blog.positive.com/predicting-random-numbers-in-ethereum-smart-contracts-e5358c6b8620
 * @source: https://etherscan.io/address/0xcC88937F325d1C6B97da0AFDbb4cA542EFA70870#code
 * @vulnerable_at_lines: 49,99,101,103,114,158
 * @author: -
 */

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

    // Constants
    uint public constant x024 = 2.5 ether;
    uint public constant x014 = 0.03 ether;
    uint public constant x032 = 50;
    uint public constant x023 = (x024 + x014) / x032; // Make sure this divides evenly
    address x015;

    // Other internal variables
    bool public x022 = false;
    uint public x025 = 1;
    // <yes> <report> BAD_RANDOMNESS
    uint public x007 = block.number;
    uint x021 = 0;
    mapping (uint => x001) x011;
    uint[] x016;

    // Initialization
    function x002() public {
        x015 = msg.sender;
    }

    // Call x008() when receiving Ether outside a function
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

        // Choose winner if we sold all the tickets
        if (x021 == x032) {
            x009();
        }

        // Send back leftover money
        if (x020 > 0) {
            msg.sender.transfer(x020);
        }
    }

    function x009() private {
        // <yes> <report> BAD_RANDOMNESS
        address x028 = x011[uint(block.coinbase) % x032].x006;
        // <yes> <report> BAD_RANDOMNESS
        address x029 = x011[uint(msg.sender) % x032].x006;
        // <yes> <report> BAD_RANDOMNESS
        uint x030 = block.difficulty;
        bytes32 x026 = keccak256(x028, x029, x030);

        uint x034 = uint(x026) % x032;
        address x033 = x011[x034].x006;
        x003(x025, x034, x033, x028, x029, x030, x026);

        // Start next raffle
        x025++;
        x021 = 0;
        // <yes> <report> BAD_RANDOMNESS
        x007 = block.number;

        // x016.length = 0 isn't necessary here,
        // because x008() eventually clears
        // the x016 array in the loop itself.

        // Distribute x024 and x014
        x033.transfer(x024);
        x015.transfer(x014);
    }

    // Get your money back before the raffle occurs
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

    // Refund everyone's money, start a new raffle, then pause it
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
            // <yes> <report> BAD_RANDOMNESS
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
