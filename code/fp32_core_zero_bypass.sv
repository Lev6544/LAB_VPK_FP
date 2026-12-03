module fp32_core_zero_bypass #(
  parameter integer MULTIPLY = 0
 )(
  input  logic [31:0] i_a,
  input  logic [31:0] i_b,
  input  logic [31:0] i_raw_result,
  output logic [31:0] o_result
);
  logic a_zero, b_zero;
  assign a_zero = (i_a[30:0] == 31'd0);
  assign b_zero = (i_b[30:0] == 31'd0);
  generate
    if( MULTIPLY != 0 ) begin : g_multiply
      always_comb begin
        case( {a_zero,b_zero} )
          2'b00: o_result = i_raw_result;
          default: o_result = {i_a[31] ^ i_b[31], 31'd0};
        endcase
      end
    end else begin : g_add
      always_comb begin
        case( {a_zero,b_zero} )
          2'b00: o_result = i_raw_result;
          2'b01: o_result = i_a;
          2'b10: o_result = i_b;
          2'b11: o_result = {( i_a[31] && i_b[31] ), 31'd0};
          default: o_result = 32'd0;
        endcase
      end
    end
  endgenerate
endmodule
