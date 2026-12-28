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

  assign soma[0] = (P[2] * 21) + (P[6] * 4) - ((P[0] * 4) + (P[4] * 21));
  assign soma[1] = (P[1] * 4) + (P[2] * 4) + (P[5] * 4) + (P[6] * 4) - ((P[3] * 17) + (P[4] * 17));
  assign soma[2] = (P[2] * 4) + (P[3] * 17) + (P[6] * 4) - ((P[1] * 4) + (P[4] * 17) + (P[5] * 4));
  assign soma[3] = (P[1] * 2) + P[2] + (P[5] * 8) + (P[6] * 4) - ((P[3] * 10) + (P[4] * 5));
  assign soma[4] = P[2] + (P[3] * 10) + (P[6] * 4) - ((P[1] * 2) + (P[4] * 5) + (P[5] * 8));
  assign soma[5] = (P[1] * 4) + (P[2] * 8) + P[5] + (P[6] * 2) - ((P[3] * 5) + (P[4] * 10));
  assign soma[6] = (P[2] * 8) + (P[3] * 5) + (P[6] * 2) - ((P[1] * 4) + (P[4] * 10) + P[5]);
  assign soma[7] = (P[3] * 21) + (P[7] * 4) - ((P[1] * 4) + (P[5] * 21));
  assign soma[8] = (P[10] * 21) + (P[14] * 4) - ((P[8] * 4) + (P[12] * 21));
  assign soma[9] = (P[9] * 4) + (P[10] * 4) + (P[13] * 4) + (P[14] * 4) - ((P[11] * 17) + (P[12] * 17));
  assign soma[10] = (P[10] * 4) + (P[11] * 17) + (P[14] * 4) - ((P[9] * 4) + (P[12] * 17) + (P[13] * 4));
  assign soma[11] = (P[9] * 2) + P[10] + (P[13] * 8) + (P[14] * 4) - ((P[11] * 10) + (P[12] * 5));
  assign soma[12] = P[10] + (P[11] * 10) + (P[14] * 4) - ((P[9] * 2) + (P[12] * 5) + (P[13] * 8));
  assign soma[13] = (P[9] * 4) + (P[10] * 8) + P[13] + (P[14] * 2) - ((P[11] * 5) + (P[12] * 10));
  assign soma[14] = (P[10] * 8) + (P[11] * 5) + (P[14] * 2) - ((P[9] * 4) + (P[12] * 10) + P[13]);
  assign soma[15] = (P[11] * 21) + (P[15] * 4) - ((P[9] * 4) + (P[13] * 21));
  assign soma[16] = (P[18] * 21) + (P[22] * 4) - ((P[16] * 4) + (P[20] * 21));
  assign soma[17] = (P[17] * 4) + (P[18] * 4) + (P[21] * 4) + (P[22] * 4) - ((P[19] * 17) + (P[20] * 17));
  assign soma[18] = (P[18] * 4) + (P[19] * 17) + (P[22] * 4) - ((P[17] * 4) + (P[20] * 17) + (P[21] * 4));
  assign soma[19] = (P[17] * 2) + P[18] + (P[21] * 8) + (P[22] * 4) - ((P[19] * 10) + (P[20] * 5));
  assign soma[20] = P[18] + (P[19] * 10) + (P[22] * 4) - ((P[17] * 2) + (P[20] * 5) + (P[21] * 8));
  assign soma[21] = (P[17] * 4) + (P[18] * 8) + P[21] + (P[22] * 2) - ((P[19] * 5) + (P[20] * 10));
  assign soma[22] = (P[18] * 8) + (P[19] * 5) + (P[22] * 2) - ((P[17] * 4) + (P[20] * 10) + P[21]);
  assign soma[23] = (P[19] * 21) + (P[23] * 4) - ((P[17] * 4) + (P[21] * 21));
  assign soma[24] = (P[26] * 21) + (P[30] * 4) - ((P[24] * 4) + (P[28] * 21));
  assign soma[25] = (P[25] * 4) + (P[26] * 4) + (P[29] * 4) + (P[30] * 4) - ((P[27] * 17) + (P[28] * 17));
  assign soma[26] = (P[26] * 4) + (P[27] * 17) + (P[30] * 4) - ((P[25] * 4) + (P[28] * 17) + (P[29] * 4));
  assign soma[27] = (P[25] * 2) + P[26] + (P[29] * 8) + (P[30] * 4) - ((P[27] * 10) + (P[28] * 5));
  assign soma[28] = P[26] + (P[27] * 10) + (P[30] * 4) - ((P[25] * 2) + (P[28] * 5) + (P[29] * 8));
  assign soma[29] = (P[25] * 4) + (P[26] * 8) + P[29] + (P[30] * 2) - ((P[27] * 5) + (P[28] * 10));
  assign soma[30] = (P[26] * 8) + (P[27] * 5) + (P[30] * 2) - ((P[25] * 4) + (P[28] * 10) + P[29]);
  assign soma[31] = (P[27] * 21) + (P[31] * 4) - ((P[25] * 4) + (P[29] * 21));
  assign soma[32] = (P[34] * 21) + (P[38] * 4) - ((P[32] * 4) + (P[36] * 21));
  assign soma[33] = (P[33] * 4) + (P[34] * 4) + (P[37] * 4) + (P[38] * 4) - ((P[35] * 17) + (P[36] * 17));
  assign soma[34] = (P[34] * 4) + (P[35] * 17) + (P[38] * 4) - ((P[33] * 4) + (P[36] * 17) + (P[37] * 4));
  assign soma[35] = (P[33] * 2) + P[34] + (P[37] * 8) + (P[38] * 4) - ((P[35] * 10) + (P[36] * 5));
  assign soma[36] = P[34] + (P[35] * 10) + (P[38] * 4) - ((P[33] * 2) + (P[36] * 5) + (P[37] * 8));
  assign soma[37] = (P[33] * 4) + (P[34] * 8) + P[37] + (P[38] * 2) - ((P[35] * 5) + (P[36] * 10));
  assign soma[38] = (P[34] * 8) + (P[35] * 5) + (P[38] * 2) - ((P[33] * 4) + (P[36] * 10) + P[37]);
  assign soma[39] = (P[35] * 21) + (P[39] * 4) - ((P[33] * 4) + (P[37] * 21));
  assign soma[40] = (P[42] * 21) + (P[46] * 4) - ((P[40] * 4) + (P[44] * 21));
  assign soma[41] = (P[41] * 4) + (P[42] * 4) + (P[45] * 4) + (P[46] * 4) - ((P[43] * 17) + (P[44] * 17));
  assign soma[42] = (P[42] * 4) + (P[43] * 17) + (P[46] * 4) - ((P[41] * 4) + (P[44] * 17) + (P[45] * 4));
  assign soma[43] = (P[41] * 2) + P[42] + (P[45] * 8) + (P[46] * 4) - ((P[43] * 10) + (P[44] * 5));
  assign soma[44] = P[42] + (P[43] * 10) + (P[46] * 4) - ((P[41] * 2) + (P[44] * 5) + (P[45] * 8));
  assign soma[45] = (P[41] * 4) + (P[42] * 8) + P[45] + (P[46] * 2) - ((P[43] * 5) + (P[44] * 10));
  assign soma[46] = (P[42] * 8) + (P[43] * 5) + (P[46] * 2) - ((P[41] * 4) + (P[44] * 10) + P[45]);
  assign soma[47] = (P[43] * 21) + (P[47] * 4) - ((P[41] * 4) + (P[45] * 21));
  assign soma[48] = (P[50] * 21) + (P[54] * 4) - ((P[48] * 4) + (P[52] * 21));
  assign soma[49] = (P[49] * 4) + (P[50] * 4) + (P[53] * 4) + (P[54] * 4) - ((P[51] * 17) + (P[52] * 17));
  assign soma[50] = (P[50] * 4) + (P[51] * 17) + (P[54] * 4) - ((P[49] * 4) + (P[52] * 17) + (P[53] * 4));
  assign soma[51] = (P[49] * 2) + P[50] + (P[53] * 8) + (P[54] * 4) - ((P[51] * 10) + (P[52] * 5));
  assign soma[52] = P[50] + (P[51] * 10) + (P[54] * 4) - ((P[49] * 2) + (P[52] * 5) + (P[53] * 8));
  assign soma[53] = (P[49] * 4) + (P[50] * 8) + P[53] + (P[54] * 2) - ((P[51] * 5) + (P[52] * 10));
  assign soma[54] = (P[50] * 8) + (P[51] * 5) + (P[54] * 2) - ((P[49] * 4) + (P[52] * 10) + P[53]);
  assign soma[55] = (P[51] * 21) + (P[55] * 4) - ((P[49] * 4) + (P[53] * 21));
  assign soma[56] = (P[58] * 21) + (P[62] * 4) - ((P[56] * 4) + (P[60] * 21));
  assign soma[57] = (P[57] * 4) + (P[58] * 4) + (P[61] * 4) + (P[62] * 4) - ((P[59] * 17) + (P[60] * 17));
  assign soma[58] = (P[58] * 4) + (P[59] * 17) + (P[62] * 4) - ((P[57] * 4) + (P[60] * 17) + (P[61] * 4));
  assign soma[59] = (P[57] * 2) + P[58] + (P[61] * 8) + (P[62] * 4) - ((P[59] * 10) + (P[60] * 5));
  assign soma[60] = P[58] + (P[59] * 10) + (P[62] * 4) - ((P[57] * 2) + (P[60] * 5) + (P[61] * 8));
  assign soma[61] = (P[57] * 4) + (P[58] * 8) + P[61] + (P[62] * 2) - ((P[59] * 5) + (P[60] * 10));
  assign soma[62] = (P[58] * 8) + (P[59] * 5) + (P[62] * 2) - ((P[57] * 4) + (P[60] * 10) + P[61]);
  assign soma[63] = (P[59] * 21) + (P[63] * 4) - ((P[57] * 4) + (P[61] * 21));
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

  assign soma[0] = (P[16] * 21) + (P[48] * 4) - ((P[0] * 4) + (P[32] * 21));
  assign soma[1] = (P[17] * 21) + (P[49] * 4) - ((P[1] * 4) + (P[33] * 21));
  assign soma[2] = (P[18] * 21) + (P[50] * 4) - ((P[2] * 4) + (P[34] * 21));
  assign soma[3] = (P[19] * 21) + (P[51] * 4) - ((P[3] * 4) + (P[35] * 21));
  assign soma[4] = (P[20] * 21) + (P[52] * 4) - ((P[4] * 4) + (P[36] * 21));
  assign soma[5] = (P[21] * 21) + (P[53] * 4) - ((P[5] * 4) + (P[37] * 21));
  assign soma[6] = (P[22] * 21) + (P[54] * 4) - ((P[6] * 4) + (P[38] * 21));
  assign soma[7] = (P[23] * 21) + (P[55] * 4) - ((P[7] * 4) + (P[39] * 21));
  assign soma[8] = (P[8] * 4) + (P[16] * 4) + (P[40] * 4) + (P[48] * 4) - ((P[24] * 17) + (P[32] * 17));
  assign soma[9] = (P[9] * 4) + (P[17] * 4) + (P[41] * 4) + (P[49] * 4) - ((P[25] * 17) + (P[33] * 17));
  assign soma[10] = (P[10] * 4) + (P[18] * 4) + (P[42] * 4) + (P[50] * 4) - ((P[26] * 17) + (P[34] * 17));
  assign soma[11] = (P[11] * 4) + (P[19] * 4) + (P[43] * 4) + (P[51] * 4) - ((P[27] * 17) + (P[35] * 17));
  assign soma[12] = (P[12] * 4) + (P[20] * 4) + (P[44] * 4) + (P[52] * 4) - ((P[28] * 17) + (P[36] * 17));
  assign soma[13] = (P[13] * 4) + (P[21] * 4) + (P[45] * 4) + (P[53] * 4) - ((P[29] * 17) + (P[37] * 17));
  assign soma[14] = (P[14] * 4) + (P[22] * 4) + (P[46] * 4) + (P[54] * 4) - ((P[30] * 17) + (P[38] * 17));
  assign soma[15] = (P[15] * 4) + (P[23] * 4) + (P[47] * 4) + (P[55] * 4) - ((P[31] * 17) + (P[39] * 17));
  assign soma[16] = (P[16] * 4) + (P[24] * 17) + (P[48] * 4) - ((P[8] * 4) + (P[32] * 17) + (P[40] * 4));
  assign soma[17] = (P[17] * 4) + (P[25] * 17) + (P[49] * 4) - ((P[9] * 4) + (P[33] * 17) + (P[41] * 4));
  assign soma[18] = (P[18] * 4) + (P[26] * 17) + (P[50] * 4) - ((P[10] * 4) + (P[34] * 17) + (P[42] * 4));
  assign soma[19] = (P[19] * 4) + (P[27] * 17) + (P[51] * 4) - ((P[11] * 4) + (P[35] * 17) + (P[43] * 4));
  assign soma[20] = (P[20] * 4) + (P[28] * 17) + (P[52] * 4) - ((P[12] * 4) + (P[36] * 17) + (P[44] * 4));
  assign soma[21] = (P[21] * 4) + (P[29] * 17) + (P[53] * 4) - ((P[13] * 4) + (P[37] * 17) + (P[45] * 4));
  assign soma[22] = (P[22] * 4) + (P[30] * 17) + (P[54] * 4) - ((P[14] * 4) + (P[38] * 17) + (P[46] * 4));
  assign soma[23] = (P[23] * 4) + (P[31] * 17) + (P[55] * 4) - ((P[15] * 4) + (P[39] * 17) + (P[47] * 4));
  assign soma[24] = (P[8] * 2) + P[16] + (P[40] * 8) + (P[48] * 4) - ((P[24] * 10) + (P[32] * 5));
  assign soma[25] = (P[9] * 2) + P[17] + (P[41] * 8) + (P[49] * 4) - ((P[25] * 10) + (P[33] * 5));
  assign soma[26] = (P[10] * 2) + P[18] + (P[42] * 8) + (P[50] * 4) - ((P[26] * 10) + (P[34] * 5));
  assign soma[27] = (P[11] * 2) + P[19] + (P[43] * 8) + (P[51] * 4) - ((P[27] * 10) + (P[35] * 5));
  assign soma[28] = (P[12] * 2) + P[20] + (P[44] * 8) + (P[52] * 4) - ((P[28] * 10) + (P[36] * 5));
  assign soma[29] = (P[13] * 2) + P[21] + (P[45] * 8) + (P[53] * 4) - ((P[29] * 10) + (P[37] * 5));
  assign soma[30] = (P[14] * 2) + P[22] + (P[46] * 8) + (P[54] * 4) - ((P[30] * 10) + (P[38] * 5));
  assign soma[31] = (P[15] * 2) + P[23] + (P[47] * 8) + (P[55] * 4) - ((P[31] * 10) + (P[39] * 5));
  assign soma[32] = P[16] + (P[24] * 10) + (P[48] * 4) - ((P[8] * 2) + (P[32] * 5) + (P[40] * 8));
  assign soma[33] = P[17] + (P[25] * 10) + (P[49] * 4) - ((P[9] * 2) + (P[33] * 5) + (P[41] * 8));
  assign soma[34] = P[18] + (P[26] * 10) + (P[50] * 4) - ((P[10] * 2) + (P[34] * 5) + (P[42] * 8));
  assign soma[35] = P[19] + (P[27] * 10) + (P[51] * 4) - ((P[11] * 2) + (P[35] * 5) + (P[43] * 8));
  assign soma[36] = P[20] + (P[28] * 10) + (P[52] * 4) - ((P[12] * 2) + (P[36] * 5) + (P[44] * 8));
  assign soma[37] = P[21] + (P[29] * 10) + (P[53] * 4) - ((P[13] * 2) + (P[37] * 5) + (P[45] * 8));
  assign soma[38] = P[22] + (P[30] * 10) + (P[54] * 4) - ((P[14] * 2) + (P[38] * 5) + (P[46] * 8));
  assign soma[39] = P[23] + (P[31] * 10) + (P[55] * 4) - ((P[15] * 2) + (P[39] * 5) + (P[47] * 8));
  assign soma[40] = (P[8] * 4) + (P[16] * 8) + P[40] + (P[48] * 2) - ((P[24] * 5) + (P[32] * 10));
  assign soma[41] = (P[9] * 4) + (P[17] * 8) + P[41] + (P[49] * 2) - ((P[25] * 5) + (P[33] * 10));
  assign soma[42] = (P[10] * 4) + (P[18] * 8) + P[42] + (P[50] * 2) - ((P[26] * 5) + (P[34] * 10));
  assign soma[43] = (P[11] * 4) + (P[19] * 8) + P[43] + (P[51] * 2) - ((P[27] * 5) + (P[35] * 10));
  assign soma[44] = (P[12] * 4) + (P[20] * 8) + P[44] + (P[52] * 2) - ((P[28] * 5) + (P[36] * 10));
  assign soma[45] = (P[13] * 4) + (P[21] * 8) + P[45] + (P[53] * 2) - ((P[29] * 5) + (P[37] * 10));
  assign soma[46] = (P[14] * 4) + (P[22] * 8) + P[46] + (P[54] * 2) - ((P[30] * 5) + (P[38] * 10));
  assign soma[47] = (P[15] * 4) + (P[23] * 8) + P[47] + (P[55] * 2) - ((P[31] * 5) + (P[39] * 10));
  assign soma[48] = (P[16] * 8) + (P[24] * 5) + (P[48] * 2) - ((P[8] * 4) + (P[32] * 10) + P[40]);
  assign soma[49] = (P[17] * 8) + (P[25] * 5) + (P[49] * 2) - ((P[9] * 4) + (P[33] * 10) + P[41]);
  assign soma[50] = (P[18] * 8) + (P[26] * 5) + (P[50] * 2) - ((P[10] * 4) + (P[34] * 10) + P[42]);
  assign soma[51] = (P[19] * 8) + (P[27] * 5) + (P[51] * 2) - ((P[11] * 4) + (P[35] * 10) + P[43]);
  assign soma[52] = (P[20] * 8) + (P[28] * 5) + (P[52] * 2) - ((P[12] * 4) + (P[36] * 10) + P[44]);
  assign soma[53] = (P[21] * 8) + (P[29] * 5) + (P[53] * 2) - ((P[13] * 4) + (P[37] * 10) + P[45]);
  assign soma[54] = (P[22] * 8) + (P[30] * 5) + (P[54] * 2) - ((P[14] * 4) + (P[38] * 10) + P[46]);
  assign soma[55] = (P[23] * 8) + (P[31] * 5) + (P[55] * 2) - ((P[15] * 4) + (P[39] * 10) + P[47]);
  assign soma[56] = (P[24] * 21) + (P[56] * 4) - ((P[8] * 4) + (P[40] * 21));
  assign soma[57] = (P[25] * 21) + (P[57] * 4) - ((P[9] * 4) + (P[41] * 21));
  assign soma[58] = (P[26] * 21) + (P[58] * 4) - ((P[10] * 4) + (P[42] * 21));
  assign soma[59] = (P[27] * 21) + (P[59] * 4) - ((P[11] * 4) + (P[43] * 21));
  assign soma[60] = (P[28] * 21) + (P[60] * 4) - ((P[12] * 4) + (P[44] * 21));
  assign soma[61] = (P[29] * 21) + (P[61] * 4) - ((P[13] * 4) + (P[45] * 21));
  assign soma[62] = (P[30] * 21) + (P[62] * 4) - ((P[14] * 4) + (P[46] * 21));
  assign soma[63] = (P[31] * 21) + (P[63] * 4) - ((P[15] * 4) + (P[47] * 21));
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

  assign soma[0] = P[0] + P[1] + P[2] + P[3] + P[4] + (P[5] * 32) + (P[6] * 32);
  assign soma[1] = P[1] + (P[3] * 2) + (P[5] * 16) - (P[2] + (P[4] * 2) + (P[6] * 16));
  assign soma[2] = P[1] + P[2] + (P[3] * 4) + (P[4] * 4) + (P[5] * 8) + (P[6] * 8);
  assign soma[3] = P[1] + (P[3] * 8) + (P[5] * 4) - (P[2] + (P[4] * 8) + (P[6] * 4));
  assign soma[4] = P[1] + P[2] + (P[3] * 16) + (P[4] * 16) + (P[5] * 2) + (P[6] * 2);
  assign soma[5] = P[1] + (P[3] * 32) + P[5] + P[7] - (P[2] + (P[4] * 32) + P[6]);
  assign soma[6] = P[8] + P[9] + P[10] + P[11] + P[12] + (P[13] * 32) + (P[14] * 32);
  assign soma[7] = P[9] + (P[11] * 2) + (P[13] * 16) - (P[10] + (P[12] * 2) + (P[14] * 16));
  assign soma[8] = P[9] + P[10] + (P[11] * 4) + (P[12] * 4) + (P[13] * 8) + (P[14] * 8);
  assign soma[9] = P[9] + (P[11] * 8) + (P[13] * 4) - (P[10] + (P[12] * 8) + (P[14] * 4));
  assign soma[10] = P[9] + P[10] + (P[11] * 16) + (P[12] * 16) + (P[13] * 2) + (P[14] * 2);
  assign soma[11] = P[9] + (P[11] * 32) + P[13] + P[15] - (P[10] + (P[12] * 32) + P[14]);
  assign soma[12] = P[16] + P[17] + P[18] + P[19] + P[20] + (P[21] * 32) + (P[22] * 32);
  assign soma[13] = P[17] + (P[19] * 2) + (P[21] * 16) - (P[18] + (P[20] * 2) + (P[22] * 16));
  assign soma[14] = P[17] + P[18] + (P[19] * 4) + (P[20] * 4) + (P[21] * 8) + (P[22] * 8);
  assign soma[15] = P[17] + (P[19] * 8) + (P[21] * 4) - (P[18] + (P[20] * 8) + (P[22] * 4));
  assign soma[16] = P[17] + P[18] + (P[19] * 16) + (P[20] * 16) + (P[21] * 2) + (P[22] * 2);
  assign soma[17] = P[17] + (P[19] * 32) + P[21] + P[23] - (P[18] + (P[20] * 32) + P[22]);
  assign soma[18] = P[24] + P[25] + P[26] + P[27] + P[28] + (P[29] * 32) + (P[30] * 32);
  assign soma[19] = P[25] + (P[27] * 2) + (P[29] * 16) - (P[26] + (P[28] * 2) + (P[30] * 16));
  assign soma[20] = P[25] + P[26] + (P[27] * 4) + (P[28] * 4) + (P[29] * 8) + (P[30] * 8);
  assign soma[21] = P[25] + (P[27] * 8) + (P[29] * 4) - (P[26] + (P[28] * 8) + (P[30] * 4));
  assign soma[22] = P[25] + P[26] + (P[27] * 16) + (P[28] * 16) + (P[29] * 2) + (P[30] * 2);
  assign soma[23] = P[25] + (P[27] * 32) + P[29] + P[31] - (P[26] + (P[28] * 32) + P[30]);
  assign soma[24] = P[32] + P[33] + P[34] + P[35] + P[36] + (P[37] * 32) + (P[38] * 32);
  assign soma[25] = P[33] + (P[35] * 2) + (P[37] * 16) - (P[34] + (P[36] * 2) + (P[38] * 16));
  assign soma[26] = P[33] + P[34] + (P[35] * 4) + (P[36] * 4) + (P[37] * 8) + (P[38] * 8);
  assign soma[27] = P[33] + (P[35] * 8) + (P[37] * 4) - (P[34] + (P[36] * 8) + (P[38] * 4));
  assign soma[28] = P[33] + P[34] + (P[35] * 16) + (P[36] * 16) + (P[37] * 2) + (P[38] * 2);
  assign soma[29] = P[33] + (P[35] * 32) + P[37] + P[39] - (P[34] + (P[36] * 32) + P[38]);
  assign soma[30] = P[40] + P[41] + P[42] + P[43] + P[44] + (P[45] * 32) + (P[46] * 32);
  assign soma[31] = P[41] + (P[43] * 2) + (P[45] * 16) - (P[42] + (P[44] * 2) + (P[46] * 16));
  assign soma[32] = P[41] + P[42] + (P[43] * 4) + (P[44] * 4) + (P[45] * 8) + (P[46] * 8);
  assign soma[33] = P[41] + (P[43] * 8) + (P[45] * 4) - (P[42] + (P[44] * 8) + (P[46] * 4));
  assign soma[34] = P[41] + P[42] + (P[43] * 16) + (P[44] * 16) + (P[45] * 2) + (P[46] * 2);
  assign soma[35] = P[41] + (P[43] * 32) + P[45] + P[47] - (P[42] + (P[44] * 32) + P[46]);
  assign soma[36] = P[48] + P[49] + P[50] + P[51] + P[52] + (P[53] * 32) + (P[54] * 32);
  assign soma[37] = P[49] + (P[51] * 2) + (P[53] * 16) - (P[50] + (P[52] * 2) + (P[54] * 16));
  assign soma[38] = P[49] + P[50] + (P[51] * 4) + (P[52] * 4) + (P[53] * 8) + (P[54] * 8);
  assign soma[39] = P[49] + (P[51] * 8) + (P[53] * 4) - (P[50] + (P[52] * 8) + (P[54] * 4));
  assign soma[40] = P[49] + P[50] + (P[51] * 16) + (P[52] * 16) + (P[53] * 2) + (P[54] * 2);
  assign soma[41] = P[49] + (P[51] * 32) + P[53] + P[55] - (P[50] + (P[52] * 32) + P[54]);
  assign soma[42] = P[56] + P[57] + P[58] + P[59] + P[60] + (P[61] * 32) + (P[62] * 32);
  assign soma[43] = P[57] + (P[59] * 2) + (P[61] * 16) - (P[58] + (P[60] * 2) + (P[62] * 16));
  assign soma[44] = P[57] + P[58] + (P[59] * 4) + (P[60] * 4) + (P[61] * 8) + (P[62] * 8);
  assign soma[45] = P[57] + (P[59] * 8) + (P[61] * 4) - (P[58] + (P[60] * 8) + (P[62] * 4));
  assign soma[46] = P[57] + P[58] + (P[59] * 16) + (P[60] * 16) + (P[61] * 2) + (P[62] * 2);
  assign soma[47] = P[57] + (P[59] * 32) + P[61] + P[63] - (P[58] + (P[60] * 32) + P[62]);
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

  assign soma[0] = P[0] + P[6] + P[12] + P[18] + P[24] + (P[30] * 32) + (P[36] * 32);
  assign soma[1] = P[1] + P[7] + P[13] + P[19] + P[25] + (P[31] * 32) + (P[37] * 32);
  assign soma[2] = P[2] + P[8] + P[14] + P[20] + P[26] + (P[32] * 32) + (P[38] * 32);
  assign soma[3] = P[3] + P[9] + P[15] + P[21] + P[27] + (P[33] * 32) + (P[39] * 32);
  assign soma[4] = P[4] + P[10] + P[16] + P[22] + P[28] + (P[34] * 32) + (P[40] * 32);
  assign soma[5] = P[5] + P[11] + P[17] + P[23] + P[29] + (P[35] * 32) + (P[41] * 32);
  assign soma[6] = P[6] + (P[18] * 2) + (P[30] * 16) - (P[12] + (P[24] * 2) + (P[36] * 16));
  assign soma[7] = P[7] + (P[19] * 2) + (P[31] * 16) - (P[13] + (P[25] * 2) + (P[37] * 16));
  assign soma[8] = P[8] + (P[20] * 2) + (P[32] * 16) - (P[14] + (P[26] * 2) + (P[38] * 16));
  assign soma[9] = P[9] + (P[21] * 2) + (P[33] * 16) - (P[15] + (P[27] * 2) + (P[39] * 16));
  assign soma[10] = P[10] + (P[22] * 2) + (P[34] * 16) - (P[16] + (P[28] * 2) + (P[40] * 16));
  assign soma[11] = P[11] + (P[23] * 2) + (P[35] * 16) - (P[17] + (P[29] * 2) + (P[41] * 16));
  assign soma[12] = P[6] + P[12] + (P[18] * 4) + (P[24] * 4) + (P[30] * 8) + (P[36] * 8);
  assign soma[13] = P[7] + P[13] + (P[19] * 4) + (P[25] * 4) + (P[31] * 8) + (P[37] * 8);
  assign soma[14] = P[8] + P[14] + (P[20] * 4) + (P[26] * 4) + (P[32] * 8) + (P[38] * 8);
  assign soma[15] = P[9] + P[15] + (P[21] * 4) + (P[27] * 4) + (P[33] * 8) + (P[39] * 8);
  assign soma[16] = P[10] + P[16] + (P[22] * 4) + (P[28] * 4) + (P[34] * 8) + (P[40] * 8);
  assign soma[17] = P[11] + P[17] + (P[23] * 4) + (P[29] * 4) + (P[35] * 8) + (P[41] * 8);
  assign soma[18] = P[6] + (P[18] * 8) + (P[30] * 4) - (P[12] + (P[24] * 8) + (P[36] * 4));
  assign soma[19] = P[7] + (P[19] * 8) + (P[31] * 4) - (P[13] + (P[25] * 8) + (P[37] * 4));
  assign soma[20] = P[8] + (P[20] * 8) + (P[32] * 4) - (P[14] + (P[26] * 8) + (P[38] * 4));
  assign soma[21] = P[9] + (P[21] * 8) + (P[33] * 4) - (P[15] + (P[27] * 8) + (P[39] * 4));
  assign soma[22] = P[10] + (P[22] * 8) + (P[34] * 4) - (P[16] + (P[28] * 8) + (P[40] * 4));
  assign soma[23] = P[11] + (P[23] * 8) + (P[35] * 4) - (P[17] + (P[29] * 8) + (P[41] * 4));
  assign soma[24] = P[6] + P[12] + (P[18] * 16) + (P[24] * 16) + (P[30] * 2) + (P[36] * 2);
  assign soma[25] = P[7] + P[13] + (P[19] * 16) + (P[25] * 16) + (P[31] * 2) + (P[37] * 2);
  assign soma[26] = P[8] + P[14] + (P[20] * 16) + (P[26] * 16) + (P[32] * 2) + (P[38] * 2);
  assign soma[27] = P[9] + P[15] + (P[21] * 16) + (P[27] * 16) + (P[33] * 2) + (P[39] * 2);
  assign soma[28] = P[10] + P[16] + (P[22] * 16) + (P[28] * 16) + (P[34] * 2) + (P[40] * 2);
  assign soma[29] = P[11] + P[17] + (P[23] * 16) + (P[29] * 16) + (P[35] * 2) + (P[41] * 2);
  assign soma[30] = P[6] + (P[18] * 32) + P[30] + P[42] - (P[12] + (P[24] * 32) + P[36]);
  assign soma[31] = P[7] + (P[19] * 32) + P[31] + P[43] - (P[13] + (P[25] * 32) + P[37]);
  assign soma[32] = P[8] + (P[20] * 32) + P[32] + P[44] - (P[14] + (P[26] * 32) + P[38]);
  assign soma[33] = P[9] + (P[21] * 32) + P[33] + P[45] - (P[15] + (P[27] * 32) + P[39]);
  assign soma[34] = P[10] + (P[22] * 32) + P[34] + P[46] - (P[16] + (P[28] * 32) + P[40]);
  assign soma[35] = P[11] + (P[23] * 32) + P[35] + P[47] - (P[17] + (P[29] * 32) + P[41]);
endmodule
