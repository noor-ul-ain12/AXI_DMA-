// One-master/one-subordinate AXI pass-through. No arbitration is implemented.
module AXI_Interconnect(
 input wire [31:0] m_awaddr, input wire [3:0] m_awlen, input wire [2:0] m_awsize,
 input wire [1:0] m_awburst, input wire m_awvalid, output wire m_awready,
 input wire [31:0] m_wdata, input wire [3:0] m_wstrb, input wire m_wlast,
 input wire m_wvalid, output wire m_wready,
 output wire [1:0] m_bresp, output wire m_bvalid, input wire m_bready,
 input wire [31:0] m_araddr, input wire [3:0] m_arlen, input wire [2:0] m_arsize,
 input wire [1:0] m_arburst, input wire m_arvalid, output wire m_arready,
 output wire [31:0] m_rdata, output wire [1:0] m_rresp, output wire m_rlast,
 output wire m_rvalid, input wire m_rready,
 output wire [31:0] s_awaddr, output wire [3:0] s_awlen, output wire [2:0] s_awsize,
 output wire [1:0] s_awburst, output wire s_awvalid, input wire s_awready,
 output wire [31:0] s_wdata, output wire [3:0] s_wstrb, output wire s_wlast,
 output wire s_wvalid, input wire s_wready,
 input wire [1:0] s_bresp, input wire s_bvalid, output wire s_bready,
 output wire [31:0] s_araddr, output wire [3:0] s_arlen, output wire [2:0] s_arsize,
 output wire [1:0] s_arburst, output wire s_arvalid, input wire s_arready,
 input wire [31:0] s_rdata, input wire [1:0] s_rresp, input wire s_rlast,
 input wire s_rvalid, output wire s_rready
);
 assign s_awaddr=m_awaddr; assign s_awlen=m_awlen; assign s_awsize=m_awsize;
 assign s_awburst=m_awburst; assign s_awvalid=m_awvalid; assign m_awready=s_awready;
 assign s_wdata=m_wdata; assign s_wstrb=m_wstrb; assign s_wlast=m_wlast;
 assign s_wvalid=m_wvalid; assign m_wready=s_wready;
 assign m_bresp=s_bresp; assign m_bvalid=s_bvalid; assign s_bready=m_bready;
 assign s_araddr=m_araddr; assign s_arlen=m_arlen; assign s_arsize=m_arsize;
 assign s_arburst=m_arburst; assign s_arvalid=m_arvalid; assign m_arready=s_arready;
 assign m_rdata=s_rdata; assign m_rresp=s_rresp; assign m_rlast=s_rlast;
 assign m_rvalid=s_rvalid; assign s_rready=m_rready;
endmodule
