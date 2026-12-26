// Bounded model of a legal APB requester and independent register scoreboard.
module apb_formal(input wire pclk);
  (* anyseq *) logic presetn,psel,penable,pwrite;
  (* anyseq *) logic [7:0] paddr;
  (* anyseq *) logic [31:0] pwdata;
  (* anyseq *) logic [3:0] pstrb;
  wire pready,pslverr;
  wire [31:0] prdata;
  apb_regs #(.WAIT_CYCLES(2)) dut(.*);
  logic started=0;
  logic phase;
  logic [1:0] delay_count;
  logic [7:0] address;
  logic [31:0] data;
  logic [3:0] strobe;
  logic wr;
  logic [31:0] model[0:3];
  wire mapped = address < 16 && address[1:0]==0;
  wire id = address == 16;
  wire bad = !(mapped || (id && !wr));

  always @(posedge pclk) begin
    started<=1;
    if(!started) assume(!presetn);
    else assume(presetn);
    if(!presetn) begin
      assume(!psel && !penable);
      phase<=0;delay_count<=0;address<=0;data<=0;strobe<=0;wr<=0;
      for(integer i=0;i<4;i=i+1)model[i]<=0;
    end else begin
      if(phase) begin
        assume(psel && penable);
        assume(paddr==address && pwdata==data && pstrb==strobe && pwrite==wr);
        assert(pready == (delay_count==0));
        assert(pslverr == ((delay_count==0) && bad));
        if(delay_count!=0) delay_count<=delay_count-1;
        else begin
          if(!wr && mapped)assert(prdata==model[address[3:2]]);
          if(!wr && id)assert(prdata==32'h41504234);
          if(wr && mapped)
            for(integer b=0;b<4;b=b+1)
              if(strobe[b])model[address[3:2]][8*b+:8]<=data[8*b+:8];
          phase<=0;
        end
      end else begin
        assume(!penable);
        assert(!pready && !pslverr);
        if(psel)begin
          if(!pwrite)assume(pstrb==0);
          phase<=1; delay_count<=2;
          address<=paddr; data<=pwdata; strobe<=pstrb; wr<=pwrite;
        end
      end
    end
  end
endmodule
