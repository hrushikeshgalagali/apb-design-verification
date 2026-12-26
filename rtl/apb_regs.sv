module apb_regs #(
    parameter integer WAIT_CYCLES = 2
)(
    input logic pclk, presetn, psel, penable, pwrite,
    input logic [7:0] paddr,
    input logic [31:0] pwdata,
    input logic [3:0] pstrb,
    output logic pready, pslverr,
    output logic [31:0] prdata
);
    localparam integer CW = (WAIT_CYCLES < 1) ? 1 : $clog2(WAIT_CYCLES+1);
    logic [31:0] regs [0:3];
    logic [7:0] addr_q;
    logic [31:0] data_q;
    logic [3:0] strb_q;
    logic write_q, active;
    logic [CW-1:0] remaining;
    wire rw_addr = (addr_q[1:0] == 0) && (addr_q < 8'h10);
    wire id_addr = addr_q == 8'h10;
    wire bad_access = !(rw_addr || (id_addr && !write_q));
    assign pready = presetn && psel && penable && active && (remaining == 0);
    assign pslverr = pready && bad_access;
    always_comb begin
      prdata = 0;
      if (active && !write_q) begin
        if (rw_addr) prdata = regs[addr_q[3:2]];
        else if (id_addr) prdata = 32'h41504234;
      end
    end
    always_ff @(posedge pclk or negedge presetn) begin
      if (!presetn) begin
        for (integer i=0; i<4; i=i+1) regs[i] <= 32'b0;
        addr_q<=0; data_q<=0; strb_q<=0; write_q<=0; active<=0; remaining<=0;
      end else if (psel && !penable) begin
        addr_q<=paddr; data_q<=pwdata; strb_q<=pstrb; write_q<=pwrite;
        active<=1; remaining<=CW'(WAIT_CYCLES);
      end else if (psel && penable && active) begin
        if (remaining!=0) remaining<=remaining-1'b1;
        else begin
          if (write_q && rw_addr)
            for (integer b=0; b<4; b=b+1)
              if (strb_q[b]) regs[addr_q[3:2]][b*8 +: 8] <= data_q[b*8 +: 8];
          active<=0;
        end
      end else if (!psel) active<=0;
    end
endmodule
