`timescale 1ns/1ps
import nibble_cpu_tb_pkg::*;

class Scoreboard;

  mailbox #(Transaction) exp_mbx;
  mailbox #(Transaction) obs_mbx;

  int no_transactions;
  int error_cnt;

  function new(mailbox #(Transaction) exp_mbx,
               mailbox #(Transaction) obs_mbx);
    this.exp_mbx = exp_mbx;
    this.obs_mbx = obs_mbx;
    no_transactions = 0;
    error_cnt = 0;
  endfunction

  function logic [31:0] predict(Transaction stim);
    case (stim.op)
      opcode_add: return (stim.operand1 + stim.operand2);
      opcode_sub: return (stim.operand1 - stim.operand2);
      opcode_mul: return (stim.operand1 * stim.operand2);
      opcode_div: return (stim.operand1 / stim.operand2);
      opcode_and: return (stim.operand1 & stim.operand2);
      opcode_or : return (stim.operand1 | stim.operand2);
      opcode_xor: return (stim.operand1 ^ stim.operand2);
      opcode_inv: return (~stim.operand1);
      default   : return 32'h0;
    endcase
  endfunction

  task main();
    Transaction exp, obs;
    logic [31:0] exp_val;

    forever begin
      exp_mbx.get(exp);
      obs_mbx.get(obs);

      exp_val = predict(exp);

      if (exp_val !== obs.actual_result) begin
        $display("[SCB][ERROR] exp=0x%08h obs=0x%08h op=%0d addr=%0d",
                 exp_val, obs.actual_result, exp.op, exp.address);
        error_cnt++;
      end else begin
        $display("[SCB][PASS ] exp=0x%08h obs=0x%08h",
                 exp_val, obs.actual_result);
      end

      no_transactions++;
    end
  endtask
endclass
