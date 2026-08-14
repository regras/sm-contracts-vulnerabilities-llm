






pragma solidity ^0.4.0;

 contract x001 {

     uint constant public x005 = 6800;
     

     uint constant public x033 = 100000000000000000;
     

     uint constant public x004 = 5000000000000000000;

     function x014() constant returns(uint){ return x005; }
     function x023() constant returns(uint){ return x033; }
     

     struct x002 {
         address[] x008;
         uint x026;
         uint x034;
         mapping(uint=>bool) x025;
         mapping(address=>uint) x035;
     }
     mapping(uint => x002) x028;
     

     function x020() constant returns (uint){
         

         return block.number/x005;
     }

     function x018(uint x027,uint x030) constant returns (bool){
         

         return x028[x027].x025[x030];
     }


     function x010(uint x027, uint x030) constant returns(address){
         

         var x013 = x016(x027,x030);

         if(x013>block.number)
             return;
         

         var x012 = x017(x013);
         var x037 = x012%x028[x027].x034;
         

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
         

         var x036 = x010(x027,x030);
         var x029 = x021(x027);

         
         x036.send(x029);

         x028[x027].x025[x030] = true;
         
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
         

         var x027 = x020();
         var value = msg.value-(msg.value%x033);

         if(value==0) return;

         if(value<msg.value){
             
             msg.sender.send(msg.value-value);
         }
         

         var x034 = value/x033;
         x028[x027].x034+=x034;

         if(x028[x027].x035[msg.sender]==0){
             var x009 = x028[x027].x008.length++;
             x028[x027].x008[x009] = msg.sender;
         }

         x028[x027].x035[msg.sender]+=x034;
         x028[x027].x034+=x034;
         

         x028[x027].x026+=value;
         

     }

 }
