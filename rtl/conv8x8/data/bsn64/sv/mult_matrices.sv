module Transform #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 8,
    parameter int CONV_INPUT_SIZE = 10,
    parameter int CONV_KERNEL_SIZE = 8,
    parameter int HADAMARD_SIZE = 14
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
    parameter int CONV_OUTPUT_SIZE = 8,
    parameter int CONV_INPUT_SIZE = 10,
    parameter int CONV_KERNEL_SIZE = 8,
    parameter int HADAMARD_SIZE = 14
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
    parameter int CONV_INPUT_SIZE = 10,
    parameter int CONV_KERNEL_SIZE = 8,
    parameter int HADAMARD_SIZE = 14
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*CONV_INPUT_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[9] - (P[5]);
  assign soma[1] = P[5] - (P[1]);
  assign soma[2] = P[5] + P[6] - (P[7] + P[8]);
  assign soma[3] = P[1] + P[2] - (P[3] + P[4]);
  assign soma[4] = P[6] + P[8] - (P[5] + P[7]);
  assign soma[5] = P[2] + P[4] - (P[1] + P[3]);
  assign soma[6] = P[5] + P[6] + P[7] + P[8];
  assign soma[7] = P[1] + P[2] + P[3] + P[4];
  assign soma[8] = P[5] - (P[7]);
  assign soma[9] = P[1] - (P[3]);
  assign soma[10] = P[8] - (P[6]);
  assign soma[11] = P[4] - (P[2]);
  assign soma[12] = P[4] - (P[8]);
  assign soma[13] = P[0] - (P[4]);
  assign soma[14] = P[19] - (P[15]);
  assign soma[15] = P[15] - (P[11]);
  assign soma[16] = P[15] + P[16] - (P[17] + P[18]);
  assign soma[17] = P[11] + P[12] - (P[13] + P[14]);
  assign soma[18] = P[16] + P[18] - (P[15] + P[17]);
  assign soma[19] = P[12] + P[14] - (P[11] + P[13]);
  assign soma[20] = P[15] + P[16] + P[17] + P[18];
  assign soma[21] = P[11] + P[12] + P[13] + P[14];
  assign soma[22] = P[15] - (P[17]);
  assign soma[23] = P[11] - (P[13]);
  assign soma[24] = P[18] - (P[16]);
  assign soma[25] = P[14] - (P[12]);
  assign soma[26] = P[14] - (P[18]);
  assign soma[27] = P[10] - (P[14]);
  assign soma[28] = P[29] - (P[25]);
  assign soma[29] = P[25] - (P[21]);
  assign soma[30] = P[25] + P[26] - (P[27] + P[28]);
  assign soma[31] = P[21] + P[22] - (P[23] + P[24]);
  assign soma[32] = P[26] + P[28] - (P[25] + P[27]);
  assign soma[33] = P[22] + P[24] - (P[21] + P[23]);
  assign soma[34] = P[25] + P[26] + P[27] + P[28];
  assign soma[35] = P[21] + P[22] + P[23] + P[24];
  assign soma[36] = P[25] - (P[27]);
  assign soma[37] = P[21] - (P[23]);
  assign soma[38] = P[28] - (P[26]);
  assign soma[39] = P[24] - (P[22]);
  assign soma[40] = P[24] - (P[28]);
  assign soma[41] = P[20] - (P[24]);
  assign soma[42] = P[39] - (P[35]);
  assign soma[43] = P[35] - (P[31]);
  assign soma[44] = P[35] + P[36] - (P[37] + P[38]);
  assign soma[45] = P[31] + P[32] - (P[33] + P[34]);
  assign soma[46] = P[36] + P[38] - (P[35] + P[37]);
  assign soma[47] = P[32] + P[34] - (P[31] + P[33]);
  assign soma[48] = P[35] + P[36] + P[37] + P[38];
  assign soma[49] = P[31] + P[32] + P[33] + P[34];
  assign soma[50] = P[35] - (P[37]);
  assign soma[51] = P[31] - (P[33]);
  assign soma[52] = P[38] - (P[36]);
  assign soma[53] = P[34] - (P[32]);
  assign soma[54] = P[34] - (P[38]);
  assign soma[55] = P[30] - (P[34]);
  assign soma[56] = P[49] - (P[45]);
  assign soma[57] = P[45] - (P[41]);
  assign soma[58] = P[45] + P[46] - (P[47] + P[48]);
  assign soma[59] = P[41] + P[42] - (P[43] + P[44]);
  assign soma[60] = P[46] + P[48] - (P[45] + P[47]);
  assign soma[61] = P[42] + P[44] - (P[41] + P[43]);
  assign soma[62] = P[45] + P[46] + P[47] + P[48];
  assign soma[63] = P[41] + P[42] + P[43] + P[44];
  assign soma[64] = P[45] - (P[47]);
  assign soma[65] = P[41] - (P[43]);
  assign soma[66] = P[48] - (P[46]);
  assign soma[67] = P[44] - (P[42]);
  assign soma[68] = P[44] - (P[48]);
  assign soma[69] = P[40] - (P[44]);
  assign soma[70] = P[59] - (P[55]);
  assign soma[71] = P[55] - (P[51]);
  assign soma[72] = P[55] + P[56] - (P[57] + P[58]);
  assign soma[73] = P[51] + P[52] - (P[53] + P[54]);
  assign soma[74] = P[56] + P[58] - (P[55] + P[57]);
  assign soma[75] = P[52] + P[54] - (P[51] + P[53]);
  assign soma[76] = P[55] + P[56] + P[57] + P[58];
  assign soma[77] = P[51] + P[52] + P[53] + P[54];
  assign soma[78] = P[55] - (P[57]);
  assign soma[79] = P[51] - (P[53]);
  assign soma[80] = P[58] - (P[56]);
  assign soma[81] = P[54] - (P[52]);
  assign soma[82] = P[54] - (P[58]);
  assign soma[83] = P[50] - (P[54]);
  assign soma[84] = P[69] - (P[65]);
  assign soma[85] = P[65] - (P[61]);
  assign soma[86] = P[65] + P[66] - (P[67] + P[68]);
  assign soma[87] = P[61] + P[62] - (P[63] + P[64]);
  assign soma[88] = P[66] + P[68] - (P[65] + P[67]);
  assign soma[89] = P[62] + P[64] - (P[61] + P[63]);
  assign soma[90] = P[65] + P[66] + P[67] + P[68];
  assign soma[91] = P[61] + P[62] + P[63] + P[64];
  assign soma[92] = P[65] - (P[67]);
  assign soma[93] = P[61] - (P[63]);
  assign soma[94] = P[68] - (P[66]);
  assign soma[95] = P[64] - (P[62]);
  assign soma[96] = P[64] - (P[68]);
  assign soma[97] = P[60] - (P[64]);
  assign soma[98] = P[79] - (P[75]);
  assign soma[99] = P[75] - (P[71]);
  assign soma[100] = P[75] + P[76] - (P[77] + P[78]);
  assign soma[101] = P[71] + P[72] - (P[73] + P[74]);
  assign soma[102] = P[76] + P[78] - (P[75] + P[77]);
  assign soma[103] = P[72] + P[74] - (P[71] + P[73]);
  assign soma[104] = P[75] + P[76] + P[77] + P[78];
  assign soma[105] = P[71] + P[72] + P[73] + P[74];
  assign soma[106] = P[75] - (P[77]);
  assign soma[107] = P[71] - (P[73]);
  assign soma[108] = P[78] - (P[76]);
  assign soma[109] = P[74] - (P[72]);
  assign soma[110] = P[74] - (P[78]);
  assign soma[111] = P[70] - (P[74]);
  assign soma[112] = P[89] - (P[85]);
  assign soma[113] = P[85] - (P[81]);
  assign soma[114] = P[85] + P[86] - (P[87] + P[88]);
  assign soma[115] = P[81] + P[82] - (P[83] + P[84]);
  assign soma[116] = P[86] + P[88] - (P[85] + P[87]);
  assign soma[117] = P[82] + P[84] - (P[81] + P[83]);
  assign soma[118] = P[85] + P[86] + P[87] + P[88];
  assign soma[119] = P[81] + P[82] + P[83] + P[84];
  assign soma[120] = P[85] - (P[87]);
  assign soma[121] = P[81] - (P[83]);
  assign soma[122] = P[88] - (P[86]);
  assign soma[123] = P[84] - (P[82]);
  assign soma[124] = P[84] - (P[88]);
  assign soma[125] = P[80] - (P[84]);
  assign soma[126] = P[99] - (P[95]);
  assign soma[127] = P[95] - (P[91]);
  assign soma[128] = P[95] + P[96] - (P[97] + P[98]);
  assign soma[129] = P[91] + P[92] - (P[93] + P[94]);
  assign soma[130] = P[96] + P[98] - (P[95] + P[97]);
  assign soma[131] = P[92] + P[94] - (P[91] + P[93]);
  assign soma[132] = P[95] + P[96] + P[97] + P[98];
  assign soma[133] = P[91] + P[92] + P[93] + P[94];
  assign soma[134] = P[95] - (P[97]);
  assign soma[135] = P[91] - (P[93]);
  assign soma[136] = P[98] - (P[96]);
  assign soma[137] = P[94] - (P[92]);
  assign soma[138] = P[94] - (P[98]);
  assign soma[139] = P[90] - (P[94]);
