`timescale 1ns/1ps

module memory_model (
    input              clk,
    input              mem_en,
    input              mem_we,
    input      [11:0]  mem_addr,
    input      [31:0]  mem_wdata,
    output reg [31:0]  mem_rdata
);

    reg [31:0] mem [0:4095];

    integer i;

    initial begin
        for (i = 0; i < 4096; i = i + 1)
            mem[i] = 32'd0;
    end

    always @(posedge clk) begin
        if (mem_en) begin
            if (mem_we) begin
                mem[mem_addr] <= mem_wdata;
            end
            mem_rdata <= mem[mem_addr];
        end
    end

endmodule

