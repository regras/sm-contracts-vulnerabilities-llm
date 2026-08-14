





pragma solidity ^0.4.25;

contract x001 {

    uint x009 = 0;
    uint[] x002;

    function x008(uint value,uint x010) public {

        
        
        for(uint x007=0;x007<x010;x007++) {
            if(x009 == x002.length) {
                x002.length += 1;
            }
            x002[x009++] = value;
        }
    }

    function x003() public {
        require(x009>1500);
        x009 = 0;
    }

    
    function x004() public {

        
        require(x009>1500);
        x002 = new uint[](0);
        x009 = 0;
    }

    function x005() public view returns(uint) {
        return x009;
    }

    function x006() public view returns(uint) {
        return x002.length;
    }
}
