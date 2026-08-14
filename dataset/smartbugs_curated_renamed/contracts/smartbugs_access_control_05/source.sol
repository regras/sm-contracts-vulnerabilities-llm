/*
 * @source: https://smartcontractsecurity.github.io/SWC-registry/docs/SWC-118#incorrect-constructor-name2sol
 * @author: Ben Perez
 * @vulnerable_at_lines: 17
 */

pragma solidity ^0.4.24;

contract x002{
    address private x005;

    modifier x004 {
        require(msg.sender==x005);
        x003;
    }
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
