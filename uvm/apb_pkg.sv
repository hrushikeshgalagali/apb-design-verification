`timescale 1ns/1ps
package apb_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class apb_item extends uvm_sequence_item;
    `uvm_object_utils(apb_item)
    rand bit wr;
    rand bit [7:0] addr;
    rand bit [31:0] data;
    rand bit [3:0] strobe;
    bit [31:0] observed;
    bit error;
    int unsigned wait_count;
    constraint addresses {addr inside {[0:31]};}
    constraint strobes {if(!wr) strobe==0;}
    function new(string name="apb_item");super.new(name);endfunction
  endclass

  class apb_sequence extends uvm_sequence #(apb_item);
    `uvm_object_utils(apb_sequence)
    function new(string name="apb_sequence");super.new(name);endfunction
    task send_direct(bit wr, bit[7:0] addr, bit[31:0] data, bit[3:0] strobe);
      apb_item item=apb_item::type_id::create("direct");
      start_item(item);
      item.wr=wr;item.addr=addr;item.data=data;item.strobe=strobe;
      finish_item(item);
    endtask
    task body();
      for(int i=0;i<4;i++) begin
        send_direct(1,8'(i*4),32'h10203040+i,4'hf);
        send_direct(1,8'(i*4),32'hffeeaabb,4'h5);
        send_direct(0,8'(i*4),0,0);
      end
      send_direct(0,8'h10,0,0);
      send_direct(1,8'h10,0,4'hf);
      send_direct(0,8'h01,0,0);
      for(int i=0;i<300;i++)begin
        apb_item item=apb_item::type_id::create("random_item");
        start_item(item);
        if(item.randomize()==0)`uvm_fatal("RAND","constraint solver failed")
        finish_item(item);
      end
      for(int i=0;i<4;i++)send_direct(0,8'(i*4),0,0);
    endtask
  endclass

  class apb_driver extends uvm_driver #(apb_item);
    `uvm_component_utils(apb_driver)
    virtual apb_if vif;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if(!uvm_config_db#(virtual apb_if)::get(this,"","vif",vif))
        `uvm_fatal("NOVIF","driver has no interface")
    endfunction
    task run_phase(uvm_phase phase);
      vif.psel=0;vif.penable=0;vif.paddr=0;vif.pwrite=0;vif.pwdata=0;vif.pstrb=0;
      wait(vif.presetn===1'b1);
      forever begin
        apb_item item;
        int unsigned cycles;
        seq_item_port.get_next_item(item);
        @(negedge vif.pclk);
        vif.psel=1;vif.penable=0;vif.pwrite=item.wr;
        vif.paddr=item.addr;vif.pwdata=item.data;vif.pstrb=item.strobe;
        @(negedge vif.pclk);vif.penable=1;
        cycles=0;
        @(posedge vif.pclk);
        while(!vif.pready)begin
          if(++cycles>20)`uvm_fatal("TIMEOUT","APB did not complete")
          @(posedge vif.pclk);
        end
        @(negedge vif.pclk);vif.psel=0;vif.penable=0;
        seq_item_port.item_done();
      end
    endtask
  endclass

  class apb_monitor extends uvm_monitor;
    `uvm_component_utils(apb_monitor)
    virtual apb_if vif;
    uvm_analysis_port #(apb_item) results;
    function new(string name,uvm_component parent);super.new(name,parent);results=new("results",this);endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if(!uvm_config_db#(virtual apb_if)::get(this,"","vif",vif))
        `uvm_fatal("NOVIF","monitor has no interface")
    endfunction
    task run_phase(uvm_phase phase);
      apb_item item;
      forever begin
        @(posedge vif.pclk);
        if(!vif.presetn)item=null;
        else if(vif.psel&&!vif.penable)begin
          if(item!=null)`uvm_fatal("PROTO","setup during incomplete transfer")
          item=apb_item::type_id::create("observed_item");
          item.wr=vif.pwrite;item.addr=vif.paddr;item.data=vif.pwdata;
          item.strobe=vif.pstrb;item.wait_count=0;
        end else if(vif.psel&&vif.penable)begin
          if(item==null)`uvm_fatal("PROTO","access without setup")
          if({vif.pwrite,vif.paddr,vif.pwdata,vif.pstrb}!=={item.wr,item.addr,item.data,item.strobe})
            `uvm_fatal("PROTO","request changed during access")
          if(vif.pready)begin
            item.observed=vif.prdata;item.error=vif.pslverr;
            results.write(item);item=null;
          end else begin
            if(vif.pslverr)`uvm_fatal("PROTO","early error")
            item.wait_count++;
          end
        end
      end
    endtask
  endclass

  class apb_agent extends uvm_agent;
    `uvm_component_utils(apb_agent)
    apb_driver driver;
    apb_monitor monitor;
    uvm_sequencer #(apb_item) sequencer;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      driver=apb_driver::type_id::create("driver",this);
      monitor=apb_monitor::type_id::create("monitor",this);
      sequencer=new("sequencer",this);
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
  endclass

  class apb_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(apb_scoreboard)
    uvm_analysis_imp #(apb_item,apb_scoreboard) actual;
    bit [31:0] model[4];
    int unsigned count,reads,writes,errors,partial_writes;
    function new(string name,uvm_component parent);super.new(name,parent);actual=new("actual",this);endfunction
    function void write(apb_item t);
      bit mapped=(t.addr<16 && t.addr[1:0]==0);
      bit id=(t.addr==16 && !t.wr);
      bit expected_error=!(mapped||id);
      if(t.wait_count!=2)`uvm_fatal("WAIT","wrong wait count")
      if(t.error!==expected_error)`uvm_fatal("ERROR","error mismatch")
      if(expected_error)errors++;
      else if(t.wr)begin
        writes++;
        if(t.strobe!=4'hf)partial_writes++;
        for(int i=0;i<4;i++)if(t.strobe[i])
          model[t.addr[3:2]][i*8+:8]=t.data[i*8+:8];
      end else begin
        reads++;
        if(t.observed!==(id?32'h41504234:model[t.addr[3:2]]))
          `uvm_fatal("DATA","read mismatch")
      end
      count++;
    endfunction
    function void check_phase(uvm_phase phase);
      super.check_phase(phase);
      if(count!=319 || reads==0 || writes==0 || errors==0 || partial_writes==0)
        `uvm_fatal("COVER","expected count/stimulus classes missing")
    endfunction
    function void report_phase(uvm_phase phase);
      super.report_phase(phase);
      `uvm_info("RESULT",$sformatf("APB UVM PASS count=%0d reads=%0d writes=%0d errors=%0d partial=%0d",count,reads,writes,errors,partial_writes),UVM_LOW)
    endfunction
  endclass

  class apb_env extends uvm_env;
    `uvm_component_utils(apb_env)
    apb_agent agent;
    apb_scoreboard scoreboard;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agent=apb_agent::type_id::create("agent",this);
      scoreboard=apb_scoreboard::type_id::create("scoreboard",this);
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      agent.monitor.results.connect(scoreboard.actual);
    endfunction
  endclass

  class apb_test extends uvm_test;
    `uvm_component_utils(apb_test)
    apb_env env;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);env=apb_env::type_id::create("env",this);
    endfunction
    task run_phase(uvm_phase phase);
      apb_sequence seq=apb_sequence::type_id::create("seq");
      phase.raise_objection(this);seq.start(env.agent.sequencer);
      #20;phase.drop_objection(this);
    endtask
  endclass
endpackage
