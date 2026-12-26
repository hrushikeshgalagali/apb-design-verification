`timescale 1ns/1ps
interface apb_if(input logic pclk);
  logic presetn, psel, penable, pwrite;
  logic [7:0] paddr;
  logic [31:0] pwdata,prdata;
  logic [3:0] pstrb;
  logic pready,pslverr;
endinterface
