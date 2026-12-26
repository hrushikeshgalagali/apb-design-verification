`timescale 1ns/1ps
module tb_apb #(parameter integer WAIT_CYCLES=2);
  logic pclk=0,presetn=0,psel=0,penable=0,pwrite=0;
  logic [7:0] paddr=0;
  logic [31:0] pwdata=0,prdata;
  logic [3:0] pstrb=0;
  logic pready,pslverr;
  logic [31:0] refmem[0:3];
  integer seed=42;
  logic [31:0] rng;
  integer transfers=0,reads=0,writes=0,errors=0,partial=0,waits=0,read_only=0;
  apb_regs #(.WAIT_CYCLES(WAIT_CYCLES)) dut(.*);
  always #5 pclk=~pclk;
  function automatic [31:0] advance(input [31:0] x);
    reg [31:0] a; begin a=x^(x<<13);a=a^(a>>17);advance=a^(a<<5);end
  endfunction
  task automatic access(input logic wr,input logic [7:0] addr,input logic [31:0] data,input logic [3:0] strobe);
    logic invalid;
    logic [31:0] expected;
    integer count;
    begin
      invalid = !((addr<16 && addr[1:0]==0) || (addr==16 && !wr));
      expected=0;
      if(addr<16&&addr[1:0]==0)expected=refmem[addr[3:2]];
      else if(addr==16)expected=32'h41504234;
      @(negedge pclk);psel=1;penable=0;pwrite=wr;paddr=addr;pwdata=data;pstrb=wr?strobe:0;
      @(posedge pclk);if(pready || pslverr)$fatal(1,"response during setup");
      @(negedge pclk);penable=1;
      count=0;
      @(posedge pclk);
      while(!pready) begin
        if(pslverr)$fatal(1,"error asserted before completion");
        count=count+1;
        if(count>20)$fatal(1,"timeout");
        @(posedge pclk);
      end
      if(count!=WAIT_CYCLES)$fatal(1,"wait count expected %0d got %0d",WAIT_CYCLES,count);
      if(pslverr!==invalid)$fatal(1,"error mismatch address=%h",addr);
      if(!wr&&!invalid&&prdata!==expected)$fatal(1,"read mismatch addr=%h expected=%h got=%h",addr,expected,prdata);
      if(invalid)errors=errors+1;
      else if(wr)begin
        writes=writes+1;
        if(strobe!=15)partial=partial+1;
        for(integer b=0;b<4;b=b+1)if(strobe[b])refmem[addr[3:2]][b*8+:8]=data[b*8+:8];
      end else begin reads=reads+1;if(addr==16)read_only=read_only+1;end
      transfers=transfers+1; waits=waits+count;
    end
  endtask
  // Immediate protocol checks for legal requester stimulus and output error qualification.
  logic prev_wait=0;
  logic [44:0] held;
  always @(posedge pclk) begin
    if(!presetn)prev_wait=0;
    else begin
      if(pslverr && !(psel && penable && pready))$fatal(1,"unqualified PSLVERR");
      if(penable && !psel)$fatal(1,"PENABLE without PSEL in this single-slave test");
      if(prev_wait && (!psel || !penable || held !== {paddr,pwrite,pwdata,pstrb}))$fatal(1,"request changed during wait");
      prev_wait=psel&&penable&&!pready; held={paddr,pwrite,pwdata,pstrb};
    end
  end
  initial begin
    if($value$plusargs("seed=%d",seed))begin end
    rng=seed|1;
    $dumpfile("apb.vcd");$dumpvars(0,tb_apb);
    for(integer i=0;i<4;i=i+1)refmem[i]=0;
    #22;presetn=1;
    for(integer i=0;i<4;i=i+1)access(0,8'(i*4),0,0);
    access(1,0,32'h11223344,15); access(1,0,32'haabbccdd,4'b0101); access(0,0,0,0);
    access(0,16,0,0);access(1,16,32'hffffffff,15);access(0,1,0,0);
    access(1,8'hf0,32'hffffffff,15);access(1,0,32'hffffffff,0);access(0,0,0,0);
    for(integer i=0;i<300;i=i+1)begin
      rng=advance(rng);access(rng[12],{3'b0,rng[4:0]},rng,rng[11:8]);
    end
    for(integer i=0;i<4;i=i+1)access(0,8'(i*4),0,0);
    @(negedge pclk);psel=0;penable=0;presetn=0;
    for(integer i=0;i<4;i=i+1)refmem[i]=0;
    repeat(2)@(negedge pclk);presetn=1;
    for(integer i=0;i<4;i=i+1)access(0,8'(i*4),0,0);
    @(negedge pclk);psel=0;penable=0;
    if(!reads||!writes||!errors||!partial||!read_only)$fatal(1,"missing coverage category");
    $display("APB PASS wait=%0d seed=%0d transfers=%0d reads=%0d writes=%0d errors=%0d partial=%0d wait_cycles=%0d",WAIT_CYCLES,seed,transfers,reads,writes,errors,partial,waits);
    $finish;
  end
  initial #100000 $fatal(1,"global timeout");
endmodule
