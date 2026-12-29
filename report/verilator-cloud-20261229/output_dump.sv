// Adaptacao externa ao testbench (nenhum arquivo original e alterado): modulo ligado por `bind` a
// tb_stream_column que grava, ao $finish, a memoria de saida do testbench (grade fisica
// N_CHANNEL_OUT x P x P), para run.py comparar com o s.txt versionado sem depender do const_feat_out.
`timescale 1ns/1ps

module tb_output_dump;
  final begin
    int fd;
    fd = $fopen("output_bank.txt", "w");
    for (int unsigned i = 0; i < tb_stream_column.OUTPUT_MEMORY_SIZE; i++)
      $fdisplay(fd, "%0d", $signed(tb_stream_column.output_bank[i]));
    $fclose(fd);
  end
endmodule

bind tb_stream_column tb_output_dump u_output_dump ();
