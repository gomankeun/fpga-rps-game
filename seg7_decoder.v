`timescale 1ns / 1ps

module seg7_decoder (
    input  wire clk,
    input  wire rst,
    input  wire [1:0] user_choice,
    input  wire [1:0] ai_choice,
    input  wire [3:0] win_streak,
    input  wire [1:0] state,
    output reg  [7:0] an,  // Anode (Active LOW)
    output reg  [6:0] seg  // Cathode (Active LOW: seg[6]=CG ... seg[0]=CA)
);
    reg [16:0] refresh_counter;
    wire [2:0] active_digit;

    always @(posedge clk or posedge rst) begin
        if (rst) refresh_counter <= 17'd0;
        else     refresh_counter <= refresh_counter + 1'b1;
    end

    assign active_digit = refresh_counter[16:14];

    function [6:0] encode_rps(input [1:0] rps);
        case (rps)
            2'b00: encode_rps = 7'b0010010; // 'S' (가위)
            2'b01: encode_rps = 7'b0101111; // 'r' (바위)
            2'b10: encode_rps = 7'b0001100; // 'P' (보)
            default: encode_rps = 7'b1111111;
        endcase
    endfunction

    function [6:0] encode_num(input [3:0] num);
        case (num)
            4'd0: encode_num = 7'b1000000; // '0'
            4'd1: encode_num = 7'b1111001; // '1'
            4'd2: encode_num = 7'b0100100; // '2'
            4'd3: encode_num = 7'b0110000; // '3'
            4'd4: encode_num = 7'b0011001; // '4'
            4'd5: encode_num = 7'b0010010; // '5'
            4'd6: encode_num = 7'b0000010; // '6'
            4'd7: encode_num = 7'b1111000; // '7'
            4'd8: encode_num = 7'b0000000; // '8'
            4'd9: encode_num = 7'b0010000; // '9'
            default: encode_num = 7'b1000000;
        endcase
    endfunction

    always @(*) begin
        an  = 8'b11111111;
        seg = 7'b1111111;
        
        case (active_digit)
            3'd7: begin // Digit 7 (맨 좌측): 유저 선택
                an[7] = 1'b0;
                if (state != 2'b00) 
                    seg = encode_rps(user_choice);
                else 
                    seg = 7'b1111111;
            end
            3'd4: begin // Digit 4 (중앙): AI 선택
                an[4] = 1'b0;
                if (state == 2'b11) 
                    seg = encode_rps(ai_choice);
                else 
                    seg = 7'b1111111;
            end
            3'd0: begin // Digit 0 (맨 우측): 연승 점수
                an[0] = 1'b0;
                seg   = encode_num(win_streak);
            end
            default: begin
                an  = 8'b11111111;
                seg = 7'b1111111;
            end
        endcase
    end
endmodule