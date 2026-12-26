`timescale 1ns/1ps
module tb_uvm;
  import uvm_pkg::*;
  import apb_pkg::*;
  logic pclk=0;
  always #5 pclk=~pclk;
  apb_if bus(pclk);
  apb_regs #(.WAIT_CYCLES(2)) dut(.pclk(pclk),.presetn(bus.presetn),.psel(bus.psel),.penable(bus.penable),
  .pwrite(bus.pwrite),.paddr(bus.paddr),.pwdata(bus.pwdata),.pstrb(bus.pstrb),
  .pready(bus.pready),.pslverr(bus.pslverr),.prdata(bus.prdata));
  initial begin
    bus.presetn=0;#22;bus.presetn=1;
  end
  initial begin
    uvm_config_db#(virtual apb_if)::set(null,"uvm_test_top.*","vif",bus);
    // Let the initial interface and DUT signals settle before UVM starts.\n    #1;\n    run_test("apb_test");
  end
  initial #100000 $fatal(1,"UVM test timeout");
endmodule
