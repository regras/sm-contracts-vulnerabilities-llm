/*
 * @source: https://github.com/trailofbits/not-so-smart-contracts/blob/master/wrong_constructor_name/incorrect_constructor.sol
 * @author: Ben Perez
 * @vulnerable_at_lines: 20
 */

pragma solidity ^0.4.24;

contract x002{
    address private x005;

    modifier x004 {
        require(msg.sender==x005);
        x003;
    }

    // The name of the constructor should be x002
    // Anyone can call the x001 once the contract is deployed
    // <yes> <report> ACCESS_CONTROL
    function x001()
        public
    {
        x005 = msg.sender;
    }

    function () payable {}

    function x006()
        public
        x004
    {
       x005.transfer(this.balance);
    }
}
