`timescale 1ns/1ps
import nibble_cpu_tb_pkg::*;

class test_random;
  Environment env;

  function new(virtual prog_if vif);
    env = new(vif);
  endfunction

  task run();
    $display("Starting Random Test...");
    env.gen.repeat_count = 100;
    env.run();
  endtask
endclass
