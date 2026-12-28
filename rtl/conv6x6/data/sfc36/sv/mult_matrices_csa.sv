module Transform #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 6,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 10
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
    parameter int HADAMARD_SIZE = 10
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
    parameter int HADAMARD_SIZE = 10
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*CONV_INPUT_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35, sp36, sp37, sp38, sp39, sp40, sp41, sp42, sp43, sp44, sp45, sp46, sp47, sp48, sp49, sp50, sp51, sp52, sp53, sp54, sp55, sp56, sp57, sp58, sp59, sp60, sp61, sp62, sp63, sp64, sp65, sp66, sp67, sp68, sp69, sp70, sp71, sp72, sp73, sp74, sp75, sp76, sp77, sp78, sp79;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35, sn36, sn37, sn38, sn39, sn40, sn41, sn42, sn43, sn44, sn45, sn46, sn47, sn48, sn49, sn50, sn51, sn52, sn53, sn54, sn55, sn56, sn57, sn58, sn59, sn60, sn61, sn62, sn63, sn64, sn65, sn66, sn67, sn68, sn69, sn70, sn71, sn72, sn73, sn74, sn75, sn76, sn77, sn78, sn79;

  CSA_6 #(.NBITS(NBITS)) csa_p0(P[1], P[2], P[3], P[4], P[5], P[6], sp0);
  CSA_2 #(.NBITS(NBITS)) csa_p1(P[1], P[2], sp1);
  CSA_2 #(.NBITS(NBITS)) csa_p2(P[5], P[6], sp2);
  CSA_2 #(.NBITS(NBITS)) csa_p3(P[1], P[6], sp3);
  CSA_2 #(.NBITS(NBITS)) csa_p4(P[1], P[4], sp4);
  CSA_2 #(.NBITS(NBITS)) csa_p5(P[3], P[6], sp5);
  CSA_2 #(.NBITS(NBITS)) csa_p6(P[1], P[4], sp6);
  CSA_3 #(.NBITS(NBITS)) csa_p7(P[1], P[3], P[5], sp7);
  assign sp8 = P[0];
  assign sp9 = P[7];
  CSA_6 #(.NBITS(NBITS)) csa_p10(P[9], P[10], P[11], P[12], P[13], P[14], sp10);
  CSA_2 #(.NBITS(NBITS)) csa_p11(P[9], P[10], sp11);
  CSA_2 #(.NBITS(NBITS)) csa_p12(P[13], P[14], sp12);
  CSA_2 #(.NBITS(NBITS)) csa_p13(P[9], P[14], sp13);
  CSA_2 #(.NBITS(NBITS)) csa_p14(P[9], P[12], sp14);
  CSA_2 #(.NBITS(NBITS)) csa_p15(P[11], P[14], sp15);
  CSA_2 #(.NBITS(NBITS)) csa_p16(P[9], P[12], sp16);
  CSA_3 #(.NBITS(NBITS)) csa_p17(P[9], P[11], P[13], sp17);
  assign sp18 = P[8];
  assign sp19 = P[15];
  CSA_6 #(.NBITS(NBITS)) csa_p20(P[17], P[18], P[19], P[20], P[21], P[22], sp20);
  CSA_2 #(.NBITS(NBITS)) csa_p21(P[17], P[18], sp21);
  CSA_2 #(.NBITS(NBITS)) csa_p22(P[21], P[22], sp22);
  CSA_2 #(.NBITS(NBITS)) csa_p23(P[17], P[22], sp23);
  CSA_2 #(.NBITS(NBITS)) csa_p24(P[17], P[20], sp24);
  CSA_2 #(.NBITS(NBITS)) csa_p25(P[19], P[22], sp25);
  CSA_2 #(.NBITS(NBITS)) csa_p26(P[17], P[20], sp26);
  CSA_3 #(.NBITS(NBITS)) csa_p27(P[17], P[19], P[21], sp27);
  assign sp28 = P[16];
  assign sp29 = P[23];
  CSA_6 #(.NBITS(NBITS)) csa_p30(P[25], P[26], P[27], P[28], P[29], P[30], sp30);
  CSA_2 #(.NBITS(NBITS)) csa_p31(P[25], P[26], sp31);
  CSA_2 #(.NBITS(NBITS)) csa_p32(P[29], P[30], sp32);
  CSA_2 #(.NBITS(NBITS)) csa_p33(P[25], P[30], sp33);
  CSA_2 #(.NBITS(NBITS)) csa_p34(P[25], P[28], sp34);
  CSA_2 #(.NBITS(NBITS)) csa_p35(P[27], P[30], sp35);
  CSA_2 #(.NBITS(NBITS)) csa_p36(P[25], P[28], sp36);
  CSA_3 #(.NBITS(NBITS)) csa_p37(P[25], P[27], P[29], sp37);
  assign sp38 = P[24];
  assign sp39 = P[31];
  CSA_6 #(.NBITS(NBITS)) csa_p40(P[33], P[34], P[35], P[36], P[37], P[38], sp40);
  CSA_2 #(.NBITS(NBITS)) csa_p41(P[33], P[34], sp41);
  CSA_2 #(.NBITS(NBITS)) csa_p42(P[37], P[38], sp42);
  CSA_2 #(.NBITS(NBITS)) csa_p43(P[33], P[38], sp43);
  CSA_2 #(.NBITS(NBITS)) csa_p44(P[33], P[36], sp44);
  CSA_2 #(.NBITS(NBITS)) csa_p45(P[35], P[38], sp45);
  CSA_2 #(.NBITS(NBITS)) csa_p46(P[33], P[36], sp46);
  CSA_3 #(.NBITS(NBITS)) csa_p47(P[33], P[35], P[37], sp47);
  assign sp48 = P[32];
  assign sp49 = P[39];
  CSA_6 #(.NBITS(NBITS)) csa_p50(P[41], P[42], P[43], P[44], P[45], P[46], sp50);
  CSA_2 #(.NBITS(NBITS)) csa_p51(P[41], P[42], sp51);
  CSA_2 #(.NBITS(NBITS)) csa_p52(P[45], P[46], sp52);
  CSA_2 #(.NBITS(NBITS)) csa_p53(P[41], P[46], sp53);
  CSA_2 #(.NBITS(NBITS)) csa_p54(P[41], P[44], sp54);
  CSA_2 #(.NBITS(NBITS)) csa_p55(P[43], P[46], sp55);
  CSA_2 #(.NBITS(NBITS)) csa_p56(P[41], P[44], sp56);
  CSA_3 #(.NBITS(NBITS)) csa_p57(P[41], P[43], P[45], sp57);
  assign sp58 = P[40];
  assign sp59 = P[47];
  CSA_6 #(.NBITS(NBITS)) csa_p60(P[49], P[50], P[51], P[52], P[53], P[54], sp60);
  CSA_2 #(.NBITS(NBITS)) csa_p61(P[49], P[50], sp61);
  CSA_2 #(.NBITS(NBITS)) csa_p62(P[53], P[54], sp62);
  CSA_2 #(.NBITS(NBITS)) csa_p63(P[49], P[54], sp63);
  CSA_2 #(.NBITS(NBITS)) csa_p64(P[49], P[52], sp64);
  CSA_2 #(.NBITS(NBITS)) csa_p65(P[51], P[54], sp65);
  CSA_2 #(.NBITS(NBITS)) csa_p66(P[49], P[52], sp66);
  CSA_3 #(.NBITS(NBITS)) csa_p67(P[49], P[51], P[53], sp67);
  assign sp68 = P[48];
  assign sp69 = P[55];
  CSA_6 #(.NBITS(NBITS)) csa_p70(P[57], P[58], P[59], P[60], P[61], P[62], sp70);
  CSA_2 #(.NBITS(NBITS)) csa_p71(P[57], P[58], sp71);
  CSA_2 #(.NBITS(NBITS)) csa_p72(P[61], P[62], sp72);
  CSA_2 #(.NBITS(NBITS)) csa_p73(P[57], P[62], sp73);
  CSA_2 #(.NBITS(NBITS)) csa_p74(P[57], P[60], sp74);
  CSA_2 #(.NBITS(NBITS)) csa_p75(P[59], P[62], sp75);
  CSA_2 #(.NBITS(NBITS)) csa_p76(P[57], P[60], sp76);
  CSA_3 #(.NBITS(NBITS)) csa_p77(P[57], P[59], P[61], sp77);
  assign sp78 = P[56];
  assign sp79 = P[63];
  CSA_2 #(.NBITS(NBITS)) csa_n1(P[4], P[5], sn1);
  CSA_2 #(.NBITS(NBITS)) csa_n2(P[2], P[3], sn2);
  CSA_2 #(.NBITS(NBITS)) csa_n3(P[3], P[4], sn3);
  CSA_2 #(.NBITS(NBITS)) csa_n4(P[3], P[6], sn4);
  CSA_2 #(.NBITS(NBITS)) csa_n5(P[2], P[5], sn5);
  CSA_2 #(.NBITS(NBITS)) csa_n6(P[2], P[5], sn6);
  CSA_3 #(.NBITS(NBITS)) csa_n7(P[2], P[4], P[6], sn7);
  assign sn8 = P[6];
  assign sn9 = P[1];
  CSA_2 #(.NBITS(NBITS)) csa_n11(P[12], P[13], sn11);
  CSA_2 #(.NBITS(NBITS)) csa_n12(P[10], P[11], sn12);
  CSA_2 #(.NBITS(NBITS)) csa_n13(P[11], P[12], sn13);
  CSA_2 #(.NBITS(NBITS)) csa_n14(P[11], P[14], sn14);
  CSA_2 #(.NBITS(NBITS)) csa_n15(P[10], P[13], sn15);
  CSA_2 #(.NBITS(NBITS)) csa_n16(P[10], P[13], sn16);
  CSA_3 #(.NBITS(NBITS)) csa_n17(P[10], P[12], P[14], sn17);
  assign sn18 = P[14];
  assign sn19 = P[9];
  CSA_2 #(.NBITS(NBITS)) csa_n21(P[20], P[21], sn21);
  CSA_2 #(.NBITS(NBITS)) csa_n22(P[18], P[19], sn22);
  CSA_2 #(.NBITS(NBITS)) csa_n23(P[19], P[20], sn23);
  CSA_2 #(.NBITS(NBITS)) csa_n24(P[19], P[22], sn24);
  CSA_2 #(.NBITS(NBITS)) csa_n25(P[18], P[21], sn25);
  CSA_2 #(.NBITS(NBITS)) csa_n26(P[18], P[21], sn26);
  CSA_3 #(.NBITS(NBITS)) csa_n27(P[18], P[20], P[22], sn27);
  assign sn28 = P[22];
  assign sn29 = P[17];
  CSA_2 #(.NBITS(NBITS)) csa_n31(P[28], P[29], sn31);
  CSA_2 #(.NBITS(NBITS)) csa_n32(P[26], P[27], sn32);
  CSA_2 #(.NBITS(NBITS)) csa_n33(P[27], P[28], sn33);
  CSA_2 #(.NBITS(NBITS)) csa_n34(P[27], P[30], sn34);
  CSA_2 #(.NBITS(NBITS)) csa_n35(P[26], P[29], sn35);
  CSA_2 #(.NBITS(NBITS)) csa_n36(P[26], P[29], sn36);
  CSA_3 #(.NBITS(NBITS)) csa_n37(P[26], P[28], P[30], sn37);
  assign sn38 = P[30];
  assign sn39 = P[25];
  CSA_2 #(.NBITS(NBITS)) csa_n41(P[36], P[37], sn41);
  CSA_2 #(.NBITS(NBITS)) csa_n42(P[34], P[35], sn42);
  CSA_2 #(.NBITS(NBITS)) csa_n43(P[35], P[36], sn43);
  CSA_2 #(.NBITS(NBITS)) csa_n44(P[35], P[38], sn44);
  CSA_2 #(.NBITS(NBITS)) csa_n45(P[34], P[37], sn45);
  CSA_2 #(.NBITS(NBITS)) csa_n46(P[34], P[37], sn46);
  CSA_3 #(.NBITS(NBITS)) csa_n47(P[34], P[36], P[38], sn47);
  assign sn48 = P[38];
  assign sn49 = P[33];
  CSA_2 #(.NBITS(NBITS)) csa_n51(P[44], P[45], sn51);
  CSA_2 #(.NBITS(NBITS)) csa_n52(P[42], P[43], sn52);
  CSA_2 #(.NBITS(NBITS)) csa_n53(P[43], P[44], sn53);
  CSA_2 #(.NBITS(NBITS)) csa_n54(P[43], P[46], sn54);
  CSA_2 #(.NBITS(NBITS)) csa_n55(P[42], P[45], sn55);
  CSA_2 #(.NBITS(NBITS)) csa_n56(P[42], P[45], sn56);
  CSA_3 #(.NBITS(NBITS)) csa_n57(P[42], P[44], P[46], sn57);
  assign sn58 = P[46];
  assign sn59 = P[41];
  CSA_2 #(.NBITS(NBITS)) csa_n61(P[52], P[53], sn61);
  CSA_2 #(.NBITS(NBITS)) csa_n62(P[50], P[51], sn62);
  CSA_2 #(.NBITS(NBITS)) csa_n63(P[51], P[52], sn63);
  CSA_2 #(.NBITS(NBITS)) csa_n64(P[51], P[54], sn64);
  CSA_2 #(.NBITS(NBITS)) csa_n65(P[50], P[53], sn65);
  CSA_2 #(.NBITS(NBITS)) csa_n66(P[50], P[53], sn66);
  CSA_3 #(.NBITS(NBITS)) csa_n67(P[50], P[52], P[54], sn67);
  assign sn68 = P[54];
  assign sn69 = P[49];
  CSA_2 #(.NBITS(NBITS)) csa_n71(P[60], P[61], sn71);
  CSA_2 #(.NBITS(NBITS)) csa_n72(P[58], P[59], sn72);
  CSA_2 #(.NBITS(NBITS)) csa_n73(P[59], P[60], sn73);
  CSA_2 #(.NBITS(NBITS)) csa_n74(P[59], P[62], sn74);
  CSA_2 #(.NBITS(NBITS)) csa_n75(P[58], P[61], sn75);
  CSA_2 #(.NBITS(NBITS)) csa_n76(P[58], P[61], sn76);
  CSA_3 #(.NBITS(NBITS)) csa_n77(P[58], P[60], P[62], sn77);
  assign sn78 = P[62];
  assign sn79 = P[57];
  assign soma[0] = sp0;
  assign soma[1] = sp1 - sn1;
  assign soma[2] = sp2 - sn2;
  assign soma[3] = sp3 - sn3;
  assign soma[4] = sp4 - sn4;
  assign soma[5] = sp5 - sn5;
  assign soma[6] = sp6 - sn6;
  assign soma[7] = sp7 - sn7;
  assign soma[8] = sp8 - sn8;
  assign soma[9] = sp9 - sn9;
  assign soma[10] = sp10;
  assign soma[11] = sp11 - sn11;
  assign soma[12] = sp12 - sn12;
  assign soma[13] = sp13 - sn13;
  assign soma[14] = sp14 - sn14;
  assign soma[15] = sp15 - sn15;
  assign soma[16] = sp16 - sn16;
  assign soma[17] = sp17 - sn17;
  assign soma[18] = sp18 - sn18;
  assign soma[19] = sp19 - sn19;
  assign soma[20] = sp20;
  assign soma[21] = sp21 - sn21;
  assign soma[22] = sp22 - sn22;
  assign soma[23] = sp23 - sn23;
  assign soma[24] = sp24 - sn24;
  assign soma[25] = sp25 - sn25;
  assign soma[26] = sp26 - sn26;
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
  assign soma[37] = sp37 - sn37;
  assign soma[38] = sp38 - sn38;
  assign soma[39] = sp39 - sn39;
  assign soma[40] = sp40;
  assign soma[41] = sp41 - sn41;
  assign soma[42] = sp42 - sn42;
  assign soma[43] = sp43 - sn43;
  assign soma[44] = sp44 - sn44;
  assign soma[45] = sp45 - sn45;
  assign soma[46] = sp46 - sn46;
  assign soma[47] = sp47 - sn47;
  assign soma[48] = sp48 - sn48;
  assign soma[49] = sp49 - sn49;
  assign soma[50] = sp50;
  assign soma[51] = sp51 - sn51;
  assign soma[52] = sp52 - sn52;
  assign soma[53] = sp53 - sn53;
  assign soma[54] = sp54 - sn54;
  assign soma[55] = sp55 - sn55;
  assign soma[56] = sp56 - sn56;
  assign soma[57] = sp57 - sn57;
  assign soma[58] = sp58 - sn58;
  assign soma[59] = sp59 - sn59;
  assign soma[60] = sp60;
  assign soma[61] = sp61 - sn61;
  assign soma[62] = sp62 - sn62;
  assign soma[63] = sp63 - sn63;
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
  assign soma[74] = sp74 - sn74;
  assign soma[75] = sp75 - sn75;
  assign soma[76] = sp76 - sn76;
  assign soma[77] = sp77 - sn77;
  assign soma[78] = sp78 - sn78;
  assign soma[79] = sp79 - sn79;
