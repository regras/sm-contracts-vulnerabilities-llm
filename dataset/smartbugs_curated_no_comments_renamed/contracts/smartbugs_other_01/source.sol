



pragma solidity ^0.4.19;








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
        
        x011 = uint8(sha3(now, block.blockhash(block.number-1))) % 20 + 1;
    }

    function x009(uint256 number) payable public {
        require(msg.value >= x003 && number <= 10);
        
        x002 x004; 
        x004.x010 = msg.sender;
        x004.number = number;
        x005.push(x004);

        if (number == x011) {
            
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
