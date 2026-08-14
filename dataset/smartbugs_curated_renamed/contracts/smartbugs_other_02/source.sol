/*
 * @source: https://github.com/sigp/solidity-security-blog#storage-example
 * @vulnerable_at_lines: 21
 */
// A Locked Name Registrar

pragma solidity ^0.4.15;
contract x002 {

    bool public x011 = false;  // registrar locked, no x006 updates

    struct x001 { // map hashes to addresses
        bytes32 x006;
        address x005;
    }

    mapping(address => x001) public x009; // records who registered names
    mapping(bytes32 => address) public x010; // resolves hashes to addresses

    function x008(bytes32 x004, address x003) public {
        // set up the new x001
        // <yes> <report> OTHER - uninitialized storage
        x001 x007;
        x007.x006 = x004;
        x007.x005 = x003;

        x010[x004] = x003;
        x009[msg.sender] = x007;

        require(x011); // only allow registrations if contract is x011
    }
}