endmodule

module MatrixC1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 10
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [HADAMARD_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35, sp36, sp37, sp38, sp39, sp40, sp41, sp42, sp43, sp44, sp45, sp46, sp47, sp48, sp49, sp50, sp51, sp52, sp53, sp54, sp55, sp56, sp57, sp58, sp59, sp60, sp61, sp62, sp63, sp64, sp65, sp66, sp67, sp68, sp69, sp70, sp71, sp72, sp73, sp74, sp75, sp76, sp77, sp78, sp79, sp80, sp81, sp82, sp83, sp84, sp85, sp86, sp87, sp88, sp89, sp90, sp91, sp92, sp93, sp94, sp95, sp96, sp97, sp98, sp99;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35, sn36, sn37, sn38, sn39, sn40, sn41, sn42, sn43, sn44, sn45, sn46, sn47, sn48, sn49, sn50, sn51, sn52, sn53, sn54, sn55, sn56, sn57, sn58, sn59, sn60, sn61, sn62, sn63, sn64, sn65, sn66, sn67, sn68, sn69, sn70, sn71, sn72, sn73, sn74, sn75, sn76, sn77, sn78, sn79, sn80, sn81, sn82, sn83, sn84, sn85, sn86, sn87, sn88, sn89, sn90, sn91, sn92, sn93, sn94, sn95, sn96, sn97, sn98, sn99;

  CSA_6 #(.NBITS(NBITS)) csa_p0(P[10], P[20], P[30], P[40], P[50], P[60], sp0);
  CSA_6 #(.NBITS(NBITS)) csa_p1(P[11], P[21], P[31], P[41], P[51], P[61], sp1);
  CSA_6 #(.NBITS(NBITS)) csa_p2(P[12], P[22], P[32], P[42], P[52], P[62], sp2);
  CSA_6 #(.NBITS(NBITS)) csa_p3(P[13], P[23], P[33], P[43], P[53], P[63], sp3);
  CSA_6 #(.NBITS(NBITS)) csa_p4(P[14], P[24], P[34], P[44], P[54], P[64], sp4);
  CSA_6 #(.NBITS(NBITS)) csa_p5(P[15], P[25], P[35], P[45], P[55], P[65], sp5);
  CSA_6 #(.NBITS(NBITS)) csa_p6(P[16], P[26], P[36], P[46], P[56], P[66], sp6);
  CSA_6 #(.NBITS(NBITS)) csa_p7(P[17], P[27], P[37], P[47], P[57], P[67], sp7);
  CSA_6 #(.NBITS(NBITS)) csa_p8(P[18], P[28], P[38], P[48], P[58], P[68], sp8);
  CSA_6 #(.NBITS(NBITS)) csa_p9(P[19], P[29], P[39], P[49], P[59], P[69], sp9);
  CSA_2 #(.NBITS(NBITS)) csa_p10(P[10], P[20], sp10);
  CSA_2 #(.NBITS(NBITS)) csa_p11(P[11], P[21], sp11);
  CSA_2 #(.NBITS(NBITS)) csa_p12(P[12], P[22], sp12);
  CSA_2 #(.NBITS(NBITS)) csa_p13(P[13], P[23], sp13);
  CSA_2 #(.NBITS(NBITS)) csa_p14(P[14], P[24], sp14);
  CSA_2 #(.NBITS(NBITS)) csa_p15(P[15], P[25], sp15);
  CSA_2 #(.NBITS(NBITS)) csa_p16(P[16], P[26], sp16);
  CSA_2 #(.NBITS(NBITS)) csa_p17(P[17], P[27], sp17);
  CSA_2 #(.NBITS(NBITS)) csa_p18(P[18], P[28], sp18);
  CSA_2 #(.NBITS(NBITS)) csa_p19(P[19], P[29], sp19);
  CSA_2 #(.NBITS(NBITS)) csa_p20(P[50], P[60], sp20);
  CSA_2 #(.NBITS(NBITS)) csa_p21(P[51], P[61], sp21);
  CSA_2 #(.NBITS(NBITS)) csa_p22(P[52], P[62], sp22);
  CSA_2 #(.NBITS(NBITS)) csa_p23(P[53], P[63], sp23);
  CSA_2 #(.NBITS(NBITS)) csa_p24(P[54], P[64], sp24);
  CSA_2 #(.NBITS(NBITS)) csa_p25(P[55], P[65], sp25);
  CSA_2 #(.NBITS(NBITS)) csa_p26(P[56], P[66], sp26);
  CSA_2 #(.NBITS(NBITS)) csa_p27(P[57], P[67], sp27);
  CSA_2 #(.NBITS(NBITS)) csa_p28(P[58], P[68], sp28);
  CSA_2 #(.NBITS(NBITS)) csa_p29(P[59], P[69], sp29);
  CSA_2 #(.NBITS(NBITS)) csa_p30(P[10], P[60], sp30);
  CSA_2 #(.NBITS(NBITS)) csa_p31(P[11], P[61], sp31);
  CSA_2 #(.NBITS(NBITS)) csa_p32(P[12], P[62], sp32);
  CSA_2 #(.NBITS(NBITS)) csa_p33(P[13], P[63], sp33);
  CSA_2 #(.NBITS(NBITS)) csa_p34(P[14], P[64], sp34);
  CSA_2 #(.NBITS(NBITS)) csa_p35(P[15], P[65], sp35);
  CSA_2 #(.NBITS(NBITS)) csa_p36(P[16], P[66], sp36);
  CSA_2 #(.NBITS(NBITS)) csa_p37(P[17], P[67], sp37);
  CSA_2 #(.NBITS(NBITS)) csa_p38(P[18], P[68], sp38);
  CSA_2 #(.NBITS(NBITS)) csa_p39(P[19], P[69], sp39);
  CSA_2 #(.NBITS(NBITS)) csa_p40(P[10], P[40], sp40);
  CSA_2 #(.NBITS(NBITS)) csa_p41(P[11], P[41], sp41);
  CSA_2 #(.NBITS(NBITS)) csa_p42(P[12], P[42], sp42);
  CSA_2 #(.NBITS(NBITS)) csa_p43(P[13], P[43], sp43);
  CSA_2 #(.NBITS(NBITS)) csa_p44(P[14], P[44], sp44);
  CSA_2 #(.NBITS(NBITS)) csa_p45(P[15], P[45], sp45);
  CSA_2 #(.NBITS(NBITS)) csa_p46(P[16], P[46], sp46);
  CSA_2 #(.NBITS(NBITS)) csa_p47(P[17], P[47], sp47);
  CSA_2 #(.NBITS(NBITS)) csa_p48(P[18], P[48], sp48);
  CSA_2 #(.NBITS(NBITS)) csa_p49(P[19], P[49], sp49);
  CSA_2 #(.NBITS(NBITS)) csa_p50(P[30], P[60], sp50);
  CSA_2 #(.NBITS(NBITS)) csa_p51(P[31], P[61], sp51);
  CSA_2 #(.NBITS(NBITS)) csa_p52(P[32], P[62], sp52);
  CSA_2 #(.NBITS(NBITS)) csa_p53(P[33], P[63], sp53);
  CSA_2 #(.NBITS(NBITS)) csa_p54(P[34], P[64], sp54);
  CSA_2 #(.NBITS(NBITS)) csa_p55(P[35], P[65], sp55);
  CSA_2 #(.NBITS(NBITS)) csa_p56(P[36], P[66], sp56);
  CSA_2 #(.NBITS(NBITS)) csa_p57(P[37], P[67], sp57);
  CSA_2 #(.NBITS(NBITS)) csa_p58(P[38], P[68], sp58);
  CSA_2 #(.NBITS(NBITS)) csa_p59(P[39], P[69], sp59);
  CSA_2 #(.NBITS(NBITS)) csa_p60(P[10], P[40], sp60);
  CSA_2 #(.NBITS(NBITS)) csa_p61(P[11], P[41], sp61);
  CSA_2 #(.NBITS(NBITS)) csa_p62(P[12], P[42], sp62);
  CSA_2 #(.NBITS(NBITS)) csa_p63(P[13], P[43], sp63);
  CSA_2 #(.NBITS(NBITS)) csa_p64(P[14], P[44], sp64);
  CSA_2 #(.NBITS(NBITS)) csa_p65(P[15], P[45], sp65);
  CSA_2 #(.NBITS(NBITS)) csa_p66(P[16], P[46], sp66);
  CSA_2 #(.NBITS(NBITS)) csa_p67(P[17], P[47], sp67);
  CSA_2 #(.NBITS(NBITS)) csa_p68(P[18], P[48], sp68);
  CSA_2 #(.NBITS(NBITS)) csa_p69(P[19], P[49], sp69);
  CSA_3 #(.NBITS(NBITS)) csa_p70(P[10], P[30], P[50], sp70);
  CSA_3 #(.NBITS(NBITS)) csa_p71(P[11], P[31], P[51], sp71);
  CSA_3 #(.NBITS(NBITS)) csa_p72(P[12], P[32], P[52], sp72);
  CSA_3 #(.NBITS(NBITS)) csa_p73(P[13], P[33], P[53], sp73);
  CSA_3 #(.NBITS(NBITS)) csa_p74(P[14], P[34], P[54], sp74);
  CSA_3 #(.NBITS(NBITS)) csa_p75(P[15], P[35], P[55], sp75);
  CSA_3 #(.NBITS(NBITS)) csa_p76(P[16], P[36], P[56], sp76);
  CSA_3 #(.NBITS(NBITS)) csa_p77(P[17], P[37], P[57], sp77);
  CSA_3 #(.NBITS(NBITS)) csa_p78(P[18], P[38], P[58], sp78);
  CSA_3 #(.NBITS(NBITS)) csa_p79(P[19], P[39], P[59], sp79);
  assign sp80 = P[0];
  assign sp81 = P[1];
  assign sp82 = P[2];
  assign sp83 = P[3];
  assign sp84 = P[4];
  assign sp85 = P[5];
  assign sp86 = P[6];
  assign sp87 = P[7];
  assign sp88 = P[8];
  assign sp89 = P[9];
  assign sp90 = P[70];
  assign sp91 = P[71];
  assign sp92 = P[72];
  assign sp93 = P[73];
  assign sp94 = P[74];
  assign sp95 = P[75];
  assign sp96 = P[76];
  assign sp97 = P[77];
  assign sp98 = P[78];
  assign sp99 = P[79];
  CSA_2 #(.NBITS(NBITS)) csa_n10(P[40], P[50], sn10);
  CSA_2 #(.NBITS(NBITS)) csa_n11(P[41], P[51], sn11);
  CSA_2 #(.NBITS(NBITS)) csa_n12(P[42], P[52], sn12);
  CSA_2 #(.NBITS(NBITS)) csa_n13(P[43], P[53], sn13);
  CSA_2 #(.NBITS(NBITS)) csa_n14(P[44], P[54], sn14);
  CSA_2 #(.NBITS(NBITS)) csa_n15(P[45], P[55], sn15);
  CSA_2 #(.NBITS(NBITS)) csa_n16(P[46], P[56], sn16);
  CSA_2 #(.NBITS(NBITS)) csa_n17(P[47], P[57], sn17);
  CSA_2 #(.NBITS(NBITS)) csa_n18(P[48], P[58], sn18);
  CSA_2 #(.NBITS(NBITS)) csa_n19(P[49], P[59], sn19);
  CSA_2 #(.NBITS(NBITS)) csa_n20(P[20], P[30], sn20);
  CSA_2 #(.NBITS(NBITS)) csa_n21(P[21], P[31], sn21);
  CSA_2 #(.NBITS(NBITS)) csa_n22(P[22], P[32], sn22);
  CSA_2 #(.NBITS(NBITS)) csa_n23(P[23], P[33], sn23);
  CSA_2 #(.NBITS(NBITS)) csa_n24(P[24], P[34], sn24);
  CSA_2 #(.NBITS(NBITS)) csa_n25(P[25], P[35], sn25);
  CSA_2 #(.NBITS(NBITS)) csa_n26(P[26], P[36], sn26);
  CSA_2 #(.NBITS(NBITS)) csa_n27(P[27], P[37], sn27);
  CSA_2 #(.NBITS(NBITS)) csa_n28(P[28], P[38], sn28);
  CSA_2 #(.NBITS(NBITS)) csa_n29(P[29], P[39], sn29);
  CSA_2 #(.NBITS(NBITS)) csa_n30(P[30], P[40], sn30);
  CSA_2 #(.NBITS(NBITS)) csa_n31(P[31], P[41], sn31);
  CSA_2 #(.NBITS(NBITS)) csa_n32(P[32], P[42], sn32);
  CSA_2 #(.NBITS(NBITS)) csa_n33(P[33], P[43], sn33);
  CSA_2 #(.NBITS(NBITS)) csa_n34(P[34], P[44], sn34);
  CSA_2 #(.NBITS(NBITS)) csa_n35(P[35], P[45], sn35);
  CSA_2 #(.NBITS(NBITS)) csa_n36(P[36], P[46], sn36);
  CSA_2 #(.NBITS(NBITS)) csa_n37(P[37], P[47], sn37);
  CSA_2 #(.NBITS(NBITS)) csa_n38(P[38], P[48], sn38);
  CSA_2 #(.NBITS(NBITS)) csa_n39(P[39], P[49], sn39);
  CSA_2 #(.NBITS(NBITS)) csa_n40(P[30], P[60], sn40);
  CSA_2 #(.NBITS(NBITS)) csa_n41(P[31], P[61], sn41);
  CSA_2 #(.NBITS(NBITS)) csa_n42(P[32], P[62], sn42);
  CSA_2 #(.NBITS(NBITS)) csa_n43(P[33], P[63], sn43);
  CSA_2 #(.NBITS(NBITS)) csa_n44(P[34], P[64], sn44);
  CSA_2 #(.NBITS(NBITS)) csa_n45(P[35], P[65], sn45);
  CSA_2 #(.NBITS(NBITS)) csa_n46(P[36], P[66], sn46);
  CSA_2 #(.NBITS(NBITS)) csa_n47(P[37], P[67], sn47);
  CSA_2 #(.NBITS(NBITS)) csa_n48(P[38], P[68], sn48);
  CSA_2 #(.NBITS(NBITS)) csa_n49(P[39], P[69], sn49);
  CSA_2 #(.NBITS(NBITS)) csa_n50(P[20], P[50], sn50);
  CSA_2 #(.NBITS(NBITS)) csa_n51(P[21], P[51], sn51);
  CSA_2 #(.NBITS(NBITS)) csa_n52(P[22], P[52], sn52);
  CSA_2 #(.NBITS(NBITS)) csa_n53(P[23], P[53], sn53);
  CSA_2 #(.NBITS(NBITS)) csa_n54(P[24], P[54], sn54);
  CSA_2 #(.NBITS(NBITS)) csa_n55(P[25], P[55], sn55);
  CSA_2 #(.NBITS(NBITS)) csa_n56(P[26], P[56], sn56);
  CSA_2 #(.NBITS(NBITS)) csa_n57(P[27], P[57], sn57);
  CSA_2 #(.NBITS(NBITS)) csa_n58(P[28], P[58], sn58);
  CSA_2 #(.NBITS(NBITS)) csa_n59(P[29], P[59], sn59);
  CSA_2 #(.NBITS(NBITS)) csa_n60(P[20], P[50], sn60);
  CSA_2 #(.NBITS(NBITS)) csa_n61(P[21], P[51], sn61);
  CSA_2 #(.NBITS(NBITS)) csa_n62(P[22], P[52], sn62);
  CSA_2 #(.NBITS(NBITS)) csa_n63(P[23], P[53], sn63);
  CSA_2 #(.NBITS(NBITS)) csa_n64(P[24], P[54], sn64);
  CSA_2 #(.NBITS(NBITS)) csa_n65(P[25], P[55], sn65);
  CSA_2 #(.NBITS(NBITS)) csa_n66(P[26], P[56], sn66);
  CSA_2 #(.NBITS(NBITS)) csa_n67(P[27], P[57], sn67);
  CSA_2 #(.NBITS(NBITS)) csa_n68(P[28], P[58], sn68);
  CSA_2 #(.NBITS(NBITS)) csa_n69(P[29], P[59], sn69);
  CSA_3 #(.NBITS(NBITS)) csa_n70(P[20], P[40], P[60], sn70);
  CSA_3 #(.NBITS(NBITS)) csa_n71(P[21], P[41], P[61], sn71);
  CSA_3 #(.NBITS(NBITS)) csa_n72(P[22], P[42], P[62], sn72);
  CSA_3 #(.NBITS(NBITS)) csa_n73(P[23], P[43], P[63], sn73);
  CSA_3 #(.NBITS(NBITS)) csa_n74(P[24], P[44], P[64], sn74);
  CSA_3 #(.NBITS(NBITS)) csa_n75(P[25], P[45], P[65], sn75);
  CSA_3 #(.NBITS(NBITS)) csa_n76(P[26], P[46], P[66], sn76);
  CSA_3 #(.NBITS(NBITS)) csa_n77(P[27], P[47], P[67], sn77);
  CSA_3 #(.NBITS(NBITS)) csa_n78(P[28], P[48], P[68], sn78);
  CSA_3 #(.NBITS(NBITS)) csa_n79(P[29], P[49], P[69], sn79);
  assign sn80 = P[60];
  assign sn81 = P[61];
  assign sn82 = P[62];
  assign sn83 = P[63];
  assign sn84 = P[64];
  assign sn85 = P[65];
  assign sn86 = P[66];
  assign sn87 = P[67];
  assign sn88 = P[68];
  assign sn89 = P[69];
  assign sn90 = P[10];
  assign sn91 = P[11];
  assign sn92 = P[12];
  assign sn93 = P[13];
  assign sn94 = P[14];
  assign sn95 = P[15];
  assign sn96 = P[16];
  assign sn97 = P[17];
  assign sn98 = P[18];
  assign sn99 = P[19];
  assign soma[0] = sp0;
  assign soma[1] = sp1;
  assign soma[2] = sp2;
  assign soma[3] = sp3;
  assign soma[4] = sp4;
  assign soma[5] = sp5;
  assign soma[6] = sp6;
  assign soma[7] = sp7;
  assign soma[8] = sp8;
  assign soma[9] = sp9;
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
  assign soma[44] = sp44 - sn44;
  assign soma[45] = sp45 - sn45;
  assign soma[46] = sp46 - sn46;
  assign soma[47] = sp47 - sn47;
  assign soma[48] = sp48 - sn48;
  assign soma[49] = sp49 - sn49;
  assign soma[50] = sp50 - sn50;
  assign soma[51] = sp51 - sn51;
  assign soma[52] = sp52 - sn52;
  assign soma[53] = sp53 - sn53;
  assign soma[54] = sp54 - sn54;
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
  assign soma[88] = sp88 - sn88;
  assign soma[89] = sp89 - sn89;
  assign soma[90] = sp90 - sn90;
  assign soma[91] = sp91 - sn91;
  assign soma[92] = sp92 - sn92;
  assign soma[93] = sp93 - sn93;
  assign soma[94] = sp94 - sn94;
  assign soma[95] = sp95 - sn95;
  assign soma[96] = sp96 - sn96;
  assign soma[97] = sp97 - sn97;
  assign soma[98] = sp98 - sn98;
  assign soma[99] = sp99 - sn99;
endmodule

module MatrixA1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 10
  ) (
    input  logic [NBITS-1:0] P [HADAMARD_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35, sp36, sp37, sp38, sp39, sp40, sp41, sp42, sp43, sp44, sp45, sp46, sp47, sp48, sp49, sp50, sp51, sp52, sp53, sp54, sp55, sp56, sp57, sp58, sp59;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35, sn36, sn37, sn38, sn39, sn40, sn41, sn42, sn43, sn44, sn45, sn46, sn47, sn48, sn49, sn50, sn51, sn52, sn53, sn54, sn55, sn56, sn57, sn58, sn59;

  CSA_5 #(.NBITS(NBITS)) csa_p0(P[0], P[1] <<< 1, P[4], P[5], P[8], sp0);
  CSA_6 #(.NBITS(NBITS)) csa_p1(P[0], P[1], P[2], P[5], P[6], P[7], sp1);
  CSA_4 #(.NBITS(NBITS)) csa_p2(P[0], P[2] <<< 1, P[4], P[6], sp2);
  CSA_6 #(.NBITS(NBITS)) csa_p3(P[0], P[2], P[3], P[4], P[5], P[7], sp3);
  CSA_4 #(.NBITS(NBITS)) csa_p4(P[0], P[3] <<< 1, P[5], P[6], sp4);
  CSA_7 #(.NBITS(NBITS)) csa_p5(P[0], P[1], P[3], P[4], P[6], P[7], P[9], sp5);
  CSA_5 #(.NBITS(NBITS)) csa_p6(P[10], P[11] <<< 1, P[14], P[15], P[18], sp6);
  CSA_6 #(.NBITS(NBITS)) csa_p7(P[10], P[11], P[12], P[15], P[16], P[17], sp7);
  CSA_4 #(.NBITS(NBITS)) csa_p8(P[10], P[12] <<< 1, P[14], P[16], sp8);
  CSA_6 #(.NBITS(NBITS)) csa_p9(P[10], P[12], P[13], P[14], P[15], P[17], sp9);
  CSA_4 #(.NBITS(NBITS)) csa_p10(P[10], P[13] <<< 1, P[15], P[16], sp10);
  CSA_7 #(.NBITS(NBITS)) csa_p11(P[10], P[11], P[13], P[14], P[16], P[17], P[19], sp11);
  CSA_5 #(.NBITS(NBITS)) csa_p12(P[20], P[21] <<< 1, P[24], P[25], P[28], sp12);
  CSA_6 #(.NBITS(NBITS)) csa_p13(P[20], P[21], P[22], P[25], P[26], P[27], sp13);
  CSA_4 #(.NBITS(NBITS)) csa_p14(P[20], P[22] <<< 1, P[24], P[26], sp14);
  CSA_6 #(.NBITS(NBITS)) csa_p15(P[20], P[22], P[23], P[24], P[25], P[27], sp15);
  CSA_4 #(.NBITS(NBITS)) csa_p16(P[20], P[23] <<< 1, P[25], P[26], sp16);
  CSA_7 #(.NBITS(NBITS)) csa_p17(P[20], P[21], P[23], P[24], P[26], P[27], P[29], sp17);
  CSA_5 #(.NBITS(NBITS)) csa_p18(P[30], P[31] <<< 1, P[34], P[35], P[38], sp18);
  CSA_6 #(.NBITS(NBITS)) csa_p19(P[30], P[31], P[32], P[35], P[36], P[37], sp19);
  CSA_4 #(.NBITS(NBITS)) csa_p20(P[30], P[32] <<< 1, P[34], P[36], sp20);
  CSA_6 #(.NBITS(NBITS)) csa_p21(P[30], P[32], P[33], P[34], P[35], P[37], sp21);
  CSA_4 #(.NBITS(NBITS)) csa_p22(P[30], P[33] <<< 1, P[35], P[36], sp22);
  CSA_7 #(.NBITS(NBITS)) csa_p23(P[30], P[31], P[33], P[34], P[36], P[37], P[39], sp23);
  CSA_5 #(.NBITS(NBITS)) csa_p24(P[40], P[41] <<< 1, P[44], P[45], P[48], sp24);
  CSA_6 #(.NBITS(NBITS)) csa_p25(P[40], P[41], P[42], P[45], P[46], P[47], sp25);
  CSA_4 #(.NBITS(NBITS)) csa_p26(P[40], P[42] <<< 1, P[44], P[46], sp26);
  CSA_6 #(.NBITS(NBITS)) csa_p27(P[40], P[42], P[43], P[44], P[45], P[47], sp27);
  CSA_4 #(.NBITS(NBITS)) csa_p28(P[40], P[43] <<< 1, P[45], P[46], sp28);
  CSA_7 #(.NBITS(NBITS)) csa_p29(P[40], P[41], P[43], P[44], P[46], P[47], P[49], sp29);
  CSA_5 #(.NBITS(NBITS)) csa_p30(P[50], P[51] <<< 1, P[54], P[55], P[58], sp30);
  CSA_6 #(.NBITS(NBITS)) csa_p31(P[50], P[51], P[52], P[55], P[56], P[57], sp31);
  CSA_4 #(.NBITS(NBITS)) csa_p32(P[50], P[52] <<< 1, P[54], P[56], sp32);
  CSA_6 #(.NBITS(NBITS)) csa_p33(P[50], P[52], P[53], P[54], P[55], P[57], sp33);
  CSA_4 #(.NBITS(NBITS)) csa_p34(P[50], P[53] <<< 1, P[55], P[56], sp34);
  CSA_7 #(.NBITS(NBITS)) csa_p35(P[50], P[51], P[53], P[54], P[56], P[57], P[59], sp35);
  CSA_5 #(.NBITS(NBITS)) csa_p36(P[60], P[61] <<< 1, P[64], P[65], P[68], sp36);
  CSA_6 #(.NBITS(NBITS)) csa_p37(P[60], P[61], P[62], P[65], P[66], P[67], sp37);
  CSA_4 #(.NBITS(NBITS)) csa_p38(P[60], P[62] <<< 1, P[64], P[66], sp38);
  CSA_6 #(.NBITS(NBITS)) csa_p39(P[60], P[62], P[63], P[64], P[65], P[67], sp39);
  CSA_4 #(.NBITS(NBITS)) csa_p40(P[60], P[63] <<< 1, P[65], P[66], sp40);
  CSA_7 #(.NBITS(NBITS)) csa_p41(P[60], P[61], P[63], P[64], P[66], P[67], P[69], sp41);
  CSA_5 #(.NBITS(NBITS)) csa_p42(P[70], P[71] <<< 1, P[74], P[75], P[78], sp42);
  CSA_6 #(.NBITS(NBITS)) csa_p43(P[70], P[71], P[72], P[75], P[76], P[77], sp43);
  CSA_4 #(.NBITS(NBITS)) csa_p44(P[70], P[72] <<< 1, P[74], P[76], sp44);
  CSA_6 #(.NBITS(NBITS)) csa_p45(P[70], P[72], P[73], P[74], P[75], P[77], sp45);
  CSA_4 #(.NBITS(NBITS)) csa_p46(P[70], P[73] <<< 1, P[75], P[76], sp46);
  CSA_7 #(.NBITS(NBITS)) csa_p47(P[70], P[71], P[73], P[74], P[76], P[77], P[79], sp47);
  CSA_5 #(.NBITS(NBITS)) csa_p48(P[80], P[81] <<< 1, P[84], P[85], P[88], sp48);
  CSA_6 #(.NBITS(NBITS)) csa_p49(P[80], P[81], P[82], P[85], P[86], P[87], sp49);
  CSA_4 #(.NBITS(NBITS)) csa_p50(P[80], P[82] <<< 1, P[84], P[86], sp50);
  CSA_6 #(.NBITS(NBITS)) csa_p51(P[80], P[82], P[83], P[84], P[85], P[87], sp51);
  CSA_4 #(.NBITS(NBITS)) csa_p52(P[80], P[83] <<< 1, P[85], P[86], sp52);
  CSA_7 #(.NBITS(NBITS)) csa_p53(P[80], P[81], P[83], P[84], P[86], P[87], P[89], sp53);
  CSA_5 #(.NBITS(NBITS)) csa_p54(P[90], P[91] <<< 1, P[94], P[95], P[98], sp54);
  CSA_6 #(.NBITS(NBITS)) csa_p55(P[90], P[91], P[92], P[95], P[96], P[97], sp55);
  CSA_4 #(.NBITS(NBITS)) csa_p56(P[90], P[92] <<< 1, P[94], P[96], sp56);
  CSA_6 #(.NBITS(NBITS)) csa_p57(P[90], P[92], P[93], P[94], P[95], P[97], sp57);
  CSA_4 #(.NBITS(NBITS)) csa_p58(P[90], P[93] <<< 1, P[95], P[96], sp58);
  CSA_7 #(.NBITS(NBITS)) csa_p59(P[90], P[91], P[93], P[94], P[96], P[97], P[99], sp59);
  CSA_4 #(.NBITS(NBITS)) csa_n0(P[2], P[3], P[6] <<< 1, P[7], sn0);
  CSA_2 #(.NBITS(NBITS)) csa_n1(P[3] <<< 1, P[4] <<< 1, sn1);
  CSA_4 #(.NBITS(NBITS)) csa_n2(P[1], P[3], P[5] <<< 1, P[7], sn2);
  CSA_2 #(.NBITS(NBITS)) csa_n3(P[1] <<< 1, P[6] <<< 1, sn3);
  CSA_4 #(.NBITS(NBITS)) csa_n4(P[1], P[2], P[4] <<< 1, P[7], sn4);
  CSA_2 #(.NBITS(NBITS)) csa_n5(P[2] <<< 1, P[5] <<< 1, sn5);
  CSA_4 #(.NBITS(NBITS)) csa_n6(P[12], P[13], P[16] <<< 1, P[17], sn6);
  CSA_2 #(.NBITS(NBITS)) csa_n7(P[13] <<< 1, P[14] <<< 1, sn7);
  CSA_4 #(.NBITS(NBITS)) csa_n8(P[11], P[13], P[15] <<< 1, P[17], sn8);
  CSA_2 #(.NBITS(NBITS)) csa_n9(P[11] <<< 1, P[16] <<< 1, sn9);
  CSA_4 #(.NBITS(NBITS)) csa_n10(P[11], P[12], P[14] <<< 1, P[17], sn10);
  CSA_2 #(.NBITS(NBITS)) csa_n11(P[12] <<< 1, P[15] <<< 1, sn11);
  CSA_4 #(.NBITS(NBITS)) csa_n12(P[22], P[23], P[26] <<< 1, P[27], sn12);
  CSA_2 #(.NBITS(NBITS)) csa_n13(P[23] <<< 1, P[24] <<< 1, sn13);
  CSA_4 #(.NBITS(NBITS)) csa_n14(P[21], P[23], P[25] <<< 1, P[27], sn14);
  CSA_2 #(.NBITS(NBITS)) csa_n15(P[21] <<< 1, P[26] <<< 1, sn15);
  CSA_4 #(.NBITS(NBITS)) csa_n16(P[21], P[22], P[24] <<< 1, P[27], sn16);
  CSA_2 #(.NBITS(NBITS)) csa_n17(P[22] <<< 1, P[25] <<< 1, sn17);
  CSA_4 #(.NBITS(NBITS)) csa_n18(P[32], P[33], P[36] <<< 1, P[37], sn18);
  CSA_2 #(.NBITS(NBITS)) csa_n19(P[33] <<< 1, P[34] <<< 1, sn19);
  CSA_4 #(.NBITS(NBITS)) csa_n20(P[31], P[33], P[35] <<< 1, P[37], sn20);
  CSA_2 #(.NBITS(NBITS)) csa_n21(P[31] <<< 1, P[36] <<< 1, sn21);
  CSA_4 #(.NBITS(NBITS)) csa_n22(P[31], P[32], P[34] <<< 1, P[37], sn22);
  CSA_2 #(.NBITS(NBITS)) csa_n23(P[32] <<< 1, P[35] <<< 1, sn23);
  CSA_4 #(.NBITS(NBITS)) csa_n24(P[42], P[43], P[46] <<< 1, P[47], sn24);
  CSA_2 #(.NBITS(NBITS)) csa_n25(P[43] <<< 1, P[44] <<< 1, sn25);
  CSA_4 #(.NBITS(NBITS)) csa_n26(P[41], P[43], P[45] <<< 1, P[47], sn26);
  CSA_2 #(.NBITS(NBITS)) csa_n27(P[41] <<< 1, P[46] <<< 1, sn27);
  CSA_4 #(.NBITS(NBITS)) csa_n28(P[41], P[42], P[44] <<< 1, P[47], sn28);
  CSA_2 #(.NBITS(NBITS)) csa_n29(P[42] <<< 1, P[45] <<< 1, sn29);
  CSA_4 #(.NBITS(NBITS)) csa_n30(P[52], P[53], P[56] <<< 1, P[57], sn30);
  CSA_2 #(.NBITS(NBITS)) csa_n31(P[53] <<< 1, P[54] <<< 1, sn31);
  CSA_4 #(.NBITS(NBITS)) csa_n32(P[51], P[53], P[55] <<< 1, P[57], sn32);
  CSA_2 #(.NBITS(NBITS)) csa_n33(P[51] <<< 1, P[56] <<< 1, sn33);
  CSA_4 #(.NBITS(NBITS)) csa_n34(P[51], P[52], P[54] <<< 1, P[57], sn34);
  CSA_2 #(.NBITS(NBITS)) csa_n35(P[52] <<< 1, P[55] <<< 1, sn35);
  CSA_4 #(.NBITS(NBITS)) csa_n36(P[62], P[63], P[66] <<< 1, P[67], sn36);
  CSA_2 #(.NBITS(NBITS)) csa_n37(P[63] <<< 1, P[64] <<< 1, sn37);
  CSA_4 #(.NBITS(NBITS)) csa_n38(P[61], P[63], P[65] <<< 1, P[67], sn38);
  CSA_2 #(.NBITS(NBITS)) csa_n39(P[61] <<< 1, P[66] <<< 1, sn39);
  CSA_4 #(.NBITS(NBITS)) csa_n40(P[61], P[62], P[64] <<< 1, P[67], sn40);
  CSA_2 #(.NBITS(NBITS)) csa_n41(P[62] <<< 1, P[65] <<< 1, sn41);
  CSA_4 #(.NBITS(NBITS)) csa_n42(P[72], P[73], P[76] <<< 1, P[77], sn42);
  CSA_2 #(.NBITS(NBITS)) csa_n43(P[73] <<< 1, P[74] <<< 1, sn43);
  CSA_4 #(.NBITS(NBITS)) csa_n44(P[71], P[73], P[75] <<< 1, P[77], sn44);
  CSA_2 #(.NBITS(NBITS)) csa_n45(P[71] <<< 1, P[76] <<< 1, sn45);
  CSA_4 #(.NBITS(NBITS)) csa_n46(P[71], P[72], P[74] <<< 1, P[77], sn46);
  CSA_2 #(.NBITS(NBITS)) csa_n47(P[72] <<< 1, P[75] <<< 1, sn47);
  CSA_4 #(.NBITS(NBITS)) csa_n48(P[82], P[83], P[86] <<< 1, P[87], sn48);
  CSA_2 #(.NBITS(NBITS)) csa_n49(P[83] <<< 1, P[84] <<< 1, sn49);
  CSA_4 #(.NBITS(NBITS)) csa_n50(P[81], P[83], P[85] <<< 1, P[87], sn50);
  CSA_2 #(.NBITS(NBITS)) csa_n51(P[81] <<< 1, P[86] <<< 1, sn51);
  CSA_4 #(.NBITS(NBITS)) csa_n52(P[81], P[82], P[84] <<< 1, P[87], sn52);
  CSA_2 #(.NBITS(NBITS)) csa_n53(P[82] <<< 1, P[85] <<< 1, sn53);
  CSA_4 #(.NBITS(NBITS)) csa_n54(P[92], P[93], P[96] <<< 1, P[97], sn54);
  CSA_2 #(.NBITS(NBITS)) csa_n55(P[93] <<< 1, P[94] <<< 1, sn55);
  CSA_4 #(.NBITS(NBITS)) csa_n56(P[91], P[93], P[95] <<< 1, P[97], sn56);
  CSA_2 #(.NBITS(NBITS)) csa_n57(P[91] <<< 1, P[96] <<< 1, sn57);
  CSA_4 #(.NBITS(NBITS)) csa_n58(P[91], P[92], P[94] <<< 1, P[97], sn58);
  CSA_2 #(.NBITS(NBITS)) csa_n59(P[92] <<< 1, P[95] <<< 1, sn59);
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
  assign soma[44] = sp44 - sn44;
  assign soma[45] = sp45 - sn45;
  assign soma[46] = sp46 - sn46;
  assign soma[47] = sp47 - sn47;
  assign soma[48] = sp48 - sn48;
  assign soma[49] = sp49 - sn49;
  assign soma[50] = sp50 - sn50;
  assign soma[51] = sp51 - sn51;
  assign soma[52] = sp52 - sn52;
  assign soma[53] = sp53 - sn53;
  assign soma[54] = sp54 - sn54;
  assign soma[55] = sp55 - sn55;
  assign soma[56] = sp56 - sn56;
  assign soma[57] = sp57 - sn57;
  assign soma[58] = sp58 - sn58;
  assign soma[59] = sp59 - sn59;
endmodule

module MatrixA0 #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 6,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 10
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35;

  CSA_5 #(.NBITS(NBITS)) csa_p0(P[0], P[6] <<< 1, P[24], P[30], P[48], sp0);
  CSA_5 #(.NBITS(NBITS)) csa_p1(P[1], P[7] <<< 1, P[25], P[31], P[49], sp1);
  CSA_5 #(.NBITS(NBITS)) csa_p2(P[2], P[8] <<< 1, P[26], P[32], P[50], sp2);
  CSA_5 #(.NBITS(NBITS)) csa_p3(P[3], P[9] <<< 1, P[27], P[33], P[51], sp3);
  CSA_5 #(.NBITS(NBITS)) csa_p4(P[4], P[10] <<< 1, P[28], P[34], P[52], sp4);
  CSA_5 #(.NBITS(NBITS)) csa_p5(P[5], P[11] <<< 1, P[29], P[35], P[53], sp5);
  CSA_6 #(.NBITS(NBITS)) csa_p6(P[0], P[6], P[12], P[30], P[36], P[42], sp6);
  CSA_6 #(.NBITS(NBITS)) csa_p7(P[1], P[7], P[13], P[31], P[37], P[43], sp7);
  CSA_6 #(.NBITS(NBITS)) csa_p8(P[2], P[8], P[14], P[32], P[38], P[44], sp8);
  CSA_6 #(.NBITS(NBITS)) csa_p9(P[3], P[9], P[15], P[33], P[39], P[45], sp9);
  CSA_6 #(.NBITS(NBITS)) csa_p10(P[4], P[10], P[16], P[34], P[40], P[46], sp10);
  CSA_6 #(.NBITS(NBITS)) csa_p11(P[5], P[11], P[17], P[35], P[41], P[47], sp11);
  CSA_4 #(.NBITS(NBITS)) csa_p12(P[0], P[12] <<< 1, P[24], P[36], sp12);
  CSA_4 #(.NBITS(NBITS)) csa_p13(P[1], P[13] <<< 1, P[25], P[37], sp13);
  CSA_4 #(.NBITS(NBITS)) csa_p14(P[2], P[14] <<< 1, P[26], P[38], sp14);
  CSA_4 #(.NBITS(NBITS)) csa_p15(P[3], P[15] <<< 1, P[27], P[39], sp15);
  CSA_4 #(.NBITS(NBITS)) csa_p16(P[4], P[16] <<< 1, P[28], P[40], sp16);
  CSA_4 #(.NBITS(NBITS)) csa_p17(P[5], P[17] <<< 1, P[29], P[41], sp17);
  CSA_6 #(.NBITS(NBITS)) csa_p18(P[0], P[12], P[18], P[24], P[30], P[42], sp18);
  CSA_6 #(.NBITS(NBITS)) csa_p19(P[1], P[13], P[19], P[25], P[31], P[43], sp19);
  CSA_6 #(.NBITS(NBITS)) csa_p20(P[2], P[14], P[20], P[26], P[32], P[44], sp20);
  CSA_6 #(.NBITS(NBITS)) csa_p21(P[3], P[15], P[21], P[27], P[33], P[45], sp21);
  CSA_6 #(.NBITS(NBITS)) csa_p22(P[4], P[16], P[22], P[28], P[34], P[46], sp22);
  CSA_6 #(.NBITS(NBITS)) csa_p23(P[5], P[17], P[23], P[29], P[35], P[47], sp23);
  CSA_4 #(.NBITS(NBITS)) csa_p24(P[0], P[18] <<< 1, P[30], P[36], sp24);
  CSA_4 #(.NBITS(NBITS)) csa_p25(P[1], P[19] <<< 1, P[31], P[37], sp25);
  CSA_4 #(.NBITS(NBITS)) csa_p26(P[2], P[20] <<< 1, P[32], P[38], sp26);
  CSA_4 #(.NBITS(NBITS)) csa_p27(P[3], P[21] <<< 1, P[33], P[39], sp27);
  CSA_4 #(.NBITS(NBITS)) csa_p28(P[4], P[22] <<< 1, P[34], P[40], sp28);
  CSA_4 #(.NBITS(NBITS)) csa_p29(P[5], P[23] <<< 1, P[35], P[41], sp29);
  CSA_7 #(.NBITS(NBITS)) csa_p30(P[0], P[6], P[18], P[24], P[36], P[42], P[54], sp30);
  CSA_7 #(.NBITS(NBITS)) csa_p31(P[1], P[7], P[19], P[25], P[37], P[43], P[55], sp31);
  CSA_7 #(.NBITS(NBITS)) csa_p32(P[2], P[8], P[20], P[26], P[38], P[44], P[56], sp32);
  CSA_7 #(.NBITS(NBITS)) csa_p33(P[3], P[9], P[21], P[27], P[39], P[45], P[57], sp33);
  CSA_7 #(.NBITS(NBITS)) csa_p34(P[4], P[10], P[22], P[28], P[40], P[46], P[58], sp34);
  CSA_7 #(.NBITS(NBITS)) csa_p35(P[5], P[11], P[23], P[29], P[41], P[47], P[59], sp35);
  CSA_4 #(.NBITS(NBITS)) csa_n0(P[12], P[18], P[36] <<< 1, P[42], sn0);
  CSA_4 #(.NBITS(NBITS)) csa_n1(P[13], P[19], P[37] <<< 1, P[43], sn1);
  CSA_4 #(.NBITS(NBITS)) csa_n2(P[14], P[20], P[38] <<< 1, P[44], sn2);
  CSA_4 #(.NBITS(NBITS)) csa_n3(P[15], P[21], P[39] <<< 1, P[45], sn3);
  CSA_4 #(.NBITS(NBITS)) csa_n4(P[16], P[22], P[40] <<< 1, P[46], sn4);
  CSA_4 #(.NBITS(NBITS)) csa_n5(P[17], P[23], P[41] <<< 1, P[47], sn5);
  CSA_2 #(.NBITS(NBITS)) csa_n6(P[18] <<< 1, P[24] <<< 1, sn6);
  CSA_2 #(.NBITS(NBITS)) csa_n7(P[19] <<< 1, P[25] <<< 1, sn7);
  CSA_2 #(.NBITS(NBITS)) csa_n8(P[20] <<< 1, P[26] <<< 1, sn8);
  CSA_2 #(.NBITS(NBITS)) csa_n9(P[21] <<< 1, P[27] <<< 1, sn9);
  CSA_2 #(.NBITS(NBITS)) csa_n10(P[22] <<< 1, P[28] <<< 1, sn10);
  CSA_2 #(.NBITS(NBITS)) csa_n11(P[23] <<< 1, P[29] <<< 1, sn11);
  CSA_4 #(.NBITS(NBITS)) csa_n12(P[6], P[18], P[30] <<< 1, P[42], sn12);
  CSA_4 #(.NBITS(NBITS)) csa_n13(P[7], P[19], P[31] <<< 1, P[43], sn13);
  CSA_4 #(.NBITS(NBITS)) csa_n14(P[8], P[20], P[32] <<< 1, P[44], sn14);
  CSA_4 #(.NBITS(NBITS)) csa_n15(P[9], P[21], P[33] <<< 1, P[45], sn15);
  CSA_4 #(.NBITS(NBITS)) csa_n16(P[10], P[22], P[34] <<< 1, P[46], sn16);
  CSA_4 #(.NBITS(NBITS)) csa_n17(P[11], P[23], P[35] <<< 1, P[47], sn17);
  CSA_2 #(.NBITS(NBITS)) csa_n18(P[6] <<< 1, P[36] <<< 1, sn18);
  CSA_2 #(.NBITS(NBITS)) csa_n19(P[7] <<< 1, P[37] <<< 1, sn19);
  CSA_2 #(.NBITS(NBITS)) csa_n20(P[8] <<< 1, P[38] <<< 1, sn20);
  CSA_2 #(.NBITS(NBITS)) csa_n21(P[9] <<< 1, P[39] <<< 1, sn21);
  CSA_2 #(.NBITS(NBITS)) csa_n22(P[10] <<< 1, P[40] <<< 1, sn22);
  CSA_2 #(.NBITS(NBITS)) csa_n23(P[11] <<< 1, P[41] <<< 1, sn23);
  CSA_4 #(.NBITS(NBITS)) csa_n24(P[6], P[12], P[24] <<< 1, P[42], sn24);
  CSA_4 #(.NBITS(NBITS)) csa_n25(P[7], P[13], P[25] <<< 1, P[43], sn25);
  CSA_4 #(.NBITS(NBITS)) csa_n26(P[8], P[14], P[26] <<< 1, P[44], sn26);
  CSA_4 #(.NBITS(NBITS)) csa_n27(P[9], P[15], P[27] <<< 1, P[45], sn27);
  CSA_4 #(.NBITS(NBITS)) csa_n28(P[10], P[16], P[28] <<< 1, P[46], sn28);
  CSA_4 #(.NBITS(NBITS)) csa_n29(P[11], P[17], P[29] <<< 1, P[47], sn29);
  CSA_2 #(.NBITS(NBITS)) csa_n30(P[12] <<< 1, P[30] <<< 1, sn30);
  CSA_2 #(.NBITS(NBITS)) csa_n31(P[13] <<< 1, P[31] <<< 1, sn31);
  CSA_2 #(.NBITS(NBITS)) csa_n32(P[14] <<< 1, P[32] <<< 1, sn32);
  CSA_2 #(.NBITS(NBITS)) csa_n33(P[15] <<< 1, P[33] <<< 1, sn33);
  CSA_2 #(.NBITS(NBITS)) csa_n34(P[16] <<< 1, P[34] <<< 1, sn34);
  CSA_2 #(.NBITS(NBITS)) csa_n35(P[17] <<< 1, P[35] <<< 1, sn35);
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
endmodule
