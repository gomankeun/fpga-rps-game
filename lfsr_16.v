`timescale 1ns / 1ps

module lfsr_16 (
    input  wire clk,
    input  wire rst,
    output wire [1:0] rand_out // 00: 가위, 01: 바위, 10: 보
);
    reg [15:0] lfsr_reg;
    wire feedback;

    assign feedback = lfsr_reg[15] ^ lfsr_reg[13] ^ lfsr_reg[12] ^ lfsr_reg[10];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            lfsr_reg <= 16'hACE1;
        end else begin
            lfsr_reg <= {lfsr_reg[14:0], feedback};
        end
    end

    assign rand_out = (lfsr_reg[1:0] == 2'b11) ? 2'b00 : lfsr_reg[1:0];
endmodule