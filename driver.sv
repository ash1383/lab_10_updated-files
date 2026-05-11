`timescale 1ns/1ps
import nibble_cpu_tb_pkg::*;

class Driver;

  virtual prog_if vif;
  mailbox #(Transaction) drv_mbx;

  function new(virtual prog_if vif, mailbox #(Transaction) drv_mbx);
    this.vif = vif;
    this.drv_mbx = drv_mbx;
  endfunction

  task reset();
    $display("[ Driver ] ----- Reset Started -----");
    vif.apply_reset();
    $display("[ Driver ] ----- Reset Ended -----");
  endtask

  task main();
    Transaction tr;
    forever begin
      drv_mbx.get(tr);
      drive_transaction(tr);
      tr.display("[ Driver ]");
    end
  endtask

  local task drive_transaction(Transaction tr);
    logic [7:0]  cmd;
    logic [11:0] res_addr;

    // write operands
    vif.send_frame_fields(tr.address,     8'h02, tr.operand1);
    vif.send_frame_fields(tr.address + 1, 8'h02, tr.operand2);

    case (tr.op)
      opcode_add: cmd = 8'h10;
      opcode_sub: cmd = 8'h11;
      opcode_mul: cmd = 8'h12;
      opcode_div: cmd = 8'h13;
      opcode_inv: cmd = 8'h14;
      opcode_and: cmd = 8'h15;
      opcode_or : cmd = 8'h16;
      opcode_xor: cmd = 8'h17;
      default   : cmd = 8'h10;
    endcase

    // execute
    vif.send_frame_fields(tr.address, cmd, 32'h0);

    // readback address rule
    if (tr.op == opcode_inv) res_addr = tr.address;
    else                     res_addr = tr.address + 2;

    // for non-INV operations, request READ
    if (tr.op != opcode_inv) begin
      vif.send_frame_fields(res_addr, 8'h03, 32'h0);
    end

    $display("Driver sent transaction OP %0h at %0t", tr.op, $time);
    repeat (10) @vif.cb;
  endtask

endclass
