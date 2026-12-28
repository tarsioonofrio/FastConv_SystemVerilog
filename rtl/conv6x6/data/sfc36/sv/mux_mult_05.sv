//-------------------------------------------------------------------------
// Index multiplexer module for selecting register indices based on state
//-------------------------------------------------------------------------

package pack_mux_mult;
  parameter int NUM_MULT = 5;
  parameter int STATE_MULT = 20;
endpackage


module MuxMult
  (
    input  logic[$clog2(20-1):0] idx_in, // current state
    output logic[$clog2(20*5-1):0] idx_out[0:5-1]  // index array output
  );

  timeunit 1ns;
  timeprecision 1ps;

  always_comb begin
    unique case (idx_in)
      default: begin idx_out[0]=0; idx_out[1]=1; idx_out[2]=2; idx_out[3]=3; idx_out[4]=4; end
      1: begin idx_out[0]=5; idx_out[1]=6; idx_out[2]=7; idx_out[3]=8; idx_out[4]=9; end
      2: begin idx_out[0]=10; idx_out[1]=11; idx_out[2]=12; idx_out[3]=13; idx_out[4]=14; end
      3: begin idx_out[0]=15; idx_out[1]=16; idx_out[2]=17; idx_out[3]=18; idx_out[4]=19; end
      4: begin idx_out[0]=20; idx_out[1]=21; idx_out[2]=22; idx_out[3]=23; idx_out[4]=24; end
      5: begin idx_out[0]=25; idx_out[1]=26; idx_out[2]=27; idx_out[3]=28; idx_out[4]=29; end
      6: begin idx_out[0]=30; idx_out[1]=31; idx_out[2]=32; idx_out[3]=33; idx_out[4]=34; end
      7: begin idx_out[0]=35; idx_out[1]=36; idx_out[2]=37; idx_out[3]=38; idx_out[4]=39; end
      8: begin idx_out[0]=40; idx_out[1]=41; idx_out[2]=42; idx_out[3]=43; idx_out[4]=44; end
      9: begin idx_out[0]=45; idx_out[1]=46; idx_out[2]=47; idx_out[3]=48; idx_out[4]=49; end
      10: begin idx_out[0]=50; idx_out[1]=51; idx_out[2]=52; idx_out[3]=53; idx_out[4]=54; end
      11: begin idx_out[0]=55; idx_out[1]=56; idx_out[2]=57; idx_out[3]=58; idx_out[4]=59; end
      12: begin idx_out[0]=60; idx_out[1]=61; idx_out[2]=62; idx_out[3]=63; idx_out[4]=64; end
      13: begin idx_out[0]=65; idx_out[1]=66; idx_out[2]=67; idx_out[3]=68; idx_out[4]=69; end
      14: begin idx_out[0]=70; idx_out[1]=71; idx_out[2]=72; idx_out[3]=73; idx_out[4]=74; end
      15: begin idx_out[0]=75; idx_out[1]=76; idx_out[2]=77; idx_out[3]=78; idx_out[4]=79; end
      16: begin idx_out[0]=80; idx_out[1]=81; idx_out[2]=82; idx_out[3]=83; idx_out[4]=84; end
      17: begin idx_out[0]=85; idx_out[1]=86; idx_out[2]=87; idx_out[3]=88; idx_out[4]=89; end
      18: begin idx_out[0]=90; idx_out[1]=91; idx_out[2]=92; idx_out[3]=93; idx_out[4]=94; end
      19: begin idx_out[0]=95; idx_out[1]=96; idx_out[2]=97; idx_out[3]=98; idx_out[4]=99; end
    endcase
  end

endmodule
