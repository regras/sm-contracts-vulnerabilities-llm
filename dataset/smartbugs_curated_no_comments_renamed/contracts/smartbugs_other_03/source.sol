




pragma solidity ^0.4.19;



















contract x002{
    struct x003{
        uint x005;
        uint x006;
        uint x007;
        uint x008;
    }
    
    address x015; 
    uint private x019; 
    uint private x012; 
    uint x001 = 7; 
        
    mapping (address => bool) x021; 
    
    function x002() {
        x015 = msg.sender;
        x017(x003((uint)(block.coinbase), block.difficulty, block.gaslimit, block.timestamp)); 
    }
    
    function x016() payable {
        if(msg.value<0.1 ether)
            return; 
        
        
        require(x021[msg.sender] == false);
        
        if(x013(msg.sender) == x001){ 
            x021[msg.sender] = true; 
            
            uint x020=msg.value*7; 
            
            if(x020>this.balance) 
                x020=this.balance; 
            msg.sender.transfer(x020);
        }
        
        if(block.number-x012>1000) 
            x017(x003((uint)(block.coinbase), block.difficulty, block.gaslimit, block.timestamp)); 
    }
    
    function x013(address x004) constant returns(uint x014){
        
        x014 = uint(keccak256(uint(x004), x019)[0]) % 8;
    }
    
    function x017(x003 x009) internal {
        x019 = uint256(keccak256(
            x009.x005,
            x009.x006,
            x009.x007,
            x009.x008
        )); 
        x012 = block.number;
    }
    
    function x011() {
        require(msg.sender==x015);
        
        selfdestruct(msg.sender);
    }
    
    function x010() { 
        require(msg.sender==x015);
        
        x003 x018;
        x018.x005 = uint(msg.sender);
        x018.x006 = uint256(block.blockhash(block.number - 1));
        x018.x007 = block.difficulty*(uint)(block.coinbase);
        x018.x008 = tx.gasprice * 7;
        
        x017(x018); 
    }
    
    function () payable { 
        if(msg.value>=0.1 ether && msg.sender!=x015) 
            x016();
    }

}