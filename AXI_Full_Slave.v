// Simulation-only AXI memory subordinate: single-beat reads/writes, byte strobes,
// independent AW/W acceptance, and programmable handshake/response delays.
module AXI_Full_Slave #(
 parameter integer MEM_WORDS=256, READY_DELAY=1, READ_DELAY=2, RESP_DELAY=2
)(
 input wire clk, rst_n,
 input wire [31:0] s_axi_awaddr, input wire [3:0] s_axi_awlen,
 input wire [2:0] s_axi_awsize, input wire [1:0] s_axi_awburst,
 input wire s_axi_awvalid, output wire s_axi_awready,
 input wire [31:0] s_axi_wdata, input wire [3:0] s_axi_wstrb,
 input wire s_axi_wlast, input wire s_axi_wvalid, output wire s_axi_wready,
 output reg [1:0] s_axi_bresp, output reg s_axi_bvalid, input wire s_axi_bready,
 input wire [31:0] s_axi_araddr, input wire [3:0] s_axi_arlen,
 input wire [2:0] s_axi_arsize, input wire [1:0] s_axi_arburst,
 input wire s_axi_arvalid, output wire s_axi_arready,
 output reg [31:0] s_axi_rdata, output reg [1:0] s_axi_rresp,
 output reg s_axi_rlast, output reg s_axi_rvalid, input wire s_axi_rready
);
 reg [31:0] mem[0:MEM_WORDS-1];
 reg aw_pending,w_pending,r_pending;
 reg [31:0] awaddr_q,wdata_q,raddr_q;
 reg [3:0] wstrb_q;
 reg wlast_q;
 integer aw_wait,w_wait,ar_wait,r_delay,b_delay;
 wire aw_fire=s_axi_awvalid && s_axi_awready;
 wire w_fire=s_axi_wvalid && s_axi_wready;
 wire ar_fire=s_axi_arvalid && s_axi_arready;
 wire pair_done=(aw_pending||aw_fire)&&(w_pending||w_fire)&&!s_axi_bvalid;
 wire [31:0] wa=aw_pending?awaddr_q:s_axi_awaddr;
 wire [31:0] wd=w_pending?wdata_q:s_axi_wdata;
 wire [3:0] ws=w_pending?wstrb_q:s_axi_wstrb;
 wire wl=w_pending?wlast_q:s_axi_wlast;
 assign s_axi_awready=!aw_pending&&!s_axi_bvalid&&(aw_wait>=READY_DELAY);
 assign s_axi_wready=!w_pending&&!s_axi_bvalid&&(w_wait>=READY_DELAY+1);
 assign s_axi_arready=!r_pending&&!s_axi_rvalid&&(ar_wait>=READY_DELAY+2);
 integer k,idx;
 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
   aw_pending<=0; w_pending<=0; r_pending<=0;
   awaddr_q<=0; wdata_q<=0; wstrb_q<=0; wlast_q<=0; raddr_q<=0;
   s_axi_bresp<=0; s_axi_bvalid<=0; s_axi_rdata<=0; s_axi_rresp<=0;
   s_axi_rlast<=0; s_axi_rvalid<=0;
   aw_wait<=0; w_wait<=0; ar_wait<=0; r_delay<=0; b_delay<=0;
  end else begin
   if(s_axi_awvalid&&!s_axi_awready) aw_wait<=aw_wait+1; else if(aw_fire) aw_wait<=0;
   if(s_axi_wvalid&&!s_axi_wready) w_wait<=w_wait+1; else if(w_fire) w_wait<=0;
   if(s_axi_arvalid&&!s_axi_arready) ar_wait<=ar_wait+1; else if(ar_fire) ar_wait<=0;
   if(aw_fire) begin awaddr_q<=s_axi_awaddr; aw_pending<=1; end
   if(w_fire) begin wdata_q<=s_axi_wdata; wstrb_q<=s_axi_wstrb; wlast_q<=s_axi_wlast; w_pending<=1; end

   if(pair_done) begin
    idx=wa>>2;
    if(wa[1:0]!=0 || idx>=MEM_WORDS || s_axi_awlen!=0 ||
       s_axi_awsize!=3'd2 || s_axi_awburst!=2'b01 || !wl) s_axi_bresp<=2'b10;
    else begin
     for(k=0;k<4;k=k+1) if(ws[k]) mem[idx][k*8 +: 8]<=wd[k*8 +: 8];
     s_axi_bresp<=2'b00;
    end
    aw_pending<=0; w_pending<=0; b_delay<=RESP_DELAY;
   end else if(!s_axi_bvalid && b_delay>0) begin
    b_delay<=b_delay-1;
    if(b_delay==1) s_axi_bvalid<=1;
   end
   if(s_axi_bvalid&&s_axi_bready) begin s_axi_bvalid<=0; b_delay<=0; end

   if(ar_fire) begin raddr_q<=s_axi_araddr; r_pending<=1; r_delay<=READ_DELAY; end
   else if(r_pending&&!s_axi_rvalid) begin
    if(r_delay>0) r_delay<=r_delay-1;
    else begin
     idx=raddr_q>>2;
     if(raddr_q[1:0]!=0 || idx>=MEM_WORDS) begin s_axi_rdata<=0; s_axi_rresp<=2'b10; end
     else begin s_axi_rdata<=mem[idx]; s_axi_rresp<=2'b00; end
     s_axi_rlast<=1; s_axi_rvalid<=1; r_pending<=0;
    end
   end
   if(s_axi_rvalid&&s_axi_rready) begin s_axi_rvalid<=0; s_axi_rlast<=0; r_delay<=0; end
  end
 end
endmodule
