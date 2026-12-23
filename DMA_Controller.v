// 32-bit single-channel DMA. Each word is transferred as one AXI4 INCR beat.
module DMA_Controller(
 input wire clk, rst_n, start,
 input wire [31:0] src_addr_in, dest_addr_in,
 input wire [7:0] transfer_len_in, // number of 32-bit words (1..255)
 output reg busy, done, error,
 output reg [31:0] m_axi_awaddr, output reg [3:0] m_axi_awlen,
 output reg [2:0] m_axi_awsize, output reg [1:0] m_axi_awburst,
 output reg m_axi_awvalid, input wire m_axi_awready,
 output reg [31:0] m_axi_wdata, output reg [3:0] m_axi_wstrb,
 output reg m_axi_wlast, output reg m_axi_wvalid, input wire m_axi_wready,
 input wire [1:0] m_axi_bresp, input wire m_axi_bvalid, output reg m_axi_bready,
 output reg [31:0] m_axi_araddr, output reg [3:0] m_axi_arlen,
 output reg [2:0] m_axi_arsize, output reg [1:0] m_axi_arburst,
 output reg m_axi_arvalid, input wire m_axi_arready,
 input wire [31:0] m_axi_rdata, input wire [1:0] m_axi_rresp,
 input wire m_axi_rlast, input wire m_axi_rvalid, output reg m_axi_rready
);
 localparam [2:0] IDLE=0, READ_ADDR=1, READ_DATA=2, WRITE_REQ=3, WRITE_RESP=4;
 reg [2:0] state;
 reg [31:0] src_addr, dest_addr;
 reg [7:0] remaining;
 reg aw_done, w_done;
 wire aw_fire=m_axi_awvalid && m_axi_awready;
 wire w_fire=m_axi_wvalid && m_axi_wready;

 always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
   state<=IDLE; busy<=0; done<=0; error<=0;
   src_addr<=0; dest_addr<=0; remaining<=0;
   aw_done<=0; w_done<=0;
   m_axi_awaddr<=0; m_axi_awlen<=0; m_axi_awsize<=3'd2; m_axi_awburst<=2'b01; m_axi_awvalid<=0;
   m_axi_wdata<=0; m_axi_wstrb<=4'hF; m_axi_wlast<=0; m_axi_wvalid<=0; m_axi_bready<=0;
   m_axi_araddr<=0; m_axi_arlen<=0; m_axi_arsize<=3'd2; m_axi_arburst<=2'b01; m_axi_arvalid<=0; m_axi_rready<=0;
  end else begin
   done<=0;
   case(state)
    IDLE: begin
     busy<=0; m_axi_arvalid<=0; m_axi_rready<=0;
     m_axi_awvalid<=0; m_axi_wvalid<=0; m_axi_wlast<=0; m_axi_bready<=0;
     if(start) begin
      error<=0;
      if(transfer_len_in==0 || src_addr_in[1:0]!=0 || dest_addr_in[1:0]!=0) begin
       error<=1;
      end else begin
       busy<=1; src_addr<=src_addr_in; dest_addr<=dest_addr_in;
       remaining<=transfer_len_in; state<=READ_ADDR;
      end
     end
    end
    READ_ADDR: begin
     m_axi_araddr<=src_addr; m_axi_arlen<=0; m_axi_arsize<=3'd2; m_axi_arburst<=2'b01;
     m_axi_arvalid<=1;
     if(m_axi_arvalid && m_axi_arready) begin
      m_axi_arvalid<=0; m_axi_rready<=1; state<=READ_DATA;
     end
    end
    READ_DATA: begin
     m_axi_rready<=1;
     if(m_axi_rvalid && m_axi_rready) begin
      m_axi_rready<=0;
      if(m_axi_rresp!=2'b00 || !m_axi_rlast) begin
       error<=1; busy<=0; state<=IDLE;
      end else begin
       m_axi_awaddr<=dest_addr; m_axi_awlen<=0; m_axi_awsize<=3'd2; m_axi_awburst<=2'b01;
       m_axi_wdata<=m_axi_rdata; m_axi_wstrb<=4'hF; m_axi_wlast<=1;
       aw_done<=0; w_done<=0; state<=WRITE_REQ;
      end
     end
    end
    WRITE_REQ: begin
     if(!aw_done) m_axi_awvalid<=1;
     if(!w_done) m_axi_wvalid<=1;
     if(aw_fire) begin m_axi_awvalid<=0; aw_done<=1; end
     if(w_fire) begin m_axi_wvalid<=0; m_axi_wlast<=0; w_done<=1; end
     if((aw_done || aw_fire) && (w_done || w_fire)) begin
      m_axi_bready<=1; state<=WRITE_RESP;
     end
    end
    WRITE_RESP: begin
     m_axi_bready<=1;
     if(m_axi_bvalid && m_axi_bready) begin
      m_axi_bready<=0;
      if(m_axi_bresp!=2'b00) begin error<=1; busy<=0; state<=IDLE; end
      else if(remaining==1) begin
       remaining<=0; busy<=0; done<=1; state<=IDLE;
      end else begin
       remaining<=remaining-1'b1; src_addr<=src_addr+4; dest_addr<=dest_addr+4;
       state<=READ_ADDR;
      end
     end
    end
    default: begin state<=IDLE; busy<=0; error<=1; end
   endcase
  end
 end
endmodule
