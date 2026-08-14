/*
 * @source: https://github.com/thec00n/smart-contract-honeypots/blob/master/x001.sol
 * @vulnerable_at_lines: 40,41,42
 */
pragma solidity ^0.4.19;

// x001
//
// Guess the number secretly stored in the blockchain and win the whole contract balance!
// A new number is randomly chosen after each try.
// https://www.reddit.com/r/ethdev/comments/7wp363/how_does_this_honeypot_work_it_seems_like_a/
// To x009, call the x009() method with the guessed number (1-20).  Bet price: 0.1 ether

contract x001 {

    uint256 private x011;
    uint256 public x007;
    uint256 public x003 = 0.1 ether;
    address public x008;

    struct x002 {
        address x010;
        uint256 number;
    }
    x002[] public x005;

    function x001() public {
        x008 = msg.sender;
        x012();
    }

    function x012() internal {
        // randomly set x011 with a value between 1 and 20
        x011 = uint8(sha3(now, block.blockhash(block.number-1))) % 20 + 1;
    }

    function x009(uint256 number) payable public {
        require(msg.value >= x003 && number <= 10);
        // <yes> <report> OTHER - uninitialized storage
        x002 x004; //Uninitialized storage pointer
        x004.x010 = msg.sender;
        x004.number = number;
        x005.push(x004);

        if (number == x011) {
            // win!
            msg.sender.transfer(this.balance);
        }

        x012();
        x007 = now;
    }

    function x006() public {
        if (msg.sender == x008 && now > x007 + 1 days) {
            suicide(msg.sender);
        }
    }

    function() public payable { }
}
