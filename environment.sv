`timescale 1ns/1ps
import nibble_cpu_tb_pkg::*;

class Environment;

  virtual prog_if vif;

  Generator  gen;
  Driver     drv;
  Monitor    mon;
  Scoreboard scb;
  Coverage   cov;

  mailbox #(Transaction) gen2drv;
  mailbox #(Transaction) gen2scb;
  mailbox #(Transaction) mon2scb;
  mailbox #(Transaction) mon2cov;

  function new(virtual prog_if vif);
    this.vif = vif;

    gen2drv = new();
    gen2scb = new();
    mon2scb = new();
    mon2cov = new();

    gen = new(gen2drv, gen2scb);
    drv = new(vif, gen2drv);
    mon = new(vif, mon2scb, mon2cov);
    scb = new(gen2scb, mon2scb);
    cov = new();
  endfunction

  task pre_test();
    drv.reset();
  endtask

  task test();
    fork
      gen.main();
      drv.main();
      mon.main();
      scb.main();
      begin
        Transaction t;
        forever begin
          mon2cov.get(t);
          cov.sample(t);
        end
      end
    join_any
  endtask

  task post_test();
    wait(gen.ended.triggered);
    wait(gen.repeat_count == scb.no_transactions);
    $display("------------------------------------------------");
    if (scb.error_cnt == 0)
      $display("TEST PASSED after %0d transactions", scb.no_transactions);
    else
      $display("TEST FAILED with %0d errors out of %0d transactions",
               scb.error_cnt, scb.no_transactions);
    $display("------------------------------------------------");
    cov.print_coverage();
  endtask

  task run();
    pre_test();
    test();
    post_test();
    $finish;
  endtask

endclass
