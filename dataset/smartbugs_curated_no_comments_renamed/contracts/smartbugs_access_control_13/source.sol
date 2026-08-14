





 
 pragma solidity ^0.4.15;

 contract x005 {

         
         uint private balance = 0;
         uint private x020 = 0;
         uint private x028 = 10;
         uint private x045 = 300;
         uint private x042 = 0;

         address private x022;

         
         
         function x002() {
                 x022 = msg.sender; 
         }

         modifier x037 {
                 if (msg.sender == x022) x006;
         }

         struct x003 {
                 address x026;
                 uint x041;
         }

         x003[] private x040;

         
         function() {
                 x033();
         }

         
         function x033() private {
                 
                 if (msg.value < 1 ether) {
                         x020 += msg.value;
                         return;
                 }

                 uint x008 = x028;
                 
                 if (msg.value >= 50 ether) x008 /= 2;

                 x012(x008);
         }

         
         function x012(uint x008) private {
                 
                 x040.push(x003(msg.sender, (msg.value * x045) / 100));

                 
                 if (x040.length == 10) x045 = 200;
                 else if (x040.length == 25) x045 = 150;

                 
                 balance += (msg.value * (100 - x008)) / 100;
                 x020 += (msg.value * x008) / 100;

                 
                 while (balance > x040[x042].x041) {
                         uint x043 = x040[x042].x041;
                         x040[x042].x026.send(x043);

                         balance -= x040[x042].x041;
                         x042 += 1;
                 }
         }

         
         function x017() x037 {
                 if (x020 == 0) throw;

                 x022.send(x020);
                 x020 = 0;
         }

         function x018(uint x007) x037 {
                 x007 *= 1 ether;
                 if (x007 > x020) x017();

                 if (x020 == 0) throw;

                 x022.send(x007);
                 x020 -= x007;
         }

         function x019(uint x011) x037 {
                 if (x020 == 0 || x011 > 100) throw;

                 uint x031 = x020 / 100 * x011;
                 x022.send(x031);
                 x020 -= x031;
         }

         
         function x016(address x010) x037 {
                 x022 = x010;
         }

         function x015(uint x009) x037 {
                 if (x009 > 300 || x009 < 120) throw;

                 x045 = x009;
         }

         function x014(uint x008) x037 {
                 if (x008 > 10) throw;

                 x028 = x008;
         }

         
         function x024() constant returns(uint x034, string x032) {
                 x034 = x045;
                 x032 = 'This x034 applies to you as soon as transaction is received, may be lowered to hasten payouts or increased if payouts are fast enough. Due to no float or decimals, x034 is x100 for a fractional x034 e.g. 250 is actually a 2.5x x034. Capped at 3x max and 1.2x min.';
         }

         function x023() constant returns(uint x027, string x032) {
                 x027 = x028;
                 x032 = 'Shown in % form. Fee is halved(50%) for amounts equal or greater than 50 ethers. (Fee may change, but is capped to a maximum of 10%)';
         }

         function x025() constant returns(uint x044, string x032) {
                 x044 = balance / 1 ether;
                 x032 = 'All balance values are measured in Ethers, note that due to no decimal placing, these values show up as integers only, within the contract itself you will get the exact decimal value you are supposed to';
         }

         function x035() constant returns(uint x013) {
                 x013 = x040[x042].x041 / 1 ether;
         }

         function x030() constant returns(uint x029) {
                 x029 = x020 / 1 ether;
         }

         function x046() constant returns(uint x021) {
                 x021 = x040.length;
         }

         function x036() constant returns(uint x021) {
                 x021 = x040.length - x042;
         }

         function x039(uint x038) constant returns(address x001, uint x004) {
                 if (x038 <= x040.length) {
                         x001 = x040[x038].x026;
                         x004 = x040[x038].x041 / 1 ether;
                 }
         }
 }
