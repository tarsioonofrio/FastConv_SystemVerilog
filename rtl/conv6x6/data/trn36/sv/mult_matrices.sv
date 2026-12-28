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

  assign soma[0] = P[0] + P[1] + P[3] - (P[4]);
  assign soma[1] = P[3] - (P[6]);
  assign soma[2] = P[1] + P[6] - (P[3] + P[4]);
  assign soma[3] = P[2] + P[4] - (P[1] + P[3]);
  assign soma[4] = P[3] + P[5];
  assign soma[5] = P[4] + P[6] + P[7] - (P[3]);
  assign soma[6] = P[4] - (P[3]);
  assign soma[7] = P[2] + P[4];
  assign soma[8] = P[3] + P[5] - (P[4] + P[6]);
  assign soma[9] = P[3] - (P[2] + P[4]);
  assign soma[10] = P[4] - (P[3] + P[5]);
  assign soma[11] = P[8] + P[9] + P[11] - (P[12]);
  assign soma[12] = P[11] - (P[14]);
  assign soma[13] = P[9] + P[14] - (P[11] + P[12]);
  assign soma[14] = P[10] + P[12] - (P[9] + P[11]);
  assign soma[15] = P[11] + P[13];
  assign soma[16] = P[12] + P[14] + P[15] - (P[11]);
  assign soma[17] = P[12] - (P[11]);
  assign soma[18] = P[10] + P[12];
  assign soma[19] = P[11] + P[13] - (P[12] + P[14]);
  assign soma[20] = P[11] - (P[10] + P[12]);
  assign soma[21] = P[12] - (P[11] + P[13]);
  assign soma[22] = P[16] + P[17] + P[19] - (P[20]);
  assign soma[23] = P[19] - (P[22]);
  assign soma[24] = P[17] + P[22] - (P[19] + P[20]);
  assign soma[25] = P[18] + P[20] - (P[17] + P[19]);
  assign soma[26] = P[19] + P[21];
  assign soma[27] = P[20] + P[22] + P[23] - (P[19]);
  assign soma[28] = P[20] - (P[19]);
  assign soma[29] = P[18] + P[20];
  assign soma[30] = P[19] + P[21] - (P[20] + P[22]);
  assign soma[31] = P[19] - (P[18] + P[20]);
  assign soma[32] = P[20] - (P[19] + P[21]);
  assign soma[33] = P[24] + P[25] + P[27] - (P[28]);
  assign soma[34] = P[27] - (P[30]);
  assign soma[35] = P[25] + P[30] - (P[27] + P[28]);
  assign soma[36] = P[26] + P[28] - (P[25] + P[27]);
  assign soma[37] = P[27] + P[29];
  assign soma[38] = P[28] + P[30] + P[31] - (P[27]);
  assign soma[39] = P[28] - (P[27]);
  assign soma[40] = P[26] + P[28];
  assign soma[41] = P[27] + P[29] - (P[28] + P[30]);
  assign soma[42] = P[27] - (P[26] + P[28]);
  assign soma[43] = P[28] - (P[27] + P[29]);
  assign soma[44] = P[32] + P[33] + P[35] - (P[36]);
  assign soma[45] = P[35] - (P[38]);
  assign soma[46] = P[33] + P[38] - (P[35] + P[36]);
  assign soma[47] = P[34] + P[36] - (P[33] + P[35]);
  assign soma[48] = P[35] + P[37];
  assign soma[49] = P[36] + P[38] + P[39] - (P[35]);
  assign soma[50] = P[36] - (P[35]);
  assign soma[51] = P[34] + P[36];
  assign soma[52] = P[35] + P[37] - (P[36] + P[38]);
  assign soma[53] = P[35] - (P[34] + P[36]);
  assign soma[54] = P[36] - (P[35] + P[37]);
  assign soma[55] = P[40] + P[41] + P[43] - (P[44]);
  assign soma[56] = P[43] - (P[46]);
  assign soma[57] = P[41] + P[46] - (P[43] + P[44]);
  assign soma[58] = P[42] + P[44] - (P[41] + P[43]);
  assign soma[59] = P[43] + P[45];
  assign soma[60] = P[44] + P[46] + P[47] - (P[43]);
  assign soma[61] = P[44] - (P[43]);
  assign soma[62] = P[42] + P[44];
  assign soma[63] = P[43] + P[45] - (P[44] + P[46]);
  assign soma[64] = P[43] - (P[42] + P[44]);
  assign soma[65] = P[44] - (P[43] + P[45]);
  assign soma[66] = P[48] + P[49] + P[51] - (P[52]);
  assign soma[67] = P[51] - (P[54]);
  assign soma[68] = P[49] + P[54] - (P[51] + P[52]);
  assign soma[69] = P[50] + P[52] - (P[49] + P[51]);
  assign soma[70] = P[51] + P[53];
  assign soma[71] = P[52] + P[54] + P[55] - (P[51]);
  assign soma[72] = P[52] - (P[51]);
  assign soma[73] = P[50] + P[52];
  assign soma[74] = P[51] + P[53] - (P[52] + P[54]);
  assign soma[75] = P[51] - (P[50] + P[52]);
  assign soma[76] = P[52] - (P[51] + P[53]);
  assign soma[77] = P[56] + P[57] + P[59] - (P[60]);
  assign soma[78] = P[59] - (P[62]);
  assign soma[79] = P[57] + P[62] - (P[59] + P[60]);
  assign soma[80] = P[58] + P[60] - (P[57] + P[59]);
  assign soma[81] = P[59] + P[61];
  assign soma[82] = P[60] + P[62] + P[63] - (P[59]);
  assign soma[83] = P[60] - (P[59]);
  assign soma[84] = P[58] + P[60];
  assign soma[85] = P[59] + P[61] - (P[60] + P[62]);
  assign soma[86] = P[59] - (P[58] + P[60]);
  assign soma[87] = P[60] - (P[59] + P[61]);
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

  assign soma[0] = P[0] + P[11] + P[33] - (P[44]);
  assign soma[1] = P[1] + P[12] + P[34] - (P[45]);
  assign soma[2] = P[2] + P[13] + P[35] - (P[46]);
  assign soma[3] = P[3] + P[14] + P[36] - (P[47]);
  assign soma[4] = P[4] + P[15] + P[37] - (P[48]);
  assign soma[5] = P[5] + P[16] + P[38] - (P[49]);
  assign soma[6] = P[6] + P[17] + P[39] - (P[50]);
  assign soma[7] = P[7] + P[18] + P[40] - (P[51]);
  assign soma[8] = P[8] + P[19] + P[41] - (P[52]);
  assign soma[9] = P[9] + P[20] + P[42] - (P[53]);
  assign soma[10] = P[10] + P[21] + P[43] - (P[54]);
  assign soma[11] = P[33] - (P[66]);
  assign soma[12] = P[34] - (P[67]);
  assign soma[13] = P[35] - (P[68]);
  assign soma[14] = P[36] - (P[69]);
  assign soma[15] = P[37] - (P[70]);
  assign soma[16] = P[38] - (P[71]);
  assign soma[17] = P[39] - (P[72]);
  assign soma[18] = P[40] - (P[73]);
  assign soma[19] = P[41] - (P[74]);
  assign soma[20] = P[42] - (P[75]);
  assign soma[21] = P[43] - (P[76]);
  assign soma[22] = P[11] + P[66] - (P[33] + P[44]);
  assign soma[23] = P[12] + P[67] - (P[34] + P[45]);
  assign soma[24] = P[13] + P[68] - (P[35] + P[46]);
  assign soma[25] = P[14] + P[69] - (P[36] + P[47]);
  assign soma[26] = P[15] + P[70] - (P[37] + P[48]);
  assign soma[27] = P[16] + P[71] - (P[38] + P[49]);
  assign soma[28] = P[17] + P[72] - (P[39] + P[50]);
  assign soma[29] = P[18] + P[73] - (P[40] + P[51]);
  assign soma[30] = P[19] + P[74] - (P[41] + P[52]);
  assign soma[31] = P[20] + P[75] - (P[42] + P[53]);
  assign soma[32] = P[21] + P[76] - (P[43] + P[54]);
  assign soma[33] = P[22] + P[44] - (P[11] + P[33]);
  assign soma[34] = P[23] + P[45] - (P[12] + P[34]);
  assign soma[35] = P[24] + P[46] - (P[13] + P[35]);
  assign soma[36] = P[25] + P[47] - (P[14] + P[36]);
  assign soma[37] = P[26] + P[48] - (P[15] + P[37]);
  assign soma[38] = P[27] + P[49] - (P[16] + P[38]);
  assign soma[39] = P[28] + P[50] - (P[17] + P[39]);
  assign soma[40] = P[29] + P[51] - (P[18] + P[40]);
  assign soma[41] = P[30] + P[52] - (P[19] + P[41]);
  assign soma[42] = P[31] + P[53] - (P[20] + P[42]);
  assign soma[43] = P[32] + P[54] - (P[21] + P[43]);
  assign soma[44] = P[33] + P[55];
  assign soma[45] = P[34] + P[56];
  assign soma[46] = P[35] + P[57];
  assign soma[47] = P[36] + P[58];
  assign soma[48] = P[37] + P[59];
  assign soma[49] = P[38] + P[60];
  assign soma[50] = P[39] + P[61];
  assign soma[51] = P[40] + P[62];
  assign soma[52] = P[41] + P[63];
  assign soma[53] = P[42] + P[64];
  assign soma[54] = P[43] + P[65];
  assign soma[55] = P[44] + P[66] + P[77] - (P[33]);
  assign soma[56] = P[45] + P[67] + P[78] - (P[34]);
  assign soma[57] = P[46] + P[68] + P[79] - (P[35]);
  assign soma[58] = P[47] + P[69] + P[80] - (P[36]);
  assign soma[59] = P[48] + P[70] + P[81] - (P[37]);
  assign soma[60] = P[49] + P[71] + P[82] - (P[38]);
  assign soma[61] = P[50] + P[72] + P[83] - (P[39]);
  assign soma[62] = P[51] + P[73] + P[84] - (P[40]);
  assign soma[63] = P[52] + P[74] + P[85] - (P[41]);
  assign soma[64] = P[53] + P[75] + P[86] - (P[42]);
  assign soma[65] = P[54] + P[76] + P[87] - (P[43]);
  assign soma[66] = P[44] - (P[33]);
  assign soma[67] = P[45] - (P[34]);
  assign soma[68] = P[46] - (P[35]);
  assign soma[69] = P[47] - (P[36]);
  assign soma[70] = P[48] - (P[37]);
  assign soma[71] = P[49] - (P[38]);
  assign soma[72] = P[50] - (P[39]);
  assign soma[73] = P[51] - (P[40]);
  assign soma[74] = P[52] - (P[41]);
  assign soma[75] = P[53] - (P[42]);
  assign soma[76] = P[54] - (P[43]);
  assign soma[77] = P[22] + P[44];
  assign soma[78] = P[23] + P[45];
  assign soma[79] = P[24] + P[46];
  assign soma[80] = P[25] + P[47];
  assign soma[81] = P[26] + P[48];
  assign soma[82] = P[27] + P[49];
  assign soma[83] = P[28] + P[50];
  assign soma[84] = P[29] + P[51];
  assign soma[85] = P[30] + P[52];
  assign soma[86] = P[31] + P[53];
  assign soma[87] = P[32] + P[54];
  assign soma[88] = P[33] + P[55] - (P[44] + P[66]);
  assign soma[89] = P[34] + P[56] - (P[45] + P[67]);
  assign soma[90] = P[35] + P[57] - (P[46] + P[68]);
  assign soma[91] = P[36] + P[58] - (P[47] + P[69]);
  assign soma[92] = P[37] + P[59] - (P[48] + P[70]);
  assign soma[93] = P[38] + P[60] - (P[49] + P[71]);
  assign soma[94] = P[39] + P[61] - (P[50] + P[72]);
  assign soma[95] = P[40] + P[62] - (P[51] + P[73]);
  assign soma[96] = P[41] + P[63] - (P[52] + P[74]);
  assign soma[97] = P[42] + P[64] - (P[53] + P[75]);
  assign soma[98] = P[43] + P[65] - (P[54] + P[76]);
  assign soma[99] = P[33] - (P[22] + P[44]);
  assign soma[100] = P[34] - (P[23] + P[45]);
  assign soma[101] = P[35] - (P[24] + P[46]);
  assign soma[102] = P[36] - (P[25] + P[47]);
  assign soma[103] = P[37] - (P[26] + P[48]);
  assign soma[104] = P[38] - (P[27] + P[49]);
  assign soma[105] = P[39] - (P[28] + P[50]);
  assign soma[106] = P[40] - (P[29] + P[51]);
  assign soma[107] = P[41] - (P[30] + P[52]);
  assign soma[108] = P[42] - (P[31] + P[53]);
  assign soma[109] = P[43] - (P[32] + P[54]);
  assign soma[110] = P[44] - (P[33] + P[55]);
  assign soma[111] = P[45] - (P[34] + P[56]);
  assign soma[112] = P[46] - (P[35] + P[57]);
  assign soma[113] = P[47] - (P[36] + P[58]);
  assign soma[114] = P[48] - (P[37] + P[59]);
  assign soma[115] = P[49] - (P[38] + P[60]);
  assign soma[116] = P[50] - (P[39] + P[61]);
  assign soma[117] = P[51] - (P[40] + P[62]);
  assign soma[118] = P[52] - (P[41] + P[63]);
  assign soma[119] = P[53] - (P[42] + P[64]);
  assign soma[120] = P[54] - (P[43] + P[65]);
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

  assign soma[0] = P[0] + P[3] + P[6] + P[9];
  assign soma[1] = P[1] + P[2] + P[7] - (P[3] + P[9]);
  assign soma[2] = P[7] - (P[6] + P[9]);
  assign soma[3] = P[4] + P[10] - (P[6]);
  assign soma[4] = P[4] + P[8] + P[10] - (P[1]);
  assign soma[5] = P[5] + P[6] - (P[8] + P[10]);
  assign soma[6] = P[11] + P[14] + P[17] + P[20];
  assign soma[7] = P[12] + P[13] + P[18] - (P[14] + P[20]);
  assign soma[8] = P[18] - (P[17] + P[20]);
  assign soma[9] = P[15] + P[21] - (P[17]);
  assign soma[10] = P[15] + P[19] + P[21] - (P[12]);
  assign soma[11] = P[16] + P[17] - (P[19] + P[21]);
  assign soma[12] = P[22] + P[25] + P[28] + P[31];
  assign soma[13] = P[23] + P[24] + P[29] - (P[25] + P[31]);
  assign soma[14] = P[29] - (P[28] + P[31]);
  assign soma[15] = P[26] + P[32] - (P[28]);
  assign soma[16] = P[26] + P[30] + P[32] - (P[23]);
  assign soma[17] = P[27] + P[28] - (P[30] + P[32]);
  assign soma[18] = P[33] + P[36] + P[39] + P[42];
  assign soma[19] = P[34] + P[35] + P[40] - (P[36] + P[42]);
  assign soma[20] = P[40] - (P[39] + P[42]);
  assign soma[21] = P[37] + P[43] - (P[39]);
  assign soma[22] = P[37] + P[41] + P[43] - (P[34]);
  assign soma[23] = P[38] + P[39] - (P[41] + P[43]);
  assign soma[24] = P[44] + P[47] + P[50] + P[53];
  assign soma[25] = P[45] + P[46] + P[51] - (P[47] + P[53]);
  assign soma[26] = P[51] - (P[50] + P[53]);
  assign soma[27] = P[48] + P[54] - (P[50]);
  assign soma[28] = P[48] + P[52] + P[54] - (P[45]);
  assign soma[29] = P[49] + P[50] - (P[52] + P[54]);
  assign soma[30] = P[55] + P[58] + P[61] + P[64];
  assign soma[31] = P[56] + P[57] + P[62] - (P[58] + P[64]);
  assign soma[32] = P[62] - (P[61] + P[64]);
  assign soma[33] = P[59] + P[65] - (P[61]);
  assign soma[34] = P[59] + P[63] + P[65] - (P[56]);
  assign soma[35] = P[60] + P[61] - (P[63] + P[65]);
  assign soma[36] = P[66] + P[69] + P[72] + P[75];
  assign soma[37] = P[67] + P[68] + P[73] - (P[69] + P[75]);
  assign soma[38] = P[73] - (P[72] + P[75]);
  assign soma[39] = P[70] + P[76] - (P[72]);
  assign soma[40] = P[70] + P[74] + P[76] - (P[67]);
  assign soma[41] = P[71] + P[72] - (P[74] + P[76]);
  assign soma[42] = P[77] + P[80] + P[83] + P[86];
  assign soma[43] = P[78] + P[79] + P[84] - (P[80] + P[86]);
  assign soma[44] = P[84] - (P[83] + P[86]);
  assign soma[45] = P[81] + P[87] - (P[83]);
  assign soma[46] = P[81] + P[85] + P[87] - (P[78]);
  assign soma[47] = P[82] + P[83] - (P[85] + P[87]);
  assign soma[48] = P[88] + P[91] + P[94] + P[97];
  assign soma[49] = P[89] + P[90] + P[95] - (P[91] + P[97]);
  assign soma[50] = P[95] - (P[94] + P[97]);
  assign soma[51] = P[92] + P[98] - (P[94]);
  assign soma[52] = P[92] + P[96] + P[98] - (P[89]);
  assign soma[53] = P[93] + P[94] - (P[96] + P[98]);
  assign soma[54] = P[99] + P[102] + P[105] + P[108];
  assign soma[55] = P[100] + P[101] + P[106] - (P[102] + P[108]);
  assign soma[56] = P[106] - (P[105] + P[108]);
  assign soma[57] = P[103] + P[109] - (P[105]);
  assign soma[58] = P[103] + P[107] + P[109] - (P[100]);
  assign soma[59] = P[104] + P[105] - (P[107] + P[109]);
  assign soma[60] = P[110] + P[113] + P[116] + P[119];
  assign soma[61] = P[111] + P[112] + P[117] - (P[113] + P[119]);
  assign soma[62] = P[117] - (P[116] + P[119]);
  assign soma[63] = P[114] + P[120] - (P[116]);
  assign soma[64] = P[114] + P[118] + P[120] - (P[111]);
  assign soma[65] = P[115] + P[116] - (P[118] + P[120]);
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

  assign soma[0] = P[0] + P[18] + P[36] + P[54];
  assign soma[1] = P[1] + P[19] + P[37] + P[55];
  assign soma[2] = P[2] + P[20] + P[38] + P[56];
  assign soma[3] = P[3] + P[21] + P[39] + P[57];
  assign soma[4] = P[4] + P[22] + P[40] + P[58];
  assign soma[5] = P[5] + P[23] + P[41] + P[59];
  assign soma[6] = P[6] + P[12] + P[42] - (P[18] + P[54]);
  assign soma[7] = P[7] + P[13] + P[43] - (P[19] + P[55]);
  assign soma[8] = P[8] + P[14] + P[44] - (P[20] + P[56]);
  assign soma[9] = P[9] + P[15] + P[45] - (P[21] + P[57]);
  assign soma[10] = P[10] + P[16] + P[46] - (P[22] + P[58]);
  assign soma[11] = P[11] + P[17] + P[47] - (P[23] + P[59]);
  assign soma[12] = P[42] - (P[36] + P[54]);
  assign soma[13] = P[43] - (P[37] + P[55]);
  assign soma[14] = P[44] - (P[38] + P[56]);
  assign soma[15] = P[45] - (P[39] + P[57]);
  assign soma[16] = P[46] - (P[40] + P[58]);
  assign soma[17] = P[47] - (P[41] + P[59]);
  assign soma[18] = P[24] + P[60] - (P[36]);
  assign soma[19] = P[25] + P[61] - (P[37]);
  assign soma[20] = P[26] + P[62] - (P[38]);
  assign soma[21] = P[27] + P[63] - (P[39]);
  assign soma[22] = P[28] + P[64] - (P[40]);
  assign soma[23] = P[29] + P[65] - (P[41]);
  assign soma[24] = P[24] + P[48] + P[60] - (P[6]);
  assign soma[25] = P[25] + P[49] + P[61] - (P[7]);
  assign soma[26] = P[26] + P[50] + P[62] - (P[8]);
  assign soma[27] = P[27] + P[51] + P[63] - (P[9]);
  assign soma[28] = P[28] + P[52] + P[64] - (P[10]);
  assign soma[29] = P[29] + P[53] + P[65] - (P[11]);
  assign soma[30] = P[30] + P[36] - (P[48] + P[60]);
  assign soma[31] = P[31] + P[37] - (P[49] + P[61]);
  assign soma[32] = P[32] + P[38] - (P[50] + P[62]);
  assign soma[33] = P[33] + P[39] - (P[51] + P[63]);
  assign soma[34] = P[34] + P[40] - (P[52] + P[64]);
  assign soma[35] = P[35] + P[41] - (P[53] + P[65]);
endmodule
