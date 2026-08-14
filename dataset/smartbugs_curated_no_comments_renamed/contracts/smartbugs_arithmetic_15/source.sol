





pragma solidity ^0.4.21;

contract x002 {
    mapping(address => uint256) public x004;
    uint256 constant x001 = 1 ether;

    function x002(address x003) public payable {
        require(msg.value == 1 ether);
    }

    function x006() public view returns (bool) {
        return address(this).balance < 1 ether;
    }

    function x005(uint256 x007) public payable {
        
        require(msg.value == x007 * x001);
        
        x004[msg.sender] += x007;
    }

    function x008(uint256 x007) public {
        require(x004[msg.sender] >= x007);

        x004[msg.sender] -= x007;
        
        msg.sender.transfer(x007 * x001);
    }
}
