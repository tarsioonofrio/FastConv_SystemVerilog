//-------------------------------------------------------------------------
// Index multiplexer module for selecting register indices based on state
//-------------------------------------------------------------------------

package pack_mux_mult;
  parameter int NUM_MULT = 2;
  parameter int STATE_MULT = 98;
endpackage


module MuxMult
  (
    input  logic[$clog2(98-1):0] idx_in, // current state
    output logic[$clog2(98*2-1):0] idx_out[0:2-1]  // index array output
  );

  timeunit 1ns;
  timeprecision 1ps;

  always_comb begin
    unique case (idx_in)
      default: begin idx_out[0]=0; idx_out[1]=1; end
      1: begin idx_out[0]=2; idx_out[1]=3; end
      2: begin idx_out[0]=4; idx_out[1]=5; end
      3: begin idx_out[0]=6; idx_out[1]=7; end
      4: begin idx_out[0]=8; idx_out[1]=9; end
      5: begin idx_out[0]=10; idx_out[1]=11; end
      6: begin idx_out[0]=12; idx_out[1]=13; end
      7: begin idx_out[0]=14; idx_out[1]=15; end
      8: begin idx_out[0]=16; idx_out[1]=17; end
      9: begin idx_out[0]=18; idx_out[1]=19; end
      10: begin idx_out[0]=20; idx_out[1]=21; end
      11: begin idx_out[0]=22; idx_out[1]=23; end
      12: begin idx_out[0]=24; idx_out[1]=25; end
      13: begin idx_out[0]=26; idx_out[1]=27; end
      14: begin idx_out[0]=28; idx_out[1]=29; end
      15: begin idx_out[0]=30; idx_out[1]=31; end
      16: begin idx_out[0]=32; idx_out[1]=33; end
      17: begin idx_out[0]=34; idx_out[1]=35; end
      18: begin idx_out[0]=36; idx_out[1]=37; end
      19: begin idx_out[0]=38; idx_out[1]=39; end
      20: begin idx_out[0]=40; idx_out[1]=41; end
      21: begin idx_out[0]=42; idx_out[1]=43; end
      22: begin idx_out[0]=44; idx_out[1]=45; end
      23: begin idx_out[0]=46; idx_out[1]=47; end
      24: begin idx_out[0]=48; idx_out[1]=49; end
      25: begin idx_out[0]=50; idx_out[1]=51; end
      26: begin idx_out[0]=52; idx_out[1]=53; end
      27: begin idx_out[0]=54; idx_out[1]=55; end
      28: begin idx_out[0]=56; idx_out[1]=57; end
      29: begin idx_out[0]=58; idx_out[1]=59; end
      30: begin idx_out[0]=60; idx_out[1]=61; end
      31: begin idx_out[0]=62; idx_out[1]=63; end
      32: begin idx_out[0]=64; idx_out[1]=65; end
      33: begin idx_out[0]=66; idx_out[1]=67; end
      34: begin idx_out[0]=68; idx_out[1]=69; end
      35: begin idx_out[0]=70; idx_out[1]=71; end
      36: begin idx_out[0]=72; idx_out[1]=73; end
      37: begin idx_out[0]=74; idx_out[1]=75; end
      38: begin idx_out[0]=76; idx_out[1]=77; end
      39: begin idx_out[0]=78; idx_out[1]=79; end
      40: begin idx_out[0]=80; idx_out[1]=81; end
      41: begin idx_out[0]=82; idx_out[1]=83; end
      42: begin idx_out[0]=84; idx_out[1]=85; end
      43: begin idx_out[0]=86; idx_out[1]=87; end
      44: begin idx_out[0]=88; idx_out[1]=89; end
      45: begin idx_out[0]=90; idx_out[1]=91; end
      46: begin idx_out[0]=92; idx_out[1]=93; end
      47: begin idx_out[0]=94; idx_out[1]=95; end
      48: begin idx_out[0]=96; idx_out[1]=97; end
      49: begin idx_out[0]=98; idx_out[1]=99; end
      50: begin idx_out[0]=100; idx_out[1]=101; end
      51: begin idx_out[0]=102; idx_out[1]=103; end
      52: begin idx_out[0]=104; idx_out[1]=105; end
      53: begin idx_out[0]=106; idx_out[1]=107; end
      54: begin idx_out[0]=108; idx_out[1]=109; end
      55: begin idx_out[0]=110; idx_out[1]=111; end
      56: begin idx_out[0]=112; idx_out[1]=113; end
      57: begin idx_out[0]=114; idx_out[1]=115; end
      58: begin idx_out[0]=116; idx_out[1]=117; end
      59: begin idx_out[0]=118; idx_out[1]=119; end
      60: begin idx_out[0]=120; idx_out[1]=121; end
      61: begin idx_out[0]=122; idx_out[1]=123; end
      62: begin idx_out[0]=124; idx_out[1]=125; end
      63: begin idx_out[0]=126; idx_out[1]=127; end
      64: begin idx_out[0]=128; idx_out[1]=129; end
      65: begin idx_out[0]=130; idx_out[1]=131; end
      66: begin idx_out[0]=132; idx_out[1]=133; end
      67: begin idx_out[0]=134; idx_out[1]=135; end
      68: begin idx_out[0]=136; idx_out[1]=137; end
      69: begin idx_out[0]=138; idx_out[1]=139; end
      70: begin idx_out[0]=140; idx_out[1]=141; end
      71: begin idx_out[0]=142; idx_out[1]=143; end
      72: begin idx_out[0]=144; idx_out[1]=145; end
      73: begin idx_out[0]=146; idx_out[1]=147; end
      74: begin idx_out[0]=148; idx_out[1]=149; end
      75: begin idx_out[0]=150; idx_out[1]=151; end
      76: begin idx_out[0]=152; idx_out[1]=153; end
      77: begin idx_out[0]=154; idx_out[1]=155; end
      78: begin idx_out[0]=156; idx_out[1]=157; end
      79: begin idx_out[0]=158; idx_out[1]=159; end
      80: begin idx_out[0]=160; idx_out[1]=161; end
      81: begin idx_out[0]=162; idx_out[1]=163; end
      82: begin idx_out[0]=164; idx_out[1]=165; end
      83: begin idx_out[0]=166; idx_out[1]=167; end
      84: begin idx_out[0]=168; idx_out[1]=169; end
      85: begin idx_out[0]=170; idx_out[1]=171; end
      86: begin idx_out[0]=172; idx_out[1]=173; end
      87: begin idx_out[0]=174; idx_out[1]=175; end
      88: begin idx_out[0]=176; idx_out[1]=177; end
      89: begin idx_out[0]=178; idx_out[1]=179; end
      90: begin idx_out[0]=180; idx_out[1]=181; end
      91: begin idx_out[0]=182; idx_out[1]=183; end
      92: begin idx_out[0]=184; idx_out[1]=185; end
      93: begin idx_out[0]=186; idx_out[1]=187; end
      94: begin idx_out[0]=188; idx_out[1]=189; end
      95: begin idx_out[0]=190; idx_out[1]=191; end
      96: begin idx_out[0]=192; idx_out[1]=193; end
      97: begin idx_out[0]=194; idx_out[1]=195; end
    endcase
  end

endmodule
