`timescale 1ns/1ps

package nibble_cpu_tb_pkg;

  typedef enum logic [7:0] {
    opcode_fill0 = 8'h00,
    opcode_fill1 = 8'h01,
    opcode_add   = 8'h10,
    opcode_sub   = 8'h11,
    opcode_mul   = 8'h12,
    opcode_div   = 8'h13,
    opcode_inv   = 8'h14,
    opcode_and   = 8'h15,
    opcode_or    = 8'h16,
    opcode_xor   = 8'h17,
    CMD_WRITE    = 8'h02,
    CMD_READ     = 8'h03,
    CMD_WRITE_INC = 8'h04,
    CMD_READ_SEQ  = 8'h05,
    CMD_INC_ACC   = 8'h06
  } opcode_t;

  typedef struct packed {
    logic [11:0] addr;
    logic [7:0]  cmd;
    logic [31:0] wdata;
  } cpu_frame_t;

  typedef struct {
    logic [11:0] addr;
    opcode_t     opcode;
    logic [31:0] operand1;
    logic [31:0] operand2;
  } frame_t;

  // Include ALL TB classes here
  `include "transactor.sv"
  `include "generator.sv"
  `include "driver.sv"
  `include "monitor.sv"
  `include "scoreboard.sv"
  `include "coverage.sv"
  `include "environment.sv"

endpackage
