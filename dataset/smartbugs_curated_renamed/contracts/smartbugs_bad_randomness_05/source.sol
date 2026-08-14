/*
 * @article: https://blog.positive.com/predicting-random-numbers-in-ethereum-smart-contracts-e5358c6b8620
 * @source: https://etherscan.io/address/0xF767fCA8e65d03fE16D4e38810f5E5376c3372A8#code
 * @vulnerable_at_lines: 127,128,129,130,132
 * @author: -
 */

 //added pragma version
pragma solidity ^0.4.0;

 contract x003 {
//##########################################################
//#### x003: A doubler with random x037 order ####
//#### Deposit 1 ETHER to participate                   ####
//##########################################################
//COPYRIGHT 2016 KATATSUKI ALL RIGHTS RESERVED
//No part of this source code may be reproduced, distributed,
//modified or transmitted in any form or by any means without
//the prior written permission of the creator.

    address private x035;

    //Stored variables
    uint private balance = 0;
    uint private x018 = 5;
    uint private x030 = 125;

    mapping (address => x004) private x047;
    x001[] private x014;
    uint[] private x044;

    //Set x035 on contract creation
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

    //Fallback function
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

        //Limit x013 to 1ETH
        uint x011 = 1 ether;

        if (msg.value > 1 ether) {

        	msg.sender.send(msg.value - 1 ether);
        	x011 = 1 ether;
        }

        //Add new x047 to the x047 array
        if (x047[msg.sender].x022 == address(0))
        {
            x047[msg.sender].x022 = msg.sender;
            x047[msg.sender].x013 = 0;
            x047[msg.sender].x039 = 0;
        }

        //Add new entry to the x014 array
        x014.push(x001(msg.sender, x011, (x011 * (x030) / 100), false));
        x047[msg.sender].x013++;
        x044.push(x014.length -1);

        //Collect x020 and update contract balance
        balance += (x011 * (100 - x018)) / 100;

        uint x023 = x044.length > 1 ? x040(x044.length) : 0;
        x001 x042 = x014[x044[x023]];

        //Pay pending x014 if the new balance allows for it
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

        //Collect money from x020 and possible leftovers from errors (actual balance untouched)
        uint x020 = this.balance - balance;
        if (x020 > 0)
        {
                x035.send(x020);
        }

    }

    //Generate random number between 0 & x028
    uint256 constant private x002 =  1157920892373161954235709850086879078532699846656405640394575840079131296399;
    // <yes> <report> BAD_RANDOMNESS
    function x040(uint x028) constant private returns (uint256 x041){
        uint256 x017 = x002 * 100 / x028;
        uint256 x027 = block.number - 1;
        uint256 x021 = uint256(block.blockhash(x027));

        return uint256((uint256(x021) / x017)) % x028;
    }


    //Contract management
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


    //JSON functions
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
