//-------------------------------------------------------------------------
// Index multiplexer module for selecting register indices based on state
//-------------------------------------------------------------------------

package pack_mux_mult;
  parameter int NUM_MULT = 10;
  parameter int STATE_MULT = 10;
endpackage


module MuxMult
  (
    input  logic[$clog2(10-1):0] idx_in, // current state
    output logic[$clog2(10*10-1):0] idx_out[0:10-1]  // index array output
  );

  timeunit 1ns;
  timeprecision 1ps;

  always_comb begin
    unique case (idx_in)
      default: begin idx_out[0]=0; idx_out[1]=1; idx_out[2]=2; idx_out[3]=3; idx_out[4]=4; idx_out[5]=5; idx_out[6]=6; idx_out[7]=7; idx_out[8]=8; idx_out[9]=9; end
      1: begin idx_out[0]=10; idx_out[1]=11; idx_out[2]=12; idx_out[3]=13; idx_out[4]=14; idx_out[5]=15; idx_out[6]=16; idx_out[7]=17; idx_out[8]=18; idx_out[9]=19; end
      2: begin idx_out[0]=20; idx_out[1]=21; idx_out[2]=22; idx_out[3]=23; idx_out[4]=24; idx_out[5]=25; idx_out[6]=26; idx_out[7]=27; idx_out[8]=28; idx_out[9]=29; end
      3: begin idx_out[0]=30; idx_out[1]=31; idx_out[2]=32; idx_out[3]=33; idx_out[4]=34; idx_out[5]=35; idx_out[6]=36; idx_out[7]=37; idx_out[8]=38; idx_out[9]=39; end
      4: begin idx_out[0]=40; idx_out[1]=41; idx_out[2]=42; idx_out[3]=43; idx_out[4]=44; idx_out[5]=45; idx_out[6]=46; idx_out[7]=47; idx_out[8]=48; idx_out[9]=49; end
      5: begin idx_out[0]=50; idx_out[1]=51; idx_out[2]=52; idx_out[3]=53; idx_out[4]=54; idx_out[5]=55; idx_out[6]=56; idx_out[7]=57; idx_out[8]=58; idx_out[9]=59; end
      6: begin idx_out[0]=60; idx_out[1]=61; idx_out[2]=62; idx_out[3]=63; idx_out[4]=64; idx_out[5]=65; idx_out[6]=66; idx_out[7]=67; idx_out[8]=68; idx_out[9]=69; end
      7: begin idx_out[0]=70; idx_out[1]=71; idx_out[2]=72; idx_out[3]=73; idx_out[4]=74; idx_out[5]=75; idx_out[6]=76; idx_out[7]=77; idx_out[8]=78; idx_out[9]=79; end
      8: begin idx_out[0]=80; idx_out[1]=81; idx_out[2]=82; idx_out[3]=83; idx_out[4]=84; idx_out[5]=85; idx_out[6]=86; idx_out[7]=87; idx_out[8]=88; idx_out[9]=89; end
      9: begin idx_out[0]=90; idx_out[1]=91; idx_out[2]=92; idx_out[3]=93; idx_out[4]=94; idx_out[5]=95; idx_out[6]=96; idx_out[7]=97; idx_out[8]=98; idx_out[9]=99; end
    endcase
  end

endmodule
