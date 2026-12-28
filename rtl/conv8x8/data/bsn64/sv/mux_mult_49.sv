//-------------------------------------------------------------------------
// Index multiplexer module for selecting register indices based on state
//-------------------------------------------------------------------------

package pack_mux_mult;
  parameter int NUM_MULT = 49;
  parameter int STATE_MULT = 4;
endpackage


module MuxMult
  (
    input  logic[$clog2(4-1):0] idx_in, // current state
    output logic[$clog2(4*49-1):0] idx_out[0:49-1]  // index array output
  );

  timeunit 1ns;
  timeprecision 1ps;

  always_comb begin
    unique case (idx_in)
      default: begin idx_out[0]=0; idx_out[1]=1; idx_out[2]=2; idx_out[3]=3; idx_out[4]=4; idx_out[5]=5; idx_out[6]=6; idx_out[7]=7; idx_out[8]=8; idx_out[9]=9; idx_out[10]=10; idx_out[11]=11; idx_out[12]=12; idx_out[13]=13; idx_out[14]=14; idx_out[15]=15; idx_out[16]=16; idx_out[17]=17; idx_out[18]=18; idx_out[19]=19; idx_out[20]=20; idx_out[21]=21; idx_out[22]=22; idx_out[23]=23; idx_out[24]=24; idx_out[25]=25; idx_out[26]=26; idx_out[27]=27; idx_out[28]=28; idx_out[29]=29; idx_out[30]=30; idx_out[31]=31; idx_out[32]=32; idx_out[33]=33; idx_out[34]=34; idx_out[35]=35; idx_out[36]=36; idx_out[37]=37; idx_out[38]=38; idx_out[39]=39; idx_out[40]=40; idx_out[41]=41; idx_out[42]=42; idx_out[43]=43; idx_out[44]=44; idx_out[45]=45; idx_out[46]=46; idx_out[47]=47; idx_out[48]=48; end
      1: begin idx_out[0]=49; idx_out[1]=50; idx_out[2]=51; idx_out[3]=52; idx_out[4]=53; idx_out[5]=54; idx_out[6]=55; idx_out[7]=56; idx_out[8]=57; idx_out[9]=58; idx_out[10]=59; idx_out[11]=60; idx_out[12]=61; idx_out[13]=62; idx_out[14]=63; idx_out[15]=64; idx_out[16]=65; idx_out[17]=66; idx_out[18]=67; idx_out[19]=68; idx_out[20]=69; idx_out[21]=70; idx_out[22]=71; idx_out[23]=72; idx_out[24]=73; idx_out[25]=74; idx_out[26]=75; idx_out[27]=76; idx_out[28]=77; idx_out[29]=78; idx_out[30]=79; idx_out[31]=80; idx_out[32]=81; idx_out[33]=82; idx_out[34]=83; idx_out[35]=84; idx_out[36]=85; idx_out[37]=86; idx_out[38]=87; idx_out[39]=88; idx_out[40]=89; idx_out[41]=90; idx_out[42]=91; idx_out[43]=92; idx_out[44]=93; idx_out[45]=94; idx_out[46]=95; idx_out[47]=96; idx_out[48]=97; end
      2: begin idx_out[0]=98; idx_out[1]=99; idx_out[2]=100; idx_out[3]=101; idx_out[4]=102; idx_out[5]=103; idx_out[6]=104; idx_out[7]=105; idx_out[8]=106; idx_out[9]=107; idx_out[10]=108; idx_out[11]=109; idx_out[12]=110; idx_out[13]=111; idx_out[14]=112; idx_out[15]=113; idx_out[16]=114; idx_out[17]=115; idx_out[18]=116; idx_out[19]=117; idx_out[20]=118; idx_out[21]=119; idx_out[22]=120; idx_out[23]=121; idx_out[24]=122; idx_out[25]=123; idx_out[26]=124; idx_out[27]=125; idx_out[28]=126; idx_out[29]=127; idx_out[30]=128; idx_out[31]=129; idx_out[32]=130; idx_out[33]=131; idx_out[34]=132; idx_out[35]=133; idx_out[36]=134; idx_out[37]=135; idx_out[38]=136; idx_out[39]=137; idx_out[40]=138; idx_out[41]=139; idx_out[42]=140; idx_out[43]=141; idx_out[44]=142; idx_out[45]=143; idx_out[46]=144; idx_out[47]=145; idx_out[48]=146; end
      3: begin idx_out[0]=147; idx_out[1]=148; idx_out[2]=149; idx_out[3]=150; idx_out[4]=151; idx_out[5]=152; idx_out[6]=153; idx_out[7]=154; idx_out[8]=155; idx_out[9]=156; idx_out[10]=157; idx_out[11]=158; idx_out[12]=159; idx_out[13]=160; idx_out[14]=161; idx_out[15]=162; idx_out[16]=163; idx_out[17]=164; idx_out[18]=165; idx_out[19]=166; idx_out[20]=167; idx_out[21]=168; idx_out[22]=169; idx_out[23]=170; idx_out[24]=171; idx_out[25]=172; idx_out[26]=173; idx_out[27]=174; idx_out[28]=175; idx_out[29]=176; idx_out[30]=177; idx_out[31]=178; idx_out[32]=179; idx_out[33]=180; idx_out[34]=181; idx_out[35]=182; idx_out[36]=183; idx_out[37]=184; idx_out[38]=185; idx_out[39]=186; idx_out[40]=187; idx_out[41]=188; idx_out[42]=189; idx_out[43]=190; idx_out[44]=191; idx_out[45]=192; idx_out[46]=193; idx_out[47]=194; idx_out[48]=195; end
    endcase
  end

endmodule
