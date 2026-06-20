// Top level for Nandland Go Board
// Receives UDP frames over RMII (LAN8720 on PMOD)
// Drives LEDs from first payload byte. There is protocol 
// other random packets change the LEDs as well.

`timescale 1ns/1ps

module top #(
  parameter [47:0] FPGA_MAC        = 48'he86a64e7e830,
  parameter [47:0] HOST_MAC        = 48'h9cbf0d0033cd,
  parameter [31:0] FPGA_IP         = 32'hC0A80164,
  parameter [31:0] HOST_IP         = 32'hC0A80165,
  parameter [15:0] FPGA_PORT       = 16'h4567,
  parameter [15:0] HOST_PORT       = 16'h4567,
  parameter        CHECK_DESTINATION = 0,
) (
  input  i_Clk,

  output o_LED_1,
  output o_LED_2,
  output o_LED_3,
  output o_LED_4,

  // LAN8720 RMII on PMOD
  input        ETH_REFCLK,
  input  [1:0] ETH_RXD,
  input        ETH_CRSDV,
  output       ETH_TXEN,
  output [1:0] ETH_TXD,
);

  // Reset: hold for 1024 cycles after power on
  reg [9:0] rst_ctr = 0;
  reg       rst = 1;
  always @(posedge ETH_REFCLK) begin
    if (!rst_ctr[9]) begin rst_ctr<=rst_ctr+1; rst<=1; end
    else rst<=0;
  end

  // Packet receiver
  wire       rx_valid;
  wire [7:0] rx_data;
  wire       rx_last;
  wire [1:0] rx_state;

  packet_recv #(
    .FPGA_MAC(FPGA_MAC), .HOST_MAC(HOST_MAC),
    .FPGA_IP(FPGA_IP),   .HOST_IP(HOST_IP),
    .FPGA_PORT(FPGA_PORT), .HOST_PORT(HOST_PORT),
    .CHECK_DESTINATION(CHECK_DESTINATION)
  ) u_recv (
    .clk(ETH_REFCLK), .rst(rst),
    .RXD(ETH_RXD), .RXDV(ETH_CRSDV),
    .M_AXIS_TVALID(rx_valid),
    .M_AXIS_TDATA (rx_data),
    .M_AXIS_TLAST (rx_last),
    .o_state      (rx_state)
  );

  assign ETH_TXEN = 0;
  assign ETH_TXD  = 0;

  // LED latch first payload byte per packet
  reg [7:0] led_reg   = 0;
  reg       first_seen = 0;
  always @(posedge ETH_REFCLK) begin
    if (rst) begin led_reg<=0; first_seen<=0; end
    else begin
      if (rx_last)             first_seen<=0;
      if (rx_valid && !first_seen) begin
        led_reg    <= rx_data;
        first_seen <= 1;
      end
    end
  end

  assign o_LED_1 = led_reg[0];
  assign o_LED_2 = led_reg[1];
  assign o_LED_3 = led_reg[2];
  assign o_LED_4 = led_reg[3];

endmodule
