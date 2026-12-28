module Transform #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 6,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 11
  ) (
    input  logic [NBITS-1:0] pin [CONV_INPUT_SIZE*CONV_INPUT_SIZE-1:0],
    output logic [NBITS-1:0] pout [HADAMARD_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  logic [NBITS-1:0] partial [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0];

  // Instance of matrix multiplier "C"
  MatrixC0 #(
    .NBITS(NBITS),
    .CONV_INPUT_SIZE(CONV_INPUT_SIZE),
    .HADAMARD_SIZE(HADAMARD_SIZE)
  ) matrix_c0(
    .P(pin),
    .soma(partial)
  );
  MatrixC1 #(
    .NBITS(NBITS),
    .CONV_INPUT_SIZE(CONV_INPUT_SIZE),
    .HADAMARD_SIZE(HADAMARD_SIZE)
  ) matrix_c1(
    .P(partial),
    .soma(pout)
  );
endmodule

module Inverse #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 6,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 11
  ) (
    input  logic [NBITS-1:0] pin [HADAMARD_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] pout [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0]
 );
  timeunit 1ns;
  timeprecision 1ps;

  logic [NBITS-1:0] partial [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0];

  MatrixA1 #(
    .NBITS(NBITS),
    .CONV_INPUT_SIZE(CONV_INPUT_SIZE),
    .HADAMARD_SIZE(HADAMARD_SIZE)
  ) matrix_a1 (
    .P(pin),
    .soma(partial)
  );
  MatrixA0 #(
    .NBITS(NBITS),
    .CONV_OUTPUT_SIZE(CONV_OUTPUT_SIZE),
    .CONV_INPUT_SIZE(CONV_INPUT_SIZE),
    .HADAMARD_SIZE(HADAMARD_SIZE)
  ) matrix_a0 (
    .P(partial),
    .soma(pout)
  );
endmodule

