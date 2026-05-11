`timescale 1ns/1ps
import nibble_cpu_tb_pkg::*;

class Generator;

  mailbox #(Transaction) drv_mbx;
  mailbox #(Transaction) scb_mbx;

  int repeat_count;
  Transaction trans, tr;
  event ended;

  function new(mailbox #(Transaction) drv_mbx,
               mailbox #(Transaction) scb_mbx);
    this.drv_mbx = drv_mbx;
    this.scb_mbx = scb_mbx;
    trans = new();
  endfunction

  task main();
    $display("[Generator] repeat_count = %0d", repeat_count);
    repeat (repeat_count) begin
      if (!trans.randomize()) $fatal(1, "[Generator] randomization failed");
      tr = trans.do_copy();
      drv_mbx.put(tr);
      scb_mbx.put(tr);
    end
    -> ended;
  endtask

endclass
