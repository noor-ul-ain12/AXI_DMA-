`timescale 1ns/1ps
module tb_dma_controller;
 reg clk=0, rst_n=0, start=0;
 reg [31:0] src_addr_in=0, dest_addr_in=0;
 reg [7:0] transfer_len_in=0;
 wire busy,done,error;
 wire [31:0] ma,mw,mar,mr,sa,sw,sar,sr;
 wire [3:0] mal,mstrb,marl,sal,sstrb,sarl;
 wire [2:0] mas,mars,sas,sars;
 wire [1:0] mab,marb,mbresp,mrresp,sab,sarb,sbresp,srresp;
 wire mav,marready,mwlast,mwv,mwr,mbv,mbr,marv,marr,mrlast,mrv,mrr;
 wire sav,sarready,swlast,swv,swr,sbv,sbr,sarv,sarr,srlast,srv,srr;
 integer i,cycles;
 reg [31:0] expected[0:7];
 always #5 clk=~clk;

 DMA_Controller dma(
  .clk(clk),.rst_n(rst_n),.start(start),.src_addr_in(src_addr_in),
  .dest_addr_in(dest_addr_in),.transfer_len_in(transfer_len_in),
  .busy(busy),.done(done),.error(error),
  .m_axi_awaddr(ma),.m_axi_awlen(mal),.m_axi_awsize(mas),.m_axi_awburst(mab),
  .m_axi_awvalid(mav),.m_axi_awready(marready),
  .m_axi_wdata(mw),.m_axi_wstrb(mstrb),.m_axi_wlast(mwlast),
  .m_axi_wvalid(mwv),.m_axi_wready(mwr),.m_axi_bresp(mbresp),
  .m_axi_bvalid(mbv),.m_axi_bready(mbr),
  .m_axi_araddr(mar),.m_axi_arlen(marl),.m_axi_arsize(mars),.m_axi_arburst(marb),
  .m_axi_arvalid(marv),.m_axi_arready(marr),.m_axi_rdata(mr),
  .m_axi_rresp(mrresp),.m_axi_rlast(mrlast),.m_axi_rvalid(mrv),.m_axi_rready(mrr)
 );
 AXI_Interconnect ic(
  .m_awaddr(ma),.m_awlen(mal),.m_awsize(mas),.m_awburst(mab),.m_awvalid(mav),.m_awready(marready),
  .m_wdata(mw),.m_wstrb(mstrb),.m_wlast(mwlast),.m_wvalid(mwv),.m_wready(mwr),
  .m_bresp(mbresp),.m_bvalid(mbv),.m_bready(mbr),
  .m_araddr(mar),.m_arlen(marl),.m_arsize(mars),.m_arburst(marb),.m_arvalid(marv),.m_arready(marr),
  .m_rdata(mr),.m_rresp(mrresp),.m_rlast(mrlast),.m_rvalid(mrv),.m_rready(mrr),
  .s_awaddr(sa),.s_awlen(sal),.s_awsize(sas),.s_awburst(sab),.s_awvalid(sav),.s_awready(sarready),
  .s_wdata(sw),.s_wstrb(sstrb),.s_wlast(swlast),.s_wvalid(swv),.s_wready(swr),
  .s_bresp(sbresp),.s_bvalid(sbv),.s_bready(sbr),
  .s_araddr(sar),.s_arlen(sarl),.s_arsize(sars),.s_arburst(sarb),.s_arvalid(sarv),.s_arready(sarr),
  .s_rdata(sr),.s_rresp(srresp),.s_rlast(srlast),.s_rvalid(srv),.s_rready(srr)
 );
 AXI_Full_Slave #(.MEM_WORDS(256),.READY_DELAY(1),.READ_DELAY(2),.RESP_DELAY(2)) mem(
  .clk(clk),.rst_n(rst_n),
  .s_axi_awaddr(sa),.s_axi_awlen(sal),.s_axi_awsize(sas),.s_axi_awburst(sab),
  .s_axi_awvalid(sav),.s_axi_awready(sarready),
  .s_axi_wdata(sw),.s_axi_wstrb(sstrb),.s_axi_wlast(swlast),.s_axi_wvalid(swv),.s_axi_wready(swr),
  .s_axi_bresp(sbresp),.s_axi_bvalid(sbv),.s_axi_bready(sbr),
  .s_axi_araddr(sar),.s_axi_arlen(sarl),.s_axi_arsize(sars),.s_axi_arburst(sarb),
  .s_axi_arvalid(sarv),.s_axi_arready(sarr),
  .s_axi_rdata(sr),.s_axi_rresp(srresp),.s_axi_rlast(srlast),.s_axi_rvalid(srv),.s_axi_rready(srr)
 );

 task automatic run_copy(input [31:0] src, input [31:0] dst, input integer words);
  integer j, limit, src_idx, dst_idx;
  begin
   src_addr_in=src; dest_addr_in=dst; transfer_len_in=words;
   src_idx=src>>2; dst_idx=dst>>2;
   for(j=0;j<words;j=j+1) begin
    expected[j]=32'hC001_0000 ^ (words<<8) ^ j ^ (src>>2);
    mem.mem[src_idx+j]=expected[j];
   end
   @(negedge clk); start=1;
   @(negedge clk); start=0;
   limit=0;
   while(!done && !error && limit<3000) begin @(posedge clk); limit=limit+1; end
   if(limit>=3000) begin $display("FAIL timeout for length %0d",words); $fatal(1); end
   if(error || !done) begin $display("FAIL status for length %0d",words); $fatal(1); end
   for(j=0;j<words;j=j+1) begin
    if(mem.mem[dst_idx+j] !== expected[j]) begin
     $display("FAIL len=%0d word=%0d expected=%h got=%h",words,j,expected[j],mem.mem[dst_idx+j]);
     $fatal(1);
    end
   end
   $display("PASS: %0d-word transfer; %0d sampled cycles.",words,limit);
   @(negedge clk);
  end
 endtask

 initial begin
  $dumpfile("dma_waveform.vcd"); $dumpvars(0,tb_dma_controller);
  repeat(4) @(posedge clk); rst_n=1;
  repeat(2) @(posedge clk);
  run_copy(32'h100,32'h200,1);
  run_copy(32'h140,32'h240,2);
  run_copy(32'h180,32'h280,4);
  run_copy(32'h1C0,32'h2C0,8);

  // Invalid alignment request must be rejected without bus activity.
  src_addr_in=32'h101; dest_addr_in=32'h300; transfer_len_in=1;
  @(negedge clk); start=1;
  @(negedge clk); start=0;
  @(posedge clk);
  if(!error || busy) begin $display("FAIL: unaligned request was not rejected"); $fatal(1); end

  $display("PASS: all transfer lengths and alignment-rejection test completed.");
  repeat(3) @(posedge clk); $finish;
 end
 initial begin #100000; $display("FAIL global timeout"); $fatal(1); end
endmodule
