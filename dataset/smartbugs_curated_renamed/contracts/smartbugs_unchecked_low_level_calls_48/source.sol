/*
 * @source: https://github.com/etherpot/contract/blob/master/app/contracts/lotto.sol
 * @author: -
 * @vulnerable_at_lines: 109,141
 */

//added pragma version
pragma solidity ^0.4.0;

 contract x001 {

     uint constant public x005 = 6800;
     // there are an infinite number of x028 (just like a real lottery that takes place every week). `x005` decides how many blocks each round will last. 6800 is around a day.

     uint constant public x033 = 100000000000000000;
     // the cost of each ticket is .1 ether.

     uint constant public x004 = 5000000000000000000;

     function x014() constant returns(uint){ return x005; }
     function x023() constant returns(uint){ return x033; }
     //accessors for constants

     struct x002 {
         address[] x008;
         uint x026;
         uint x034;
         mapping(uint=>bool) x025;
         mapping(address=>uint) x035;
     }
     mapping(uint => x002) x028;
     //the contract maintains a mapping of x028. Each round maintains a list of tickets, the total amount of the x026, and whether or not the round was "cashed". "Cashing" is the act of paying out the x026 to the x036.

     function x020() constant returns (uint){
         //The round index tells us which round we're on. For example if we're on block 24, we're on round 2. Division in Solidity automatically x028 down, so we don't need to worry about decimals.

         return block.number/x005;
     }

     function x018(uint x027,uint x030) constant returns (bool){
         //Determine if a given.

         return x028[x027].x025[x030];
     }


     function x010(uint x027, uint x030) constant returns(address){
         //note this function only calculates the winners. It does not do any state changes and therefore does not include various validitiy checks

         var x013 = x016(x027,x030);

         if(x013>block.number)
             return;
         //We can't decided the x036 if the round isn't over yet

         var x012 = x017(x013);
         var x037 = x012%x028[x027].x034;
         //We perform a modulus of the blockhash to determine the x036

         var x032 = uint256(0);

         for(var x007 = 0; x007<x028[x027].x008.length; x007++){
             var x006 = x028[x027].x008[x007];
             x032+=x028[x027].x035[x006];

             if(x032>x037){
                 return x006;
             }
         }
     }

     function x016(uint x027,uint x030) constant returns (uint){
         return ((x027+1)*x005)+x030;
     }

     function x022(uint x027) constant returns(uint){
         var x031 = x028[x027].x026/x004;

         if(x028[x027].x026%x004>0)
             x031++;

         return x031;
     }

     function x021(uint x027) constant returns(uint){
         return x028[x027].x026/x022(x027);
     }

     function x011(uint x027, uint x030){

         var x031 = x022(x027);

         if(x030>=x031)
             return;

         var x013 = x016(x027,x030);

         if(x013>block.number)
             return;

         if(x028[x027].x025[x030])
             return;
         //Subpots can only be cashed once. This is to prevent double payouts

         var x036 = x010(x027,x030);
         var x029 = x021(x027);

         // <yes> <report> UNCHECKED_LL_CALLS
         x036.send(x029);

         x028[x027].x025[x030] = true;
         //Mark the round as cashed
     }

     function x017(uint x003) constant returns(uint){
         return uint(block.blockhash(x003));
     }

     function x015(uint x027,address x006) constant returns (address[]){
         return x028[x027].x008;
     }

     function x024(uint x027,address x006) constant returns (uint){
         return x028[x027].x035[x006];
     }

     function x019(uint x027) constant returns(uint){
         return x028[x027].x026;
     }

     function() {
         //this is the function that gets called when people send money to the contract.

         var x027 = x020();
         var value = msg.value-(msg.value%x033);

         if(value==0) return;

         if(value<msg.value){
             // <yes> <report> UNCHECKED_LL_CALLS
             msg.sender.send(msg.value-value);
         }
         //no partial tickets, send a partial refund

         var x034 = value/x033;
         x028[x027].x034+=x034;

         if(x028[x027].x035[msg.sender]==0){
             var x009 = x028[x027].x008.length++;
             x028[x027].x008[x009] = msg.sender;
         }

         x028[x027].x035[msg.sender]+=x034;
         x028[x027].x034+=x034;
         //keep track of the total tickets

         x028[x027].x026+=value;
         //keep track of the total x026

     }

 }