endmodule

module MatrixC1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 10,
    parameter int CONV_KERNEL_SIZE = 8,
    parameter int HADAMARD_SIZE = 14
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [HADAMARD_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[126] - (P[70]);
  assign soma[1] = P[127] - (P[71]);
  assign soma[2] = P[128] - (P[72]);
  assign soma[3] = P[129] - (P[73]);
  assign soma[4] = P[130] - (P[74]);
  assign soma[5] = P[131] - (P[75]);
  assign soma[6] = P[132] - (P[76]);
  assign soma[7] = P[133] - (P[77]);
  assign soma[8] = P[134] - (P[78]);
  assign soma[9] = P[135] - (P[79]);
  assign soma[10] = P[136] - (P[80]);
  assign soma[11] = P[137] - (P[81]);
  assign soma[12] = P[138] - (P[82]);
  assign soma[13] = P[139] - (P[83]);
  assign soma[14] = P[70] - (P[14]);
  assign soma[15] = P[71] - (P[15]);
  assign soma[16] = P[72] - (P[16]);
  assign soma[17] = P[73] - (P[17]);
  assign soma[18] = P[74] - (P[18]);
  assign soma[19] = P[75] - (P[19]);
  assign soma[20] = P[76] - (P[20]);
  assign soma[21] = P[77] - (P[21]);
  assign soma[22] = P[78] - (P[22]);
  assign soma[23] = P[79] - (P[23]);
  assign soma[24] = P[80] - (P[24]);
  assign soma[25] = P[81] - (P[25]);
  assign soma[26] = P[82] - (P[26]);
  assign soma[27] = P[83] - (P[27]);
  assign soma[28] = P[70] + P[84] - (P[98] + P[112]);
  assign soma[29] = P[71] + P[85] - (P[99] + P[113]);
  assign soma[30] = P[72] + P[86] - (P[100] + P[114]);
  assign soma[31] = P[73] + P[87] - (P[101] + P[115]);
  assign soma[32] = P[74] + P[88] - (P[102] + P[116]);
  assign soma[33] = P[75] + P[89] - (P[103] + P[117]);
  assign soma[34] = P[76] + P[90] - (P[104] + P[118]);
  assign soma[35] = P[77] + P[91] - (P[105] + P[119]);
  assign soma[36] = P[78] + P[92] - (P[106] + P[120]);
  assign soma[37] = P[79] + P[93] - (P[107] + P[121]);
  assign soma[38] = P[80] + P[94] - (P[108] + P[122]);
  assign soma[39] = P[81] + P[95] - (P[109] + P[123]);
  assign soma[40] = P[82] + P[96] - (P[110] + P[124]);
  assign soma[41] = P[83] + P[97] - (P[111] + P[125]);
  assign soma[42] = P[14] + P[28] - (P[42] + P[56]);
  assign soma[43] = P[15] + P[29] - (P[43] + P[57]);
  assign soma[44] = P[16] + P[30] - (P[44] + P[58]);
  assign soma[45] = P[17] + P[31] - (P[45] + P[59]);
  assign soma[46] = P[18] + P[32] - (P[46] + P[60]);
  assign soma[47] = P[19] + P[33] - (P[47] + P[61]);
  assign soma[48] = P[20] + P[34] - (P[48] + P[62]);
  assign soma[49] = P[21] + P[35] - (P[49] + P[63]);
  assign soma[50] = P[22] + P[36] - (P[50] + P[64]);
  assign soma[51] = P[23] + P[37] - (P[51] + P[65]);
  assign soma[52] = P[24] + P[38] - (P[52] + P[66]);
  assign soma[53] = P[25] + P[39] - (P[53] + P[67]);
  assign soma[54] = P[26] + P[40] - (P[54] + P[68]);
  assign soma[55] = P[27] + P[41] - (P[55] + P[69]);
  assign soma[56] = P[84] + P[112] - (P[70] + P[98]);
  assign soma[57] = P[85] + P[113] - (P[71] + P[99]);
  assign soma[58] = P[86] + P[114] - (P[72] + P[100]);
  assign soma[59] = P[87] + P[115] - (P[73] + P[101]);
  assign soma[60] = P[88] + P[116] - (P[74] + P[102]);
  assign soma[61] = P[89] + P[117] - (P[75] + P[103]);
  assign soma[62] = P[90] + P[118] - (P[76] + P[104]);
  assign soma[63] = P[91] + P[119] - (P[77] + P[105]);
  assign soma[64] = P[92] + P[120] - (P[78] + P[106]);
  assign soma[65] = P[93] + P[121] - (P[79] + P[107]);
  assign soma[66] = P[94] + P[122] - (P[80] + P[108]);
  assign soma[67] = P[95] + P[123] - (P[81] + P[109]);
  assign soma[68] = P[96] + P[124] - (P[82] + P[110]);
  assign soma[69] = P[97] + P[125] - (P[83] + P[111]);
  assign soma[70] = P[28] + P[56] - (P[14] + P[42]);
  assign soma[71] = P[29] + P[57] - (P[15] + P[43]);
  assign soma[72] = P[30] + P[58] - (P[16] + P[44]);
  assign soma[73] = P[31] + P[59] - (P[17] + P[45]);
  assign soma[74] = P[32] + P[60] - (P[18] + P[46]);
  assign soma[75] = P[33] + P[61] - (P[19] + P[47]);
  assign soma[76] = P[34] + P[62] - (P[20] + P[48]);
  assign soma[77] = P[35] + P[63] - (P[21] + P[49]);
  assign soma[78] = P[36] + P[64] - (P[22] + P[50]);
  assign soma[79] = P[37] + P[65] - (P[23] + P[51]);
  assign soma[80] = P[38] + P[66] - (P[24] + P[52]);
  assign soma[81] = P[39] + P[67] - (P[25] + P[53]);
  assign soma[82] = P[40] + P[68] - (P[26] + P[54]);
  assign soma[83] = P[41] + P[69] - (P[27] + P[55]);
  assign soma[84] = P[70] + P[84] + P[98] + P[112];
  assign soma[85] = P[71] + P[85] + P[99] + P[113];
  assign soma[86] = P[72] + P[86] + P[100] + P[114];
  assign soma[87] = P[73] + P[87] + P[101] + P[115];
  assign soma[88] = P[74] + P[88] + P[102] + P[116];
  assign soma[89] = P[75] + P[89] + P[103] + P[117];
  assign soma[90] = P[76] + P[90] + P[104] + P[118];
  assign soma[91] = P[77] + P[91] + P[105] + P[119];
  assign soma[92] = P[78] + P[92] + P[106] + P[120];
  assign soma[93] = P[79] + P[93] + P[107] + P[121];
  assign soma[94] = P[80] + P[94] + P[108] + P[122];
  assign soma[95] = P[81] + P[95] + P[109] + P[123];
  assign soma[96] = P[82] + P[96] + P[110] + P[124];
  assign soma[97] = P[83] + P[97] + P[111] + P[125];
  assign soma[98] = P[14] + P[28] + P[42] + P[56];
  assign soma[99] = P[15] + P[29] + P[43] + P[57];
  assign soma[100] = P[16] + P[30] + P[44] + P[58];
  assign soma[101] = P[17] + P[31] + P[45] + P[59];
  assign soma[102] = P[18] + P[32] + P[46] + P[60];
  assign soma[103] = P[19] + P[33] + P[47] + P[61];
  assign soma[104] = P[20] + P[34] + P[48] + P[62];
  assign soma[105] = P[21] + P[35] + P[49] + P[63];
  assign soma[106] = P[22] + P[36] + P[50] + P[64];
  assign soma[107] = P[23] + P[37] + P[51] + P[65];
  assign soma[108] = P[24] + P[38] + P[52] + P[66];
  assign soma[109] = P[25] + P[39] + P[53] + P[67];
  assign soma[110] = P[26] + P[40] + P[54] + P[68];
  assign soma[111] = P[27] + P[41] + P[55] + P[69];
  assign soma[112] = P[70] - (P[98]);
  assign soma[113] = P[71] - (P[99]);
  assign soma[114] = P[72] - (P[100]);
  assign soma[115] = P[73] - (P[101]);
  assign soma[116] = P[74] - (P[102]);
  assign soma[117] = P[75] - (P[103]);
  assign soma[118] = P[76] - (P[104]);
  assign soma[119] = P[77] - (P[105]);
  assign soma[120] = P[78] - (P[106]);
  assign soma[121] = P[79] - (P[107]);
  assign soma[122] = P[80] - (P[108]);
  assign soma[123] = P[81] - (P[109]);
  assign soma[124] = P[82] - (P[110]);
  assign soma[125] = P[83] - (P[111]);
  assign soma[126] = P[14] - (P[42]);
  assign soma[127] = P[15] - (P[43]);
  assign soma[128] = P[16] - (P[44]);
  assign soma[129] = P[17] - (P[45]);
  assign soma[130] = P[18] - (P[46]);
  assign soma[131] = P[19] - (P[47]);
  assign soma[132] = P[20] - (P[48]);
  assign soma[133] = P[21] - (P[49]);
  assign soma[134] = P[22] - (P[50]);
  assign soma[135] = P[23] - (P[51]);
  assign soma[136] = P[24] - (P[52]);
  assign soma[137] = P[25] - (P[53]);
  assign soma[138] = P[26] - (P[54]);
  assign soma[139] = P[27] - (P[55]);
  assign soma[140] = P[112] - (P[84]);
  assign soma[141] = P[113] - (P[85]);
  assign soma[142] = P[114] - (P[86]);
  assign soma[143] = P[115] - (P[87]);
  assign soma[144] = P[116] - (P[88]);
  assign soma[145] = P[117] - (P[89]);
  assign soma[146] = P[118] - (P[90]);
  assign soma[147] = P[119] - (P[91]);
  assign soma[148] = P[120] - (P[92]);
  assign soma[149] = P[121] - (P[93]);
  assign soma[150] = P[122] - (P[94]);
  assign soma[151] = P[123] - (P[95]);
  assign soma[152] = P[124] - (P[96]);
  assign soma[153] = P[125] - (P[97]);
  assign soma[154] = P[56] - (P[28]);
  assign soma[155] = P[57] - (P[29]);
  assign soma[156] = P[58] - (P[30]);
  assign soma[157] = P[59] - (P[31]);
  assign soma[158] = P[60] - (P[32]);
  assign soma[159] = P[61] - (P[33]);
  assign soma[160] = P[62] - (P[34]);
  assign soma[161] = P[63] - (P[35]);
  assign soma[162] = P[64] - (P[36]);
  assign soma[163] = P[65] - (P[37]);
  assign soma[164] = P[66] - (P[38]);
  assign soma[165] = P[67] - (P[39]);
  assign soma[166] = P[68] - (P[40]);
  assign soma[167] = P[69] - (P[41]);
  assign soma[168] = P[56] - (P[112]);
  assign soma[169] = P[57] - (P[113]);
  assign soma[170] = P[58] - (P[114]);
  assign soma[171] = P[59] - (P[115]);
  assign soma[172] = P[60] - (P[116]);
  assign soma[173] = P[61] - (P[117]);
  assign soma[174] = P[62] - (P[118]);
  assign soma[175] = P[63] - (P[119]);
  assign soma[176] = P[64] - (P[120]);
  assign soma[177] = P[65] - (P[121]);
  assign soma[178] = P[66] - (P[122]);
  assign soma[179] = P[67] - (P[123]);
  assign soma[180] = P[68] - (P[124]);
  assign soma[181] = P[69] - (P[125]);
  assign soma[182] = P[0] - (P[56]);
  assign soma[183] = P[1] - (P[57]);
  assign soma[184] = P[2] - (P[58]);
  assign soma[185] = P[3] - (P[59]);
  assign soma[186] = P[4] - (P[60]);
  assign soma[187] = P[5] - (P[61]);
  assign soma[188] = P[6] - (P[62]);
  assign soma[189] = P[7] - (P[63]);
  assign soma[190] = P[8] - (P[64]);
  assign soma[191] = P[9] - (P[65]);
  assign soma[192] = P[10] - (P[66]);
  assign soma[193] = P[11] - (P[67]);
  assign soma[194] = P[12] - (P[68]);
  assign soma[195] = P[13] - (P[69]);
endmodule

module MatrixA1 #(
    parameter int NBITS = 20,
    parameter int CONV_INPUT_SIZE = 10,
    parameter int CONV_KERNEL_SIZE = 8,
    parameter int HADAMARD_SIZE = 14
  ) (
    input  logic [NBITS-1:0] P [HADAMARD_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[3] + P[5] + P[7] + P[11] + P[13];
  assign soma[1] = P[3] + P[7] + P[9] - (P[5]);
  assign soma[2] = P[5] + P[7] - (P[3] + P[11]);
  assign soma[3] = P[1] + P[7] - (P[3] + P[5] + P[9]);
  assign soma[4] = P[2] + P[4] + P[6] + P[10] + P[12];
  assign soma[5] = P[2] + P[6] + P[8] - (P[4]);
  assign soma[6] = P[4] + P[6] - (P[2] + P[10]);
  assign soma[7] = P[0] + P[6] - (P[2] + P[4] + P[8]);
  assign soma[8] = P[17] + P[19] + P[21] + P[25] + P[27];
  assign soma[9] = P[17] + P[21] + P[23] - (P[19]);
  assign soma[10] = P[19] + P[21] - (P[17] + P[25]);
  assign soma[11] = P[15] + P[21] - (P[17] + P[19] + P[23]);
  assign soma[12] = P[16] + P[18] + P[20] + P[24] + P[26];
  assign soma[13] = P[16] + P[20] + P[22] - (P[18]);
  assign soma[14] = P[18] + P[20] - (P[16] + P[24]);
  assign soma[15] = P[14] + P[20] - (P[16] + P[18] + P[22]);
  assign soma[16] = P[31] + P[33] + P[35] + P[39] + P[41];
  assign soma[17] = P[31] + P[35] + P[37] - (P[33]);
  assign soma[18] = P[33] + P[35] - (P[31] + P[39]);
  assign soma[19] = P[29] + P[35] - (P[31] + P[33] + P[37]);
  assign soma[20] = P[30] + P[32] + P[34] + P[38] + P[40];
  assign soma[21] = P[30] + P[34] + P[36] - (P[32]);
  assign soma[22] = P[32] + P[34] - (P[30] + P[38]);
  assign soma[23] = P[28] + P[34] - (P[30] + P[32] + P[36]);
  assign soma[24] = P[45] + P[47] + P[49] + P[53] + P[55];
  assign soma[25] = P[45] + P[49] + P[51] - (P[47]);
  assign soma[26] = P[47] + P[49] - (P[45] + P[53]);
  assign soma[27] = P[43] + P[49] - (P[45] + P[47] + P[51]);
  assign soma[28] = P[44] + P[46] + P[48] + P[52] + P[54];
  assign soma[29] = P[44] + P[48] + P[50] - (P[46]);
  assign soma[30] = P[46] + P[48] - (P[44] + P[52]);
  assign soma[31] = P[42] + P[48] - (P[44] + P[46] + P[50]);
  assign soma[32] = P[59] + P[61] + P[63] + P[67] + P[69];
  assign soma[33] = P[59] + P[63] + P[65] - (P[61]);
  assign soma[34] = P[61] + P[63] - (P[59] + P[67]);
  assign soma[35] = P[57] + P[63] - (P[59] + P[61] + P[65]);
  assign soma[36] = P[58] + P[60] + P[62] + P[66] + P[68];
  assign soma[37] = P[58] + P[62] + P[64] - (P[60]);
  assign soma[38] = P[60] + P[62] - (P[58] + P[66]);
  assign soma[39] = P[56] + P[62] - (P[58] + P[60] + P[64]);
  assign soma[40] = P[73] + P[75] + P[77] + P[81] + P[83];
  assign soma[41] = P[73] + P[77] + P[79] - (P[75]);
  assign soma[42] = P[75] + P[77] - (P[73] + P[81]);
  assign soma[43] = P[71] + P[77] - (P[73] + P[75] + P[79]);
  assign soma[44] = P[72] + P[74] + P[76] + P[80] + P[82];
  assign soma[45] = P[72] + P[76] + P[78] - (P[74]);
  assign soma[46] = P[74] + P[76] - (P[72] + P[80]);
  assign soma[47] = P[70] + P[76] - (P[72] + P[74] + P[78]);
  assign soma[48] = P[87] + P[89] + P[91] + P[95] + P[97];
  assign soma[49] = P[87] + P[91] + P[93] - (P[89]);
  assign soma[50] = P[89] + P[91] - (P[87] + P[95]);
  assign soma[51] = P[85] + P[91] - (P[87] + P[89] + P[93]);
  assign soma[52] = P[86] + P[88] + P[90] + P[94] + P[96];
  assign soma[53] = P[86] + P[90] + P[92] - (P[88]);
  assign soma[54] = P[88] + P[90] - (P[86] + P[94]);
  assign soma[55] = P[84] + P[90] - (P[86] + P[88] + P[92]);
  assign soma[56] = P[101] + P[103] + P[105] + P[109] + P[111];
  assign soma[57] = P[101] + P[105] + P[107] - (P[103]);
  assign soma[58] = P[103] + P[105] - (P[101] + P[109]);
  assign soma[59] = P[99] + P[105] - (P[101] + P[103] + P[107]);
  assign soma[60] = P[100] + P[102] + P[104] + P[108] + P[110];
  assign soma[61] = P[100] + P[104] + P[106] - (P[102]);
  assign soma[62] = P[102] + P[104] - (P[100] + P[108]);
  assign soma[63] = P[98] + P[104] - (P[100] + P[102] + P[106]);
  assign soma[64] = P[115] + P[117] + P[119] + P[123] + P[125];
  assign soma[65] = P[115] + P[119] + P[121] - (P[117]);
  assign soma[66] = P[117] + P[119] - (P[115] + P[123]);
  assign soma[67] = P[113] + P[119] - (P[115] + P[117] + P[121]);
  assign soma[68] = P[114] + P[116] + P[118] + P[122] + P[124];
  assign soma[69] = P[114] + P[118] + P[120] - (P[116]);
  assign soma[70] = P[116] + P[118] - (P[114] + P[122]);
  assign soma[71] = P[112] + P[118] - (P[114] + P[116] + P[120]);
  assign soma[72] = P[129] + P[131] + P[133] + P[137] + P[139];
  assign soma[73] = P[129] + P[133] + P[135] - (P[131]);
  assign soma[74] = P[131] + P[133] - (P[129] + P[137]);
  assign soma[75] = P[127] + P[133] - (P[129] + P[131] + P[135]);
  assign soma[76] = P[128] + P[130] + P[132] + P[136] + P[138];
  assign soma[77] = P[128] + P[132] + P[134] - (P[130]);
  assign soma[78] = P[130] + P[132] - (P[128] + P[136]);
  assign soma[79] = P[126] + P[132] - (P[128] + P[130] + P[134]);
  assign soma[80] = P[143] + P[145] + P[147] + P[151] + P[153];
  assign soma[81] = P[143] + P[147] + P[149] - (P[145]);
  assign soma[82] = P[145] + P[147] - (P[143] + P[151]);
  assign soma[83] = P[141] + P[147] - (P[143] + P[145] + P[149]);
  assign soma[84] = P[142] + P[144] + P[146] + P[150] + P[152];
  assign soma[85] = P[142] + P[146] + P[148] - (P[144]);
  assign soma[86] = P[144] + P[146] - (P[142] + P[150]);
  assign soma[87] = P[140] + P[146] - (P[142] + P[144] + P[148]);
  assign soma[88] = P[157] + P[159] + P[161] + P[165] + P[167];
  assign soma[89] = P[157] + P[161] + P[163] - (P[159]);
  assign soma[90] = P[159] + P[161] - (P[157] + P[165]);
  assign soma[91] = P[155] + P[161] - (P[157] + P[159] + P[163]);
  assign soma[92] = P[156] + P[158] + P[160] + P[164] + P[166];
  assign soma[93] = P[156] + P[160] + P[162] - (P[158]);
  assign soma[94] = P[158] + P[160] - (P[156] + P[164]);
  assign soma[95] = P[154] + P[160] - (P[156] + P[158] + P[162]);
  assign soma[96] = P[171] + P[173] + P[175] + P[179] + P[181];
  assign soma[97] = P[171] + P[175] + P[177] - (P[173]);
  assign soma[98] = P[173] + P[175] - (P[171] + P[179]);
  assign soma[99] = P[169] + P[175] - (P[171] + P[173] + P[177]);
  assign soma[100] = P[170] + P[172] + P[174] + P[178] + P[180];
  assign soma[101] = P[170] + P[174] + P[176] - (P[172]);
  assign soma[102] = P[172] + P[174] - (P[170] + P[178]);
  assign soma[103] = P[168] + P[174] - (P[170] + P[172] + P[176]);
  assign soma[104] = P[185] + P[187] + P[189] + P[193] + P[195];
  assign soma[105] = P[185] + P[189] + P[191] - (P[187]);
  assign soma[106] = P[187] + P[189] - (P[185] + P[193]);
  assign soma[107] = P[183] + P[189] - (P[185] + P[187] + P[191]);
  assign soma[108] = P[184] + P[186] + P[188] + P[192] + P[194];
  assign soma[109] = P[184] + P[188] + P[190] - (P[186]);
  assign soma[110] = P[186] + P[188] - (P[184] + P[192]);
  assign soma[111] = P[182] + P[188] - (P[184] + P[186] + P[190]);
endmodule

module MatrixA0 #(
    parameter int NBITS = 20,
    parameter int CONV_OUTPUT_SIZE = 8,
    parameter int CONV_INPUT_SIZE = 10,
    parameter int CONV_KERNEL_SIZE = 8,
    parameter int HADAMARD_SIZE = 14
  ) (
    input  logic [NBITS-1:0] P [CONV_INPUT_SIZE*HADAMARD_SIZE-1:0],
    output logic [NBITS-1:0] soma [CONV_OUTPUT_SIZE*CONV_OUTPUT_SIZE-1:0]
  );
  timeunit 1ns;
  timeprecision 1ps;

  assign soma[0] = P[24] + P[40] + P[56] + P[88] + P[104];
  assign soma[1] = P[25] + P[41] + P[57] + P[89] + P[105];
  assign soma[2] = P[26] + P[42] + P[58] + P[90] + P[106];
  assign soma[3] = P[27] + P[43] + P[59] + P[91] + P[107];
  assign soma[4] = P[28] + P[44] + P[60] + P[92] + P[108];
  assign soma[5] = P[29] + P[45] + P[61] + P[93] + P[109];
  assign soma[6] = P[30] + P[46] + P[62] + P[94] + P[110];
  assign soma[7] = P[31] + P[47] + P[63] + P[95] + P[111];
  assign soma[8] = P[24] + P[56] + P[72] - (P[40]);
  assign soma[9] = P[25] + P[57] + P[73] - (P[41]);
  assign soma[10] = P[26] + P[58] + P[74] - (P[42]);
  assign soma[11] = P[27] + P[59] + P[75] - (P[43]);
  assign soma[12] = P[28] + P[60] + P[76] - (P[44]);
  assign soma[13] = P[29] + P[61] + P[77] - (P[45]);
  assign soma[14] = P[30] + P[62] + P[78] - (P[46]);
  assign soma[15] = P[31] + P[63] + P[79] - (P[47]);
  assign soma[16] = P[40] + P[56] - (P[24] + P[88]);
  assign soma[17] = P[41] + P[57] - (P[25] + P[89]);
  assign soma[18] = P[42] + P[58] - (P[26] + P[90]);
  assign soma[19] = P[43] + P[59] - (P[27] + P[91]);
  assign soma[20] = P[44] + P[60] - (P[28] + P[92]);
  assign soma[21] = P[45] + P[61] - (P[29] + P[93]);
  assign soma[22] = P[46] + P[62] - (P[30] + P[94]);
  assign soma[23] = P[47] + P[63] - (P[31] + P[95]);
  assign soma[24] = P[8] + P[56] - (P[24] + P[40] + P[72]);
  assign soma[25] = P[9] + P[57] - (P[25] + P[41] + P[73]);
  assign soma[26] = P[10] + P[58] - (P[26] + P[42] + P[74]);
  assign soma[27] = P[11] + P[59] - (P[27] + P[43] + P[75]);
  assign soma[28] = P[12] + P[60] - (P[28] + P[44] + P[76]);
  assign soma[29] = P[13] + P[61] - (P[29] + P[45] + P[77]);
  assign soma[30] = P[14] + P[62] - (P[30] + P[46] + P[78]);
  assign soma[31] = P[15] + P[63] - (P[31] + P[47] + P[79]);
  assign soma[32] = P[16] + P[32] + P[48] + P[80] + P[96];
  assign soma[33] = P[17] + P[33] + P[49] + P[81] + P[97];
  assign soma[34] = P[18] + P[34] + P[50] + P[82] + P[98];
  assign soma[35] = P[19] + P[35] + P[51] + P[83] + P[99];
  assign soma[36] = P[20] + P[36] + P[52] + P[84] + P[100];
  assign soma[37] = P[21] + P[37] + P[53] + P[85] + P[101];
  assign soma[38] = P[22] + P[38] + P[54] + P[86] + P[102];
  assign soma[39] = P[23] + P[39] + P[55] + P[87] + P[103];
  assign soma[40] = P[16] + P[48] + P[64] - (P[32]);
  assign soma[41] = P[17] + P[49] + P[65] - (P[33]);
  assign soma[42] = P[18] + P[50] + P[66] - (P[34]);
  assign soma[43] = P[19] + P[51] + P[67] - (P[35]);
  assign soma[44] = P[20] + P[52] + P[68] - (P[36]);
  assign soma[45] = P[21] + P[53] + P[69] - (P[37]);
  assign soma[46] = P[22] + P[54] + P[70] - (P[38]);
  assign soma[47] = P[23] + P[55] + P[71] - (P[39]);
  assign soma[48] = P[32] + P[48] - (P[16] + P[80]);
  assign soma[49] = P[33] + P[49] - (P[17] + P[81]);
  assign soma[50] = P[34] + P[50] - (P[18] + P[82]);
  assign soma[51] = P[35] + P[51] - (P[19] + P[83]);
  assign soma[52] = P[36] + P[52] - (P[20] + P[84]);
  assign soma[53] = P[37] + P[53] - (P[21] + P[85]);
  assign soma[54] = P[38] + P[54] - (P[22] + P[86]);
  assign soma[55] = P[39] + P[55] - (P[23] + P[87]);
  assign soma[56] = P[0] + P[48] - (P[16] + P[32] + P[64]);
  assign soma[57] = P[1] + P[49] - (P[17] + P[33] + P[65]);
  assign soma[58] = P[2] + P[50] - (P[18] + P[34] + P[66]);
  assign soma[59] = P[3] + P[51] - (P[19] + P[35] + P[67]);
  assign soma[60] = P[4] + P[52] - (P[20] + P[36] + P[68]);
  assign soma[61] = P[5] + P[53] - (P[21] + P[37] + P[69]);
  assign soma[62] = P[6] + P[54] - (P[22] + P[38] + P[70]);
  assign soma[63] = P[7] + P[55] - (P[23] + P[39] + P[71]);
endmodule
