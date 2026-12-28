module Transform #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 4,
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
    parameter int HADAMARD_SIZE = 7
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
    parameter int HADAMARD_SIZE = 7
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
    parameter int HADAMARD_SIZE = 7
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*CONV_INPUT_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  // Grafo de somadores do CP-SAT (hub frentes/chaveamento-cpsat/m1/gera_cse.py).
  for (genvar r = 0; r < 6; r++) begin: ROW
    logic [NBITS-1:0] n0;
    logic [NBITS-1:0] n1;
    logic [NBITS-1:0] n2;
    logic [NBITS-1:0] n3;
    logic [NBITS-1:0] n4;
    logic [NBITS-1:0] n5;
    logic [NBITS-1:0] n6;
    logic [NBITS-1:0] n7;
    logic [NBITS-1:0] n8;
    logic [NBITS-1:0] n9;
    assign n0 = P[r*6+2] - P[r*6+4];
    assign n1 = P[r*6+2] + P[r*6+4];
    assign n2 = P[r*6+1] - P[r*6+3];
    assign n3 = P[r*6+5] - P[r*6+1];
    assign n4 = P[r*6+1] + P[r*6+3];
    assign n5 = P[r*6+0] - P[r*6+4];
    assign n6 = n2 - n0;
    assign n7 = n1 - n4;
    assign n8 = -n2 - n0;
    assign n9 = n4 + n1;
    assign soma[r*7+0] = n5;
    assign soma[r*7+1] = n3;
    assign soma[r*7+2] = n9;
    assign soma[r*7+3] = n7;
    assign soma[r*7+4] = n0;
    assign soma[r*7+5] = n6;
    assign soma[r*7+6] = n8;
  end
endmodule

module MatrixC1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
    parameter int HADAMARD_SIZE = 7
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [HADAMARD_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;
  // Grafo de somadores do CP-SAT (hub frentes/chaveamento-cpsat/m1/gera_cse.py).
  for (genvar k = 0; k < 7; k++) begin: COL
    logic [NBITS-1:0] n0;
    logic [NBITS-1:0] n1;
    logic [NBITS-1:0] n2;
    logic [NBITS-1:0] n3;
    logic [NBITS-1:0] n4;
    logic [NBITS-1:0] n5;
    logic [NBITS-1:0] n6;
    logic [NBITS-1:0] n7;
    logic [NBITS-1:0] n8;
    logic [NBITS-1:0] n9;
    assign n0 = P[7*2+k] - P[7*4+k];
    assign n1 = P[7*2+k] + P[7*4+k];
    assign n2 = P[7*1+k] - P[7*3+k];
    assign n3 = P[7*5+k] - P[7*1+k];
    assign n4 = P[7*1+k] + P[7*3+k];
    assign n5 = P[7*0+k] - P[7*4+k];
    assign n6 = n2 - n0;
    assign n7 = n1 - n4;
    assign n8 = -n2 - n0;
    assign n9 = n4 + n1;
    assign soma[0*7+k] = n5;
    assign soma[1*7+k] = n3;
    assign soma[2*7+k] = n9;
    assign soma[3*7+k] = n7;
    assign soma[4*7+k] = n0;
    assign soma[5*7+k] = n6;
    assign soma[6*7+k] = n8;
  end
endmodule

module MatrixA1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
    parameter int HADAMARD_SIZE = 7
  ) (
    input  logic [NBITS-1:0] P [HADAMARD_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[0] + P[2] + P[3] + P[5] + P[6];
  assign soma[1] = P[2] + P[4] + P[5] - (P[3] + P[6]);
  assign soma[2] = P[2] + P[3] - (P[5] + P[6]);
  assign soma[3] = P[1] + P[2] + P[6] - (P[3] + P[4] + P[5]);
  assign soma[4] = P[7] + P[9] + P[10] + P[12] + P[13];
  assign soma[5] = P[9] + P[11] + P[12] - (P[10] + P[13]);
  assign soma[6] = P[9] + P[10] - (P[12] + P[13]);
  assign soma[7] = P[8] + P[9] + P[13] - (P[10] + P[11] + P[12]);
  assign soma[8] = P[14] + P[16] + P[17] + P[19] + P[20];
  assign soma[9] = P[16] + P[18] + P[19] - (P[17] + P[20]);
  assign soma[10] = P[16] + P[17] - (P[19] + P[20]);
  assign soma[11] = P[15] + P[16] + P[20] - (P[17] + P[18] + P[19]);
  assign soma[12] = P[21] + P[23] + P[24] + P[26] + P[27];
  assign soma[13] = P[23] + P[25] + P[26] - (P[24] + P[27]);
  assign soma[14] = P[23] + P[24] - (P[26] + P[27]);
  assign soma[15] = P[22] + P[23] + P[27] - (P[24] + P[25] + P[26]);
  assign soma[16] = P[28] + P[30] + P[31] + P[33] + P[34];
  assign soma[17] = P[30] + P[32] + P[33] - (P[31] + P[34]);
  assign soma[18] = P[30] + P[31] - (P[33] + P[34]);
  assign soma[19] = P[29] + P[30] + P[34] - (P[31] + P[32] + P[33]);
  assign soma[20] = P[35] + P[37] + P[38] + P[40] + P[41];
  assign soma[21] = P[37] + P[39] + P[40] - (P[38] + P[41]);
  assign soma[22] = P[37] + P[38] - (P[40] + P[41]);
  assign soma[23] = P[36] + P[37] + P[41] - (P[38] + P[39] + P[40]);
  assign soma[24] = P[42] + P[44] + P[45] + P[47] + P[48];
  assign soma[25] = P[44] + P[46] + P[47] - (P[45] + P[48]);
  assign soma[26] = P[44] + P[45] - (P[47] + P[48]);
  assign soma[27] = P[43] + P[44] + P[48] - (P[45] + P[46] + P[47]);
endmodule

module MatrixA0 #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 4,
    parameter int CONV_INPUT_SIZE = 6,
    parameter int CONV_KERNEL_SIZE = 4,
    parameter int HADAMARD_SIZE = 7
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[0] + P[8] + P[12] + P[20] + P[24];
  assign soma[1] = P[8] + P[16] + P[20] - (P[12] + P[24]);
  assign soma[2] = P[8] + P[12] - (P[20] + P[24]);
  assign soma[3] = P[4] + P[8] + P[24] - (P[12] + P[16] + P[20]);
  assign soma[4] = P[1] + P[9] + P[13] + P[21] + P[25];
  assign soma[5] = P[9] + P[17] + P[21] - (P[13] + P[25]);
  assign soma[6] = P[9] + P[13] - (P[21] + P[25]);
  assign soma[7] = P[5] + P[9] + P[25] - (P[13] + P[17] + P[21]);
  assign soma[8] = P[2] + P[10] + P[14] + P[22] + P[26];
  assign soma[9] = P[10] + P[18] + P[22] - (P[14] + P[26]);
  assign soma[10] = P[10] + P[14] - (P[22] + P[26]);
  assign soma[11] = P[6] + P[10] + P[26] - (P[14] + P[18] + P[22]);
  assign soma[12] = P[3] + P[11] + P[15] + P[23] + P[27];
  assign soma[13] = P[11] + P[19] + P[23] - (P[15] + P[27]);
  assign soma[14] = P[11] + P[15] - (P[23] + P[27]);
  assign soma[15] = P[7] + P[11] + P[27] - (P[15] + P[19] + P[23]);
endmodule
