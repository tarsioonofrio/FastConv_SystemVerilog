//-------------------------------------------------------------------------
// Index multiplexer module for selecting register indices based on state
//-------------------------------------------------------------------------

package pack_mux_mult;
  parameter int NUM_MULT = 50;
  parameter int STATE_MULT = 2;
endpackage


module MuxMult
  (
    input  logic[$clog2(2-1):0] idx_in, // current state
    output logic[$clog2(2*50-1):0] idx_out[0:50-1]  // index array output
  );

  timeunit 1ns;
  timeprecision 1ps;

  always_comb begin
    unique case (idx_in)
      default: begin idx_out[0]=0; idx_out[1]=1; idx_out[2]=2; idx_out[3]=3; idx_out[4]=4; idx_out[5]=5; idx_out[6]=6; idx_out[7]=7; idx_out[8]=8; idx_out[9]=9; idx_out[10]=10; idx_out[11]=11; idx_out[12]=12; idx_out[13]=13; idx_out[14]=14; idx_out[15]=15; idx_out[16]=16; idx_out[17]=17; idx_out[18]=18; idx_out[19]=19; idx_out[20]=20; idx_out[21]=21; idx_out[22]=22; idx_out[23]=23; idx_out[24]=24; idx_out[25]=25; idx_out[26]=26; idx_out[27]=27; idx_out[28]=28; idx_out[29]=29; idx_out[30]=30; idx_out[31]=31; idx_out[32]=32; idx_out[33]=33; idx_out[34]=34; idx_out[35]=35; idx_out[36]=36; idx_out[37]=37; idx_out[38]=38; idx_out[39]=39; idx_out[40]=40; idx_out[41]=41; idx_out[42]=42; idx_out[43]=43; idx_out[44]=44; idx_out[45]=45; idx_out[46]=46; idx_out[47]=47; idx_out[48]=48; idx_out[49]=49; end
      1: begin idx_out[0]=50; idx_out[1]=51; idx_out[2]=52; idx_out[3]=53; idx_out[4]=54; idx_out[5]=55; idx_out[6]=56; idx_out[7]=57; idx_out[8]=58; idx_out[9]=59; idx_out[10]=60; idx_out[11]=61; idx_out[12]=62; idx_out[13]=63; idx_out[14]=64; idx_out[15]=65; idx_out[16]=66; idx_out[17]=67; idx_out[18]=68; idx_out[19]=69; idx_out[20]=70; idx_out[21]=71; idx_out[22]=72; idx_out[23]=73; idx_out[24]=74; idx_out[25]=75; idx_out[26]=76; idx_out[27]=77; idx_out[28]=78; idx_out[29]=79; idx_out[30]=80; idx_out[31]=81; idx_out[32]=82; idx_out[33]=83; idx_out[34]=84; idx_out[35]=85; idx_out[36]=86; idx_out[37]=87; idx_out[38]=88; idx_out[39]=89; idx_out[40]=90; idx_out[41]=91; idx_out[42]=92; idx_out[43]=93; idx_out[44]=94; idx_out[45]=95; idx_out[46]=96; idx_out[47]=97; idx_out[48]=98; idx_out[49]=99; end
    endcase
  end

endmodule
