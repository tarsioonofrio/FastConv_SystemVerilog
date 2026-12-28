//-------------------------------------------------------------------------
// Index multiplexer module for selecting register indices based on state
//-------------------------------------------------------------------------

package pack_mux_mult;
  parameter int NUM_MULT = 11;
  parameter int STATE_MULT = 11;
endpackage


module MuxMult
  (
    input  logic[$clog2(11-1):0] idx_in, // current state
    output logic[$clog2(11*11-1):0] idx_out[0:11-1]  // index array output
  );

  timeunit 1ns;
  timeprecision 1ps;

  always_comb begin
    unique case (idx_in)
      default: begin idx_out[0]=0; idx_out[1]=1; idx_out[2]=2; idx_out[3]=3; idx_out[4]=4; idx_out[5]=5; idx_out[6]=6; idx_out[7]=7; idx_out[8]=8; idx_out[9]=9; idx_out[10]=10; end
      1: begin idx_out[0]=11; idx_out[1]=12; idx_out[2]=13; idx_out[3]=14; idx_out[4]=15; idx_out[5]=16; idx_out[6]=17; idx_out[7]=18; idx_out[8]=19; idx_out[9]=20; idx_out[10]=21; end
      2: begin idx_out[0]=22; idx_out[1]=23; idx_out[2]=24; idx_out[3]=25; idx_out[4]=26; idx_out[5]=27; idx_out[6]=28; idx_out[7]=29; idx_out[8]=30; idx_out[9]=31; idx_out[10]=32; end
      3: begin idx_out[0]=33; idx_out[1]=34; idx_out[2]=35; idx_out[3]=36; idx_out[4]=37; idx_out[5]=38; idx_out[6]=39; idx_out[7]=40; idx_out[8]=41; idx_out[9]=42; idx_out[10]=43; end
      4: begin idx_out[0]=44; idx_out[1]=45; idx_out[2]=46; idx_out[3]=47; idx_out[4]=48; idx_out[5]=49; idx_out[6]=50; idx_out[7]=51; idx_out[8]=52; idx_out[9]=53; idx_out[10]=54; end
      5: begin idx_out[0]=55; idx_out[1]=56; idx_out[2]=57; idx_out[3]=58; idx_out[4]=59; idx_out[5]=60; idx_out[6]=61; idx_out[7]=62; idx_out[8]=63; idx_out[9]=64; idx_out[10]=65; end
      6: begin idx_out[0]=66; idx_out[1]=67; idx_out[2]=68; idx_out[3]=69; idx_out[4]=70; idx_out[5]=71; idx_out[6]=72; idx_out[7]=73; idx_out[8]=74; idx_out[9]=75; idx_out[10]=76; end
      7: begin idx_out[0]=77; idx_out[1]=78; idx_out[2]=79; idx_out[3]=80; idx_out[4]=81; idx_out[5]=82; idx_out[6]=83; idx_out[7]=84; idx_out[8]=85; idx_out[9]=86; idx_out[10]=87; end
      8: begin idx_out[0]=88; idx_out[1]=89; idx_out[2]=90; idx_out[3]=91; idx_out[4]=92; idx_out[5]=93; idx_out[6]=94; idx_out[7]=95; idx_out[8]=96; idx_out[9]=97; idx_out[10]=98; end
      9: begin idx_out[0]=99; idx_out[1]=100; idx_out[2]=101; idx_out[3]=102; idx_out[4]=103; idx_out[5]=104; idx_out[6]=105; idx_out[7]=106; idx_out[8]=107; idx_out[9]=108; idx_out[10]=109; end
      10: begin idx_out[0]=110; idx_out[1]=111; idx_out[2]=112; idx_out[3]=113; idx_out[4]=114; idx_out[5]=115; idx_out[6]=116; idx_out[7]=117; idx_out[8]=118; idx_out[9]=119; idx_out[10]=120; end
    endcase
  end

endmodule
