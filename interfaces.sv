`timescale 1ns/1ps
import nibble_cpu_tb_pkg::*;

// ============================================================
// Programming Interface
// ============================================================
interface prog_if (input logic clk);

  logic        rst_n;
  logic [3:0]  prog_nibble_in;
  logic        prog_nibble_in_valid;
  logic [3:0]  prog_nibble_out;
  logic        prog_out_valid;
  logic        prog_done;

  // Clocking block for TB timing-safe drives/samples
  clocking cb @(posedge clk);
    output prog_nibble_in;
    output prog_nibble_in_valid;
    input  prog_nibble_out;
    input  prog_out_valid;
    input  prog_done;
  endclocking

  // Reset sequence
  task automatic apply_reset();
    rst_n = 0;
    cb.prog_nibble_in       <= 0;
    cb.prog_nibble_in_valid <= 0;
    repeat (5) @(cb);
    rst_n = 1;
    @(cb);
  endtask

  // Send one nibble
  task automatic send_nibble(input logic [3:0] nib);
    cb.prog_nibble_in <= nib;
    @(cb);
  endtask

  // Send one full frame
  task automatic send_frame(input cpu_frame_t fr);
    int i;
    logic [51:0] bits;
    logic [3:0] n[0:12];

    bits = {fr.addr, fr.cmd, fr.wdata};

    // addr: 12b -> 3 nibbles
    for (i = 0; i < 3; i++) n[i]   = bits[40 + i*4 +: 4];
    // cmd: 8b -> 2 nibbles
    for (i = 0; i < 2; i++) n[i+3] = bits[32 + i*4 +: 4];
    // data: 32b -> 8 nibbles
    for (i = 0; i < 8; i++) n[i+5] = bits[i*4 +: 4];

    cb.prog_nibble_in_valid <= 1;
    for (i = 0; i < 13; i++) send_nibble(n[i]);
    cb.prog_nibble_in_valid <= 0;

    wait (cb.prog_done);
  endtask

  // Convenience helper used by driver
  task automatic send_frame_fields(
    input logic [11:0] addr,
    input logic [7:0]  cmd,
    input logic [31:0] wdata
  );
    cpu_frame_t fr;
    fr.addr  = addr;
    fr.cmd   = cmd;
    fr.wdata = wdata;
    send_frame(fr);
  endtask

  // REQUIRED by cpu_top.sv: prog_if.DUT pif
  modport DUT (
    input  clk,
    input  rst_n,
    input  prog_nibble_in,
    input  prog_nibble_in_valid,
    output prog_nibble_out,
    output prog_out_valid,
    output prog_done
  );

  // TB-side access
  modport TB (
    clocking cb,
    output rst_n,
    import apply_reset,
    import send_nibble,
    import send_frame,
    import send_frame_fields
  );

endinterface


// ============================================================
// Memory Interface
// ============================================================
interface mem_if (input logic clk);

  logic        mem_cen;
  logic        mem_wen;
  logic [11:0] mem_addr;
  logic [31:0] mem_wdata;
  logic [31:0] mem_rdata;

  modport DUT (
    output mem_cen,
    output mem_wen,
    output mem_addr,
    output mem_wdata,
    input  mem_rdata
  );

  modport MEM (
    input  clk,
    input  mem_cen,
    input  mem_wen,
    input  mem_addr,
    input  mem_wdata,
    output mem_rdata
  );

endinterface
