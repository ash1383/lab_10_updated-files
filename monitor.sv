`timescale 1ns/1ps
import nibble_cpu_tb_pkg::*;

class Monitor;

  virtual prog_if vif;
  mailbox #(Transaction) mon2scb;
  mailbox #(Transaction) mon2cov;

  function new(virtual prog_if vif,
               mailbox #(Transaction) mon2scb,
               mailbox #(Transaction) mon2cov = null);
    this.vif = vif;
    this.mon2scb = mon2scb;
    this.mon2cov = mon2cov;
  endfunction

  task main();
    logic [31:0] result;
    int nibble_count;
    Transaction obs;

    forever begin
      @(posedge vif.prog_out_valid);
      result = 0;
      nibble_count = 0;

      while (nibble_count < 8) begin
        result = {vif.prog_nibble_out, result[31:4]};
        nibble_count++;
        @(posedge vif.clk);
      end

      obs = new();
      obs.actual_result = result;

      mon2scb.put(obs);

      if (mon2cov != null)
        mon2cov.put(obs);

      $display("[ Monitor ] %0t, Captured result: 0x%h", $time, result);
    end
  endtask

endclass
