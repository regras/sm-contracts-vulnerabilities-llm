/*
 * @source: https://consensys.github.io/smart-contract-best-practices/known_attacks/
 * @author: consensys
 * @vulnerable_at_lines: 28
 */

pragma solidity ^0.4.24;

contract x001{

    // INSECURE
    mapping (address => uint) private x008;
    mapping (address => bool) private x003;
    mapping (address => uint) private x006;

    function x009(address x005) public {
        uint x002 = x006[x005];
        x006[x005] = 0;
        (bool x007, ) = x005.call.value(x002)("");
        require(x007);
    }

    function x004(address x005) public {
        require(!x003[x005]); // Each x005 should only be able to claim the bonus once

        x006[x005] += 100;
        // <yes> <report> REENTRANCY
        x009(x005); // At this point, the caller will be able to execute x004 again.
        x003[x005] = true;
    }
}
