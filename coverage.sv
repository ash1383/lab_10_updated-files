class Coverage;

    // Covergroup for opcodes
    covergroup cg_ops;
        cp_opcode: coverpoint t.op {
            bins fill0 = {opcode_fill0};
            bins fill1 = {opcode_fill1};
            bins add = {opcode_add};
            bins sub = {opcode_sub};
            bins mul = {opcode_mul};
            bins div = {opcode_div};
            bins inv = {opcode_inv};
            bins and_op = {opcode_and};
            bins or_op = {opcode_or};
            bins xor_op = {opcode_xor};
            bins cmd_write = {CMD_WRITE};
            bins cmd_read = {CMD_READ};
            bins write_inc = {CMD_WRITE_INC};
            bins read_seq = {CMD_READ_SEQ};
            bins inc_acc = {CMD_INC_ACC};
        }
    endgroup

    // Covergroup for operand1
    covergroup cg_operand1;
        cp_op1: coverpoint t.operand1 {
            bins zero = {32'h00000000};
            bins one = {32'h00000001};
            bins range_2_to_10 = {[32'h00000002:32'h0000000A]};
            bins range_100_1k = {[32'h00000064:32'h000003E8]};
            bins range_10k_2m = {[32'h00002710:32'h001F4000]};
            bins max_minus_2 = {32'hFFFFFFFD};
            bins max_minus_1 = {32'hFFFFFFFE};
            bins max_val = {32'hFFFFFFFF};
        }
    endgroup

    // Covergroup for operand2
    covergroup cg_operand2;
        cp_op2: coverpoint t.operand2 {
            bins zero = {32'h00000000};
            bins one = {32'h00000001};
            bins range_2_to_10 = {[32'h00000002:32'h0000000A]};
            bins range_100_1k = {[32'h00000064:32'h000003E8]};
            bins range_10k_2m = {[32'h00002710:32'h001F4000]};
            bins max_minus_2 = {32'hFFFFFFFD};
            bins max_minus_1 = {32'hFFFFFFFE};
            bins max_val = {32'hFFFFFFFF};
        }
    endgroup

    // Covergroup for address
    covergroup cg_address;
        cp_addr: coverpoint t.address {
            bins zero = {12'h000};
            bins low_range = {[12'h001:12'h0FF]};
            bins mid_range = {[12'h100:12'h7FF]};
            bins high_range = {[12'h800:12'hEFF]};
            bins max_minus_3 = {12'hFFC};
            bins max_minus_2 = {12'hFFD};
            bins max_minus_1 = {12'hFFE};
            bins max_val = {12'hFFF};
        }
    endgroup

    // Covergroup for data patterns
    covergroup cg_data;
        cp_write_data: coverpoint t.operand1 {
            bins all_zeros = {32'h00000000};
            bins all_ones = {32'hFFFFFFFF};
            bins all_as = {32'hAAAAAAAA};
            bins pattern_f0f0 = {32'hF0F0F0F0};
            bins pattern_0f0f = {32'h0F0F0F0F};
            bins pattern_ff00 = {32'hFF00FF00};
            bins pattern_00ff = {32'h00FF00FF};
        }
    endgroup

    // Covergroup for error cases - FIXED for achievable conditions
    covergroup cg_errors;
        cp_div_by_zero: coverpoint (t.op == opcode_div && t.operand2 == 0) {
            bins div_zero_yes = {1'b1};
            bins div_zero_no = {1'b0};
        }
        cp_addr_at_max: coverpoint (t.address == 12'hFFF) {
            bins addr_max_yes = {1'b1};
            bins addr_max_no = {1'b0};
        }
    endgroup

    // Covergroup for overflow detection
    covergroup cg_overflow;
        cp_add_overflow: coverpoint (t.op == opcode_add) {
            bins add_op = {1'b1};
            bins other = {1'b0};
        }
        cp_add_result: coverpoint (t.op == opcode_add && (t.operand1[31] && t.operand2[31])) {
            bins overflow_yes = {1'b1};
            bins overflow_no = {1'b0};
        }
        cp_sub_underflow: coverpoint (t.op == opcode_sub && t.operand1 < t.operand2) {
            bins sub_underflow_yes = {1'b1};
            bins sub_underflow_no = {1'b0};
        }
        cp_mul_overflow: coverpoint (t.op == opcode_mul) {
            bins mul_overflow_yes = {1'b1};
            bins mul_overflow_no = {1'b0};
        }
    endgroup

    // Cross coverage: opcode x operand1
    covergroup cg_cross_op_operand1;
        cp_op: coverpoint t.op {
            bins arithmetic = {opcode_add, opcode_sub, opcode_mul, opcode_div};
            bins logical = {opcode_and, opcode_or, opcode_xor, opcode_inv};
            bins memory = {CMD_WRITE, CMD_READ, CMD_WRITE_INC, CMD_READ_SEQ, CMD_INC_ACC};
            bins fill = {opcode_fill0, opcode_fill1};
        }
        cp_op1: coverpoint t.operand1 {
            bins zero = {32'h00000000};
            bins small_rng = {[32'h00000002:32'h0000000A]};
            bins medium_rng = {[32'h00000064:32'h000003E8]};
            bins large_rng = {[32'h00002710:32'h001F4000]};
            bins max = {32'hFFFFFFFF};
        }
        cross cp_op, cp_op1 {
            ignore_bins ignore_bad = binsof(cp_op) intersect {opcode_fill0, opcode_fill1} && binsof(cp_op1) intersect {[32'h00000002:32'h0000000A]};
        }
    endgroup

    // Cross coverage: opcode x operand2
    covergroup cg_cross_op_operand2;
        cp_op: coverpoint t.op {
            bins arithmetic = {opcode_add, opcode_sub, opcode_mul, opcode_div};
            bins logical = {opcode_and, opcode_or, opcode_xor, opcode_inv};
            bins memory = {CMD_WRITE, CMD_READ, CMD_WRITE_INC, CMD_READ_SEQ, CMD_INC_ACC};
            bins fill = {opcode_fill0, opcode_fill1};
        }
        cp_op2: coverpoint t.operand2 {
            bins zero = {32'h00000000};
            bins small_rng = {[32'h00000002:32'h0000000A]};
            bins medium_rng = {[32'h00000064:32'h000003E8]};
            bins large_rng = {[32'h00002710:32'h001F4000]};
            bins max = {32'hFFFFFFFF};
        }
        cross cp_op, cp_op2 {
            ignore_bins ignore_bad = binsof(cp_op) intersect {opcode_fill0, opcode_fill1} && binsof(cp_op2) intersect {[32'h00000002:32'h0000000A]};
        }
    endgroup

    // Cross coverage: opcode x address
    covergroup cg_cross_op_address;
        cp_op: coverpoint t.op {
            bins arithmetic = {opcode_add, opcode_sub, opcode_mul, opcode_div};
            bins logical = {opcode_and, opcode_or, opcode_xor, opcode_inv};
            bins memory = {CMD_WRITE, CMD_READ, CMD_WRITE_INC, CMD_READ_SEQ, CMD_INC_ACC};
            bins fill = {opcode_fill0, opcode_fill1};
        }
        cp_addr: coverpoint t.address {
            bins zero = {12'h000};
            bins low_addr = {[12'h001:12'h0FF]};
            bins mid_addr = {[12'h100:12'h7FF]};
            bins high_addr = {[12'h800:12'hFFF]};
        }
        cross cp_op, cp_addr;
    endgroup

    Transaction t;

    function new();
        cg_ops = new();
        cg_operand1 = new();
        cg_operand2 = new();
        cg_address = new();
        cg_data = new();
        cg_errors = new();
        cg_overflow = new();
        cg_cross_op_operand1 = new();
        cg_cross_op_operand2 = new();
        cg_cross_op_address = new();
    endfunction

    function void sample(Transaction trans);
        t = trans;
        cg_ops.sample();
        cg_operand1.sample();
        cg_operand2.sample();
        cg_address.sample();
        cg_data.sample();
        cg_errors.sample();
        cg_overflow.sample();
        cg_cross_op_operand1.sample();
        cg_cross_op_operand2.sample();
        cg_cross_op_address.sample();
    endfunction

    function void print_coverage();
        $display("\n========================================");
        $display("      FUNCTIONAL COVERAGE REPORT");
        $display("========================================");
        $display("Coverage for cg_ops: %.2f %%", cg_ops.get_coverage());
        $display("Coverage for cg_operand1: %.2f %%", cg_operand1.get_coverage());
        $display("Coverage for cg_operand2: %.2f %%", cg_operand2.get_coverage());
        $display("Coverage for cg_address: %.2f %%", cg_address.get_coverage());
        $display("Coverage for cg_data: %.2f %%", cg_data.get_coverage());
        $display("Coverage for cg_errors: %.2f %%", cg_errors.get_coverage());
        $display("Coverage for cg_overflow: %.2f %%", cg_overflow.get_coverage());
        $display("Coverage for cg_cross_op_operand1: %.2f %%", cg_cross_op_operand1.get_coverage());
        $display("Coverage for cg_cross_op_operand2: %.2f %%", cg_cross_op_operand2.get_coverage());
        $display("Coverage for cg_cross_op_address: %.2f %%", cg_cross_op_address.get_coverage());
        $display("================================================\n");
    endfunction

endclass
