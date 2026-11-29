`timescale 1ns / 1ps

module debounce #(
    parameter COUNT_MAX = 2000000 // 100MHz ±‚¡ÿ 20ms
)(
    input  wire clk,
    input  wire rst,
    input  wire btn_in,
    output reg  btn_out
);
    reg [20:0] count;
    reg btn_sync_0, btn_sync_1;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            btn_sync_0 <= 1'b0;
            btn_sync_1 <= 1'b0;
        end else begin
            btn_sync_0 <= btn_in;
            btn_sync_1 <= btn_sync_0;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count   <= 21'd0;
            btn_out <= 1'b0;
        end else begin
            if (btn_sync_1 != btn_out) begin
                count <= count + 1'b1;
                if (count >= COUNT_MAX - 1) begin
                    btn_out <= btn_sync_1;
                    count   <= 21'd0;
                end
            end else begin
                count <= 21'd0;
            end
        end
    end
endmodule