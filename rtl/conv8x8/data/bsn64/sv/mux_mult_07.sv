//-------------------------------------------------------------------------
// Index multiplexer module for selecting register indices based on state
//-------------------------------------------------------------------------

package pack_mux_mult;
  parameter int NUM_MULT = 7;
  parameter int STATE_MULT = 28;
endpackage


module MuxMult
  (
    input  logic[$clog2(28-1):0] idx_in, // current state
    output logic[$clog2(28*7-1):0] idx_out[0:7-1]  // index array output
  );

  timeunit 1ns;
  timeprecision 1ps;

  always_comb begin
    unique case (idx_in)
      default: begin idx_out[0]=0; idx_out[1]=1; idx_out[2]=2; idx_out[3]=3; idx_out[4]=4; idx_out[5]=5; idx_out[6]=6; end
      1: begin idx_out[0]=7; idx_out[1]=8; idx_out[2]=9; idx_out[3]=10; idx_out[4]=11; idx_out[5]=12; idx_out[6]=13; end
      2: begin idx_out[0]=14; idx_out[1]=15; idx_out[2]=16; idx_out[3]=17; idx_out[4]=18; idx_out[5]=19; idx_out[6]=20; end
      3: begin idx_out[0]=21; idx_out[1]=22; idx_out[2]=23; idx_out[3]=24; idx_out[4]=25; idx_out[5]=26; idx_out[6]=27; end
      4: begin idx_out[0]=28; idx_out[1]=29; idx_out[2]=30; idx_out[3]=31; idx_out[4]=32; idx_out[5]=33; idx_out[6]=34; end
      5: begin idx_out[0]=35; idx_out[1]=36; idx_out[2]=37; idx_out[3]=38; idx_out[4]=39; idx_out[5]=40; idx_out[6]=41; end
      6: begin idx_out[0]=42; idx_out[1]=43; idx_out[2]=44; idx_out[3]=45; idx_out[4]=46; idx_out[5]=47; idx_out[6]=48; end
      7: begin idx_out[0]=49; idx_out[1]=50; idx_out[2]=51; idx_out[3]=52; idx_out[4]=53; idx_out[5]=54; idx_out[6]=55; end
      8: begin idx_out[0]=56; idx_out[1]=57; idx_out[2]=58; idx_out[3]=59; idx_out[4]=60; idx_out[5]=61; idx_out[6]=62; end
      9: begin idx_out[0]=63; idx_out[1]=64; idx_out[2]=65; idx_out[3]=66; idx_out[4]=67; idx_out[5]=68; idx_out[6]=69; end
      10: begin idx_out[0]=70; idx_out[1]=71; idx_out[2]=72; idx_out[3]=73; idx_out[4]=74; idx_out[5]=75; idx_out[6]=76; end
      11: begin idx_out[0]=77; idx_out[1]=78; idx_out[2]=79; idx_out[3]=80; idx_out[4]=81; idx_out[5]=82; idx_out[6]=83; end
      12: begin idx_out[0]=84; idx_out[1]=85; idx_out[2]=86; idx_out[3]=87; idx_out[4]=88; idx_out[5]=89; idx_out[6]=90; end
      13: begin idx_out[0]=91; idx_out[1]=92; idx_out[2]=93; idx_out[3]=94; idx_out[4]=95; idx_out[5]=96; idx_out[6]=97; end
      14: begin idx_out[0]=98; idx_out[1]=99; idx_out[2]=100; idx_out[3]=101; idx_out[4]=102; idx_out[5]=103; idx_out[6]=104; end
      15: begin idx_out[0]=105; idx_out[1]=106; idx_out[2]=107; idx_out[3]=108; idx_out[4]=109; idx_out[5]=110; idx_out[6]=111; end
      16: begin idx_out[0]=112; idx_out[1]=113; idx_out[2]=114; idx_out[3]=115; idx_out[4]=116; idx_out[5]=117; idx_out[6]=118; end
      17: begin idx_out[0]=119; idx_out[1]=120; idx_out[2]=121; idx_out[3]=122; idx_out[4]=123; idx_out[5]=124; idx_out[6]=125; end
      18: begin idx_out[0]=126; idx_out[1]=127; idx_out[2]=128; idx_out[3]=129; idx_out[4]=130; idx_out[5]=131; idx_out[6]=132; end
      19: begin idx_out[0]=133; idx_out[1]=134; idx_out[2]=135; idx_out[3]=136; idx_out[4]=137; idx_out[5]=138; idx_out[6]=139; end
      20: begin idx_out[0]=140; idx_out[1]=141; idx_out[2]=142; idx_out[3]=143; idx_out[4]=144; idx_out[5]=145; idx_out[6]=146; end
      21: begin idx_out[0]=147; idx_out[1]=148; idx_out[2]=149; idx_out[3]=150; idx_out[4]=151; idx_out[5]=152; idx_out[6]=153; end
      22: begin idx_out[0]=154; idx_out[1]=155; idx_out[2]=156; idx_out[3]=157; idx_out[4]=158; idx_out[5]=159; idx_out[6]=160; end
      23: begin idx_out[0]=161; idx_out[1]=162; idx_out[2]=163; idx_out[3]=164; idx_out[4]=165; idx_out[5]=166; idx_out[6]=167; end
      24: begin idx_out[0]=168; idx_out[1]=169; idx_out[2]=170; idx_out[3]=171; idx_out[4]=172; idx_out[5]=173; idx_out[6]=174; end
      25: begin idx_out[0]=175; idx_out[1]=176; idx_out[2]=177; idx_out[3]=178; idx_out[4]=179; idx_out[5]=180; idx_out[6]=181; end
      26: begin idx_out[0]=182; idx_out[1]=183; idx_out[2]=184; idx_out[3]=185; idx_out[4]=186; idx_out[5]=187; idx_out[6]=188; end
      27: begin idx_out[0]=189; idx_out[1]=190; idx_out[2]=191; idx_out[3]=192; idx_out[4]=193; idx_out[5]=194; idx_out[6]=195; end
    endcase
  end

endmodule
