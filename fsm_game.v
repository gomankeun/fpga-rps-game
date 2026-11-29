`timescale 1ns / 1ps

module fsm_game #(
    parameter RESULT_DELAY_MAX = 200000000 // 2초 (100MHz)
)(
    input  wire clk,
    input  wire rst,
    input  wire btn_s_db,
    input  wire btn_r_db,
    input  wire btn_p_db,
    input  wire [1:0] ai_rand,
    output reg  [1:0] user_choice,
    output reg  [1:0] ai_choice,
    output reg  [1:0] game_result, // 00: IDLE, 01: Win, 10: Lose, 11: Draw
    output reg  [3:0] win_streak,
    output reg  [1:0] current_state
);
    localparam STATE_IDLE   = 2'b00;
    localparam STATE_RESULT = 2'b11;

    reg [1:0] state;
    reg [27:0] timer_cnt;

    wire any_btn = btn_s_db || btn_r_db || btn_p_db;
    reg  btn_ready;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state         <= STATE_IDLE;
            current_state <= STATE_IDLE;
            user_choice   <= 2'b00;
            ai_choice     <= 2'b00;
            game_result   <= 2'b00;
            win_streak    <= 4'd0;
            timer_cnt     <= 28'd0;
            btn_ready     <= 1'b1;
        end else begin
            case (state)
                STATE_IDLE: begin
                    current_state <= STATE_IDLE;
                    timer_cnt     <= 28'd0;
                    game_result   <= 2'b00;

                    if (!any_btn) begin
                        btn_ready <= 1'b1;
                    end else if (btn_ready) begin
                        btn_ready <= 1'b0;
                        state     <= STATE_RESULT;
                        ai_choice <= ai_rand;

                        // 1) 가위(00) 선택 시
                        if (btn_s_db) begin
                            user_choice <= 2'b00;
                            if (ai_rand == 2'b00) begin
                                game_result <= 2'b11; // 무승부
                            end else if (ai_rand == 2'b10) begin
                                game_result <= 2'b01; // 승리 (가위 vs 보)
                                if (win_streak < 4'd9) win_streak <= win_streak + 4'd1;
                            end else begin
                                game_result <= 2'b10; // 패배 (가위 vs 바위)
                                win_streak  <= 4'd0;
                            end
                        end
                        // 2) 바위(01) 선택 시
                        else if (btn_r_db) begin
                            user_choice <= 2'b01;
                            if (ai_rand == 2'b01) begin
                                game_result <= 2'b11; // 무승부
                            end else if (ai_rand == 2'b00) begin
                                game_result <= 2'b01; // 승리 (바위 vs 가위)
                                if (win_streak < 4'd9) win_streak <= win_streak + 4'd1;
                            end else begin
                                game_result <= 2'b10; // 패배 (바위 vs 보)
                                win_streak  <= 4'd0;
                            end
                        end
                        // 3) 보(10) 선택 시
                        else if (btn_p_db) begin
                            user_choice <= 2'b10;
                            if (ai_rand == 2'b10) begin
                                game_result <= 2'b11; // 무승부
                            end else if (ai_rand == 2'b01) begin
                                game_result <= 2'b01; // 승리 (보 vs 바위)
                                if (win_streak < 4'd9) win_streak <= win_streak + 4'd1;
                            end else begin
                                game_result <= 2'b10; // 패배 (보 vs 가위)
                                win_streak  <= 4'd0;
                            end
                        end
                    end
                end

                STATE_RESULT: begin
                    current_state <= STATE_RESULT;
                    if (timer_cnt >= RESULT_DELAY_MAX - 1) begin
                        state <= STATE_IDLE;
                    end else begin
                        timer_cnt <= timer_cnt + 1'b1;
                    end
                end

                default: state <= STATE_IDLE;
            endcase
        end
    end
endmodule