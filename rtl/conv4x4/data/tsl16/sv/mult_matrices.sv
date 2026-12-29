module Transform #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 4,
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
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
    parameter int CONV_OUTPUT_SIZE = 4,
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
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
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
    parameter int HADAMARD_SIZE = 8
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*CONV_INPUT_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[5] - (P[3]);
  assign soma[1] = P[3] - (P[4]);
  assign soma[2] = P[1] - (P[2]);
  assign soma[3] = P[4] - (P[2]);
  assign soma[4] = P[0] - (P[2]);
  assign soma[5] = P[1] - (P[3]);
  assign soma[6] = P[3];
  assign soma[7] = P[2];
  assign soma[8] = P[11] - (P[9]);
  assign soma[9] = P[9] - (P[10]);
  assign soma[10] = P[7] - (P[8]);
  assign soma[11] = P[10] - (P[8]);
  assign soma[12] = P[6] - (P[8]);
  assign soma[13] = P[7] - (P[9]);
  assign soma[14] = P[9];
  assign soma[15] = P[8];
  assign soma[16] = P[17] - (P[15]);
  assign soma[17] = P[15] - (P[16]);
  assign soma[18] = P[13] - (P[14]);
  assign soma[19] = P[16] - (P[14]);
  assign soma[20] = P[12] - (P[14]);
  assign soma[21] = P[13] - (P[15]);
  assign soma[22] = P[15];
  assign soma[23] = P[14];
  assign soma[24] = P[23] - (P[21]);
  assign soma[25] = P[21] - (P[22]);
  assign soma[26] = P[19] - (P[20]);
  assign soma[27] = P[22] - (P[20]);
  assign soma[28] = P[18] - (P[20]);
  assign soma[29] = P[19] - (P[21]);
  assign soma[30] = P[21];
  assign soma[31] = P[20];
  assign soma[32] = P[29] - (P[27]);
  assign soma[33] = P[27] - (P[28]);
  assign soma[34] = P[25] - (P[26]);
  assign soma[35] = P[28] - (P[26]);
  assign soma[36] = P[24] - (P[26]);
  assign soma[37] = P[25] - (P[27]);
  assign soma[38] = P[27];
  assign soma[39] = P[26];
  assign soma[40] = P[35] - (P[33]);
  assign soma[41] = P[33] - (P[34]);
  assign soma[42] = P[31] - (P[32]);
  assign soma[43] = P[34] - (P[32]);
  assign soma[44] = P[30] - (P[32]);
  assign soma[45] = P[31] - (P[33]);
  assign soma[46] = P[33];
  assign soma[47] = P[32];
endmodule

