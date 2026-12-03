module tb_fp32_top;
  timeunit 1ns;
  timeprecision 1ps;

  import fp32_regs_pkg::*;

  localparam logic [29:0] D1 = 0, D2 = 1, D3 = 2, SEL = 3,
              REZ = 4, CONTROL = 5, STATUS = 6;
  localparam logic [31:0] START = 1, SOFT_RESET = 2;
  localparam logic [31:0] IDLE = 1, BUSY = 2, DONE = 5;
  localparam logic [1:0] OK = 2'b00, SLVERR = 2'b10;

  logic clk;
  logic srst;
  logic [29:0] av_address;
  logic av_read, av_write;
  logic [31:0] av_writedata;
  logic [3:0] av_byteenable;
  logic av_waitrequest, av_readdatavalid, av_writeresponsevalid;
  logic [31:0] av_readdata;
  logic [1:0] av_response;
  logic test_passed;

  initial begin
    clk = 1'b0;
    while( test_passed !== 1'b1 ) begin
      #5ns;
      clk = ~clk;
    end
  end

  fp32_top dut (
    .i_clk                   ( clk ),
    .i_srst                  ( srst ),
    .i_av_address            ( av_address ),
    .i_av_read               ( av_read ),
    .i_av_write              ( av_write ),
    .i_av_writedata          ( av_writedata ),
    .i_av_byteenable         ( av_byteenable ),
    .o_av_waitrequest        ( av_waitrequest ),
    .o_av_readdata           ( av_readdata ),
    .o_av_readdatavalid      ( av_readdatavalid ),
    .o_av_writeresponsevalid ( av_writeresponsevalid ),
    .o_av_response           ( av_response )
  );

  task automatic await_accept();
    repeat( 16 ) begin
      @( posedge clk );
      if( av_waitrequest === 1'b0 ) return;
    end
    $fatal(1, "Avalon request timeout at word address %0h", av_address);
  endtask

  task automatic write_reg(
    input logic [29:0] i_address,
    input logic [31:0] i_data,
    input logic [3:0] i_byte_enable = 4'hf,
    input logic [1:0] i_expected_response = OK
  );
    @( negedge clk );
    av_address = i_address;
    av_writedata = i_data;
    av_byteenable = i_byte_enable;
    av_write = 1;
    await_accept();
// In this generated register block the write response is same-cycle.
    if( av_writeresponsevalid !== 1'b1 || av_response !== i_expected_response )
      $fatal(1, "Write word %0h: valid=%b response=%b expected=%b",
           i_address, av_writeresponsevalid, av_response, i_expected_response);
    #1ps;
    av_write = 0;
  endtask

  task automatic read_reg(
    input logic [29:0] i_address,
    output logic [31:0] o_data,
    input logic [1:0] i_expected_response = OK
  );
    @( negedge clk );
    av_address = i_address;
    av_byteenable = 4'hf;
    av_read = 1;
    await_accept();
    #1ps;
    av_read = 0;
    repeat( 16 ) begin
      @( posedge clk );
      if( av_readdatavalid === 1'b1 ) begin
        if( av_response !== i_expected_response )
          $fatal(1, "Read word %0h: response=%b expected=%b",
               i_address, av_response, i_expected_response);
        o_data = av_readdata;
        return;
      end
    end
    $fatal(1, "Avalon read response timeout at word address %0h", i_address);
  endtask

  task automatic expect_reg(
    input logic [29:0] i_address,
    input logic [31:0] i_expected
  );
    logic [31:0] data;
    read_reg(i_address, data);
    if( data !== i_expected )
      $fatal(1, "Read word %0h: got %08h expected %08h", i_address, data, i_expected);
  endtask

  task automatic check_overlapped_reads();
    @( negedge clk );
    av_address = STATUS;
    av_byteenable = 4'hf;
    av_read = 1;
    await_accept();
    @( negedge clk );
    av_address = D1; // Submit an illegal read while the STATUS response is valid.
    @( posedge clk );
    if( {av_waitrequest, av_readdatavalid, av_response, av_readdata} !==
      {1'b1, 1'b1, OK, IDLE})
      $fatal(1, "New read corrupted the outstanding STATUS response");
    await_accept();
    #1ps;
    av_read = 0;
    @( posedge clk );
    if( {av_readdatavalid, av_response} !== {1'b1, SLVERR} )
      $fatal(1, "Illegal D1 read did not return SLVERR");
  endtask

  task automatic expect_done(input logic [31:0] i_expected_result);
    logic [31:0] status;
    repeat( 8 ) begin
      read_reg(STATUS, status);
      if( status === DONE ) begin
        expect_reg(REZ, i_expected_result);
        return;
      end
      if( status !== BUSY ) $fatal(1, "Unexpected status %08h while running", status);
    end
    $fatal(1, "FP32 operation timeout");
  endtask

  task automatic check_operation(
    input logic [3:0] i_operation,
    input logic [31:0] i_expected_result
  );
    write_reg(SEL, {28'b0, i_operation});
    write_reg(CONTROL, START);
    expect_reg(STATUS, BUSY);
    expect_done(i_expected_result);
    expect_reg(STATUS, DONE);
    $display("PASS: operation %0d, result %08h", i_operation, i_expected_result);
  endtask

  initial begin : run_tests
    logic [31:0] unused_data;
    srst = 1'b1;
    av_address = '0;
    av_read = 1'b0;
    av_write = 1'b0;
    av_writedata = '0;
    av_byteenable = '1;
    test_passed = 1'b0;

    repeat( 3 ) @( posedge clk );
    @( negedge clk );
    srst = 0;

    expect_reg(STATUS, IDLE);
    expect_reg(REZ, '0);
    write_reg(D1, 32'h3f00_0000);
    write_reg(D1, 32'h00c0_0000, 4'b0100); // Masked write makes A = 1.5.
    write_reg(D2, 32'h4000_0000); // B = 2.0
    write_reg(D3, 32'h4080_0000); // C = 4.0

    check_operation({1'b0, FP32_OP_ADD},     32'h4060_0000); // 3.5
    check_operation({1'b0, FP32_OP_MUL},     32'h4040_0000); // 3.0
    check_operation({1'b0, FP32_OP_ADD_MUL}, 32'h4160_0000); // 14.0
    check_operation({1'b0, FP32_OP_MUL_ADD}, 32'h40e0_0000); // 7.0
    check_operation({1'b0, FP32_OP_MAC},     32'h4120_0000); // 10.0
    check_operation({1'b0, FP32_OP_MAC},     32'h4150_0000); // 13.0

// Writing SOFT_RESET on the commit edge tests clear versus pending result_we.
    write_reg(SEL, {29'b0, FP32_OP_ADD});
    write_reg(CONTROL, START);
    @( posedge clk );
    write_reg(CONTROL, SOFT_RESET);
    expect_reg(REZ, '0);
    expect_reg(STATUS, IDLE);
    check_operation({1'b0, FP32_OP_MAC}, 32'h4040_0000);

// Invalid opcode and a disabled low byte cannot start an operation.
    write_reg(CONTROL, SOFT_RESET);
    expect_reg(REZ, '0);
    write_reg(SEL, 32'd8); // Would alias to ADD if SEL were truncated to 3 bits.
    write_reg(CONTROL, START);
    expect_reg(STATUS, IDLE);
    expect_reg(REZ, '0);
    write_reg(SEL, {29'b0, FP32_OP_ADD});
    write_reg(CONTROL, START, 4'b1110);
    expect_reg(STATUS, IDLE);
    expect_reg(REZ, '0);

    read_reg(30'h20000_004, unused_data, SLVERR); // High address must not alias REZ.
    check_overlapped_reads();
    write_reg(REZ, '1, 4'hf, SLVERR);
    expect_reg(REZ, '0);
    test_passed = 1;
    $display("PASS: all fp32_top tests");
  end

  initial begin
    #50us;
    if( !test_passed ) $fatal(1, "Global testbench timeout");
  end
endmodule
