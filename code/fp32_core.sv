module fp32_core (
  input  logic        i_clk,
  input  logic        i_srst,
  input  logic        i_start,
  input  logic [3:0]  i_operation,
  input  logic [31:0] i_d1,
  input  logic [31:0] i_d2,
  input  logic [31:0] i_d3,
  output logic [31:0] o_result,
  output logic        o_result_we,
  output logic        o_ready,
  output logic        o_busy,
  output logic        o_done,
  output logic [2:0]  o_status
);
  logic [31:0] a_q, b_q, c_q;
  logic [3:0] operation_q;
  logic [31:0] temp_q;
  logic accept, load_temp, commit;
  logic mul_a_sel, mul_b_sel, result_sel;
  logic [1:0] add_a_sel, add_b_sel;
  logic [31:0] mul_a, mul_b, add_a, add_b;
  logic [31:0] mul_raw, add_raw, mul_result, add_result, selected_result;

  assign o_status = {o_done, o_busy, o_ready};

  fp32_core_control u_control (
    .i_clk         ( i_clk ),
    .i_srst        ( i_srst ),
    .i_operation_q ( operation_q ),
    .i_start       ( i_start && ( !i_srst ) ),
    .i_operation   ( i_operation ),
    .o_ready       ( o_ready ),
    .o_busy        ( o_busy ),
    .o_accept      ( accept ),
    .o_load_temp   ( load_temp ),
    .o_commit      ( commit ),
    .o_mul_a_sel   ( mul_a_sel ),
    .o_mul_b_sel   ( mul_b_sel ),
    .o_add_a_sel   ( add_a_sel ),
    .o_add_b_sel   ( add_b_sel ),
    .o_result_sel  ( result_sel )
  );

  fp32_core_mux2 u_mul_a (
    .i_d0   ( a_q ),
    .i_d1   ( temp_q ),
    .i_sel  ( mul_a_sel ),
    .o_data ( mul_a )
  );
  fp32_core_mux2 u_mul_b (
    .i_d0   ( b_q ),
    .i_d1   ( c_q ),
    .i_sel  ( mul_b_sel ),
    .o_data ( mul_b )
  );
  fp32_core_mux3 u_add_a (
    .i_d0   ( a_q ),
    .i_d1   ( temp_q ),
    .i_d2   ( o_result ),
    .i_sel  ( add_a_sel ),
    .o_data ( add_a )
  );

  fp32_core_mux3 u_add_b (
    .i_d0   ( b_q ),
    .i_d1   ( c_q ),
    .i_d2   ( temp_q ),
    .i_sel  ( add_b_sel ),
    .o_data ( add_b )
  );

  fp32_multiplier u_multiplier (
    .i_a      ( mul_a ),
    .i_b      ( mul_b ),
    .o_result ( mul_raw )
  );
  fp32_adder u_adder (
    .i_a      ( add_a ),
    .i_b      ( add_b ),
    .o_result ( add_raw )
  );

  fp32_core_zero_bypass #(
    .MULTIPLY ( 1 )
  ) u_mul_zero (
    .i_a          ( mul_a ),
    .i_b          ( mul_b ),
    .i_raw_result ( mul_raw ),
    .o_result     ( mul_result )
  );
  fp32_core_zero_bypass #(
    .MULTIPLY ( 0 )
  ) u_add_zero (
    .i_a          ( add_a ),
    .i_b          ( add_b ),
    .i_raw_result ( add_raw ),
    .o_result     ( add_result )
  );
  fp32_core_mux2 u_output (
    .i_d0   ( mul_result ),
    .i_d1   ( add_result ),
    .i_sel  ( result_sel ),
    .o_data ( selected_result )
  );

  always_ff @( posedge i_clk ) begin
    if( i_srst ) a_q <= 32'd0;
    else if( accept ) a_q <= i_d1;
  end
  always_ff @( posedge i_clk ) begin
    if( i_srst ) b_q <= 32'd0;
    else if( accept ) b_q <= i_d2;
  end
  always_ff @( posedge i_clk ) begin
    if( i_srst ) c_q <= 32'd0;
    else if( accept ) c_q <= i_d3;
  end
  always_ff @( posedge i_clk ) begin
    if( i_srst ) operation_q <= 4'd0;
    else if( accept ) operation_q <= i_operation;
  end
  always_ff @( posedge i_clk ) begin
    if( i_srst ) temp_q <= 32'd0;
    else if( load_temp ) temp_q <= selected_result;
  end
  always_ff @( posedge i_clk ) begin
    if( i_srst ) o_result <= 32'd0;
    else if( commit ) o_result <= selected_result;
  end
  always_ff @( posedge i_clk ) begin
    if( i_srst ) o_done <= 1'b0;
    else if( accept ) o_done <= 1'b0;
    else if( commit ) o_done <= 1'b1;
  end
  always_ff @( posedge i_clk ) begin
    if( i_srst ) o_result_we <= 1'b0;
    else o_result_we <= commit;
  end
endmodule
