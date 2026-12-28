module Transform #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 6,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 8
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
    parameter int HADAMARD_SIZE = 8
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
    parameter int HADAMARD_SIZE = 8
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*CONV_INPUT_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35, sp36, sp37, sp38, sp39, sp40, sp41, sp42, sp43, sp44, sp45, sp46, sp47, sp48, sp49, sp50, sp51, sp52, sp53, sp54, sp55, sp56, sp57, sp58, sp59, sp60, sp61, sp62, sp63;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35, sn36, sn37, sn38, sn39, sn40, sn41, sn42, sn43, sn44, sn45, sn46, sn47, sn48, sn49, sn50, sn51, sn52, sn53, sn54, sn55, sn56, sn57, sn58, sn59, sn60, sn61, sn62, sn63;

  CSA_4 #(.NBITS(NBITS)) csa_p0(P[2], P[2] <<< 2, P[2] <<< 4, P[6] <<< 2, sp0);
  CSA_4 #(.NBITS(NBITS)) csa_p1(P[1] <<< 2, P[2] <<< 2, P[5] <<< 2, P[6] <<< 2, sp1);
  CSA_4 #(.NBITS(NBITS)) csa_p2(P[2] <<< 2, P[3], P[3] <<< 4, P[6] <<< 2, sp2);
  CSA_4 #(.NBITS(NBITS)) csa_p3(P[1] <<< 1, P[2], P[5] <<< 3, P[6] <<< 2, sp3);
  CSA_4 #(.NBITS(NBITS)) csa_p4(P[2], P[3] <<< 1, P[3] <<< 3, P[6] <<< 2, sp4);
  CSA_4 #(.NBITS(NBITS)) csa_p5(P[1] <<< 2, P[2] <<< 3, P[5], P[6] <<< 1, sp5);
  CSA_4 #(.NBITS(NBITS)) csa_p6(P[2] <<< 3, P[3], P[3] <<< 2, P[6] <<< 1, sp6);
  CSA_4 #(.NBITS(NBITS)) csa_p7(P[3], P[3] <<< 2, P[3] <<< 4, P[7] <<< 2, sp7);
  CSA_4 #(.NBITS(NBITS)) csa_p8(P[10], P[10] <<< 2, P[10] <<< 4, P[14] <<< 2, sp8);
  CSA_4 #(.NBITS(NBITS)) csa_p9(P[9] <<< 2, P[10] <<< 2, P[13] <<< 2, P[14] <<< 2, sp9);
  CSA_4 #(.NBITS(NBITS)) csa_p10(P[10] <<< 2, P[11], P[11] <<< 4, P[14] <<< 2, sp10);
  CSA_4 #(.NBITS(NBITS)) csa_p11(P[9] <<< 1, P[10], P[13] <<< 3, P[14] <<< 2, sp11);
  CSA_4 #(.NBITS(NBITS)) csa_p12(P[10], P[11] <<< 1, P[11] <<< 3, P[14] <<< 2, sp12);
  CSA_4 #(.NBITS(NBITS)) csa_p13(P[9] <<< 2, P[10] <<< 3, P[13], P[14] <<< 1, sp13);
  CSA_4 #(.NBITS(NBITS)) csa_p14(P[10] <<< 3, P[11], P[11] <<< 2, P[14] <<< 1, sp14);
  CSA_4 #(.NBITS(NBITS)) csa_p15(P[11], P[11] <<< 2, P[11] <<< 4, P[15] <<< 2, sp15);
  CSA_4 #(.NBITS(NBITS)) csa_p16(P[18], P[18] <<< 2, P[18] <<< 4, P[22] <<< 2, sp16);
  CSA_4 #(.NBITS(NBITS)) csa_p17(P[17] <<< 2, P[18] <<< 2, P[21] <<< 2, P[22] <<< 2, sp17);
  CSA_4 #(.NBITS(NBITS)) csa_p18(P[18] <<< 2, P[19], P[19] <<< 4, P[22] <<< 2, sp18);
  CSA_4 #(.NBITS(NBITS)) csa_p19(P[17] <<< 1, P[18], P[21] <<< 3, P[22] <<< 2, sp19);
  CSA_4 #(.NBITS(NBITS)) csa_p20(P[18], P[19] <<< 1, P[19] <<< 3, P[22] <<< 2, sp20);
  CSA_4 #(.NBITS(NBITS)) csa_p21(P[17] <<< 2, P[18] <<< 3, P[21], P[22] <<< 1, sp21);
  CSA_4 #(.NBITS(NBITS)) csa_p22(P[18] <<< 3, P[19], P[19] <<< 2, P[22] <<< 1, sp22);
  CSA_4 #(.NBITS(NBITS)) csa_p23(P[19], P[19] <<< 2, P[19] <<< 4, P[23] <<< 2, sp23);
  CSA_4 #(.NBITS(NBITS)) csa_p24(P[26], P[26] <<< 2, P[26] <<< 4, P[30] <<< 2, sp24);
  CSA_4 #(.NBITS(NBITS)) csa_p25(P[25] <<< 2, P[26] <<< 2, P[29] <<< 2, P[30] <<< 2, sp25);
  CSA_4 #(.NBITS(NBITS)) csa_p26(P[26] <<< 2, P[27], P[27] <<< 4, P[30] <<< 2, sp26);
  CSA_4 #(.NBITS(NBITS)) csa_p27(P[25] <<< 1, P[26], P[29] <<< 3, P[30] <<< 2, sp27);
  CSA_4 #(.NBITS(NBITS)) csa_p28(P[26], P[27] <<< 1, P[27] <<< 3, P[30] <<< 2, sp28);
  CSA_4 #(.NBITS(NBITS)) csa_p29(P[25] <<< 2, P[26] <<< 3, P[29], P[30] <<< 1, sp29);
  CSA_4 #(.NBITS(NBITS)) csa_p30(P[26] <<< 3, P[27], P[27] <<< 2, P[30] <<< 1, sp30);
  CSA_4 #(.NBITS(NBITS)) csa_p31(P[27], P[27] <<< 2, P[27] <<< 4, P[31] <<< 2, sp31);
  CSA_4 #(.NBITS(NBITS)) csa_p32(P[34], P[34] <<< 2, P[34] <<< 4, P[38] <<< 2, sp32);
  CSA_4 #(.NBITS(NBITS)) csa_p33(P[33] <<< 2, P[34] <<< 2, P[37] <<< 2, P[38] <<< 2, sp33);
  CSA_4 #(.NBITS(NBITS)) csa_p34(P[34] <<< 2, P[35], P[35] <<< 4, P[38] <<< 2, sp34);
  CSA_4 #(.NBITS(NBITS)) csa_p35(P[33] <<< 1, P[34], P[37] <<< 3, P[38] <<< 2, sp35);
  CSA_4 #(.NBITS(NBITS)) csa_p36(P[34], P[35] <<< 1, P[35] <<< 3, P[38] <<< 2, sp36);
  CSA_4 #(.NBITS(NBITS)) csa_p37(P[33] <<< 2, P[34] <<< 3, P[37], P[38] <<< 1, sp37);
  CSA_4 #(.NBITS(NBITS)) csa_p38(P[34] <<< 3, P[35], P[35] <<< 2, P[38] <<< 1, sp38);
  CSA_4 #(.NBITS(NBITS)) csa_p39(P[35], P[35] <<< 2, P[35] <<< 4, P[39] <<< 2, sp39);
  CSA_4 #(.NBITS(NBITS)) csa_p40(P[42], P[42] <<< 2, P[42] <<< 4, P[46] <<< 2, sp40);
  CSA_4 #(.NBITS(NBITS)) csa_p41(P[41] <<< 2, P[42] <<< 2, P[45] <<< 2, P[46] <<< 2, sp41);
  CSA_4 #(.NBITS(NBITS)) csa_p42(P[42] <<< 2, P[43], P[43] <<< 4, P[46] <<< 2, sp42);
  CSA_4 #(.NBITS(NBITS)) csa_p43(P[41] <<< 1, P[42], P[45] <<< 3, P[46] <<< 2, sp43);
  CSA_4 #(.NBITS(NBITS)) csa_p44(P[42], P[43] <<< 1, P[43] <<< 3, P[46] <<< 2, sp44);
  CSA_4 #(.NBITS(NBITS)) csa_p45(P[41] <<< 2, P[42] <<< 3, P[45], P[46] <<< 1, sp45);
  CSA_4 #(.NBITS(NBITS)) csa_p46(P[42] <<< 3, P[43], P[43] <<< 2, P[46] <<< 1, sp46);
  CSA_4 #(.NBITS(NBITS)) csa_p47(P[43], P[43] <<< 2, P[43] <<< 4, P[47] <<< 2, sp47);
  CSA_4 #(.NBITS(NBITS)) csa_p48(P[50], P[50] <<< 2, P[50] <<< 4, P[54] <<< 2, sp48);
  CSA_4 #(.NBITS(NBITS)) csa_p49(P[49] <<< 2, P[50] <<< 2, P[53] <<< 2, P[54] <<< 2, sp49);
  CSA_4 #(.NBITS(NBITS)) csa_p50(P[50] <<< 2, P[51], P[51] <<< 4, P[54] <<< 2, sp50);
  CSA_4 #(.NBITS(NBITS)) csa_p51(P[49] <<< 1, P[50], P[53] <<< 3, P[54] <<< 2, sp51);
  CSA_4 #(.NBITS(NBITS)) csa_p52(P[50], P[51] <<< 1, P[51] <<< 3, P[54] <<< 2, sp52);
  CSA_4 #(.NBITS(NBITS)) csa_p53(P[49] <<< 2, P[50] <<< 3, P[53], P[54] <<< 1, sp53);
  CSA_4 #(.NBITS(NBITS)) csa_p54(P[50] <<< 3, P[51], P[51] <<< 2, P[54] <<< 1, sp54);
  CSA_4 #(.NBITS(NBITS)) csa_p55(P[51], P[51] <<< 2, P[51] <<< 4, P[55] <<< 2, sp55);
  CSA_4 #(.NBITS(NBITS)) csa_p56(P[58], P[58] <<< 2, P[58] <<< 4, P[62] <<< 2, sp56);
  CSA_4 #(.NBITS(NBITS)) csa_p57(P[57] <<< 2, P[58] <<< 2, P[61] <<< 2, P[62] <<< 2, sp57);
  CSA_4 #(.NBITS(NBITS)) csa_p58(P[58] <<< 2, P[59], P[59] <<< 4, P[62] <<< 2, sp58);
  CSA_4 #(.NBITS(NBITS)) csa_p59(P[57] <<< 1, P[58], P[61] <<< 3, P[62] <<< 2, sp59);
  CSA_4 #(.NBITS(NBITS)) csa_p60(P[58], P[59] <<< 1, P[59] <<< 3, P[62] <<< 2, sp60);
  CSA_4 #(.NBITS(NBITS)) csa_p61(P[57] <<< 2, P[58] <<< 3, P[61], P[62] <<< 1, sp61);
  CSA_4 #(.NBITS(NBITS)) csa_p62(P[58] <<< 3, P[59], P[59] <<< 2, P[62] <<< 1, sp62);
  CSA_4 #(.NBITS(NBITS)) csa_p63(P[59], P[59] <<< 2, P[59] <<< 4, P[63] <<< 2, sp63);
  CSA_4 #(.NBITS(NBITS)) csa_n0(P[0] <<< 2, P[4], P[4] <<< 2, P[4] <<< 4, sn0);
  CSA_4 #(.NBITS(NBITS)) csa_n1(P[3], P[3] <<< 4, P[4], P[4] <<< 4, sn1);
  CSA_4 #(.NBITS(NBITS)) csa_n2(P[1] <<< 2, P[4], P[4] <<< 4, P[5] <<< 2, sn2);
  CSA_4 #(.NBITS(NBITS)) csa_n3(P[3] <<< 1, P[3] <<< 3, P[4], P[4] <<< 2, sn3);
  CSA_4 #(.NBITS(NBITS)) csa_n4(P[1] <<< 1, P[4], P[4] <<< 2, P[5] <<< 3, sn4);
  CSA_4 #(.NBITS(NBITS)) csa_n5(P[3], P[3] <<< 2, P[4] <<< 1, P[4] <<< 3, sn5);
  CSA_4 #(.NBITS(NBITS)) csa_n6(P[1] <<< 2, P[4] <<< 1, P[4] <<< 3, P[5], sn6);
  CSA_4 #(.NBITS(NBITS)) csa_n7(P[1] <<< 2, P[5], P[5] <<< 2, P[5] <<< 4, sn7);
  CSA_4 #(.NBITS(NBITS)) csa_n8(P[8] <<< 2, P[12], P[12] <<< 2, P[12] <<< 4, sn8);
  CSA_4 #(.NBITS(NBITS)) csa_n9(P[11], P[11] <<< 4, P[12], P[12] <<< 4, sn9);
  CSA_4 #(.NBITS(NBITS)) csa_n10(P[9] <<< 2, P[12], P[12] <<< 4, P[13] <<< 2, sn10);
  CSA_4 #(.NBITS(NBITS)) csa_n11(P[11] <<< 1, P[11] <<< 3, P[12], P[12] <<< 2, sn11);
  CSA_4 #(.NBITS(NBITS)) csa_n12(P[9] <<< 1, P[12], P[12] <<< 2, P[13] <<< 3, sn12);
  CSA_4 #(.NBITS(NBITS)) csa_n13(P[11], P[11] <<< 2, P[12] <<< 1, P[12] <<< 3, sn13);
  CSA_4 #(.NBITS(NBITS)) csa_n14(P[9] <<< 2, P[12] <<< 1, P[12] <<< 3, P[13], sn14);
  CSA_4 #(.NBITS(NBITS)) csa_n15(P[9] <<< 2, P[13], P[13] <<< 2, P[13] <<< 4, sn15);
  CSA_4 #(.NBITS(NBITS)) csa_n16(P[16] <<< 2, P[20], P[20] <<< 2, P[20] <<< 4, sn16);
  CSA_4 #(.NBITS(NBITS)) csa_n17(P[19], P[19] <<< 4, P[20], P[20] <<< 4, sn17);
  CSA_4 #(.NBITS(NBITS)) csa_n18(P[17] <<< 2, P[20], P[20] <<< 4, P[21] <<< 2, sn18);
  CSA_4 #(.NBITS(NBITS)) csa_n19(P[19] <<< 1, P[19] <<< 3, P[20], P[20] <<< 2, sn19);
  CSA_4 #(.NBITS(NBITS)) csa_n20(P[17] <<< 1, P[20], P[20] <<< 2, P[21] <<< 3, sn20);
  CSA_4 #(.NBITS(NBITS)) csa_n21(P[19], P[19] <<< 2, P[20] <<< 1, P[20] <<< 3, sn21);
  CSA_4 #(.NBITS(NBITS)) csa_n22(P[17] <<< 2, P[20] <<< 1, P[20] <<< 3, P[21], sn22);
  CSA_4 #(.NBITS(NBITS)) csa_n23(P[17] <<< 2, P[21], P[21] <<< 2, P[21] <<< 4, sn23);
  CSA_4 #(.NBITS(NBITS)) csa_n24(P[24] <<< 2, P[28], P[28] <<< 2, P[28] <<< 4, sn24);
  CSA_4 #(.NBITS(NBITS)) csa_n25(P[27], P[27] <<< 4, P[28], P[28] <<< 4, sn25);
  CSA_4 #(.NBITS(NBITS)) csa_n26(P[25] <<< 2, P[28], P[28] <<< 4, P[29] <<< 2, sn26);
  CSA_4 #(.NBITS(NBITS)) csa_n27(P[27] <<< 1, P[27] <<< 3, P[28], P[28] <<< 2, sn27);
  CSA_4 #(.NBITS(NBITS)) csa_n28(P[25] <<< 1, P[28], P[28] <<< 2, P[29] <<< 3, sn28);
  CSA_4 #(.NBITS(NBITS)) csa_n29(P[27], P[27] <<< 2, P[28] <<< 1, P[28] <<< 3, sn29);
  CSA_4 #(.NBITS(NBITS)) csa_n30(P[25] <<< 2, P[28] <<< 1, P[28] <<< 3, P[29], sn30);
  CSA_4 #(.NBITS(NBITS)) csa_n31(P[25] <<< 2, P[29], P[29] <<< 2, P[29] <<< 4, sn31);
  CSA_4 #(.NBITS(NBITS)) csa_n32(P[32] <<< 2, P[36], P[36] <<< 2, P[36] <<< 4, sn32);
  CSA_4 #(.NBITS(NBITS)) csa_n33(P[35], P[35] <<< 4, P[36], P[36] <<< 4, sn33);
  CSA_4 #(.NBITS(NBITS)) csa_n34(P[33] <<< 2, P[36], P[36] <<< 4, P[37] <<< 2, sn34);
  CSA_4 #(.NBITS(NBITS)) csa_n35(P[35] <<< 1, P[35] <<< 3, P[36], P[36] <<< 2, sn35);
  CSA_4 #(.NBITS(NBITS)) csa_n36(P[33] <<< 1, P[36], P[36] <<< 2, P[37] <<< 3, sn36);
  CSA_4 #(.NBITS(NBITS)) csa_n37(P[35], P[35] <<< 2, P[36] <<< 1, P[36] <<< 3, sn37);
  CSA_4 #(.NBITS(NBITS)) csa_n38(P[33] <<< 2, P[36] <<< 1, P[36] <<< 3, P[37], sn38);
  CSA_4 #(.NBITS(NBITS)) csa_n39(P[33] <<< 2, P[37], P[37] <<< 2, P[37] <<< 4, sn39);
  CSA_4 #(.NBITS(NBITS)) csa_n40(P[40] <<< 2, P[44], P[44] <<< 2, P[44] <<< 4, sn40);
  CSA_4 #(.NBITS(NBITS)) csa_n41(P[43], P[43] <<< 4, P[44], P[44] <<< 4, sn41);
  CSA_4 #(.NBITS(NBITS)) csa_n42(P[41] <<< 2, P[44], P[44] <<< 4, P[45] <<< 2, sn42);
  CSA_4 #(.NBITS(NBITS)) csa_n43(P[43] <<< 1, P[43] <<< 3, P[44], P[44] <<< 2, sn43);
  CSA_4 #(.NBITS(NBITS)) csa_n44(P[41] <<< 1, P[44], P[44] <<< 2, P[45] <<< 3, sn44);
  CSA_4 #(.NBITS(NBITS)) csa_n45(P[43], P[43] <<< 2, P[44] <<< 1, P[44] <<< 3, sn45);
  CSA_4 #(.NBITS(NBITS)) csa_n46(P[41] <<< 2, P[44] <<< 1, P[44] <<< 3, P[45], sn46);
  CSA_4 #(.NBITS(NBITS)) csa_n47(P[41] <<< 2, P[45], P[45] <<< 2, P[45] <<< 4, sn47);
  CSA_4 #(.NBITS(NBITS)) csa_n48(P[48] <<< 2, P[52], P[52] <<< 2, P[52] <<< 4, sn48);
  CSA_4 #(.NBITS(NBITS)) csa_n49(P[51], P[51] <<< 4, P[52], P[52] <<< 4, sn49);
  CSA_4 #(.NBITS(NBITS)) csa_n50(P[49] <<< 2, P[52], P[52] <<< 4, P[53] <<< 2, sn50);
  CSA_4 #(.NBITS(NBITS)) csa_n51(P[51] <<< 1, P[51] <<< 3, P[52], P[52] <<< 2, sn51);
  CSA_4 #(.NBITS(NBITS)) csa_n52(P[49] <<< 1, P[52], P[52] <<< 2, P[53] <<< 3, sn52);
  CSA_4 #(.NBITS(NBITS)) csa_n53(P[51], P[51] <<< 2, P[52] <<< 1, P[52] <<< 3, sn53);
  CSA_4 #(.NBITS(NBITS)) csa_n54(P[49] <<< 2, P[52] <<< 1, P[52] <<< 3, P[53], sn54);
  CSA_4 #(.NBITS(NBITS)) csa_n55(P[49] <<< 2, P[53], P[53] <<< 2, P[53] <<< 4, sn55);
  CSA_4 #(.NBITS(NBITS)) csa_n56(P[56] <<< 2, P[60], P[60] <<< 2, P[60] <<< 4, sn56);
  CSA_4 #(.NBITS(NBITS)) csa_n57(P[59], P[59] <<< 4, P[60], P[60] <<< 4, sn57);
  CSA_4 #(.NBITS(NBITS)) csa_n58(P[57] <<< 2, P[60], P[60] <<< 4, P[61] <<< 2, sn58);
  CSA_4 #(.NBITS(NBITS)) csa_n59(P[59] <<< 1, P[59] <<< 3, P[60], P[60] <<< 2, sn59);
  CSA_4 #(.NBITS(NBITS)) csa_n60(P[57] <<< 1, P[60], P[60] <<< 2, P[61] <<< 3, sn60);
  CSA_4 #(.NBITS(NBITS)) csa_n61(P[59], P[59] <<< 2, P[60] <<< 1, P[60] <<< 3, sn61);
  CSA_4 #(.NBITS(NBITS)) csa_n62(P[57] <<< 2, P[60] <<< 1, P[60] <<< 3, P[61], sn62);
  CSA_4 #(.NBITS(NBITS)) csa_n63(P[57] <<< 2, P[61], P[61] <<< 2, P[61] <<< 4, sn63);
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
  assign soma[60] = sp60 - sn60;
  assign soma[61] = sp61 - sn61;
  assign soma[62] = sp62 - sn62;
  assign soma[63] = sp63 - sn63;
