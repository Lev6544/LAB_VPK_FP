module fp32a_index_offset (
  input  logic        [4:0] i_index,
  output logic signed [5:0] o_offset
);
  assign o_offset = $signed({1'b0, i_index}) - 6'sd26;
endmodule
