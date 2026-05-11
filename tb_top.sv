`timescale 1ns/1ps
import nibble_cpu_tb_pkg::*;

module tb_top;

  bit clk;
  always #5 clk = ~clk;

  prog_if   vif(clk);
  mem_if mif(clk);

  cpu_top dut (
    .clk (clk),
    .pif (vif),
    .mif (mif)
  );

memory_model mem (
  .clk       (clk),
  .mem_en    (mif.mem_cen),
  .mem_we    (mif.mem_wen),
  .mem_addr  (mif.mem_addr),
  .mem_wdata (mif.mem_wdata),
  .mem_rdata (mif.mem_rdata)
);

  initial clk = 0;

  initial begin
    test_random test;
    test = new(vif);
    test.run();
  end

endmodule
