





pragma solidity ^0.4.24;

contract x001{

    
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
        require(!x003[x005]); 

        x006[x005] += 100;
        
        x009(x005); 
        x003[x005] = true;
    }
}
