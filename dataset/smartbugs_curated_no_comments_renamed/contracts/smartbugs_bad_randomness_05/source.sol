






 
pragma solidity ^0.4.0;

 contract x003 {









    address private x035;

    
    uint private balance = 0;
    uint private x018 = 5;
    uint private x030 = 125;

    mapping (address => x004) private x047;
    x001[] private x014;
    uint[] private x044;

    
    function x003() {
        x035 = msg.sender;
    }

    modifier x034 { if (msg.sender == x035) x005; }

    struct x004 {
        address x022;
        uint x013;
        uint x039;
    }

    struct x001 {
        address x015;
        uint x012;
        uint x037;
        bool x036;
    }

    
    function() {
        x025();
    }

    function x025() private{

        if (msg.value < 1 ether) {
             msg.sender.send(msg.value);
            return;
        }

        x026();
    }

    function x026() private {

        
        uint x011 = 1 ether;

        if (msg.value > 1 ether) {

        	msg.sender.send(msg.value - 1 ether);
        	x011 = 1 ether;
        }

        
        if (x047[msg.sender].x022 == address(0))
        {
            x047[msg.sender].x022 = msg.sender;
            x047[msg.sender].x013 = 0;
            x047[msg.sender].x039 = 0;
        }

        
        x014.push(x001(msg.sender, x011, (x011 * (x030) / 100), false));
        x047[msg.sender].x013++;
        x044.push(x014.length -1);

        
        balance += (x011 * (100 - x018)) / 100;

        uint x023 = x044.length > 1 ? x040(x044.length) : 0;
        x001 x042 = x014[x044[x023]];

        
        if (balance > x042.x037) {

            uint x037 = x042.x037;

            x042.x015.send(x037);
            x042.x036 = true;
            x047[x042.x015].x039++;

            balance -= x037;

            if (x023 < x044.length - 1)
                x044[x023] = x044[x044.length - 1];

            x044.length--;

        }

        
        uint x020 = this.balance - balance;
        if (x020 > 0)
        {
                x035.send(x020);
        }

    }

    
    uint256 constant private x002 =  1157920892373161954235709850086879078532699846656405640394575840079131296399;
    
    function x040(uint x028) constant private returns (uint256 x041){
        uint256 x017 = x002 * 100 / x028;
        uint256 x027 = block.number - 1;
        uint256 x021 = uint256(block.blockhash(x027));

        return uint256((uint256(x021) / x017)) % x028;
    }


    
    function x008(address x033) x034 {
        x035 = x033;
    }

    function x007(uint x029) x034 {
        if (x029 < 110 || x029 > 150) throw;

        x030 = x029;
    }

    function x006(uint x032) x034 {
        if (x018 > 5)
            throw;
        x018 = x032;
    }


    
    function x031() constant returns (uint x017, string x024) {
        x017 = x030;
        x024 = 'The current x030 applied to all x013. Min 110%, x028 150%.';
    }

    function x010() constant returns (uint x019, string x024) {
        x019 = x018;
        x024 = 'The x018 percentage applied to all x013. It can change to speed x038 (x028 5%).';
    }

    function x043() constant returns (uint x009, string x024) {
        x009 = x014.length;
        x024 = 'The number of x013.';
    }

    function x046(address x045) constant returns (uint x013, uint x038, string x024)
    {
        if (x047[x045].x022 != address(0x0))
        {
            x013 = x047[x045].x013;
            x038 = x047[x045].x039;
            x024 = 'Users stats: total x013, x038 received.';
        }
    }

    function x016(uint x023) constant returns (address x045, uint x037, bool x036, string x024)
    {
        if (x023 < x014.length) {
            x045 = x014[x023].x015;
            x037 = x014[x023].x037 / 1 finney;
            x036 = x014[x023].x036;
            x024 = 'x001 x024: x045 address, expected x037 in Finneys, x037 status.';
        }
    }


}