endmodule

module MatrixC1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 8
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [HADAMARD_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35, sp36, sp37, sp38, sp39, sp40, sp41, sp42, sp43, sp44, sp45, sp46, sp47, sp48, sp49, sp50, sp51, sp52, sp53, sp54, sp55, sp56, sp57, sp58, sp59, sp60, sp61, sp62, sp63;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35, sn36, sn37, sn38, sn39, sn40, sn41, sn42, sn43, sn44, sn45, sn46, sn47, sn48, sn49, sn50, sn51, sn52, sn53, sn54, sn55, sn56, sn57, sn58, sn59, sn60, sn61, sn62, sn63;

  CSA_4 #(.NBITS(NBITS)) csa_p0(P[16], P[16] <<< 2, P[16] <<< 4, P[48] <<< 2, sp0);
  CSA_4 #(.NBITS(NBITS)) csa_p1(P[17], P[17] <<< 2, P[17] <<< 4, P[49] <<< 2, sp1);
  CSA_4 #(.NBITS(NBITS)) csa_p2(P[18], P[18] <<< 2, P[18] <<< 4, P[50] <<< 2, sp2);
  CSA_4 #(.NBITS(NBITS)) csa_p3(P[19], P[19] <<< 2, P[19] <<< 4, P[51] <<< 2, sp3);
  CSA_4 #(.NBITS(NBITS)) csa_p4(P[20], P[20] <<< 2, P[20] <<< 4, P[52] <<< 2, sp4);
  CSA_4 #(.NBITS(NBITS)) csa_p5(P[21], P[21] <<< 2, P[21] <<< 4, P[53] <<< 2, sp5);
  CSA_4 #(.NBITS(NBITS)) csa_p6(P[22], P[22] <<< 2, P[22] <<< 4, P[54] <<< 2, sp6);
  CSA_4 #(.NBITS(NBITS)) csa_p7(P[23], P[23] <<< 2, P[23] <<< 4, P[55] <<< 2, sp7);
  CSA_4 #(.NBITS(NBITS)) csa_p8(P[8] <<< 2, P[16] <<< 2, P[40] <<< 2, P[48] <<< 2, sp8);
  CSA_4 #(.NBITS(NBITS)) csa_p9(P[9] <<< 2, P[17] <<< 2, P[41] <<< 2, P[49] <<< 2, sp9);
  CSA_4 #(.NBITS(NBITS)) csa_p10(P[10] <<< 2, P[18] <<< 2, P[42] <<< 2, P[50] <<< 2, sp10);
  CSA_4 #(.NBITS(NBITS)) csa_p11(P[11] <<< 2, P[19] <<< 2, P[43] <<< 2, P[51] <<< 2, sp11);
  CSA_4 #(.NBITS(NBITS)) csa_p12(P[12] <<< 2, P[20] <<< 2, P[44] <<< 2, P[52] <<< 2, sp12);
  CSA_4 #(.NBITS(NBITS)) csa_p13(P[13] <<< 2, P[21] <<< 2, P[45] <<< 2, P[53] <<< 2, sp13);
  CSA_4 #(.NBITS(NBITS)) csa_p14(P[14] <<< 2, P[22] <<< 2, P[46] <<< 2, P[54] <<< 2, sp14);
  CSA_4 #(.NBITS(NBITS)) csa_p15(P[15] <<< 2, P[23] <<< 2, P[47] <<< 2, P[55] <<< 2, sp15);
  CSA_4 #(.NBITS(NBITS)) csa_p16(P[16] <<< 2, P[24], P[24] <<< 4, P[48] <<< 2, sp16);
  CSA_4 #(.NBITS(NBITS)) csa_p17(P[17] <<< 2, P[25], P[25] <<< 4, P[49] <<< 2, sp17);
  CSA_4 #(.NBITS(NBITS)) csa_p18(P[18] <<< 2, P[26], P[26] <<< 4, P[50] <<< 2, sp18);
  CSA_4 #(.NBITS(NBITS)) csa_p19(P[19] <<< 2, P[27], P[27] <<< 4, P[51] <<< 2, sp19);
  CSA_4 #(.NBITS(NBITS)) csa_p20(P[20] <<< 2, P[28], P[28] <<< 4, P[52] <<< 2, sp20);
  CSA_4 #(.NBITS(NBITS)) csa_p21(P[21] <<< 2, P[29], P[29] <<< 4, P[53] <<< 2, sp21);
  CSA_4 #(.NBITS(NBITS)) csa_p22(P[22] <<< 2, P[30], P[30] <<< 4, P[54] <<< 2, sp22);
  CSA_4 #(.NBITS(NBITS)) csa_p23(P[23] <<< 2, P[31], P[31] <<< 4, P[55] <<< 2, sp23);
  CSA_4 #(.NBITS(NBITS)) csa_p24(P[8] <<< 1, P[16], P[40] <<< 3, P[48] <<< 2, sp24);
  CSA_4 #(.NBITS(NBITS)) csa_p25(P[9] <<< 1, P[17], P[41] <<< 3, P[49] <<< 2, sp25);
  CSA_4 #(.NBITS(NBITS)) csa_p26(P[10] <<< 1, P[18], P[42] <<< 3, P[50] <<< 2, sp26);
  CSA_4 #(.NBITS(NBITS)) csa_p27(P[11] <<< 1, P[19], P[43] <<< 3, P[51] <<< 2, sp27);
  CSA_4 #(.NBITS(NBITS)) csa_p28(P[12] <<< 1, P[20], P[44] <<< 3, P[52] <<< 2, sp28);
  CSA_4 #(.NBITS(NBITS)) csa_p29(P[13] <<< 1, P[21], P[45] <<< 3, P[53] <<< 2, sp29);
  CSA_4 #(.NBITS(NBITS)) csa_p30(P[14] <<< 1, P[22], P[46] <<< 3, P[54] <<< 2, sp30);
  CSA_4 #(.NBITS(NBITS)) csa_p31(P[15] <<< 1, P[23], P[47] <<< 3, P[55] <<< 2, sp31);
  CSA_4 #(.NBITS(NBITS)) csa_p32(P[16], P[24] <<< 1, P[24] <<< 3, P[48] <<< 2, sp32);
  CSA_4 #(.NBITS(NBITS)) csa_p33(P[17], P[25] <<< 1, P[25] <<< 3, P[49] <<< 2, sp33);
  CSA_4 #(.NBITS(NBITS)) csa_p34(P[18], P[26] <<< 1, P[26] <<< 3, P[50] <<< 2, sp34);
  CSA_4 #(.NBITS(NBITS)) csa_p35(P[19], P[27] <<< 1, P[27] <<< 3, P[51] <<< 2, sp35);
  CSA_4 #(.NBITS(NBITS)) csa_p36(P[20], P[28] <<< 1, P[28] <<< 3, P[52] <<< 2, sp36);
  CSA_4 #(.NBITS(NBITS)) csa_p37(P[21], P[29] <<< 1, P[29] <<< 3, P[53] <<< 2, sp37);
  CSA_4 #(.NBITS(NBITS)) csa_p38(P[22], P[30] <<< 1, P[30] <<< 3, P[54] <<< 2, sp38);
  CSA_4 #(.NBITS(NBITS)) csa_p39(P[23], P[31] <<< 1, P[31] <<< 3, P[55] <<< 2, sp39);
  CSA_4 #(.NBITS(NBITS)) csa_p40(P[8] <<< 2, P[16] <<< 3, P[40], P[48] <<< 1, sp40);
  CSA_4 #(.NBITS(NBITS)) csa_p41(P[9] <<< 2, P[17] <<< 3, P[41], P[49] <<< 1, sp41);
  CSA_4 #(.NBITS(NBITS)) csa_p42(P[10] <<< 2, P[18] <<< 3, P[42], P[50] <<< 1, sp42);
  CSA_4 #(.NBITS(NBITS)) csa_p43(P[11] <<< 2, P[19] <<< 3, P[43], P[51] <<< 1, sp43);
  CSA_4 #(.NBITS(NBITS)) csa_p44(P[12] <<< 2, P[20] <<< 3, P[44], P[52] <<< 1, sp44);
  CSA_4 #(.NBITS(NBITS)) csa_p45(P[13] <<< 2, P[21] <<< 3, P[45], P[53] <<< 1, sp45);
  CSA_4 #(.NBITS(NBITS)) csa_p46(P[14] <<< 2, P[22] <<< 3, P[46], P[54] <<< 1, sp46);
  CSA_4 #(.NBITS(NBITS)) csa_p47(P[15] <<< 2, P[23] <<< 3, P[47], P[55] <<< 1, sp47);
  CSA_4 #(.NBITS(NBITS)) csa_p48(P[16] <<< 3, P[24], P[24] <<< 2, P[48] <<< 1, sp48);
  CSA_4 #(.NBITS(NBITS)) csa_p49(P[17] <<< 3, P[25], P[25] <<< 2, P[49] <<< 1, sp49);
  CSA_4 #(.NBITS(NBITS)) csa_p50(P[18] <<< 3, P[26], P[26] <<< 2, P[50] <<< 1, sp50);
  CSA_4 #(.NBITS(NBITS)) csa_p51(P[19] <<< 3, P[27], P[27] <<< 2, P[51] <<< 1, sp51);
  CSA_4 #(.NBITS(NBITS)) csa_p52(P[20] <<< 3, P[28], P[28] <<< 2, P[52] <<< 1, sp52);
  CSA_4 #(.NBITS(NBITS)) csa_p53(P[21] <<< 3, P[29], P[29] <<< 2, P[53] <<< 1, sp53);
  CSA_4 #(.NBITS(NBITS)) csa_p54(P[22] <<< 3, P[30], P[30] <<< 2, P[54] <<< 1, sp54);
  CSA_4 #(.NBITS(NBITS)) csa_p55(P[23] <<< 3, P[31], P[31] <<< 2, P[55] <<< 1, sp55);
  CSA_4 #(.NBITS(NBITS)) csa_p56(P[24], P[24] <<< 2, P[24] <<< 4, P[56] <<< 2, sp56);
  CSA_4 #(.NBITS(NBITS)) csa_p57(P[25], P[25] <<< 2, P[25] <<< 4, P[57] <<< 2, sp57);
  CSA_4 #(.NBITS(NBITS)) csa_p58(P[26], P[26] <<< 2, P[26] <<< 4, P[58] <<< 2, sp58);
  CSA_4 #(.NBITS(NBITS)) csa_p59(P[27], P[27] <<< 2, P[27] <<< 4, P[59] <<< 2, sp59);
  CSA_4 #(.NBITS(NBITS)) csa_p60(P[28], P[28] <<< 2, P[28] <<< 4, P[60] <<< 2, sp60);
  CSA_4 #(.NBITS(NBITS)) csa_p61(P[29], P[29] <<< 2, P[29] <<< 4, P[61] <<< 2, sp61);
  CSA_4 #(.NBITS(NBITS)) csa_p62(P[30], P[30] <<< 2, P[30] <<< 4, P[62] <<< 2, sp62);
  CSA_4 #(.NBITS(NBITS)) csa_p63(P[31], P[31] <<< 2, P[31] <<< 4, P[63] <<< 2, sp63);
  CSA_4 #(.NBITS(NBITS)) csa_n0(P[0] <<< 2, P[32], P[32] <<< 2, P[32] <<< 4, sn0);
  CSA_4 #(.NBITS(NBITS)) csa_n1(P[1] <<< 2, P[33], P[33] <<< 2, P[33] <<< 4, sn1);
  CSA_4 #(.NBITS(NBITS)) csa_n2(P[2] <<< 2, P[34], P[34] <<< 2, P[34] <<< 4, sn2);
  CSA_4 #(.NBITS(NBITS)) csa_n3(P[3] <<< 2, P[35], P[35] <<< 2, P[35] <<< 4, sn3);
  CSA_4 #(.NBITS(NBITS)) csa_n4(P[4] <<< 2, P[36], P[36] <<< 2, P[36] <<< 4, sn4);
  CSA_4 #(.NBITS(NBITS)) csa_n5(P[5] <<< 2, P[37], P[37] <<< 2, P[37] <<< 4, sn5);
  CSA_4 #(.NBITS(NBITS)) csa_n6(P[6] <<< 2, P[38], P[38] <<< 2, P[38] <<< 4, sn6);
  CSA_4 #(.NBITS(NBITS)) csa_n7(P[7] <<< 2, P[39], P[39] <<< 2, P[39] <<< 4, sn7);
  CSA_4 #(.NBITS(NBITS)) csa_n8(P[24], P[24] <<< 4, P[32], P[32] <<< 4, sn8);
  CSA_4 #(.NBITS(NBITS)) csa_n9(P[25], P[25] <<< 4, P[33], P[33] <<< 4, sn9);
  CSA_4 #(.NBITS(NBITS)) csa_n10(P[26], P[26] <<< 4, P[34], P[34] <<< 4, sn10);
  CSA_4 #(.NBITS(NBITS)) csa_n11(P[27], P[27] <<< 4, P[35], P[35] <<< 4, sn11);
  CSA_4 #(.NBITS(NBITS)) csa_n12(P[28], P[28] <<< 4, P[36], P[36] <<< 4, sn12);
  CSA_4 #(.NBITS(NBITS)) csa_n13(P[29], P[29] <<< 4, P[37], P[37] <<< 4, sn13);
  CSA_4 #(.NBITS(NBITS)) csa_n14(P[30], P[30] <<< 4, P[38], P[38] <<< 4, sn14);
  CSA_4 #(.NBITS(NBITS)) csa_n15(P[31], P[31] <<< 4, P[39], P[39] <<< 4, sn15);
  CSA_4 #(.NBITS(NBITS)) csa_n16(P[8] <<< 2, P[32], P[32] <<< 4, P[40] <<< 2, sn16);
  CSA_4 #(.NBITS(NBITS)) csa_n17(P[9] <<< 2, P[33], P[33] <<< 4, P[41] <<< 2, sn17);
  CSA_4 #(.NBITS(NBITS)) csa_n18(P[10] <<< 2, P[34], P[34] <<< 4, P[42] <<< 2, sn18);
  CSA_4 #(.NBITS(NBITS)) csa_n19(P[11] <<< 2, P[35], P[35] <<< 4, P[43] <<< 2, sn19);
  CSA_4 #(.NBITS(NBITS)) csa_n20(P[12] <<< 2, P[36], P[36] <<< 4, P[44] <<< 2, sn20);
  CSA_4 #(.NBITS(NBITS)) csa_n21(P[13] <<< 2, P[37], P[37] <<< 4, P[45] <<< 2, sn21);
  CSA_4 #(.NBITS(NBITS)) csa_n22(P[14] <<< 2, P[38], P[38] <<< 4, P[46] <<< 2, sn22);
  CSA_4 #(.NBITS(NBITS)) csa_n23(P[15] <<< 2, P[39], P[39] <<< 4, P[47] <<< 2, sn23);
  CSA_4 #(.NBITS(NBITS)) csa_n24(P[24] <<< 1, P[24] <<< 3, P[32], P[32] <<< 2, sn24);
  CSA_4 #(.NBITS(NBITS)) csa_n25(P[25] <<< 1, P[25] <<< 3, P[33], P[33] <<< 2, sn25);
  CSA_4 #(.NBITS(NBITS)) csa_n26(P[26] <<< 1, P[26] <<< 3, P[34], P[34] <<< 2, sn26);
  CSA_4 #(.NBITS(NBITS)) csa_n27(P[27] <<< 1, P[27] <<< 3, P[35], P[35] <<< 2, sn27);
  CSA_4 #(.NBITS(NBITS)) csa_n28(P[28] <<< 1, P[28] <<< 3, P[36], P[36] <<< 2, sn28);
  CSA_4 #(.NBITS(NBITS)) csa_n29(P[29] <<< 1, P[29] <<< 3, P[37], P[37] <<< 2, sn29);
  CSA_4 #(.NBITS(NBITS)) csa_n30(P[30] <<< 1, P[30] <<< 3, P[38], P[38] <<< 2, sn30);
  CSA_4 #(.NBITS(NBITS)) csa_n31(P[31] <<< 1, P[31] <<< 3, P[39], P[39] <<< 2, sn31);
  CSA_4 #(.NBITS(NBITS)) csa_n32(P[8] <<< 1, P[32], P[32] <<< 2, P[40] <<< 3, sn32);
  CSA_4 #(.NBITS(NBITS)) csa_n33(P[9] <<< 1, P[33], P[33] <<< 2, P[41] <<< 3, sn33);
  CSA_4 #(.NBITS(NBITS)) csa_n34(P[10] <<< 1, P[34], P[34] <<< 2, P[42] <<< 3, sn34);
  CSA_4 #(.NBITS(NBITS)) csa_n35(P[11] <<< 1, P[35], P[35] <<< 2, P[43] <<< 3, sn35);
  CSA_4 #(.NBITS(NBITS)) csa_n36(P[12] <<< 1, P[36], P[36] <<< 2, P[44] <<< 3, sn36);
  CSA_4 #(.NBITS(NBITS)) csa_n37(P[13] <<< 1, P[37], P[37] <<< 2, P[45] <<< 3, sn37);
  CSA_4 #(.NBITS(NBITS)) csa_n38(P[14] <<< 1, P[38], P[38] <<< 2, P[46] <<< 3, sn38);
  CSA_4 #(.NBITS(NBITS)) csa_n39(P[15] <<< 1, P[39], P[39] <<< 2, P[47] <<< 3, sn39);
  CSA_4 #(.NBITS(NBITS)) csa_n40(P[24], P[24] <<< 2, P[32] <<< 1, P[32] <<< 3, sn40);
  CSA_4 #(.NBITS(NBITS)) csa_n41(P[25], P[25] <<< 2, P[33] <<< 1, P[33] <<< 3, sn41);
  CSA_4 #(.NBITS(NBITS)) csa_n42(P[26], P[26] <<< 2, P[34] <<< 1, P[34] <<< 3, sn42);
  CSA_4 #(.NBITS(NBITS)) csa_n43(P[27], P[27] <<< 2, P[35] <<< 1, P[35] <<< 3, sn43);
  CSA_4 #(.NBITS(NBITS)) csa_n44(P[28], P[28] <<< 2, P[36] <<< 1, P[36] <<< 3, sn44);
  CSA_4 #(.NBITS(NBITS)) csa_n45(P[29], P[29] <<< 2, P[37] <<< 1, P[37] <<< 3, sn45);
  CSA_4 #(.NBITS(NBITS)) csa_n46(P[30], P[30] <<< 2, P[38] <<< 1, P[38] <<< 3, sn46);
  CSA_4 #(.NBITS(NBITS)) csa_n47(P[31], P[31] <<< 2, P[39] <<< 1, P[39] <<< 3, sn47);
  CSA_4 #(.NBITS(NBITS)) csa_n48(P[8] <<< 2, P[32] <<< 1, P[32] <<< 3, P[40], sn48);
  CSA_4 #(.NBITS(NBITS)) csa_n49(P[9] <<< 2, P[33] <<< 1, P[33] <<< 3, P[41], sn49);
  CSA_4 #(.NBITS(NBITS)) csa_n50(P[10] <<< 2, P[34] <<< 1, P[34] <<< 3, P[42], sn50);
  CSA_4 #(.NBITS(NBITS)) csa_n51(P[11] <<< 2, P[35] <<< 1, P[35] <<< 3, P[43], sn51);
  CSA_4 #(.NBITS(NBITS)) csa_n52(P[12] <<< 2, P[36] <<< 1, P[36] <<< 3, P[44], sn52);
  CSA_4 #(.NBITS(NBITS)) csa_n53(P[13] <<< 2, P[37] <<< 1, P[37] <<< 3, P[45], sn53);
  CSA_4 #(.NBITS(NBITS)) csa_n54(P[14] <<< 2, P[38] <<< 1, P[38] <<< 3, P[46], sn54);
  CSA_4 #(.NBITS(NBITS)) csa_n55(P[15] <<< 2, P[39] <<< 1, P[39] <<< 3, P[47], sn55);
  CSA_4 #(.NBITS(NBITS)) csa_n56(P[8] <<< 2, P[40], P[40] <<< 2, P[40] <<< 4, sn56);
  CSA_4 #(.NBITS(NBITS)) csa_n57(P[9] <<< 2, P[41], P[41] <<< 2, P[41] <<< 4, sn57);
  CSA_4 #(.NBITS(NBITS)) csa_n58(P[10] <<< 2, P[42], P[42] <<< 2, P[42] <<< 4, sn58);
  CSA_4 #(.NBITS(NBITS)) csa_n59(P[11] <<< 2, P[43], P[43] <<< 2, P[43] <<< 4, sn59);
  CSA_4 #(.NBITS(NBITS)) csa_n60(P[12] <<< 2, P[44], P[44] <<< 2, P[44] <<< 4, sn60);
  CSA_4 #(.NBITS(NBITS)) csa_n61(P[13] <<< 2, P[45], P[45] <<< 2, P[45] <<< 4, sn61);
  CSA_4 #(.NBITS(NBITS)) csa_n62(P[14] <<< 2, P[46], P[46] <<< 2, P[46] <<< 4, sn62);
  CSA_4 #(.NBITS(NBITS)) csa_n63(P[15] <<< 2, P[47], P[47] <<< 2, P[47] <<< 4, sn63);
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
  assign soma[60] = sp60 - sn60;
  assign soma[61] = sp61 - sn61;
  assign soma[62] = sp62 - sn62;
  assign soma[63] = sp63 - sn63;
endmodule

module MatrixA1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 8
  ) (
    input  logic [NBITS-1:0] P [HADAMARD_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35, sp36, sp37, sp38, sp39, sp40, sp41, sp42, sp43, sp44, sp45, sp46, sp47;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35, sn36, sn37, sn38, sn39, sn40, sn41, sn42, sn43, sn44, sn45, sn46, sn47;

  CSA_7 #(.NBITS(NBITS)) csa_p0(P[0], P[1], P[2], P[3], P[4], P[5] <<< 5, P[6] <<< 5, sp0);
  CSA_3 #(.NBITS(NBITS)) csa_p1(P[1], P[3] <<< 1, P[5] <<< 4, sp1);
  CSA_6 #(.NBITS(NBITS)) csa_p2(P[1], P[2], P[3] <<< 2, P[4] <<< 2, P[5] <<< 3, P[6] <<< 3, sp2);
  CSA_3 #(.NBITS(NBITS)) csa_p3(P[1], P[3] <<< 3, P[5] <<< 2, sp3);
  CSA_6 #(.NBITS(NBITS)) csa_p4(P[1], P[2], P[3] <<< 4, P[4] <<< 4, P[5] <<< 1, P[6] <<< 1, sp4);
  CSA_4 #(.NBITS(NBITS)) csa_p5(P[1], P[3] <<< 5, P[5], P[7], sp5);
  CSA_7 #(.NBITS(NBITS)) csa_p6(P[8], P[9], P[10], P[11], P[12], P[13] <<< 5, P[14] <<< 5, sp6);
  CSA_3 #(.NBITS(NBITS)) csa_p7(P[9], P[11] <<< 1, P[13] <<< 4, sp7);
  CSA_6 #(.NBITS(NBITS)) csa_p8(P[9], P[10], P[11] <<< 2, P[12] <<< 2, P[13] <<< 3, P[14] <<< 3, sp8);
  CSA_3 #(.NBITS(NBITS)) csa_p9(P[9], P[11] <<< 3, P[13] <<< 2, sp9);
  CSA_6 #(.NBITS(NBITS)) csa_p10(P[9], P[10], P[11] <<< 4, P[12] <<< 4, P[13] <<< 1, P[14] <<< 1, sp10);
  CSA_4 #(.NBITS(NBITS)) csa_p11(P[9], P[11] <<< 5, P[13], P[15], sp11);
  CSA_7 #(.NBITS(NBITS)) csa_p12(P[16], P[17], P[18], P[19], P[20], P[21] <<< 5, P[22] <<< 5, sp12);
  CSA_3 #(.NBITS(NBITS)) csa_p13(P[17], P[19] <<< 1, P[21] <<< 4, sp13);
  CSA_6 #(.NBITS(NBITS)) csa_p14(P[17], P[18], P[19] <<< 2, P[20] <<< 2, P[21] <<< 3, P[22] <<< 3, sp14);
  CSA_3 #(.NBITS(NBITS)) csa_p15(P[17], P[19] <<< 3, P[21] <<< 2, sp15);
  CSA_6 #(.NBITS(NBITS)) csa_p16(P[17], P[18], P[19] <<< 4, P[20] <<< 4, P[21] <<< 1, P[22] <<< 1, sp16);
  CSA_4 #(.NBITS(NBITS)) csa_p17(P[17], P[19] <<< 5, P[21], P[23], sp17);
  CSA_7 #(.NBITS(NBITS)) csa_p18(P[24], P[25], P[26], P[27], P[28], P[29] <<< 5, P[30] <<< 5, sp18);
  CSA_3 #(.NBITS(NBITS)) csa_p19(P[25], P[27] <<< 1, P[29] <<< 4, sp19);
  CSA_6 #(.NBITS(NBITS)) csa_p20(P[25], P[26], P[27] <<< 2, P[28] <<< 2, P[29] <<< 3, P[30] <<< 3, sp20);
  CSA_3 #(.NBITS(NBITS)) csa_p21(P[25], P[27] <<< 3, P[29] <<< 2, sp21);
  CSA_6 #(.NBITS(NBITS)) csa_p22(P[25], P[26], P[27] <<< 4, P[28] <<< 4, P[29] <<< 1, P[30] <<< 1, sp22);
  CSA_4 #(.NBITS(NBITS)) csa_p23(P[25], P[27] <<< 5, P[29], P[31], sp23);
  CSA_7 #(.NBITS(NBITS)) csa_p24(P[32], P[33], P[34], P[35], P[36], P[37] <<< 5, P[38] <<< 5, sp24);
  CSA_3 #(.NBITS(NBITS)) csa_p25(P[33], P[35] <<< 1, P[37] <<< 4, sp25);
  CSA_6 #(.NBITS(NBITS)) csa_p26(P[33], P[34], P[35] <<< 2, P[36] <<< 2, P[37] <<< 3, P[38] <<< 3, sp26);
  CSA_3 #(.NBITS(NBITS)) csa_p27(P[33], P[35] <<< 3, P[37] <<< 2, sp27);
  CSA_6 #(.NBITS(NBITS)) csa_p28(P[33], P[34], P[35] <<< 4, P[36] <<< 4, P[37] <<< 1, P[38] <<< 1, sp28);
  CSA_4 #(.NBITS(NBITS)) csa_p29(P[33], P[35] <<< 5, P[37], P[39], sp29);
  CSA_7 #(.NBITS(NBITS)) csa_p30(P[40], P[41], P[42], P[43], P[44], P[45] <<< 5, P[46] <<< 5, sp30);
  CSA_3 #(.NBITS(NBITS)) csa_p31(P[41], P[43] <<< 1, P[45] <<< 4, sp31);
  CSA_6 #(.NBITS(NBITS)) csa_p32(P[41], P[42], P[43] <<< 2, P[44] <<< 2, P[45] <<< 3, P[46] <<< 3, sp32);
  CSA_3 #(.NBITS(NBITS)) csa_p33(P[41], P[43] <<< 3, P[45] <<< 2, sp33);
  CSA_6 #(.NBITS(NBITS)) csa_p34(P[41], P[42], P[43] <<< 4, P[44] <<< 4, P[45] <<< 1, P[46] <<< 1, sp34);
  CSA_4 #(.NBITS(NBITS)) csa_p35(P[41], P[43] <<< 5, P[45], P[47], sp35);
  CSA_7 #(.NBITS(NBITS)) csa_p36(P[48], P[49], P[50], P[51], P[52], P[53] <<< 5, P[54] <<< 5, sp36);
  CSA_3 #(.NBITS(NBITS)) csa_p37(P[49], P[51] <<< 1, P[53] <<< 4, sp37);
  CSA_6 #(.NBITS(NBITS)) csa_p38(P[49], P[50], P[51] <<< 2, P[52] <<< 2, P[53] <<< 3, P[54] <<< 3, sp38);
  CSA_3 #(.NBITS(NBITS)) csa_p39(P[49], P[51] <<< 3, P[53] <<< 2, sp39);
  CSA_6 #(.NBITS(NBITS)) csa_p40(P[49], P[50], P[51] <<< 4, P[52] <<< 4, P[53] <<< 1, P[54] <<< 1, sp40);
  CSA_4 #(.NBITS(NBITS)) csa_p41(P[49], P[51] <<< 5, P[53], P[55], sp41);
  CSA_7 #(.NBITS(NBITS)) csa_p42(P[56], P[57], P[58], P[59], P[60], P[61] <<< 5, P[62] <<< 5, sp42);
  CSA_3 #(.NBITS(NBITS)) csa_p43(P[57], P[59] <<< 1, P[61] <<< 4, sp43);
  CSA_6 #(.NBITS(NBITS)) csa_p44(P[57], P[58], P[59] <<< 2, P[60] <<< 2, P[61] <<< 3, P[62] <<< 3, sp44);
  CSA_3 #(.NBITS(NBITS)) csa_p45(P[57], P[59] <<< 3, P[61] <<< 2, sp45);
  CSA_6 #(.NBITS(NBITS)) csa_p46(P[57], P[58], P[59] <<< 4, P[60] <<< 4, P[61] <<< 1, P[62] <<< 1, sp46);
  CSA_4 #(.NBITS(NBITS)) csa_p47(P[57], P[59] <<< 5, P[61], P[63], sp47);
  CSA_3 #(.NBITS(NBITS)) csa_n1(P[2], P[4] <<< 1, P[6] <<< 4, sn1);
  CSA_3 #(.NBITS(NBITS)) csa_n3(P[2], P[4] <<< 3, P[6] <<< 2, sn3);
  CSA_3 #(.NBITS(NBITS)) csa_n5(P[2], P[4] <<< 5, P[6], sn5);
  CSA_3 #(.NBITS(NBITS)) csa_n7(P[10], P[12] <<< 1, P[14] <<< 4, sn7);
  CSA_3 #(.NBITS(NBITS)) csa_n9(P[10], P[12] <<< 3, P[14] <<< 2, sn9);
  CSA_3 #(.NBITS(NBITS)) csa_n11(P[10], P[12] <<< 5, P[14], sn11);
  CSA_3 #(.NBITS(NBITS)) csa_n13(P[18], P[20] <<< 1, P[22] <<< 4, sn13);
  CSA_3 #(.NBITS(NBITS)) csa_n15(P[18], P[20] <<< 3, P[22] <<< 2, sn15);
  CSA_3 #(.NBITS(NBITS)) csa_n17(P[18], P[20] <<< 5, P[22], sn17);
  CSA_3 #(.NBITS(NBITS)) csa_n19(P[26], P[28] <<< 1, P[30] <<< 4, sn19);
  CSA_3 #(.NBITS(NBITS)) csa_n21(P[26], P[28] <<< 3, P[30] <<< 2, sn21);
  CSA_3 #(.NBITS(NBITS)) csa_n23(P[26], P[28] <<< 5, P[30], sn23);
  CSA_3 #(.NBITS(NBITS)) csa_n25(P[34], P[36] <<< 1, P[38] <<< 4, sn25);
  CSA_3 #(.NBITS(NBITS)) csa_n27(P[34], P[36] <<< 3, P[38] <<< 2, sn27);
  CSA_3 #(.NBITS(NBITS)) csa_n29(P[34], P[36] <<< 5, P[38], sn29);
  CSA_3 #(.NBITS(NBITS)) csa_n31(P[42], P[44] <<< 1, P[46] <<< 4, sn31);
  CSA_3 #(.NBITS(NBITS)) csa_n33(P[42], P[44] <<< 3, P[46] <<< 2, sn33);
  CSA_3 #(.NBITS(NBITS)) csa_n35(P[42], P[44] <<< 5, P[46], sn35);
  CSA_3 #(.NBITS(NBITS)) csa_n37(P[50], P[52] <<< 1, P[54] <<< 4, sn37);
  CSA_3 #(.NBITS(NBITS)) csa_n39(P[50], P[52] <<< 3, P[54] <<< 2, sn39);
  CSA_3 #(.NBITS(NBITS)) csa_n41(P[50], P[52] <<< 5, P[54], sn41);
  CSA_3 #(.NBITS(NBITS)) csa_n43(P[58], P[60] <<< 1, P[62] <<< 4, sn43);
  CSA_3 #(.NBITS(NBITS)) csa_n45(P[58], P[60] <<< 3, P[62] <<< 2, sn45);
  CSA_3 #(.NBITS(NBITS)) csa_n47(P[58], P[60] <<< 5, P[62], sn47);
  assign soma[0] = sp0;
  assign soma[1] = sp1 - sn1;
  assign soma[2] = sp2;
  assign soma[3] = sp3 - sn3;
  assign soma[4] = sp4;
  assign soma[5] = sp5 - sn5;
  assign soma[6] = sp6;
  assign soma[7] = sp7 - sn7;
  assign soma[8] = sp8;
  assign soma[9] = sp9 - sn9;
  assign soma[10] = sp10;
  assign soma[11] = sp11 - sn11;
  assign soma[12] = sp12;
  assign soma[13] = sp13 - sn13;
  assign soma[14] = sp14;
  assign soma[15] = sp15 - sn15;
  assign soma[16] = sp16;
  assign soma[17] = sp17 - sn17;
  assign soma[18] = sp18;
  assign soma[19] = sp19 - sn19;
  assign soma[20] = sp20;
  assign soma[21] = sp21 - sn21;
  assign soma[22] = sp22;
  assign soma[23] = sp23 - sn23;
  assign soma[24] = sp24;
  assign soma[25] = sp25 - sn25;
  assign soma[26] = sp26;
  assign soma[27] = sp27 - sn27;
  assign soma[28] = sp28;
  assign soma[29] = sp29 - sn29;
  assign soma[30] = sp30;
  assign soma[31] = sp31 - sn31;
  assign soma[32] = sp32;
  assign soma[33] = sp33 - sn33;
  assign soma[34] = sp34;
  assign soma[35] = sp35 - sn35;
  assign soma[36] = sp36;
  assign soma[37] = sp37 - sn37;
  assign soma[38] = sp38;
  assign soma[39] = sp39 - sn39;
  assign soma[40] = sp40;
  assign soma[41] = sp41 - sn41;
  assign soma[42] = sp42;
  assign soma[43] = sp43 - sn43;
  assign soma[44] = sp44;
  assign soma[45] = sp45 - sn45;
  assign soma[46] = sp46;
  assign soma[47] = sp47 - sn47;
endmodule

module MatrixA0 #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 6,
    parameter int CONV_INPUT_SIZE = 8,
    parameter int CONV_KERNEL_SIZE = 6,
    parameter int HADAMARD_SIZE = 8
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  logic [NBITS-1:0] sp0, sp1, sp2, sp3, sp4, sp5, sp6, sp7, sp8, sp9, sp10, sp11, sp12, sp13, sp14, sp15, sp16, sp17, sp18, sp19, sp20, sp21, sp22, sp23, sp24, sp25, sp26, sp27, sp28, sp29, sp30, sp31, sp32, sp33, sp34, sp35;
  logic [NBITS-1:0] sn0, sn1, sn2, sn3, sn4, sn5, sn6, sn7, sn8, sn9, sn10, sn11, sn12, sn13, sn14, sn15, sn16, sn17, sn18, sn19, sn20, sn21, sn22, sn23, sn24, sn25, sn26, sn27, sn28, sn29, sn30, sn31, sn32, sn33, sn34, sn35;

  CSA_7 #(.NBITS(NBITS)) csa_p0(P[0], P[6], P[12], P[18], P[24], P[30] <<< 5, P[36] <<< 5, sp0);
  CSA_7 #(.NBITS(NBITS)) csa_p1(P[1], P[7], P[13], P[19], P[25], P[31] <<< 5, P[37] <<< 5, sp1);
  CSA_7 #(.NBITS(NBITS)) csa_p2(P[2], P[8], P[14], P[20], P[26], P[32] <<< 5, P[38] <<< 5, sp2);
  CSA_7 #(.NBITS(NBITS)) csa_p3(P[3], P[9], P[15], P[21], P[27], P[33] <<< 5, P[39] <<< 5, sp3);
  CSA_7 #(.NBITS(NBITS)) csa_p4(P[4], P[10], P[16], P[22], P[28], P[34] <<< 5, P[40] <<< 5, sp4);
  CSA_7 #(.NBITS(NBITS)) csa_p5(P[5], P[11], P[17], P[23], P[29], P[35] <<< 5, P[41] <<< 5, sp5);
  CSA_3 #(.NBITS(NBITS)) csa_p6(P[6], P[18] <<< 1, P[30] <<< 4, sp6);
  CSA_3 #(.NBITS(NBITS)) csa_p7(P[7], P[19] <<< 1, P[31] <<< 4, sp7);
  CSA_3 #(.NBITS(NBITS)) csa_p8(P[8], P[20] <<< 1, P[32] <<< 4, sp8);
  CSA_3 #(.NBITS(NBITS)) csa_p9(P[9], P[21] <<< 1, P[33] <<< 4, sp9);
  CSA_3 #(.NBITS(NBITS)) csa_p10(P[10], P[22] <<< 1, P[34] <<< 4, sp10);
  CSA_3 #(.NBITS(NBITS)) csa_p11(P[11], P[23] <<< 1, P[35] <<< 4, sp11);
  CSA_6 #(.NBITS(NBITS)) csa_p12(P[6], P[12], P[18] <<< 2, P[24] <<< 2, P[30] <<< 3, P[36] <<< 3, sp12);
  CSA_6 #(.NBITS(NBITS)) csa_p13(P[7], P[13], P[19] <<< 2, P[25] <<< 2, P[31] <<< 3, P[37] <<< 3, sp13);
  CSA_6 #(.NBITS(NBITS)) csa_p14(P[8], P[14], P[20] <<< 2, P[26] <<< 2, P[32] <<< 3, P[38] <<< 3, sp14);
  CSA_6 #(.NBITS(NBITS)) csa_p15(P[9], P[15], P[21] <<< 2, P[27] <<< 2, P[33] <<< 3, P[39] <<< 3, sp15);
  CSA_6 #(.NBITS(NBITS)) csa_p16(P[10], P[16], P[22] <<< 2, P[28] <<< 2, P[34] <<< 3, P[40] <<< 3, sp16);
  CSA_6 #(.NBITS(NBITS)) csa_p17(P[11], P[17], P[23] <<< 2, P[29] <<< 2, P[35] <<< 3, P[41] <<< 3, sp17);
  CSA_3 #(.NBITS(NBITS)) csa_p18(P[6], P[18] <<< 3, P[30] <<< 2, sp18);
  CSA_3 #(.NBITS(NBITS)) csa_p19(P[7], P[19] <<< 3, P[31] <<< 2, sp19);
  CSA_3 #(.NBITS(NBITS)) csa_p20(P[8], P[20] <<< 3, P[32] <<< 2, sp20);
  CSA_3 #(.NBITS(NBITS)) csa_p21(P[9], P[21] <<< 3, P[33] <<< 2, sp21);
  CSA_3 #(.NBITS(NBITS)) csa_p22(P[10], P[22] <<< 3, P[34] <<< 2, sp22);
  CSA_3 #(.NBITS(NBITS)) csa_p23(P[11], P[23] <<< 3, P[35] <<< 2, sp23);
  CSA_6 #(.NBITS(NBITS)) csa_p24(P[6], P[12], P[18] <<< 4, P[24] <<< 4, P[30] <<< 1, P[36] <<< 1, sp24);
  CSA_6 #(.NBITS(NBITS)) csa_p25(P[7], P[13], P[19] <<< 4, P[25] <<< 4, P[31] <<< 1, P[37] <<< 1, sp25);
  CSA_6 #(.NBITS(NBITS)) csa_p26(P[8], P[14], P[20] <<< 4, P[26] <<< 4, P[32] <<< 1, P[38] <<< 1, sp26);
  CSA_6 #(.NBITS(NBITS)) csa_p27(P[9], P[15], P[21] <<< 4, P[27] <<< 4, P[33] <<< 1, P[39] <<< 1, sp27);
  CSA_6 #(.NBITS(NBITS)) csa_p28(P[10], P[16], P[22] <<< 4, P[28] <<< 4, P[34] <<< 1, P[40] <<< 1, sp28);
  CSA_6 #(.NBITS(NBITS)) csa_p29(P[11], P[17], P[23] <<< 4, P[29] <<< 4, P[35] <<< 1, P[41] <<< 1, sp29);
  CSA_4 #(.NBITS(NBITS)) csa_p30(P[6], P[18] <<< 5, P[30], P[42], sp30);
  CSA_4 #(.NBITS(NBITS)) csa_p31(P[7], P[19] <<< 5, P[31], P[43], sp31);
  CSA_4 #(.NBITS(NBITS)) csa_p32(P[8], P[20] <<< 5, P[32], P[44], sp32);
  CSA_4 #(.NBITS(NBITS)) csa_p33(P[9], P[21] <<< 5, P[33], P[45], sp33);
  CSA_4 #(.NBITS(NBITS)) csa_p34(P[10], P[22] <<< 5, P[34], P[46], sp34);
  CSA_4 #(.NBITS(NBITS)) csa_p35(P[11], P[23] <<< 5, P[35], P[47], sp35);
  CSA_3 #(.NBITS(NBITS)) csa_n6(P[12], P[24] <<< 1, P[36] <<< 4, sn6);
  CSA_3 #(.NBITS(NBITS)) csa_n7(P[13], P[25] <<< 1, P[37] <<< 4, sn7);
  CSA_3 #(.NBITS(NBITS)) csa_n8(P[14], P[26] <<< 1, P[38] <<< 4, sn8);
  CSA_3 #(.NBITS(NBITS)) csa_n9(P[15], P[27] <<< 1, P[39] <<< 4, sn9);
  CSA_3 #(.NBITS(NBITS)) csa_n10(P[16], P[28] <<< 1, P[40] <<< 4, sn10);
  CSA_3 #(.NBITS(NBITS)) csa_n11(P[17], P[29] <<< 1, P[41] <<< 4, sn11);
  CSA_3 #(.NBITS(NBITS)) csa_n18(P[12], P[24] <<< 3, P[36] <<< 2, sn18);
  CSA_3 #(.NBITS(NBITS)) csa_n19(P[13], P[25] <<< 3, P[37] <<< 2, sn19);
  CSA_3 #(.NBITS(NBITS)) csa_n20(P[14], P[26] <<< 3, P[38] <<< 2, sn20);
  CSA_3 #(.NBITS(NBITS)) csa_n21(P[15], P[27] <<< 3, P[39] <<< 2, sn21);
  CSA_3 #(.NBITS(NBITS)) csa_n22(P[16], P[28] <<< 3, P[40] <<< 2, sn22);
  CSA_3 #(.NBITS(NBITS)) csa_n23(P[17], P[29] <<< 3, P[41] <<< 2, sn23);
  CSA_3 #(.NBITS(NBITS)) csa_n30(P[12], P[24] <<< 5, P[36], sn30);
  CSA_3 #(.NBITS(NBITS)) csa_n31(P[13], P[25] <<< 5, P[37], sn31);
  CSA_3 #(.NBITS(NBITS)) csa_n32(P[14], P[26] <<< 5, P[38], sn32);
  CSA_3 #(.NBITS(NBITS)) csa_n33(P[15], P[27] <<< 5, P[39], sn33);
  CSA_3 #(.NBITS(NBITS)) csa_n34(P[16], P[28] <<< 5, P[40], sn34);
  CSA_3 #(.NBITS(NBITS)) csa_n35(P[17], P[29] <<< 5, P[41], sn35);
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
  assign soma[24] = sp24;
  assign soma[25] = sp25;
  assign soma[26] = sp26;
  assign soma[27] = sp27;
  assign soma[28] = sp28;
  assign soma[29] = sp29;
  assign soma[30] = sp30 - sn30;
  assign soma[31] = sp31 - sn31;
  assign soma[32] = sp32 - sn32;
  assign soma[33] = sp33 - sn33;
  assign soma[34] = sp34 - sn34;
  assign soma[35] = sp35 - sn35;
endmodule
