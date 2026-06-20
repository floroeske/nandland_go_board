// Based on https://github.com/HDLForBeginners/Toolbox/blob/main/ip_repo/rmii_axis_1_0/src/packet_recv.sv

`timescale 1ns/1ps

module packet_recv #(
  parameter [47:0] FPGA_MAC        = 48'he86a64e7e830,
  parameter [47:0] HOST_MAC        = 48'he86a64e7e829,
  parameter [31:0] FPGA_IP         = 32'hC0A80164,
  parameter [31:0] HOST_IP         = 32'hC0A80165,
  parameter [15:0] FPGA_PORT       = 16'h4567,
  parameter [15:0] HOST_PORT       = 16'h4567,
  parameter        CHECK_DESTINATION = 0
) (
  input        clk,
  input        rst,
  input  [1:0] RXD,
  input        RXDV,
  output       M_AXIS_TVALID,
  output [7:0] M_AXIS_TDATA,
  output       M_AXIS_TLAST,
  output [1:0] o_state
);

  // Ethernet+IPv4+UDP header = 42 bytes = 168 dibits
  localparam HEADER_DIBITS = 42 * 4;

  // 2-FF synchroniser
  reg [1:0] rxd_s0, rxd_s1;
  reg rxdv_s0, rxdv_s1, rxdv_prev;
  always @(posedge clk) begin
    if (rst) begin
      rxd_s0<=0; rxd_s1<=0; rxdv_s0<=0; rxdv_s1<=0; rxdv_prev<=0;
    end else begin
      rxd_s0<=RXD; rxd_s1<=rxd_s0;
      rxdv_s0<=RXDV; rxdv_s1<=rxdv_s0; rxdv_prev<=rxdv_s1;
    end
  end

  wire packet_start = ( rxdv_s1 && !rxdv_prev);
  wire packet_done  = (!rxdv_s1 &&  rxdv_prev);

  localparam S_IDLE=2'd0, S_PREAMBLE=2'd1, S_HEADER=2'd2, S_DATA=2'd3;
  reg [1:0]  state;
  reg [7:0]  state_ctr;

  // Preamble SFD detector
  reg [63:0] preamble_buf;

  // Header only keep first 48 bits (dst MAC) saves 288 flip-flops
  // We shift into MSB after 48 dibits dst MAC is fully loaded,
  // then we keep shifting the counter but ignore remaining header bits.
  reg [47:0] dst_mac_buf;
  reg        mac_loaded;   // set after first 24 dibits (48 bits = dst MAC)

  reg [7:0] data_buf;
  reg [7:0] data_out;
  reg       data_valid;
  reg       data_last;

  always @(posedge clk) begin
    if (rst) begin
      state<=S_IDLE; state_ctr<=0; preamble_buf<=0;
      dst_mac_buf<=0; mac_loaded<=0;
      data_buf<=0; data_out<=0; data_valid<=0; data_last<=0;
    end else begin
      data_valid<=0; data_last<=0;
      case (state)
        S_IDLE: begin
          state_ctr<=0; mac_loaded<=0;
          if (packet_start) begin preamble_buf<=0; state<=S_PREAMBLE; end
        end
        S_PREAMBLE: begin
          preamble_buf <= {rxd_s1, preamble_buf[63:2]};
          if ({rxd_s1, preamble_buf[63:2]} == 64'hD555555555555555) begin
            state<=S_HEADER; state_ctr<=0; dst_mac_buf<=0; mac_loaded<=0;
          end
          if (packet_done) state<=S_IDLE;
        end
        S_HEADER: begin
          // Shift dibits into MSB first 24 dibits = dst MAC (48 bits)
          if (!mac_loaded) begin
            dst_mac_buf <= {rxd_s1, dst_mac_buf[47:2]};
            if (state_ctr == 23) mac_loaded <= 1;
          end
          state_ctr <= state_ctr + 1;
          if (state_ctr == HEADER_DIBITS-1) begin
            state<=S_DATA; state_ctr<=0; data_buf<=0;
          end
          if (packet_done) state<=S_IDLE;
        end
        S_DATA: begin
          data_buf  <= {rxd_s1, data_buf[7:2]};
          state_ctr <= state_ctr + 1;
          if (state_ctr[1:0]==2'd0 && state_ctr!=8'd0) begin
            if (!CHECK_DESTINATION || (dst_mac_buf==FPGA_MAC)) begin
              data_valid <= 1;
              data_out   <= data_buf;
            end
          end
          if (packet_done) begin data_last<=1; state<=S_IDLE; state_ctr<=0; end
        end
        default: state<=S_IDLE;
      endcase
    end
  end

  assign M_AXIS_TVALID = data_valid;
  assign M_AXIS_TDATA  = data_out;
  assign M_AXIS_TLAST  = data_last;
  assign o_state       = state;
endmodule
