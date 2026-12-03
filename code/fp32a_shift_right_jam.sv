module fp32a_shift_right_jam #(
  parameter integer WIDTH = 27
 )(
  input  logic [WIDTH-1:0] i_data,
  input  logic [7:0]       i_shift,
  output logic [WIDTH-1:0] o_data
);
  logic sticky;
  integer j;
  always_comb begin
    sticky = 1'b0;
    for( j = 0; j < WIDTH; j = j + 1 )
      if( j < i_shift ) sticky = sticky || i_data[j];
    if( i_shift >= WIDTH ) o_data = '0;
    else o_data = i_data >> i_shift;
    o_data[0] = o_data[0] | sticky;
  end
endmodule