module MatrixC0 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 11
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*CONV_INPUT_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35, sp36, sp37, sp38, sp39, sp40, sp41, sp42, sp43, sp44, sp45, sp46, sp47, sp48, sp49, sp50, sp51, sp52, sp53, sp54, sp55, sp56, sp57, sp58, sp59, sp60, sp61, sp62, sp63, sp64, sp65, sp66, sp67, sp68, sp69, sp70, sp71, sp72, sp73, sp74, sp75, sp76, sp77, sp78, sp79, sp80, sp81, sp82, sp83, sp84, sp85, sp86, sp87;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35, sn36, sn37, sn38, sn39, sn40, sn41, sn42, sn43, sn44, sn45, sn46, sn47, sn48, sn49, sn50, sn51, sn52, sn53, sn54, sn55, sn56, sn57, sn58, sn59, sn60, sn61, sn62, sn63, sn64, sn65, sn66, sn67, sn68, sn69, sn70, sn71, sn72, sn73, sn74, sn75, sn76, sn77, sn78, sn79, sn80, sn81, sn82, sn83, sn84, sn85, sn86, sn87;

  assign sp0 = P[7];
  assign sp1 = P[3];
  CSA_2 #(.NBITS(NBITS)) csa_p2(P[3], P[6], sp2);
  CSA_2 #(.NBITS(NBITS)) csa_p3(P[4], P[6], sp3);
  CSA_4 #(.NBITS(NBITS)) csa_p4(P[3], P[4], P[5], P[6], sp4);
  assign sp5 = P[6];
  assign sp6 = P[2];
  assign sp7 = P[3];
  CSA_2 #(.NBITS(NBITS)) csa_p8(P[1], P[2], sp8);
  assign sp9 = P[2];
  assign sp10 = P[0];
  assign sp11 = P[15];
  assign sp12 = P[11];
  CSA_2 #(.NBITS(NBITS)) csa_p13(P[11], P[14], sp13);
  CSA_2 #(.NBITS(NBITS)) csa_p14(P[12], P[14], sp14);
  CSA_4 #(.NBITS(NBITS)) csa_p15(P[11], P[12], P[13], P[14], sp15);
  assign sp16 = P[14];
  assign sp17 = P[10];
  assign sp18 = P[11];
  CSA_2 #(.NBITS(NBITS)) csa_p19(P[9], P[10], sp19);
  assign sp20 = P[10];
  assign sp21 = P[8];
  assign sp22 = P[23];
  assign sp23 = P[19];
  CSA_2 #(.NBITS(NBITS)) csa_p24(P[19], P[22], sp24);
  CSA_2 #(.NBITS(NBITS)) csa_p25(P[20], P[22], sp25);
  CSA_4 #(.NBITS(NBITS)) csa_p26(P[19], P[20], P[21], P[22], sp26);
  assign sp27 = P[22];
  assign sp28 = P[18];
  assign sp29 = P[19];
  CSA_2 #(.NBITS(NBITS)) csa_p30(P[17], P[18], sp30);
  assign sp31 = P[18];
  assign sp32 = P[16];
  assign sp33 = P[31];
  assign sp34 = P[27];
  CSA_2 #(.NBITS(NBITS)) csa_p35(P[27], P[30], sp35);
  CSA_2 #(.NBITS(NBITS)) csa_p36(P[28], P[30], sp36);
  CSA_4 #(.NBITS(NBITS)) csa_p37(P[27], P[28], P[29], P[30], sp37);
  assign sp38 = P[30];
  assign sp39 = P[26];
  assign sp40 = P[27];
  CSA_2 #(.NBITS(NBITS)) csa_p41(P[25], P[26], sp41);
  assign sp42 = P[26];
  assign sp43 = P[24];
  assign sp44 = P[39];
  assign sp45 = P[35];
  CSA_2 #(.NBITS(NBITS)) csa_p46(P[35], P[38], sp46);
  CSA_2 #(.NBITS(NBITS)) csa_p47(P[36], P[38], sp47);
  CSA_4 #(.NBITS(NBITS)) csa_p48(P[35], P[36], P[37], P[38], sp48);
  assign sp49 = P[38];
  assign sp50 = P[34];
  assign sp51 = P[35];
  CSA_2 #(.NBITS(NBITS)) csa_p52(P[33], P[34], sp52);
  assign sp53 = P[34];
  assign sp54 = P[32];
  assign sp55 = P[47];
  assign sp56 = P[43];
  CSA_2 #(.NBITS(NBITS)) csa_p57(P[43], P[46], sp57);
  CSA_2 #(.NBITS(NBITS)) csa_p58(P[44], P[46], sp58);
  CSA_4 #(.NBITS(NBITS)) csa_p59(P[43], P[44], P[45], P[46], sp59);
  assign sp60 = P[46];
  assign sp61 = P[42];
  assign sp62 = P[43];
  CSA_2 #(.NBITS(NBITS)) csa_p63(P[41], P[42], sp63);
  assign sp64 = P[42];
  assign sp65 = P[40];
  assign sp66 = P[55];
  assign sp67 = P[51];
  CSA_2 #(.NBITS(NBITS)) csa_p68(P[51], P[54], sp68);
  CSA_2 #(.NBITS(NBITS)) csa_p69(P[52], P[54], sp69);
  CSA_4 #(.NBITS(NBITS)) csa_p70(P[51], P[52], P[53], P[54], sp70);
  assign sp71 = P[54];
  assign sp72 = P[50];
  assign sp73 = P[51];
  CSA_2 #(.NBITS(NBITS)) csa_p74(P[49], P[50], sp74);
  assign sp75 = P[50];
  assign sp76 = P[48];
  assign sp77 = P[63];
  assign sp78 = P[59];
  CSA_2 #(.NBITS(NBITS)) csa_p79(P[59], P[62], sp79);
  CSA_2 #(.NBITS(NBITS)) csa_p80(P[60], P[62], sp80);
  CSA_4 #(.NBITS(NBITS)) csa_p81(P[59], P[60], P[61], P[62], sp81);
  assign sp82 = P[62];
  assign sp83 = P[58];
  assign sp84 = P[59];
  CSA_2 #(.NBITS(NBITS)) csa_p85(P[57], P[58], sp85);
  assign sp86 = P[58];
  assign sp87 = P[56];
  assign sn0 = P[3];
  assign sn1 = P[1];
  CSA_2 #(.NBITS(NBITS)) csa_n2(P[4], P[5], sn2);
  CSA_2 #(.NBITS(NBITS)) csa_n3(P[3], P[5], sn3);
  assign sn5 = P[4];
  assign sn6 = P[1];
  assign sn7 = P[5];
  assign sn9 = P[6];
  assign sn10 = P[2];
  assign sn11 = P[11];
  assign sn12 = P[9];
  CSA_2 #(.NBITS(NBITS)) csa_n13(P[12], P[13], sn13);
  CSA_2 #(.NBITS(NBITS)) csa_n14(P[11], P[13], sn14);
  assign sn16 = P[12];
  assign sn17 = P[9];
  assign sn18 = P[13];
  assign sn20 = P[14];
  assign sn21 = P[10];
  assign sn22 = P[19];
  assign sn23 = P[17];
  CSA_2 #(.NBITS(NBITS)) csa_n24(P[20], P[21], sn24);
  CSA_2 #(.NBITS(NBITS)) csa_n25(P[19], P[21], sn25);
  assign sn27 = P[20];
  assign sn28 = P[17];
  assign sn29 = P[21];
  assign sn31 = P[22];
  assign sn32 = P[18];
  assign sn33 = P[27];
  assign sn34 = P[25];
  CSA_2 #(.NBITS(NBITS)) csa_n35(P[28], P[29], sn35);
  CSA_2 #(.NBITS(NBITS)) csa_n36(P[27], P[29], sn36);
  assign sn38 = P[28];
  assign sn39 = P[25];
  assign sn40 = P[29];
  assign sn42 = P[30];
  assign sn43 = P[26];
  assign sn44 = P[35];
  assign sn45 = P[33];
  CSA_2 #(.NBITS(NBITS)) csa_n46(P[36], P[37], sn46);
  CSA_2 #(.NBITS(NBITS)) csa_n47(P[35], P[37], sn47);
  assign sn49 = P[36];
  assign sn50 = P[33];
  assign sn51 = P[37];
  assign sn53 = P[38];
  assign sn54 = P[34];
  assign sn55 = P[43];
  assign sn56 = P[41];
  CSA_2 #(.NBITS(NBITS)) csa_n57(P[44], P[45], sn57);
  CSA_2 #(.NBITS(NBITS)) csa_n58(P[43], P[45], sn58);
  assign sn60 = P[44];
  assign sn61 = P[41];
  assign sn62 = P[45];
  assign sn64 = P[46];
  assign sn65 = P[42];
  assign sn66 = P[51];
  assign sn67 = P[49];
  CSA_2 #(.NBITS(NBITS)) csa_n68(P[52], P[53], sn68);
  CSA_2 #(.NBITS(NBITS)) csa_n69(P[51], P[53], sn69);
  assign sn71 = P[52];
  assign sn72 = P[49];
  assign sn73 = P[53];
  assign sn75 = P[54];
  assign sn76 = P[50];
  assign sn77 = P[59];
  assign sn78 = P[57];
  CSA_2 #(.NBITS(NBITS)) csa_n79(P[60], P[61], sn79);
  CSA_2 #(.NBITS(NBITS)) csa_n80(P[59], P[61], sn80);
  assign sn82 = P[60];
  assign sn83 = P[57];
  assign sn84 = P[61];
  assign sn86 = P[62];
  assign sn87 = P[58];
  assign soma[0] = sp0 - sn0;
  assign soma[1] = sp1 - sn1;
  assign soma[2] = sp2 - sn2;
  assign soma[3] = sp3 - sn3;
  assign soma[4] = sp4;
  assign soma[5] = sp5 - sn5;
  assign soma[6] = sp6 - sn6;
  assign soma[7] = sp7 - sn7;
  assign soma[8] = sp8;
  assign soma[9] = sp9 - sn9;
  assign soma[10] = sp10 - sn10;
  assign soma[11] = sp11 - sn11;
  assign soma[12] = sp12 - sn12;
  assign soma[13] = sp13 - sn13;
  assign soma[14] = sp14 - sn14;
  assign soma[15] = sp15;
  assign soma[16] = sp16 - sn16;
  assign soma[17] = sp17 - sn17;
  assign soma[18] = sp18 - sn18;
  assign soma[19] = sp19;
  assign soma[20] = sp20 - sn20;
  assign soma[21] = sp21 - sn21;
  assign soma[22] = sp22 - sn22;
  assign soma[23] = sp23 - sn23;
  assign soma[24] = sp24 - sn24;
  assign soma[25] = sp25 - sn25;
  assign soma[26] = sp26;
  assign soma[27] = sp27 - sn27;
  assign soma[28] = sp28 - sn28;
  assign soma[29] = sp29 - sn29;
  assign soma[30] = sp30;
  assign soma[31] = sp31 - sn31;
  assign soma[32] = sp32 - sn32;
  assign soma[33] = sp33 - sn33;
  assign soma[34] = sp34 - sn34;
  assign soma[35] = sp35 - sn35;
  assign soma[36] = sp36 - sn36;
  assign soma[37] = sp37;
  assign soma[38] = sp38 - sn38;
  assign soma[39] = sp39 - sn39;
  assign soma[40] = sp40 - sn40;
  assign soma[41] = sp41;
  assign soma[42] = sp42 - sn42;
  assign soma[43] = sp43 - sn43;
  assign soma[44] = sp44 - sn44;
  assign soma[45] = sp45 - sn45;
  assign soma[46] = sp46 - sn46;
  assign soma[47] = sp47 - sn47;
  assign soma[48] = sp48;
  assign soma[49] = sp49 - sn49;
  assign soma[50] = sp50 - sn50;
  assign soma[51] = sp51 - sn51;
  assign soma[52] = sp52;
  assign soma[53] = sp53 - sn53;
  assign soma[54] = sp54 - sn54;
  assign soma[55] = sp55 - sn55;
  assign soma[56] = sp56 - sn56;
  assign soma[57] = sp57 - sn57;
  assign soma[58] = sp58 - sn58;
  assign soma[59] = sp59;
  assign soma[60] = sp60 - sn60;
  assign soma[61] = sp61 - sn61;
  assign soma[62] = sp62 - sn62;
  assign soma[63] = sp63;
  assign soma[64] = sp64 - sn64;
  assign soma[65] = sp65 - sn65;
  assign soma[66] = sp66 - sn66;
  assign soma[67] = sp67 - sn67;
  assign soma[68] = sp68 - sn68;
  assign soma[69] = sp69 - sn69;
  assign soma[70] = sp70;
  assign soma[71] = sp71 - sn71;
  assign soma[72] = sp72 - sn72;
  assign soma[73] = sp73 - sn73;
  assign soma[74] = sp74;
  assign soma[75] = sp75 - sn75;
  assign soma[76] = sp76 - sn76;
  assign soma[77] = sp77 - sn77;
  assign soma[78] = sp78 - sn78;
  assign soma[79] = sp79 - sn79;
  assign soma[80] = sp80 - sn80;
  assign soma[81] = sp81;
  assign soma[82] = sp82 - sn82;
  assign soma[83] = sp83 - sn83;
  assign soma[84] = sp84 - sn84;
  assign soma[85] = sp85;
  assign soma[86] = sp86 - sn86;
  assign soma[87] = sp87 - sn87;
