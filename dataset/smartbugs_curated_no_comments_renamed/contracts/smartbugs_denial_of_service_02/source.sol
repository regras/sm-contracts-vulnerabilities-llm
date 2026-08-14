





pragma solidity ^0.4.25;

contract x001 {

    address[] x003;
    bool x008 = false;

    function x004() public {
        
        if(x003.length>1500) {
            x003 = new address[](0);
            x008 = true;
        }
    }

    function x002() public returns (bool) {
        for(uint x005=0;x005<350;x005++) {
          x003.push(msg.sender);
        }
        return true;
    }

    function x006() public view returns (bool) {
        return x008;
    }

    function x007() public view returns (uint) {
        return x003.length;
    }
}