module MatrixC1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
    parameter int HADAMARD_SIZE = 8
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [HADAMARD_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[40] - (P[24]);
  assign soma[1] = P[41] - (P[25]);
  assign soma[2] = P[42] - (P[26]);
  assign soma[3] = P[43] - (P[27]);
  assign soma[4] = P[44] - (P[28]);
  assign soma[5] = P[45] - (P[29]);
  assign soma[6] = P[46] - (P[30]);
  assign soma[7] = P[47] - (P[31]);
  assign soma[8] = P[24] - (P[32]);
  assign soma[9] = P[25] - (P[33]);
  assign soma[10] = P[26] - (P[34]);
  assign soma[11] = P[27] - (P[35]);
  assign soma[12] = P[28] - (P[36]);
  assign soma[13] = P[29] - (P[37]);
  assign soma[14] = P[30] - (P[38]);
  assign soma[15] = P[31] - (P[39]);
  assign soma[16] = P[8] - (P[16]);
  assign soma[17] = P[9] - (P[17]);
  assign soma[18] = P[10] - (P[18]);
  assign soma[19] = P[11] - (P[19]);
  assign soma[20] = P[12] - (P[20]);
  assign soma[21] = P[13] - (P[21]);
  assign soma[22] = P[14] - (P[22]);
  assign soma[23] = P[15] - (P[23]);
  assign soma[24] = P[32] - (P[16]);
  assign soma[25] = P[33] - (P[17]);
  assign soma[26] = P[34] - (P[18]);
  assign soma[27] = P[35] - (P[19]);
  assign soma[28] = P[36] - (P[20]);
  assign soma[29] = P[37] - (P[21]);
  assign soma[30] = P[38] - (P[22]);
  assign soma[31] = P[39] - (P[23]);
  assign soma[32] = P[0] - (P[16]);
  assign soma[33] = P[1] - (P[17]);
  assign soma[34] = P[2] - (P[18]);
  assign soma[35] = P[3] - (P[19]);
  assign soma[36] = P[4] - (P[20]);
  assign soma[37] = P[5] - (P[21]);
  assign soma[38] = P[6] - (P[22]);
  assign soma[39] = P[7] - (P[23]);
  assign soma[40] = P[8] - (P[24]);
  assign soma[41] = P[9] - (P[25]);
  assign soma[42] = P[10] - (P[26]);
  assign soma[43] = P[11] - (P[27]);
  assign soma[44] = P[12] - (P[28]);
  assign soma[45] = P[13] - (P[29]);
  assign soma[46] = P[14] - (P[30]);
  assign soma[47] = P[15] - (P[31]);
  assign soma[48] = P[24];
  assign soma[49] = P[25];
  assign soma[50] = P[26];
  assign soma[51] = P[27];
  assign soma[52] = P[28];
  assign soma[53] = P[29];
  assign soma[54] = P[30];
  assign soma[55] = P[31];
  assign soma[56] = P[16];
  assign soma[57] = P[17];
  assign soma[58] = P[18];
  assign soma[59] = P[19];
  assign soma[60] = P[20];
  assign soma[61] = P[21];
  assign soma[62] = P[22];
  assign soma[63] = P[23];
endmodule

module MatrixA1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
    parameter int HADAMARD_SIZE = 8
  ) (
    input  logic [NBITS-1:0] P [HADAMARD_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[2] + P[4] + P[7];
  assign soma[1] = P[5] + P[6] - (P[2]);
  assign soma[2] = P[1] + P[3] + P[7];
  assign soma[3] = P[0] + P[6] - (P[1]);
  assign soma[4] = P[10] + P[12] + P[15];
  assign soma[5] = P[13] + P[14] - (P[10]);
  assign soma[6] = P[9] + P[11] + P[15];
  assign soma[7] = P[8] + P[14] - (P[9]);
  assign soma[8] = P[18] + P[20] + P[23];
  assign soma[9] = P[21] + P[22] - (P[18]);
  assign soma[10] = P[17] + P[19] + P[23];
  assign soma[11] = P[16] + P[22] - (P[17]);
  assign soma[12] = P[26] + P[28] + P[31];
  assign soma[13] = P[29] + P[30] - (P[26]);
  assign soma[14] = P[25] + P[27] + P[31];
  assign soma[15] = P[24] + P[30] - (P[25]);
  assign soma[16] = P[34] + P[36] + P[39];
  assign soma[17] = P[37] + P[38] - (P[34]);
  assign soma[18] = P[33] + P[35] + P[39];
  assign soma[19] = P[32] + P[38] - (P[33]);
  assign soma[20] = P[42] + P[44] + P[47];
  assign soma[21] = P[45] + P[46] - (P[42]);
  assign soma[22] = P[41] + P[43] + P[47];
  assign soma[23] = P[40] + P[46] - (P[41]);
  assign soma[24] = P[50] + P[52] + P[55];
  assign soma[25] = P[53] + P[54] - (P[50]);
  assign soma[26] = P[49] + P[51] + P[55];
  assign soma[27] = P[48] + P[54] - (P[49]);
  assign soma[28] = P[58] + P[60] + P[63];
  assign soma[29] = P[61] + P[62] - (P[58]);
  assign soma[30] = P[57] + P[59] + P[63];
  assign soma[31] = P[56] + P[62] - (P[57]);
endmodule

module MatrixA0 #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 4,
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
    parameter int HADAMARD_SIZE = 8
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[8] + P[16] + P[28];
  assign soma[1] = P[20] + P[24] - (P[8]);
  assign soma[2] = P[4] + P[12] + P[28];
  assign soma[3] = P[0] + P[24] - (P[4]);
  assign soma[4] = P[9] + P[17] + P[29];
  assign soma[5] = P[21] + P[25] - (P[9]);
  assign soma[6] = P[5] + P[13] + P[29];
  assign soma[7] = P[1] + P[25] - (P[5]);
  assign soma[8] = P[10] + P[18] + P[30];
  assign soma[9] = P[22] + P[26] - (P[10]);
  assign soma[10] = P[6] + P[14] + P[30];
  assign soma[11] = P[2] + P[26] - (P[6]);
  assign soma[12] = P[11] + P[19] + P[31];
  assign soma[13] = P[23] + P[27] - (P[11]);
  assign soma[14] = P[7] + P[15] + P[31];
  assign soma[15] = P[3] + P[27] - (P[7]);
endmodule