endmodule

module MatrixC1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 11
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [HADAMARD_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35, sp36, sp37, sp38, sp39, sp40, sp41, sp42, sp43, sp44, sp45, sp46, sp47, sp48, sp49, sp50, sp51, sp52, sp53, sp54, sp55, sp56, sp57, sp58, sp59, sp60, sp61, sp62, sp63, sp64, sp65, sp66, sp67, sp68, sp69, sp70, sp71, sp72, sp73, sp74, sp75, sp76, sp77, sp78, sp79, sp80, sp81, sp82, sp83, sp84, sp85, sp86, sp87, sp88, sp89, sp90, sp91, sp92, sp93, sp94, sp95, sp96, sp97, sp98, sp99, sp100, sp101, sp102, sp103, sp104, sp105, sp106, sp107, sp108, sp109, sp110, sp111, sp112, sp113, sp114, sp115, sp116, sp117, sp118, sp119, sp120;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35, sn36, sn37, sn38, sn39, sn40, sn41, sn42, sn43, sn44, sn45, sn46, sn47, sn48, sn49, sn50, sn51, sn52, sn53, sn54, sn55, sn56, sn57, sn58, sn59, sn60, sn61, sn62, sn63, sn64, sn65, sn66, sn67, sn68, sn69, sn70, sn71, sn72, sn73, sn74, sn75, sn76, sn77, sn78, sn79, sn80, sn81, sn82, sn83, sn84, sn85, sn86, sn87, sn88, sn89, sn90, sn91, sn92, sn93, sn94, sn95, sn96, sn97, sn98, sn99, sn100, sn101, sn102, sn103, sn104, sn105, sn106, sn107, sn108, sn109, sn110, sn111, sn112, sn113, sn114, sn115, sn116, sn117, sn118, sn119, sn120;

  assign sp0 = P[77];
  assign sp1 = P[78];
  assign sp2 = P[79];
  assign sp3 = P[80];
  assign sp4 = P[81];
  assign sp5 = P[82];
  assign sp6 = P[83];
  assign sp7 = P[84];
  assign sp8 = P[85];
  assign sp9 = P[86];
  assign sp10 = P[87];
  assign sp11 = P[33];
  assign sp12 = P[34];
  assign sp13 = P[35];
  assign sp14 = P[36];
  assign sp15 = P[37];
  assign sp16 = P[38];
  assign sp17 = P[39];
  assign sp18 = P[40];
  assign sp19 = P[41];
  assign sp20 = P[42];
  assign sp21 = P[43];
  CSA_2 #(.NBITS(NBITS)) csa_p22(P[33], P[66], sp22);
  CSA_2 #(.NBITS(NBITS)) csa_p23(P[34], P[67], sp23);
  CSA_2 #(.NBITS(NBITS)) csa_p24(P[35], P[68], sp24);
  CSA_2 #(.NBITS(NBITS)) csa_p25(P[36], P[69], sp25);
  CSA_2 #(.NBITS(NBITS)) csa_p26(P[37], P[70], sp26);
  CSA_2 #(.NBITS(NBITS)) csa_p27(P[38], P[71], sp27);
  CSA_2 #(.NBITS(NBITS)) csa_p28(P[39], P[72], sp28);
  CSA_2 #(.NBITS(NBITS)) csa_p29(P[40], P[73], sp29);
  CSA_2 #(.NBITS(NBITS)) csa_p30(P[41], P[74], sp30);
  CSA_2 #(.NBITS(NBITS)) csa_p31(P[42], P[75], sp31);
  CSA_2 #(.NBITS(NBITS)) csa_p32(P[43], P[76], sp32);
  CSA_2 #(.NBITS(NBITS)) csa_p33(P[44], P[66], sp33);
  CSA_2 #(.NBITS(NBITS)) csa_p34(P[45], P[67], sp34);
  CSA_2 #(.NBITS(NBITS)) csa_p35(P[46], P[68], sp35);
  CSA_2 #(.NBITS(NBITS)) csa_p36(P[47], P[69], sp36);
  CSA_2 #(.NBITS(NBITS)) csa_p37(P[48], P[70], sp37);
  CSA_2 #(.NBITS(NBITS)) csa_p38(P[49], P[71], sp38);
  CSA_2 #(.NBITS(NBITS)) csa_p39(P[50], P[72], sp39);
  CSA_2 #(.NBITS(NBITS)) csa_p40(P[51], P[73], sp40);
  CSA_2 #(.NBITS(NBITS)) csa_p41(P[52], P[74], sp41);
  CSA_2 #(.NBITS(NBITS)) csa_p42(P[53], P[75], sp42);
  CSA_2 #(.NBITS(NBITS)) csa_p43(P[54], P[76], sp43);
  CSA_4 #(.NBITS(NBITS)) csa_p44(P[33], P[44], P[55], P[66], sp44);
  CSA_4 #(.NBITS(NBITS)) csa_p45(P[34], P[45], P[56], P[67], sp45);
  CSA_4 #(.NBITS(NBITS)) csa_p46(P[35], P[46], P[57], P[68], sp46);
  CSA_4 #(.NBITS(NBITS)) csa_p47(P[36], P[47], P[58], P[69], sp47);
  CSA_4 #(.NBITS(NBITS)) csa_p48(P[37], P[48], P[59], P[70], sp48);
  CSA_4 #(.NBITS(NBITS)) csa_p49(P[38], P[49], P[60], P[71], sp49);
  CSA_4 #(.NBITS(NBITS)) csa_p50(P[39], P[50], P[61], P[72], sp50);
  CSA_4 #(.NBITS(NBITS)) csa_p51(P[40], P[51], P[62], P[73], sp51);
  CSA_4 #(.NBITS(NBITS)) csa_p52(P[41], P[52], P[63], P[74], sp52);
  CSA_4 #(.NBITS(NBITS)) csa_p53(P[42], P[53], P[64], P[75], sp53);
  CSA_4 #(.NBITS(NBITS)) csa_p54(P[43], P[54], P[65], P[76], sp54);
  assign sp55 = P[66];
  assign sp56 = P[67];
  assign sp57 = P[68];
  assign sp58 = P[69];
  assign sp59 = P[70];
  assign sp60 = P[71];
  assign sp61 = P[72];
  assign sp62 = P[73];
  assign sp63 = P[74];
  assign sp64 = P[75];
  assign sp65 = P[76];
  assign sp66 = P[22];
  assign sp67 = P[23];
  assign sp68 = P[24];
  assign sp69 = P[25];
  assign sp70 = P[26];
  assign sp71 = P[27];
  assign sp72 = P[28];
  assign sp73 = P[29];
  assign sp74 = P[30];
  assign sp75 = P[31];
  assign sp76 = P[32];
  assign sp77 = P[33];
  assign sp78 = P[34];
  assign sp79 = P[35];
  assign sp80 = P[36];
  assign sp81 = P[37];
  assign sp82 = P[38];
  assign sp83 = P[39];
  assign sp84 = P[40];
  assign sp85 = P[41];
  assign sp86 = P[42];
  assign sp87 = P[43];
  CSA_2 #(.NBITS(NBITS)) csa_p88(P[11], P[22], sp88);
  CSA_2 #(.NBITS(NBITS)) csa_p89(P[12], P[23], sp89);
  CSA_2 #(.NBITS(NBITS)) csa_p90(P[13], P[24], sp90);
  CSA_2 #(.NBITS(NBITS)) csa_p91(P[14], P[25], sp91);
  CSA_2 #(.NBITS(NBITS)) csa_p92(P[15], P[26], sp92);
  CSA_2 #(.NBITS(NBITS)) csa_p93(P[16], P[27], sp93);
  CSA_2 #(.NBITS(NBITS)) csa_p94(P[17], P[28], sp94);
  CSA_2 #(.NBITS(NBITS)) csa_p95(P[18], P[29], sp95);
  CSA_2 #(.NBITS(NBITS)) csa_p96(P[19], P[30], sp96);
  CSA_2 #(.NBITS(NBITS)) csa_p97(P[20], P[31], sp97);
  CSA_2 #(.NBITS(NBITS)) csa_p98(P[21], P[32], sp98);
  assign sp99 = P[22];
  assign sp100 = P[23];
  assign sp101 = P[24];
  assign sp102 = P[25];
  assign sp103 = P[26];
  assign sp104 = P[27];
  assign sp105 = P[28];
  assign sp106 = P[29];
  assign sp107 = P[30];
  assign sp108 = P[31];
  assign sp109 = P[32];
  assign sp110 = P[0];
  assign sp111 = P[1];
  assign sp112 = P[2];
  assign sp113 = P[3];
  assign sp114 = P[4];
  assign sp115 = P[5];
  assign sp116 = P[6];
  assign sp117 = P[7];
  assign sp118 = P[8];
  assign sp119 = P[9];
  assign sp120 = P[10];
  assign sn0 = P[33];
  assign sn1 = P[34];
  assign sn2 = P[35];
  assign sn3 = P[36];
  assign sn4 = P[37];
  assign sn5 = P[38];
  assign sn6 = P[39];
  assign sn7 = P[40];
  assign sn8 = P[41];
  assign sn9 = P[42];
  assign sn10 = P[43];
  assign sn11 = P[11];
  assign sn12 = P[12];
  assign sn13 = P[13];
  assign sn14 = P[14];
  assign sn15 = P[15];
  assign sn16 = P[16];
  assign sn17 = P[17];
  assign sn18 = P[18];
  assign sn19 = P[19];
  assign sn20 = P[20];
  assign sn21 = P[21];
  CSA_2 #(.NBITS(NBITS)) csa_n22(P[44], P[55], sn22);
  CSA_2 #(.NBITS(NBITS)) csa_n23(P[45], P[56], sn23);
  CSA_2 #(.NBITS(NBITS)) csa_n24(P[46], P[57], sn24);
  CSA_2 #(.NBITS(NBITS)) csa_n25(P[47], P[58], sn25);
  CSA_2 #(.NBITS(NBITS)) csa_n26(P[48], P[59], sn26);
  CSA_2 #(.NBITS(NBITS)) csa_n27(P[49], P[60], sn27);
  CSA_2 #(.NBITS(NBITS)) csa_n28(P[50], P[61], sn28);
  CSA_2 #(.NBITS(NBITS)) csa_n29(P[51], P[62], sn29);
  CSA_2 #(.NBITS(NBITS)) csa_n30(P[52], P[63], sn30);
  CSA_2 #(.NBITS(NBITS)) csa_n31(P[53], P[64], sn31);
  CSA_2 #(.NBITS(NBITS)) csa_n32(P[54], P[65], sn32);
  CSA_2 #(.NBITS(NBITS)) csa_n33(P[33], P[55], sn33);
  CSA_2 #(.NBITS(NBITS)) csa_n34(P[34], P[56], sn34);
  CSA_2 #(.NBITS(NBITS)) csa_n35(P[35], P[57], sn35);
  CSA_2 #(.NBITS(NBITS)) csa_n36(P[36], P[58], sn36);
  CSA_2 #(.NBITS(NBITS)) csa_n37(P[37], P[59], sn37);
  CSA_2 #(.NBITS(NBITS)) csa_n38(P[38], P[60], sn38);
  CSA_2 #(.NBITS(NBITS)) csa_n39(P[39], P[61], sn39);
  CSA_2 #(.NBITS(NBITS)) csa_n40(P[40], P[62], sn40);
  CSA_2 #(.NBITS(NBITS)) csa_n41(P[41], P[63], sn41);
  CSA_2 #(.NBITS(NBITS)) csa_n42(P[42], P[64], sn42);
  CSA_2 #(.NBITS(NBITS)) csa_n43(P[43], P[65], sn43);
  assign sn55 = P[44];
  assign sn56 = P[45];
  assign sn57 = P[46];
  assign sn58 = P[47];
  assign sn59 = P[48];
  assign sn60 = P[49];
  assign sn61 = P[50];
  assign sn62 = P[51];
  assign sn63 = P[52];
  assign sn64 = P[53];
  assign sn65 = P[54];
  assign sn66 = P[11];
  assign sn67 = P[12];
  assign sn68 = P[13];
  assign sn69 = P[14];
  assign sn70 = P[15];
  assign sn71 = P[16];
  assign sn72 = P[17];
  assign sn73 = P[18];
  assign sn74 = P[19];
  assign sn75 = P[20];
  assign sn76 = P[21];
  assign sn77 = P[55];
  assign sn78 = P[56];
  assign sn79 = P[57];
  assign sn80 = P[58];
  assign sn81 = P[59];
  assign sn82 = P[60];
  assign sn83 = P[61];
  assign sn84 = P[62];
  assign sn85 = P[63];
  assign sn86 = P[64];
  assign sn87 = P[65];
  assign sn99 = P[66];
  assign sn100 = P[67];
  assign sn101 = P[68];
  assign sn102 = P[69];
  assign sn103 = P[70];
  assign sn104 = P[71];
  assign sn105 = P[72];
  assign sn106 = P[73];
  assign sn107 = P[74];
  assign sn108 = P[75];
  assign sn109 = P[76];
  assign sn110 = P[22];
  assign sn111 = P[23];
  assign sn112 = P[24];
  assign sn113 = P[25];
  assign sn114 = P[26];
  assign sn115 = P[27];
  assign sn116 = P[28];
  assign sn117 = P[29];
  assign sn118 = P[30];
  assign sn119 = P[31];
  assign sn120 = P[32];
  assign soma[0] = sp0 - sn0;
  assign soma[1] = sp1 - sn1;
  assign soma[2] = sp2 - sn2;
  assign soma[3] = sp3 - sn3;
  assign soma[4] = sp4 - sn4;
  assign soma[5] = sp5 - sn5;
  assign soma[6] = sp6 - sn6;
  assign soma[7] = sp7 - sn7;
  assign soma[8] = sp8 - sn8;
  assign soma[9] = sp9 - sn9;
  assign soma[10] = sp10 - sn10;
  assign soma[11] = sp11 - sn11;
  assign soma[12] = sp12 - sn12;
  assign soma[13] = sp13 - sn13;
  assign soma[14] = sp14 - sn14;
  assign soma[15] = sp15 - sn15;
  assign soma[16] = sp16 - sn16;
  assign soma[17] = sp17 - sn17;
  assign soma[18] = sp18 - sn18;
  assign soma[19] = sp19 - sn19;
  assign soma[20] = sp20 - sn20;
  assign soma[21] = sp21 - sn21;
  assign soma[22] = sp22 - sn22;
  assign soma[23] = sp23 - sn23;
  assign soma[24] = sp24 - sn24;
  assign soma[25] = sp25 - sn25;
  assign soma[26] = sp26 - sn26;
  assign soma[27] = sp27 - sn27;
  assign soma[28] = sp28 - sn28;
  assign soma[29] = sp29 - sn29;
  assign soma[30] = sp30 - sn30;
  assign soma[31] = sp31 - sn31;
  assign soma[32] = sp32 - sn32;
  assign soma[33] = sp33 - sn33;
  assign soma[34] = sp34 - sn34;
  assign soma[35] = sp35 - sn35;
  assign soma[36] = sp36 - sn36;
  assign soma[37] = sp37 - sn37;
  assign soma[38] = sp38 - sn38;
  assign soma[39] = sp39 - sn39;
  assign soma[40] = sp40 - sn40;
  assign soma[41] = sp41 - sn41;
  assign soma[42] = sp42 - sn42;
  assign soma[43] = sp43 - sn43;
  assign soma[44] = sp44;
  assign soma[45] = sp45;
  assign soma[46] = sp46;
  assign soma[47] = sp47;
  assign soma[48] = sp48;
  assign soma[49] = sp49;
  assign soma[50] = sp50;
  assign soma[51] = sp51;
  assign soma[52] = sp52;
  assign soma[53] = sp53;
  assign soma[54] = sp54;
  assign soma[55] = sp55 - sn55;
  assign soma[56] = sp56 - sn56;
  assign soma[57] = sp57 - sn57;
  assign soma[58] = sp58 - sn58;
  assign soma[59] = sp59 - sn59;
  assign soma[60] = sp60 - sn60;
  assign soma[61] = sp61 - sn61;
  assign soma[62] = sp62 - sn62;
  assign soma[63] = sp63 - sn63;
  assign soma[64] = sp64 - sn64;
  assign soma[65] = sp65 - sn65;
  assign soma[66] = sp66 - sn66;
  assign soma[67] = sp67 - sn67;
  assign soma[68] = sp68 - sn68;
  assign soma[69] = sp69 - sn69;
  assign soma[70] = sp70 - sn70;
  assign soma[71] = sp71 - sn71;
  assign soma[72] = sp72 - sn72;
  assign soma[73] = sp73 - sn73;
  assign soma[74] = sp74 - sn74;
  assign soma[75] = sp75 - sn75;
  assign soma[76] = sp76 - sn76;
  assign soma[77] = sp77 - sn77;
  assign soma[78] = sp78 - sn78;
  assign soma[79] = sp79 - sn79;
  assign soma[80] = sp80 - sn80;
  assign soma[81] = sp81 - sn81;
  assign soma[82] = sp82 - sn82;
  assign soma[83] = sp83 - sn83;
  assign soma[84] = sp84 - sn84;
  assign soma[85] = sp85 - sn85;
  assign soma[86] = sp86 - sn86;
  assign soma[87] = sp87 - sn87;
  assign soma[88] = sp88;
  assign soma[89] = sp89;
  assign soma[90] = sp90;
  assign soma[91] = sp91;
  assign soma[92] = sp92;
  assign soma[93] = sp93;
  assign soma[94] = sp94;
  assign soma[95] = sp95;
  assign soma[96] = sp96;
  assign soma[97] = sp97;
  assign soma[98] = sp98;
  assign soma[99] = sp99 - sn99;
  assign soma[100] = sp100 - sn100;
  assign soma[101] = sp101 - sn101;
  assign soma[102] = sp102 - sn102;
  assign soma[103] = sp103 - sn103;
  assign soma[104] = sp104 - sn104;
  assign soma[105] = sp105 - sn105;
  assign soma[106] = sp106 - sn106;
  assign soma[107] = sp107 - sn107;
  assign soma[108] = sp108 - sn108;
  assign soma[109] = sp109 - sn109;
  assign soma[110] = sp110 - sn110;
  assign soma[111] = sp111 - sn111;
  assign soma[112] = sp112 - sn112;
  assign soma[113] = sp113 - sn113;
  assign soma[114] = sp114 - sn114;
  assign soma[115] = sp115 - sn115;
  assign soma[116] = sp116 - sn116;
  assign soma[117] = sp117 - sn117;
  assign soma[118] = sp118 - sn118;
  assign soma[119] = sp119 - sn119;
  assign soma[120] = sp120 - sn120;
endmodule

module MatrixA1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 11
  ) (
    input  logic [NBITS-1:0] P [HADAMARD_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35, sp36, sp37, sp38, sp39, sp40, sp41, sp42, sp43, sp44, sp45, sp46, sp47, sp48, sp49, sp50, sp51, sp52, sp53, sp54, sp55, sp56, sp57, sp58, sp59, sp60, sp61, sp62, sp63, sp64, sp65;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35, sn36, sn37, sn38, sn39, sn40, sn41, sn42, sn43, sn44, sn45, sn46, sn47, sn48, sn49, sn50, sn51, sn52, sn53, sn54, sn55, sn56, sn57, sn58, sn59, sn60, sn61, sn62, sn63, sn64, sn65;

  CSA_3 #(.NBITS(NBITS)) csa_p0(P[6], P[8], P[10], sp0);
  CSA_2 #(.NBITS(NBITS)) csa_p1(P[1], P[8], sp1);
  CSA_5 #(.NBITS(NBITS)) csa_p2(P[2], P[3], P[4], P[5], P[9], sp2);
  CSA_2 #(.NBITS(NBITS)) csa_p3(P[4], P[7], sp3);
  CSA_2 #(.NBITS(NBITS)) csa_p4(P[3], P[4], sp4);
  CSA_3 #(.NBITS(NBITS)) csa_p5(P[0], P[2], P[4], sp5);
  CSA_3 #(.NBITS(NBITS)) csa_p6(P[17], P[19], P[21], sp6);
  CSA_2 #(.NBITS(NBITS)) csa_p7(P[12], P[19], sp7);
  CSA_5 #(.NBITS(NBITS)) csa_p8(P[13], P[14], P[15], P[16], P[20], sp8);
  CSA_2 #(.NBITS(NBITS)) csa_p9(P[15], P[18], sp9);
  CSA_2 #(.NBITS(NBITS)) csa_p10(P[14], P[15], sp10);
  CSA_3 #(.NBITS(NBITS)) csa_p11(P[11], P[13], P[15], sp11);
  CSA_3 #(.NBITS(NBITS)) csa_p12(P[28], P[30], P[32], sp12);
  CSA_2 #(.NBITS(NBITS)) csa_p13(P[23], P[30], sp13);
  CSA_5 #(.NBITS(NBITS)) csa_p14(P[24], P[25], P[26], P[27], P[31], sp14);
  CSA_2 #(.NBITS(NBITS)) csa_p15(P[26], P[29], sp15);
  CSA_2 #(.NBITS(NBITS)) csa_p16(P[25], P[26], sp16);
  CSA_3 #(.NBITS(NBITS)) csa_p17(P[22], P[24], P[26], sp17);
  CSA_3 #(.NBITS(NBITS)) csa_p18(P[39], P[41], P[43], sp18);
  CSA_2 #(.NBITS(NBITS)) csa_p19(P[34], P[41], sp19);
  CSA_5 #(.NBITS(NBITS)) csa_p20(P[35], P[36], P[37], P[38], P[42], sp20);
  CSA_2 #(.NBITS(NBITS)) csa_p21(P[37], P[40], sp21);
  CSA_2 #(.NBITS(NBITS)) csa_p22(P[36], P[37], sp22);
  CSA_3 #(.NBITS(NBITS)) csa_p23(P[33], P[35], P[37], sp23);
  CSA_3 #(.NBITS(NBITS)) csa_p24(P[50], P[52], P[54], sp24);
  CSA_2 #(.NBITS(NBITS)) csa_p25(P[45], P[52], sp25);
  CSA_5 #(.NBITS(NBITS)) csa_p26(P[46], P[47], P[48], P[49], P[53], sp26);
  CSA_2 #(.NBITS(NBITS)) csa_p27(P[48], P[51], sp27);
  CSA_2 #(.NBITS(NBITS)) csa_p28(P[47], P[48], sp28);
  CSA_3 #(.NBITS(NBITS)) csa_p29(P[44], P[46], P[48], sp29);
  CSA_3 #(.NBITS(NBITS)) csa_p30(P[61], P[63], P[65], sp30);
  CSA_2 #(.NBITS(NBITS)) csa_p31(P[56], P[63], sp31);
  CSA_5 #(.NBITS(NBITS)) csa_p32(P[57], P[58], P[59], P[60], P[64], sp32);
  CSA_2 #(.NBITS(NBITS)) csa_p33(P[59], P[62], sp33);
  CSA_2 #(.NBITS(NBITS)) csa_p34(P[58], P[59], sp34);
  CSA_3 #(.NBITS(NBITS)) csa_p35(P[55], P[57], P[59], sp35);
  CSA_3 #(.NBITS(NBITS)) csa_p36(P[72], P[74], P[76], sp36);
  CSA_2 #(.NBITS(NBITS)) csa_p37(P[67], P[74], sp37);
  CSA_5 #(.NBITS(NBITS)) csa_p38(P[68], P[69], P[70], P[71], P[75], sp38);
  CSA_2 #(.NBITS(NBITS)) csa_p39(P[70], P[73], sp39);
  CSA_2 #(.NBITS(NBITS)) csa_p40(P[69], P[70], sp40);
  CSA_3 #(.NBITS(NBITS)) csa_p41(P[66], P[68], P[70], sp41);
  CSA_3 #(.NBITS(NBITS)) csa_p42(P[83], P[85], P[87], sp42);
  CSA_2 #(.NBITS(NBITS)) csa_p43(P[78], P[85], sp43);
  CSA_5 #(.NBITS(NBITS)) csa_p44(P[79], P[80], P[81], P[82], P[86], sp44);
  CSA_2 #(.NBITS(NBITS)) csa_p45(P[81], P[84], sp45);
  CSA_2 #(.NBITS(NBITS)) csa_p46(P[80], P[81], sp46);
  CSA_3 #(.NBITS(NBITS)) csa_p47(P[77], P[79], P[81], sp47);
  CSA_3 #(.NBITS(NBITS)) csa_p48(P[94], P[96], P[98], sp48);
  CSA_2 #(.NBITS(NBITS)) csa_p49(P[89], P[96], sp49);
  CSA_5 #(.NBITS(NBITS)) csa_p50(P[90], P[91], P[92], P[93], P[97], sp50);
  CSA_2 #(.NBITS(NBITS)) csa_p51(P[92], P[95], sp51);
  CSA_2 #(.NBITS(NBITS)) csa_p52(P[91], P[92], sp52);
  CSA_3 #(.NBITS(NBITS)) csa_p53(P[88], P[90], P[92], sp53);
  CSA_3 #(.NBITS(NBITS)) csa_p54(P[105], P[107], P[109], sp54);
  CSA_2 #(.NBITS(NBITS)) csa_p55(P[100], P[107], sp55);
  CSA_5 #(.NBITS(NBITS)) csa_p56(P[101], P[102], P[103], P[104], P[108], sp56);
  CSA_2 #(.NBITS(NBITS)) csa_p57(P[103], P[106], sp57);
  CSA_2 #(.NBITS(NBITS)) csa_p58(P[102], P[103], sp58);
  CSA_3 #(.NBITS(NBITS)) csa_p59(P[99], P[101], P[103], sp59);
  CSA_3 #(.NBITS(NBITS)) csa_p60(P[116], P[118], P[120], sp60);
  CSA_2 #(.NBITS(NBITS)) csa_p61(P[111], P[118], sp61);
  CSA_5 #(.NBITS(NBITS)) csa_p62(P[112], P[113], P[114], P[115], P[119], sp62);
  CSA_2 #(.NBITS(NBITS)) csa_p63(P[114], P[117], sp63);
  CSA_2 #(.NBITS(NBITS)) csa_p64(P[113], P[114], sp64);
  CSA_3 #(.NBITS(NBITS)) csa_p65(P[110], P[112], P[114], sp65);
  assign sn1 = P[6];
  CSA_2 #(.NBITS(NBITS)) csa_n3(P[2], P[3], sn3);
  CSA_2 #(.NBITS(NBITS)) csa_n4(P[2], P[5], sn4);
  CSA_2 #(.NBITS(NBITS)) csa_n5(P[3], P[7], sn5);
  assign sn7 = P[17];
  CSA_2 #(.NBITS(NBITS)) csa_n9(P[13], P[14], sn9);
  CSA_2 #(.NBITS(NBITS)) csa_n10(P[13], P[16], sn10);
  CSA_2 #(.NBITS(NBITS)) csa_n11(P[14], P[18], sn11);
  assign sn13 = P[28];
  CSA_2 #(.NBITS(NBITS)) csa_n15(P[24], P[25], sn15);
  CSA_2 #(.NBITS(NBITS)) csa_n16(P[24], P[27], sn16);
  CSA_2 #(.NBITS(NBITS)) csa_n17(P[25], P[29], sn17);
  assign sn19 = P[39];
  CSA_2 #(.NBITS(NBITS)) csa_n21(P[35], P[36], sn21);
  CSA_2 #(.NBITS(NBITS)) csa_n22(P[35], P[38], sn22);
  CSA_2 #(.NBITS(NBITS)) csa_n23(P[36], P[40], sn23);
  assign sn25 = P[50];
  CSA_2 #(.NBITS(NBITS)) csa_n27(P[46], P[47], sn27);
  CSA_2 #(.NBITS(NBITS)) csa_n28(P[46], P[49], sn28);
  CSA_2 #(.NBITS(NBITS)) csa_n29(P[47], P[51], sn29);
  assign sn31 = P[61];
  CSA_2 #(.NBITS(NBITS)) csa_n33(P[57], P[58], sn33);
  CSA_2 #(.NBITS(NBITS)) csa_n34(P[57], P[60], sn34);
  CSA_2 #(.NBITS(NBITS)) csa_n35(P[58], P[62], sn35);
  assign sn37 = P[72];
  CSA_2 #(.NBITS(NBITS)) csa_n39(P[68], P[69], sn39);
  CSA_2 #(.NBITS(NBITS)) csa_n40(P[68], P[71], sn40);
  CSA_2 #(.NBITS(NBITS)) csa_n41(P[69], P[73], sn41);
  assign sn43 = P[83];
  CSA_2 #(.NBITS(NBITS)) csa_n45(P[79], P[80], sn45);
  CSA_2 #(.NBITS(NBITS)) csa_n46(P[79], P[82], sn46);
  CSA_2 #(.NBITS(NBITS)) csa_n47(P[80], P[84], sn47);
  assign sn49 = P[94];
  CSA_2 #(.NBITS(NBITS)) csa_n51(P[90], P[91], sn51);
  CSA_2 #(.NBITS(NBITS)) csa_n52(P[90], P[93], sn52);
  CSA_2 #(.NBITS(NBITS)) csa_n53(P[91], P[95], sn53);
  assign sn55 = P[105];
  CSA_2 #(.NBITS(NBITS)) csa_n57(P[101], P[102], sn57);
  CSA_2 #(.NBITS(NBITS)) csa_n58(P[101], P[104], sn58);
  CSA_2 #(.NBITS(NBITS)) csa_n59(P[102], P[106], sn59);
  assign sn61 = P[116];
  CSA_2 #(.NBITS(NBITS)) csa_n63(P[112], P[113], sn63);
  CSA_2 #(.NBITS(NBITS)) csa_n64(P[112], P[115], sn64);
  CSA_2 #(.NBITS(NBITS)) csa_n65(P[113], P[117], sn65);
  assign soma[0] = sp0;
  assign soma[1] = sp1 - sn1;
  assign soma[2] = sp2;
  assign soma[3] = sp3 - sn3;
  assign soma[4] = sp4 - sn4;
  assign soma[5] = sp5 - sn5;
  assign soma[6] = sp6;
  assign soma[7] = sp7 - sn7;
  assign soma[8] = sp8;
  assign soma[9] = sp9 - sn9;
  assign soma[10] = sp10 - sn10;
  assign soma[11] = sp11 - sn11;
  assign soma[12] = sp12;
  assign soma[13] = sp13 - sn13;
  assign soma[14] = sp14;
  assign soma[15] = sp15 - sn15;
  assign soma[16] = sp16 - sn16;
  assign soma[17] = sp17 - sn17;
  assign soma[18] = sp18;
  assign soma[19] = sp19 - sn19;
  assign soma[20] = sp20;
  assign soma[21] = sp21 - sn21;
  assign soma[22] = sp22 - sn22;
  assign soma[23] = sp23 - sn23;
  assign soma[24] = sp24;
  assign soma[25] = sp25 - sn25;
  assign soma[26] = sp26;
  assign soma[27] = sp27 - sn27;
  assign soma[28] = sp28 - sn28;
  assign soma[29] = sp29 - sn29;
  assign soma[30] = sp30;
  assign soma[31] = sp31 - sn31;
  assign soma[32] = sp32;
  assign soma[33] = sp33 - sn33;
  assign soma[34] = sp34 - sn34;
  assign soma[35] = sp35 - sn35;
  assign soma[36] = sp36;
  assign soma[37] = sp37 - sn37;
  assign soma[38] = sp38;
  assign soma[39] = sp39 - sn39;
  assign soma[40] = sp40 - sn40;
  assign soma[41] = sp41 - sn41;
  assign soma[42] = sp42;
  assign soma[43] = sp43 - sn43;
  assign soma[44] = sp44;
  assign soma[45] = sp45 - sn45;
  assign soma[46] = sp46 - sn46;
  assign soma[47] = sp47 - sn47;
  assign soma[48] = sp48;
  assign soma[49] = sp49 - sn49;
  assign soma[50] = sp50;
  assign soma[51] = sp51 - sn51;
  assign soma[52] = sp52 - sn52;
  assign soma[53] = sp53 - sn53;
  assign soma[54] = sp54;
  assign soma[55] = sp55 - sn55;
  assign soma[56] = sp56;
  assign soma[57] = sp57 - sn57;
  assign soma[58] = sp58 - sn58;
  assign soma[59] = sp59 - sn59;
  assign soma[60] = sp60;
  assign soma[61] = sp61 - sn61;
  assign soma[62] = sp62;
  assign soma[63] = sp63 - sn63;
  assign soma[64] = sp64 - sn64;
  assign soma[65] = sp65 - sn65;
endmodule

module MatrixA0 #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 6,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 11
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35;

  CSA_3 #(.NBITS(NBITS)) csa_p0(P[36], P[48], P[60], sp0);
  CSA_3 #(.NBITS(NBITS)) csa_p1(P[37], P[49], P[61], sp1);
  CSA_3 #(.NBITS(NBITS)) csa_p2(P[38], P[50], P[62], sp2);
  CSA_3 #(.NBITS(NBITS)) csa_p3(P[39], P[51], P[63], sp3);
  CSA_3 #(.NBITS(NBITS)) csa_p4(P[40], P[52], P[64], sp4);
  CSA_3 #(.NBITS(NBITS)) csa_p5(P[41], P[53], P[65], sp5);
  CSA_2 #(.NBITS(NBITS)) csa_p6(P[6], P[48], sp6);
  CSA_2 #(.NBITS(NBITS)) csa_p7(P[7], P[49], sp7);
  CSA_2 #(.NBITS(NBITS)) csa_p8(P[8], P[50], sp8);
  CSA_2 #(.NBITS(NBITS)) csa_p9(P[9], P[51], sp9);
  CSA_2 #(.NBITS(NBITS)) csa_p10(P[10], P[52], sp10);
  CSA_2 #(.NBITS(NBITS)) csa_p11(P[11], P[53], sp11);
  CSA_5 #(.NBITS(NBITS)) csa_p12(P[12], P[18], P[24], P[30], P[54], sp12);
  CSA_5 #(.NBITS(NBITS)) csa_p13(P[13], P[19], P[25], P[31], P[55], sp13);
  CSA_5 #(.NBITS(NBITS)) csa_p14(P[14], P[20], P[26], P[32], P[56], sp14);
  CSA_5 #(.NBITS(NBITS)) csa_p15(P[15], P[21], P[27], P[33], P[57], sp15);
  CSA_5 #(.NBITS(NBITS)) csa_p16(P[16], P[22], P[28], P[34], P[58], sp16);
  CSA_5 #(.NBITS(NBITS)) csa_p17(P[17], P[23], P[29], P[35], P[59], sp17);
  CSA_2 #(.NBITS(NBITS)) csa_p18(P[24], P[42], sp18);
  CSA_2 #(.NBITS(NBITS)) csa_p19(P[25], P[43], sp19);
  CSA_2 #(.NBITS(NBITS)) csa_p20(P[26], P[44], sp20);
  CSA_2 #(.NBITS(NBITS)) csa_p21(P[27], P[45], sp21);
  CSA_2 #(.NBITS(NBITS)) csa_p22(P[28], P[46], sp22);
  CSA_2 #(.NBITS(NBITS)) csa_p23(P[29], P[47], sp23);
  CSA_2 #(.NBITS(NBITS)) csa_p24(P[18], P[24], sp24);
  CSA_2 #(.NBITS(NBITS)) csa_p25(P[19], P[25], sp25);
  CSA_2 #(.NBITS(NBITS)) csa_p26(P[20], P[26], sp26);
  CSA_2 #(.NBITS(NBITS)) csa_p27(P[21], P[27], sp27);
  CSA_2 #(.NBITS(NBITS)) csa_p28(P[22], P[28], sp28);
  CSA_2 #(.NBITS(NBITS)) csa_p29(P[23], P[29], sp29);
  CSA_3 #(.NBITS(NBITS)) csa_p30(P[0], P[12], P[24], sp30);
  CSA_3 #(.NBITS(NBITS)) csa_p31(P[1], P[13], P[25], sp31);
  CSA_3 #(.NBITS(NBITS)) csa_p32(P[2], P[14], P[26], sp32);
  CSA_3 #(.NBITS(NBITS)) csa_p33(P[3], P[15], P[27], sp33);
  CSA_3 #(.NBITS(NBITS)) csa_p34(P[4], P[16], P[28], sp34);
  CSA_3 #(.NBITS(NBITS)) csa_p35(P[5], P[17], P[29], sp35);
  assign sn6 = P[36];
  assign sn7 = P[37];
  assign sn8 = P[38];
  assign sn9 = P[39];
  assign sn10 = P[40];
  assign sn11 = P[41];
  CSA_2 #(.NBITS(NBITS)) csa_n18(P[12], P[18], sn18);
  CSA_2 #(.NBITS(NBITS)) csa_n19(P[13], P[19], sn19);
  CSA_2 #(.NBITS(NBITS)) csa_n20(P[14], P[20], sn20);
  CSA_2 #(.NBITS(NBITS)) csa_n21(P[15], P[21], sn21);
  CSA_2 #(.NBITS(NBITS)) csa_n22(P[16], P[22], sn22);
  CSA_2 #(.NBITS(NBITS)) csa_n23(P[17], P[23], sn23);
  CSA_2 #(.NBITS(NBITS)) csa_n24(P[12], P[30], sn24);
  CSA_2 #(.NBITS(NBITS)) csa_n25(P[13], P[31], sn25);
  CSA_2 #(.NBITS(NBITS)) csa_n26(P[14], P[32], sn26);
  CSA_2 #(.NBITS(NBITS)) csa_n27(P[15], P[33], sn27);
  CSA_2 #(.NBITS(NBITS)) csa_n28(P[16], P[34], sn28);
  CSA_2 #(.NBITS(NBITS)) csa_n29(P[17], P[35], sn29);
  CSA_2 #(.NBITS(NBITS)) csa_n30(P[18], P[42], sn30);
  CSA_2 #(.NBITS(NBITS)) csa_n31(P[19], P[43], sn31);
  CSA_2 #(.NBITS(NBITS)) csa_n32(P[20], P[44], sn32);
  CSA_2 #(.NBITS(NBITS)) csa_n33(P[21], P[45], sn33);
  CSA_2 #(.NBITS(NBITS)) csa_n34(P[22], P[46], sn34);
  CSA_2 #(.NBITS(NBITS)) csa_n35(P[23], P[47], sn35);
  assign soma[0] = sp0;
  assign soma[1] = sp1;
  assign soma[2] = sp2;
  assign soma[3] = sp3;
  assign soma[4] = sp4;
  assign soma[5] = sp5;
  assign soma[6] = sp6 - sn6;
  assign soma[7] = sp7 - sn7;
  assign soma[8] = sp8 - sn8;
  assign soma[9] = sp9 - sn9;
  assign soma[10] = sp10 - sn10;
  assign soma[11] = sp11 - sn11;
  assign soma[12] = sp12;
  assign soma[13] = sp13;
  assign soma[14] = sp14;
  assign soma[15] = sp15;
  assign soma[16] = sp16;
  assign soma[17] = sp17;
  assign soma[18] = sp18 - sn18;
  assign soma[19] = sp19 - sn19;
  assign soma[20] = sp20 - sn20;
  assign soma[21] = sp21 - sn21;
  assign soma[22] = sp22 - sn22;
  assign soma[23] = sp23 - sn23;
  assign soma[24] = sp24 - sn24;
  assign soma[25] = sp25 - sn25;
  assign soma[26] = sp26 - sn26;
  assign soma[27] = sp27 - sn27;
  assign soma[28] = sp28 - sn28;
  assign soma[29] = sp29 - sn29;
  assign soma[30] = sp30 - sn30;
  assign soma[31] = sp31 - sn31;
  assign soma[32] = sp32 - sn32;
  assign soma[33] = sp33 - sn33;
  assign soma[34] = sp34 - sn34;
  assign soma[35] = sp35 - sn35;
endmodule
