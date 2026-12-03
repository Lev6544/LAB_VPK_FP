module fp32_top (
  input  logic        i_clk,
  input  logic        i_srst,

  input  logic [29:0] i_av_address,
  input  logic        i_av_read,
  input  logic        i_av_write,
  input  logic [31:0] i_av_writedata,
  input  logic [3:0]  i_av_byteenable,

  output logic        o_av_waitrequest,
  output logic [31:0] o_av_readdata,
  output logic        o_av_readdatavalid,
  output logic        o_av_writeresponsevalid,
  output logic [1:0]  o_av_response
);
  import fp32_regs_pkg::*;

  avalon_mm_intf #(
    .ADDR_WIDTH ( 30                  ),
    .DATA_WIDTH ( FP32_REGS_DATA_WIDTH )
  ) avalon ();
  fp32_regs__in_t  hwif_in;
  fp32_regs__out_t hwif_out;

  logic start, soft_reset, core_srst, launch, hold_read;
  logic [3:0] operation;
  logic [31:0] result;
  logic result_we, ready, busy, done;

  assign start      = hwif_out.fp32_block.reg_control.start.value;
  assign soft_reset = hwif_out.fp32_block.reg_control.soft_reset.value;
  assign operation  = hwif_out.fp32_block.reg_sel.operation.value;
  assign core_srst   = i_srst || soft_reset;
  assign launch     = start && ready && ( !core_srst ) &&
                      ( operation <= {1'b0, FP32_OP_MAC} );

  // A read immediately after a CONTROL write must see the updated state.
  // Drain a pending response before decoding another read.
  assign hold_read         = launch || soft_reset || avalon.readdatavalid;
  assign avalon.address    = i_av_address;
  assign avalon.read       = i_av_read && ( !hold_read );
  assign avalon.write      = i_av_write;
  assign avalon.writedata  = i_av_writedata;
  assign avalon.byteenable = i_av_byteenable;

  assign o_av_waitrequest        = avalon.waitrequest || ( i_av_read && hold_read );
  assign o_av_readdata           = avalon.readdata;
  assign o_av_readdatavalid       = avalon.readdatavalid;
  assign o_av_writeresponsevalid = avalon.writeresponsevalid;
  assign o_av_response           = avalon.response;

  // Result and DONE are captured by fp32_regs on the same edge.
  // In fp32_regs, hardware write has priority over soft-reset clear.
  assign hwif_in.fp32_block.reg_rez.result.next   = result;
  assign hwif_in.fp32_block.reg_rez.result.we     = result_we && ( !core_srst );

  assign hwif_in.fp32_block.reg_status.ready.next = soft_reset || ( ready && ( !launch ) );
  assign hwif_in.fp32_block.reg_status.busy.next  = ( !soft_reset ) && ( busy || launch );
  assign hwif_in.fp32_block.reg_status.done.next  = done && ( !launch ) && ( !soft_reset );
  assign hwif_in.fp32_block.reg_status.ready.we   = 1'b1;
  assign hwif_in.fp32_block.reg_status.busy.we    = 1'b1;
  assign hwif_in.fp32_block.reg_status.done.we    = 1'b1;

  fp32_regs u_regs (
    .i_clk  ( i_clk ),
    .i_srst ( i_srst ),
    .avalon ( avalon ),
    .i_hwif ( hwif_in ),
    .o_hwif ( hwif_out )
  );

  fp32_core u_core (
    .i_clk       ( i_clk ),
    .i_srst      ( core_srst ),
    .i_start     ( launch ),
    .i_operation ( operation ),
    .i_d1        ( hwif_out.fp32_block.reg_d1.data.value ),
    .i_d2        ( hwif_out.fp32_block.reg_d2.data.value ),
    .i_d3        ( hwif_out.fp32_block.reg_d3.data.value ),
    .o_result    ( result ),
    .o_result_we ( result_we ),
    .o_ready     ( ready ),
    .o_busy      ( busy ),
    .o_done      ( done ),
    .o_status    ()
  );
endmodule
