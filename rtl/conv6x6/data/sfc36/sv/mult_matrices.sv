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

  assign soma[0] = P[1] + P[2] + P[3] + P[4] + P[5] + P[6];
  assign soma[1] = P[1] + P[2] - (P[4] + P[5]);
  assign soma[2] = P[5] + P[6] - (P[2] + P[3]);
  assign soma[3] = P[1] + P[6] - (P[3] + P[4]);
  assign soma[4] = P[1] + P[4] - (P[3] + P[6]);
  assign soma[5] = P[3] + P[6] - (P[2] + P[5]);
  assign soma[6] = P[1] + P[4] - (P[2] + P[5]);
  assign soma[7] = P[1] + P[3] + P[5] - (P[2] + P[4] + P[6]);
  assign soma[8] = P[0] - (P[6]);
  assign soma[9] = P[7] - (P[1]);
  assign soma[10] = P[9] + P[10] + P[11] + P[12] + P[13] + P[14];
  assign soma[11] = P[9] + P[10] - (P[12] + P[13]);
  assign soma[12] = P[13] + P[14] - (P[10] + P[11]);
  assign soma[13] = P[9] + P[14] - (P[11] + P[12]);
  assign soma[14] = P[9] + P[12] - (P[11] + P[14]);
  assign soma[15] = P[11] + P[14] - (P[10] + P[13]);
  assign soma[16] = P[9] + P[12] - (P[10] + P[13]);
  assign soma[17] = P[9] + P[11] + P[13] - (P[10] + P[12] + P[14]);
  assign soma[18] = P[8] - (P[14]);
  assign soma[19] = P[15] - (P[9]);
  assign soma[20] = P[17] + P[18] + P[19] + P[20] + P[21] + P[22];
  assign soma[21] = P[17] + P[18] - (P[20] + P[21]);
  assign soma[22] = P[21] + P[22] - (P[18] + P[19]);
  assign soma[23] = P[17] + P[22] - (P[19] + P[20]);
  assign soma[24] = P[17] + P[20] - (P[19] + P[22]);
  assign soma[25] = P[19] + P[22] - (P[18] + P[21]);
  assign soma[26] = P[17] + P[20] - (P[18] + P[21]);
  assign soma[27] = P[17] + P[19] + P[21] - (P[18] + P[20] + P[22]);
  assign soma[28] = P[16] - (P[22]);
  assign soma[29] = P[23] - (P[17]);
  assign soma[30] = P[25] + P[26] + P[27] + P[28] + P[29] + P[30];
  assign soma[31] = P[25] + P[26] - (P[28] + P[29]);
  assign soma[32] = P[29] + P[30] - (P[26] + P[27]);
  assign soma[33] = P[25] + P[30] - (P[27] + P[28]);
  assign soma[34] = P[25] + P[28] - (P[27] + P[30]);
  assign soma[35] = P[27] + P[30] - (P[26] + P[29]);
  assign soma[36] = P[25] + P[28] - (P[26] + P[29]);
  assign soma[37] = P[25] + P[27] + P[29] - (P[26] + P[28] + P[30]);
  assign soma[38] = P[24] - (P[30]);
  assign soma[39] = P[31] - (P[25]);
  assign soma[40] = P[33] + P[34] + P[35] + P[36] + P[37] + P[38];
  assign soma[41] = P[33] + P[34] - (P[36] + P[37]);
  assign soma[42] = P[37] + P[38] - (P[34] + P[35]);
  assign soma[43] = P[33] + P[38] - (P[35] + P[36]);
  assign soma[44] = P[33] + P[36] - (P[35] + P[38]);
  assign soma[45] = P[35] + P[38] - (P[34] + P[37]);
  assign soma[46] = P[33] + P[36] - (P[34] + P[37]);
  assign soma[47] = P[33] + P[35] + P[37] - (P[34] + P[36] + P[38]);
  assign soma[48] = P[32] - (P[38]);
  assign soma[49] = P[39] - (P[33]);
  assign soma[50] = P[41] + P[42] + P[43] + P[44] + P[45] + P[46];
  assign soma[51] = P[41] + P[42] - (P[44] + P[45]);
  assign soma[52] = P[45] + P[46] - (P[42] + P[43]);
  assign soma[53] = P[41] + P[46] - (P[43] + P[44]);
  assign soma[54] = P[41] + P[44] - (P[43] + P[46]);
  assign soma[55] = P[43] + P[46] - (P[42] + P[45]);
  assign soma[56] = P[41] + P[44] - (P[42] + P[45]);
  assign soma[57] = P[41] + P[43] + P[45] - (P[42] + P[44] + P[46]);
  assign soma[58] = P[40] - (P[46]);
  assign soma[59] = P[47] - (P[41]);
  assign soma[60] = P[49] + P[50] + P[51] + P[52] + P[53] + P[54];
  assign soma[61] = P[49] + P[50] - (P[52] + P[53]);
  assign soma[62] = P[53] + P[54] - (P[50] + P[51]);
  assign soma[63] = P[49] + P[54] - (P[51] + P[52]);
  assign soma[64] = P[49] + P[52] - (P[51] + P[54]);
  assign soma[65] = P[51] + P[54] - (P[50] + P[53]);
  assign soma[66] = P[49] + P[52] - (P[50] + P[53]);
  assign soma[67] = P[49] + P[51] + P[53] - (P[50] + P[52] + P[54]);
  assign soma[68] = P[48] - (P[54]);
  assign soma[69] = P[55] - (P[49]);
  assign soma[70] = P[57] + P[58] + P[59] + P[60] + P[61] + P[62];
  assign soma[71] = P[57] + P[58] - (P[60] + P[61]);
  assign soma[72] = P[61] + P[62] - (P[58] + P[59]);
  assign soma[73] = P[57] + P[62] - (P[59] + P[60]);
  assign soma[74] = P[57] + P[60] - (P[59] + P[62]);
  assign soma[75] = P[59] + P[62] - (P[58] + P[61]);
  assign soma[76] = P[57] + P[60] - (P[58] + P[61]);
  assign soma[77] = P[57] + P[59] + P[61] - (P[58] + P[60] + P[62]);
  assign soma[78] = P[56] - (P[62]);
  assign soma[79] = P[63] - (P[57]);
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

  assign soma[0] = P[10] + P[20] + P[30] + P[40] + P[50] + P[60];
  assign soma[1] = P[11] + P[21] + P[31] + P[41] + P[51] + P[61];
  assign soma[2] = P[12] + P[22] + P[32] + P[42] + P[52] + P[62];
  assign soma[3] = P[13] + P[23] + P[33] + P[43] + P[53] + P[63];
  assign soma[4] = P[14] + P[24] + P[34] + P[44] + P[54] + P[64];
  assign soma[5] = P[15] + P[25] + P[35] + P[45] + P[55] + P[65];
  assign soma[6] = P[16] + P[26] + P[36] + P[46] + P[56] + P[66];
  assign soma[7] = P[17] + P[27] + P[37] + P[47] + P[57] + P[67];
  assign soma[8] = P[18] + P[28] + P[38] + P[48] + P[58] + P[68];
  assign soma[9] = P[19] + P[29] + P[39] + P[49] + P[59] + P[69];
  assign soma[10] = P[10] + P[20] - (P[40] + P[50]);
  assign soma[11] = P[11] + P[21] - (P[41] + P[51]);
  assign soma[12] = P[12] + P[22] - (P[42] + P[52]);
  assign soma[13] = P[13] + P[23] - (P[43] + P[53]);
  assign soma[14] = P[14] + P[24] - (P[44] + P[54]);
  assign soma[15] = P[15] + P[25] - (P[45] + P[55]);
  assign soma[16] = P[16] + P[26] - (P[46] + P[56]);
  assign soma[17] = P[17] + P[27] - (P[47] + P[57]);
  assign soma[18] = P[18] + P[28] - (P[48] + P[58]);
  assign soma[19] = P[19] + P[29] - (P[49] + P[59]);
  assign soma[20] = P[50] + P[60] - (P[20] + P[30]);
  assign soma[21] = P[51] + P[61] - (P[21] + P[31]);
  assign soma[22] = P[52] + P[62] - (P[22] + P[32]);
  assign soma[23] = P[53] + P[63] - (P[23] + P[33]);
  assign soma[24] = P[54] + P[64] - (P[24] + P[34]);
  assign soma[25] = P[55] + P[65] - (P[25] + P[35]);
  assign soma[26] = P[56] + P[66] - (P[26] + P[36]);
  assign soma[27] = P[57] + P[67] - (P[27] + P[37]);
  assign soma[28] = P[58] + P[68] - (P[28] + P[38]);
  assign soma[29] = P[59] + P[69] - (P[29] + P[39]);
  assign soma[30] = P[10] + P[60] - (P[30] + P[40]);
  assign soma[31] = P[11] + P[61] - (P[31] + P[41]);
  assign soma[32] = P[12] + P[62] - (P[32] + P[42]);
  assign soma[33] = P[13] + P[63] - (P[33] + P[43]);
  assign soma[34] = P[14] + P[64] - (P[34] + P[44]);
  assign soma[35] = P[15] + P[65] - (P[35] + P[45]);
  assign soma[36] = P[16] + P[66] - (P[36] + P[46]);
  assign soma[37] = P[17] + P[67] - (P[37] + P[47]);
  assign soma[38] = P[18] + P[68] - (P[38] + P[48]);
  assign soma[39] = P[19] + P[69] - (P[39] + P[49]);
  assign soma[40] = P[10] + P[40] - (P[30] + P[60]);
  assign soma[41] = P[11] + P[41] - (P[31] + P[61]);
  assign soma[42] = P[12] + P[42] - (P[32] + P[62]);
  assign soma[43] = P[13] + P[43] - (P[33] + P[63]);
  assign soma[44] = P[14] + P[44] - (P[34] + P[64]);
  assign soma[45] = P[15] + P[45] - (P[35] + P[65]);
  assign soma[46] = P[16] + P[46] - (P[36] + P[66]);
  assign soma[47] = P[17] + P[47] - (P[37] + P[67]);
  assign soma[48] = P[18] + P[48] - (P[38] + P[68]);
  assign soma[49] = P[19] + P[49] - (P[39] + P[69]);
  assign soma[50] = P[30] + P[60] - (P[20] + P[50]);
  assign soma[51] = P[31] + P[61] - (P[21] + P[51]);
  assign soma[52] = P[32] + P[62] - (P[22] + P[52]);
  assign soma[53] = P[33] + P[63] - (P[23] + P[53]);
  assign soma[54] = P[34] + P[64] - (P[24] + P[54]);
  assign soma[55] = P[35] + P[65] - (P[25] + P[55]);
  assign soma[56] = P[36] + P[66] - (P[26] + P[56]);
  assign soma[57] = P[37] + P[67] - (P[27] + P[57]);
  assign soma[58] = P[38] + P[68] - (P[28] + P[58]);
  assign soma[59] = P[39] + P[69] - (P[29] + P[59]);
  assign soma[60] = P[10] + P[40] - (P[20] + P[50]);
  assign soma[61] = P[11] + P[41] - (P[21] + P[51]);
  assign soma[62] = P[12] + P[42] - (P[22] + P[52]);
  assign soma[63] = P[13] + P[43] - (P[23] + P[53]);
  assign soma[64] = P[14] + P[44] - (P[24] + P[54]);
  assign soma[65] = P[15] + P[45] - (P[25] + P[55]);
  assign soma[66] = P[16] + P[46] - (P[26] + P[56]);
  assign soma[67] = P[17] + P[47] - (P[27] + P[57]);
  assign soma[68] = P[18] + P[48] - (P[28] + P[58]);
  assign soma[69] = P[19] + P[49] - (P[29] + P[59]);
  assign soma[70] = P[10] + P[30] + P[50] - (P[20] + P[40] + P[60]);
  assign soma[71] = P[11] + P[31] + P[51] - (P[21] + P[41] + P[61]);
  assign soma[72] = P[12] + P[32] + P[52] - (P[22] + P[42] + P[62]);
  assign soma[73] = P[13] + P[33] + P[53] - (P[23] + P[43] + P[63]);
  assign soma[74] = P[14] + P[34] + P[54] - (P[24] + P[44] + P[64]);
  assign soma[75] = P[15] + P[35] + P[55] - (P[25] + P[45] + P[65]);
  assign soma[76] = P[16] + P[36] + P[56] - (P[26] + P[46] + P[66]);
  assign soma[77] = P[17] + P[37] + P[57] - (P[27] + P[47] + P[67]);
  assign soma[78] = P[18] + P[38] + P[58] - (P[28] + P[48] + P[68]);
  assign soma[79] = P[19] + P[39] + P[59] - (P[29] + P[49] + P[69]);
  assign soma[80] = P[0] - (P[60]);
  assign soma[81] = P[1] - (P[61]);
  assign soma[82] = P[2] - (P[62]);
  assign soma[83] = P[3] - (P[63]);
  assign soma[84] = P[4] - (P[64]);
  assign soma[85] = P[5] - (P[65]);
  assign soma[86] = P[6] - (P[66]);
  assign soma[87] = P[7] - (P[67]);
  assign soma[88] = P[8] - (P[68]);
  assign soma[89] = P[9] - (P[69]);
  assign soma[90] = P[70] - (P[10]);
  assign soma[91] = P[71] - (P[11]);
  assign soma[92] = P[72] - (P[12]);
  assign soma[93] = P[73] - (P[13]);
  assign soma[94] = P[74] - (P[14]);
  assign soma[95] = P[75] - (P[15]);
  assign soma[96] = P[76] - (P[16]);
  assign soma[97] = P[77] - (P[17]);
  assign soma[98] = P[78] - (P[18]);
  assign soma[99] = P[79] - (P[19]);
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

  assign soma[0] = P[0] + (P[1] * 2) + P[4] + P[5] + P[8] - (P[2] + P[3] + (P[6] * 2) + P[7]);
  assign soma[1] = P[0] + P[1] + P[2] + P[5] + P[6] + P[7] - ((P[3] * 2) + (P[4] * 2));
  assign soma[2] = P[0] + (P[2] * 2) + P[4] + P[6] - (P[1] + P[3] + (P[5] * 2) + P[7]);
  assign soma[3] = P[0] + P[2] + P[3] + P[4] + P[5] + P[7] - ((P[1] * 2) + (P[6] * 2));
  assign soma[4] = P[0] + (P[3] * 2) + P[5] + P[6] - (P[1] + P[2] + (P[4] * 2) + P[7]);
  assign soma[5] = P[0] + P[1] + P[3] + P[4] + P[6] + P[7] + P[9] - ((P[2] * 2) + (P[5] * 2));
  assign soma[6] = P[10] + (P[11] * 2) + P[14] + P[15] + P[18] - (P[12] + P[13] + (P[16] * 2) + P[17]);
  assign soma[7] = P[10] + P[11] + P[12] + P[15] + P[16] + P[17] - ((P[13] * 2) + (P[14] * 2));
  assign soma[8] = P[10] + (P[12] * 2) + P[14] + P[16] - (P[11] + P[13] + (P[15] * 2) + P[17]);
  assign soma[9] = P[10] + P[12] + P[13] + P[14] + P[15] + P[17] - ((P[11] * 2) + (P[16] * 2));
  assign soma[10] = P[10] + (P[13] * 2) + P[15] + P[16] - (P[11] + P[12] + (P[14] * 2) + P[17]);
  assign soma[11] = P[10] + P[11] + P[13] + P[14] + P[16] + P[17] + P[19] - ((P[12] * 2) + (P[15] * 2));
  assign soma[12] = P[20] + (P[21] * 2) + P[24] + P[25] + P[28] - (P[22] + P[23] + (P[26] * 2) + P[27]);
  assign soma[13] = P[20] + P[21] + P[22] + P[25] + P[26] + P[27] - ((P[23] * 2) + (P[24] * 2));
  assign soma[14] = P[20] + (P[22] * 2) + P[24] + P[26] - (P[21] + P[23] + (P[25] * 2) + P[27]);
  assign soma[15] = P[20] + P[22] + P[23] + P[24] + P[25] + P[27] - ((P[21] * 2) + (P[26] * 2));
  assign soma[16] = P[20] + (P[23] * 2) + P[25] + P[26] - (P[21] + P[22] + (P[24] * 2) + P[27]);
  assign soma[17] = P[20] + P[21] + P[23] + P[24] + P[26] + P[27] + P[29] - ((P[22] * 2) + (P[25] * 2));
  assign soma[18] = P[30] + (P[31] * 2) + P[34] + P[35] + P[38] - (P[32] + P[33] + (P[36] * 2) + P[37]);
  assign soma[19] = P[30] + P[31] + P[32] + P[35] + P[36] + P[37] - ((P[33] * 2) + (P[34] * 2));
  assign soma[20] = P[30] + (P[32] * 2) + P[34] + P[36] - (P[31] + P[33] + (P[35] * 2) + P[37]);
  assign soma[21] = P[30] + P[32] + P[33] + P[34] + P[35] + P[37] - ((P[31] * 2) + (P[36] * 2));
  assign soma[22] = P[30] + (P[33] * 2) + P[35] + P[36] - (P[31] + P[32] + (P[34] * 2) + P[37]);
  assign soma[23] = P[30] + P[31] + P[33] + P[34] + P[36] + P[37] + P[39] - ((P[32] * 2) + (P[35] * 2));
  assign soma[24] = P[40] + (P[41] * 2) + P[44] + P[45] + P[48] - (P[42] + P[43] + (P[46] * 2) + P[47]);
  assign soma[25] = P[40] + P[41] + P[42] + P[45] + P[46] + P[47] - ((P[43] * 2) + (P[44] * 2));
  assign soma[26] = P[40] + (P[42] * 2) + P[44] + P[46] - (P[41] + P[43] + (P[45] * 2) + P[47]);
  assign soma[27] = P[40] + P[42] + P[43] + P[44] + P[45] + P[47] - ((P[41] * 2) + (P[46] * 2));
  assign soma[28] = P[40] + (P[43] * 2) + P[45] + P[46] - (P[41] + P[42] + (P[44] * 2) + P[47]);
  assign soma[29] = P[40] + P[41] + P[43] + P[44] + P[46] + P[47] + P[49] - ((P[42] * 2) + (P[45] * 2));
  assign soma[30] = P[50] + (P[51] * 2) + P[54] + P[55] + P[58] - (P[52] + P[53] + (P[56] * 2) + P[57]);
  assign soma[31] = P[50] + P[51] + P[52] + P[55] + P[56] + P[57] - ((P[53] * 2) + (P[54] * 2));
  assign soma[32] = P[50] + (P[52] * 2) + P[54] + P[56] - (P[51] + P[53] + (P[55] * 2) + P[57]);
  assign soma[33] = P[50] + P[52] + P[53] + P[54] + P[55] + P[57] - ((P[51] * 2) + (P[56] * 2));
  assign soma[34] = P[50] + (P[53] * 2) + P[55] + P[56] - (P[51] + P[52] + (P[54] * 2) + P[57]);
  assign soma[35] = P[50] + P[51] + P[53] + P[54] + P[56] + P[57] + P[59] - ((P[52] * 2) + (P[55] * 2));
  assign soma[36] = P[60] + (P[61] * 2) + P[64] + P[65] + P[68] - (P[62] + P[63] + (P[66] * 2) + P[67]);
  assign soma[37] = P[60] + P[61] + P[62] + P[65] + P[66] + P[67] - ((P[63] * 2) + (P[64] * 2));
  assign soma[38] = P[60] + (P[62] * 2) + P[64] + P[66] - (P[61] + P[63] + (P[65] * 2) + P[67]);
  assign soma[39] = P[60] + P[62] + P[63] + P[64] + P[65] + P[67] - ((P[61] * 2) + (P[66] * 2));
  assign soma[40] = P[60] + (P[63] * 2) + P[65] + P[66] - (P[61] + P[62] + (P[64] * 2) + P[67]);
  assign soma[41] = P[60] + P[61] + P[63] + P[64] + P[66] + P[67] + P[69] - ((P[62] * 2) + (P[65] * 2));
  assign soma[42] = P[70] + (P[71] * 2) + P[74] + P[75] + P[78] - (P[72] + P[73] + (P[76] * 2) + P[77]);
  assign soma[43] = P[70] + P[71] + P[72] + P[75] + P[76] + P[77] - ((P[73] * 2) + (P[74] * 2));
  assign soma[44] = P[70] + (P[72] * 2) + P[74] + P[76] - (P[71] + P[73] + (P[75] * 2) + P[77]);
  assign soma[45] = P[70] + P[72] + P[73] + P[74] + P[75] + P[77] - ((P[71] * 2) + (P[76] * 2));
  assign soma[46] = P[70] + (P[73] * 2) + P[75] + P[76] - (P[71] + P[72] + (P[74] * 2) + P[77]);
  assign soma[47] = P[70] + P[71] + P[73] + P[74] + P[76] + P[77] + P[79] - ((P[72] * 2) + (P[75] * 2));
  assign soma[48] = P[80] + (P[81] * 2) + P[84] + P[85] + P[88] - (P[82] + P[83] + (P[86] * 2) + P[87]);
  assign soma[49] = P[80] + P[81] + P[82] + P[85] + P[86] + P[87] - ((P[83] * 2) + (P[84] * 2));
  assign soma[50] = P[80] + (P[82] * 2) + P[84] + P[86] - (P[81] + P[83] + (P[85] * 2) + P[87]);
  assign soma[51] = P[80] + P[82] + P[83] + P[84] + P[85] + P[87] - ((P[81] * 2) + (P[86] * 2));
  assign soma[52] = P[80] + (P[83] * 2) + P[85] + P[86] - (P[81] + P[82] + (P[84] * 2) + P[87]);
  assign soma[53] = P[80] + P[81] + P[83] + P[84] + P[86] + P[87] + P[89] - ((P[82] * 2) + (P[85] * 2));
  assign soma[54] = P[90] + (P[91] * 2) + P[94] + P[95] + P[98] - (P[92] + P[93] + (P[96] * 2) + P[97]);
  assign soma[55] = P[90] + P[91] + P[92] + P[95] + P[96] + P[97] - ((P[93] * 2) + (P[94] * 2));
  assign soma[56] = P[90] + (P[92] * 2) + P[94] + P[96] - (P[91] + P[93] + (P[95] * 2) + P[97]);
  assign soma[57] = P[90] + P[92] + P[93] + P[94] + P[95] + P[97] - ((P[91] * 2) + (P[96] * 2));
  assign soma[58] = P[90] + (P[93] * 2) + P[95] + P[96] - (P[91] + P[92] + (P[94] * 2) + P[97]);
  assign soma[59] = P[90] + P[91] + P[93] + P[94] + P[96] + P[97] + P[99] - ((P[92] * 2) + (P[95] * 2));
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

  assign soma[0] = P[0] + (P[6] * 2) + P[24] + P[30] + P[48] - (P[12] + P[18] + (P[36] * 2) + P[42]);
  assign soma[1] = P[1] + (P[7] * 2) + P[25] + P[31] + P[49] - (P[13] + P[19] + (P[37] * 2) + P[43]);
  assign soma[2] = P[2] + (P[8] * 2) + P[26] + P[32] + P[50] - (P[14] + P[20] + (P[38] * 2) + P[44]);
  assign soma[3] = P[3] + (P[9] * 2) + P[27] + P[33] + P[51] - (P[15] + P[21] + (P[39] * 2) + P[45]);
  assign soma[4] = P[4] + (P[10] * 2) + P[28] + P[34] + P[52] - (P[16] + P[22] + (P[40] * 2) + P[46]);
  assign soma[5] = P[5] + (P[11] * 2) + P[29] + P[35] + P[53] - (P[17] + P[23] + (P[41] * 2) + P[47]);
  assign soma[6] = P[0] + P[6] + P[12] + P[30] + P[36] + P[42] - ((P[18] * 2) + (P[24] * 2));
  assign soma[7] = P[1] + P[7] + P[13] + P[31] + P[37] + P[43] - ((P[19] * 2) + (P[25] * 2));
  assign soma[8] = P[2] + P[8] + P[14] + P[32] + P[38] + P[44] - ((P[20] * 2) + (P[26] * 2));
  assign soma[9] = P[3] + P[9] + P[15] + P[33] + P[39] + P[45] - ((P[21] * 2) + (P[27] * 2));
  assign soma[10] = P[4] + P[10] + P[16] + P[34] + P[40] + P[46] - ((P[22] * 2) + (P[28] * 2));
  assign soma[11] = P[5] + P[11] + P[17] + P[35] + P[41] + P[47] - ((P[23] * 2) + (P[29] * 2));
  assign soma[12] = P[0] + (P[12] * 2) + P[24] + P[36] - (P[6] + P[18] + (P[30] * 2) + P[42]);
  assign soma[13] = P[1] + (P[13] * 2) + P[25] + P[37] - (P[7] + P[19] + (P[31] * 2) + P[43]);
  assign soma[14] = P[2] + (P[14] * 2) + P[26] + P[38] - (P[8] + P[20] + (P[32] * 2) + P[44]);
  assign soma[15] = P[3] + (P[15] * 2) + P[27] + P[39] - (P[9] + P[21] + (P[33] * 2) + P[45]);
  assign soma[16] = P[4] + (P[16] * 2) + P[28] + P[40] - (P[10] + P[22] + (P[34] * 2) + P[46]);
  assign soma[17] = P[5] + (P[17] * 2) + P[29] + P[41] - (P[11] + P[23] + (P[35] * 2) + P[47]);
  assign soma[18] = P[0] + P[12] + P[18] + P[24] + P[30] + P[42] - ((P[6] * 2) + (P[36] * 2));
  assign soma[19] = P[1] + P[13] + P[19] + P[25] + P[31] + P[43] - ((P[7] * 2) + (P[37] * 2));
  assign soma[20] = P[2] + P[14] + P[20] + P[26] + P[32] + P[44] - ((P[8] * 2) + (P[38] * 2));
  assign soma[21] = P[3] + P[15] + P[21] + P[27] + P[33] + P[45] - ((P[9] * 2) + (P[39] * 2));
  assign soma[22] = P[4] + P[16] + P[22] + P[28] + P[34] + P[46] - ((P[10] * 2) + (P[40] * 2));
  assign soma[23] = P[5] + P[17] + P[23] + P[29] + P[35] + P[47] - ((P[11] * 2) + (P[41] * 2));
  assign soma[24] = P[0] + (P[18] * 2) + P[30] + P[36] - (P[6] + P[12] + (P[24] * 2) + P[42]);
  assign soma[25] = P[1] + (P[19] * 2) + P[31] + P[37] - (P[7] + P[13] + (P[25] * 2) + P[43]);
  assign soma[26] = P[2] + (P[20] * 2) + P[32] + P[38] - (P[8] + P[14] + (P[26] * 2) + P[44]);
  assign soma[27] = P[3] + (P[21] * 2) + P[33] + P[39] - (P[9] + P[15] + (P[27] * 2) + P[45]);
  assign soma[28] = P[4] + (P[22] * 2) + P[34] + P[40] - (P[10] + P[16] + (P[28] * 2) + P[46]);
  assign soma[29] = P[5] + (P[23] * 2) + P[35] + P[41] - (P[11] + P[17] + (P[29] * 2) + P[47]);
  assign soma[30] = P[0] + P[6] + P[18] + P[24] + P[36] + P[42] + P[54] - ((P[12] * 2) + (P[30] * 2));
  assign soma[31] = P[1] + P[7] + P[19] + P[25] + P[37] + P[43] + P[55] - ((P[13] * 2) + (P[31] * 2));
  assign soma[32] = P[2] + P[8] + P[20] + P[26] + P[38] + P[44] + P[56] - ((P[14] * 2) + (P[32] * 2));
  assign soma[33] = P[3] + P[9] + P[21] + P[27] + P[39] + P[45] + P[57] - ((P[15] * 2) + (P[33] * 2));
  assign soma[34] = P[4] + P[10] + P[22] + P[28] + P[40] + P[46] + P[58] - ((P[16] * 2) + (P[34] * 2));
  assign soma[35] = P[5] + P[11] + P[23] + P[29] + P[41] + P[47] + P[59] - ((P[17] * 2) + (P[35] * 2));
endmodule
