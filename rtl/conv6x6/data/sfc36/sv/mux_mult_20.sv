//-------------------------------------------------------------------------
// Index multiplexer module for selecting register indices based on state
//-------------------------------------------------------------------------

package pack_mux_mult;
  parameter int NUM_MULT = 20;
  parameter int STATE_MULT = 5;
endpackage


module MuxMult
  (
    input  logic[$clog2(5-1):0] idx_in, // current state
    output logic[$clog2(5*20-1):0] idx_out[0:20-1]  // index array output
  );

  timeunit 1ns;
  timeprecision 1ps;

  always_comb begin
    unique case (idx_in)
      default: begin idx_out[0]=0; idx_out[1]=1; idx_out[2]=2; idx_out[3]=3; idx_out[4]=4; idx_out[5]=5; idx_out[6]=6; idx_out[7]=7; idx_out[8]=8; idx_out[9]=9; idx_out[10]=10; idx_out[11]=11; idx_out[12]=12; idx_out[13]=13; idx_out[14]=14; idx_out[15]=15; idx_out[16]=16; idx_out[17]=17; idx_out[18]=18; idx_out[19]=19; end
      1: begin idx_out[0]=20; idx_out[1]=21; idx_out[2]=22; idx_out[3]=23; idx_out[4]=24; idx_out[5]=25; idx_out[6]=26; idx_out[7]=27; idx_out[8]=28; idx_out[9]=29; idx_out[10]=30; idx_out[11]=31; idx_out[12]=32; idx_out[13]=33; idx_out[14]=34; idx_out[15]=35; idx_out[16]=36; idx_out[17]=37; idx_out[18]=38; idx_out[19]=39; end
      2: begin idx_out[0]=40; idx_out[1]=41; idx_out[2]=42; idx_out[3]=43; idx_out[4]=44; idx_out[5]=45; idx_out[6]=46; idx_out[7]=47; idx_out[8]=48; idx_out[9]=49; idx_out[10]=50; idx_out[11]=51; idx_out[12]=52; idx_out[13]=53; idx_out[14]=54; idx_out[15]=55; idx_out[16]=56; idx_out[17]=57; idx_out[18]=58; idx_out[19]=59; end
      3: begin idx_out[0]=60; idx_out[1]=61; idx_out[2]=62; idx_out[3]=63; idx_out[4]=64; idx_out[5]=65; idx_out[6]=66; idx_out[7]=67; idx_out[8]=68; idx_out[9]=69; idx_out[10]=70; idx_out[11]=71; idx_out[12]=72; idx_out[13]=73; idx_out[14]=74; idx_out[15]=75; idx_out[16]=76; idx_out[17]=77; idx_out[18]=78; idx_out[19]=79; end
      4: begin idx_out[0]=80; idx_out[1]=81; idx_out[2]=82; idx_out[3]=83; idx_out[4]=84; idx_out[5]=85; idx_out[6]=86; idx_out[7]=87; idx_out[8]=88; idx_out[9]=89; idx_out[10]=90; idx_out[11]=91; idx_out[12]=92; idx_out[13]=93; idx_out[14]=94; idx_out[15]=95; idx_out[16]=96; idx_out[17]=97; idx_out[18]=98; idx_out[19]=99; end
    endcase
  end

endmodule
