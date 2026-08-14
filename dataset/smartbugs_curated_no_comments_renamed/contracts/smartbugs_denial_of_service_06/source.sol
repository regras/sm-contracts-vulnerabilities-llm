






pragma solidity 0.4.24;

contract x001 {
    
address[] private x002;
mapping (address => uint) public x004;

    constructor() {
        x002.push(0x79B483371E87d664cd39491b5F06250165e4b184);
        x002.push(0x79B483371E87d664cd39491b5F06250165e4b185);
    }

    
    function x003() public {
        for(uint x005; x005 < x002.length; x005++) { 
        
            require(x002[x005].send(x004[x002[x005]])); 
        }
    }

}
