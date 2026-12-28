//-------------------------------------------------------------------------
// Index multiplexer module for selecting register indices based on state
//-------------------------------------------------------------------------

package pack_mux_mult;
  parameter int NUM_MULT = 28;
  parameter int STATE_MULT = 7;
endpackage


module MuxMult
  (
    input  logic[$clog2(7-1):0] idx_in, // current state
    output logic[$clog2(7*28-1):0] idx_out[0:28-1]  // index array output
  );

  timeunit 1ns;
  timeprecision 1ps;

  always_comb begin
    unique case (idx_in)
      default: begin idx_out[0]=0; idx_out[1]=1; idx_out[2]=2; idx_out[3]=3; idx_out[4]=4; idx_out[5]=5; idx_out[6]=6; idx_out[7]=7; idx_out[8]=8; idx_out[9]=9; idx_out[10]=10; idx_out[11]=11; idx_out[12]=12; idx_out[13]=13; idx_out[14]=14; idx_out[15]=15; idx_out[16]=16; idx_out[17]=17; idx_out[18]=18; idx_out[19]=19; idx_out[20]=20; idx_out[21]=21; idx_out[22]=22; idx_out[23]=23; idx_out[24]=24; idx_out[25]=25; idx_out[26]=26; idx_out[27]=27; end
      1: begin idx_out[0]=28; idx_out[1]=29; idx_out[2]=30; idx_out[3]=31; idx_out[4]=32; idx_out[5]=33; idx_out[6]=34; idx_out[7]=35; idx_out[8]=36; idx_out[9]=37; idx_out[10]=38; idx_out[11]=39; idx_out[12]=40; idx_out[13]=41; idx_out[14]=42; idx_out[15]=43; idx_out[16]=44; idx_out[17]=45; idx_out[18]=46; idx_out[19]=47; idx_out[20]=48; idx_out[21]=49; idx_out[22]=50; idx_out[23]=51; idx_out[24]=52; idx_out[25]=53; idx_out[26]=54; idx_out[27]=55; end
      2: begin idx_out[0]=56; idx_out[1]=57; idx_out[2]=58; idx_out[3]=59; idx_out[4]=60; idx_out[5]=61; idx_out[6]=62; idx_out[7]=63; idx_out[8]=64; idx_out[9]=65; idx_out[10]=66; idx_out[11]=67; idx_out[12]=68; idx_out[13]=69; idx_out[14]=70; idx_out[15]=71; idx_out[16]=72; idx_out[17]=73; idx_out[18]=74; idx_out[19]=75; idx_out[20]=76; idx_out[21]=77; idx_out[22]=78; idx_out[23]=79; idx_out[24]=80; idx_out[25]=81; idx_out[26]=82; idx_out[27]=83; end
      3: begin idx_out[0]=84; idx_out[1]=85; idx_out[2]=86; idx_out[3]=87; idx_out[4]=88; idx_out[5]=89; idx_out[6]=90; idx_out[7]=91; idx_out[8]=92; idx_out[9]=93; idx_out[10]=94; idx_out[11]=95; idx_out[12]=96; idx_out[13]=97; idx_out[14]=98; idx_out[15]=99; idx_out[16]=100; idx_out[17]=101; idx_out[18]=102; idx_out[19]=103; idx_out[20]=104; idx_out[21]=105; idx_out[22]=106; idx_out[23]=107; idx_out[24]=108; idx_out[25]=109; idx_out[26]=110; idx_out[27]=111; end
      4: begin idx_out[0]=112; idx_out[1]=113; idx_out[2]=114; idx_out[3]=115; idx_out[4]=116; idx_out[5]=117; idx_out[6]=118; idx_out[7]=119; idx_out[8]=120; idx_out[9]=121; idx_out[10]=122; idx_out[11]=123; idx_out[12]=124; idx_out[13]=125; idx_out[14]=126; idx_out[15]=127; idx_out[16]=128; idx_out[17]=129; idx_out[18]=130; idx_out[19]=131; idx_out[20]=132; idx_out[21]=133; idx_out[22]=134; idx_out[23]=135; idx_out[24]=136; idx_out[25]=137; idx_out[26]=138; idx_out[27]=139; end
      5: begin idx_out[0]=140; idx_out[1]=141; idx_out[2]=142; idx_out[3]=143; idx_out[4]=144; idx_out[5]=145; idx_out[6]=146; idx_out[7]=147; idx_out[8]=148; idx_out[9]=149; idx_out[10]=150; idx_out[11]=151; idx_out[12]=152; idx_out[13]=153; idx_out[14]=154; idx_out[15]=155; idx_out[16]=156; idx_out[17]=157; idx_out[18]=158; idx_out[19]=159; idx_out[20]=160; idx_out[21]=161; idx_out[22]=162; idx_out[23]=163; idx_out[24]=164; idx_out[25]=165; idx_out[26]=166; idx_out[27]=167; end
      6: begin idx_out[0]=168; idx_out[1]=169; idx_out[2]=170; idx_out[3]=171; idx_out[4]=172; idx_out[5]=173; idx_out[6]=174; idx_out[7]=175; idx_out[8]=176; idx_out[9]=177; idx_out[10]=178; idx_out[11]=179; idx_out[12]=180; idx_out[13]=181; idx_out[14]=182; idx_out[15]=183; idx_out[16]=184; idx_out[17]=185; idx_out[18]=186; idx_out[19]=187; idx_out[20]=188; idx_out[21]=189; idx_out[22]=190; idx_out[23]=191; idx_out[24]=192; idx_out[25]=193; idx_out[26]=194; idx_out[27]=195; end
    endcase
  end

endmodule
