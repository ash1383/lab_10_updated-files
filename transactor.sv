`timescale 1ns/1ps
import nibble_cpu_tb_pkg::*;

class Transaction;

  rand logic [11:0] address;
  rand opcode_t     op;
  rand logic [31:0] operand1;
  rand logic [31:0] operand2;

  // observed result from monitor
  logic [31:0] actual_result;

  // Lab 10 constraints
  constraint valid_address { address inside {[12'd0:12'd4090]}; }

  constraint div_nonzero {
    if (op == opcode_div) operand2 != 0;
  }

  constraint inv_operand2 {
    if (op == opcode_inv) operand2 == 0;
  }

  constraint operand_range {
    operand1 inside {[0:100]};
    operand2 inside {[0:100]};
  }

  constraint op_weight {
    op dist {
      opcode_add := 3,
      opcode_sub := 3,
      opcode_mul := 2,
      opcode_div := 2,
      opcode_and := 1,
      opcode_or  := 1,
      opcode_xor := 1,
      opcode_inv := 1
    };
  }

  function new(
    input logic [11:0] addr = 0,
    input opcode_t     opcode = opcode_add,
    input logic [31:0] op1 = 0,
    input logic [31:0] op2 = 0
  );
    address       = addr;
    op            = opcode;
    operand1      = op1;
    operand2      = op2;
    actual_result = '0;
  endfunction

  function Transaction do_copy();
    Transaction cpy = new();
    cpy.address       = this.address;
    cpy.op            = this.op;
    cpy.operand1      = this.operand1;
    cpy.operand2      = this.operand2;
    cpy.actual_result = this.actual_result;
    return cpy;
  endfunction

  function void display(string prefix = "");
    $display("%s addr=%0d op=%0d op1=%0d op2=%0d actual=%0h",
             prefix, address, op, operand1, operand2, actual_result);
  endfunction

endclass
