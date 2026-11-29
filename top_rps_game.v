`timescale 1ns / 1ps

module top_rps_game #(
    parameter DB_COUNT_MAX     = 2000000,   // 20ms Debounce
    parameter RESULT_DELAY_MAX = 200000000  // 2sec Result Display
)(
    input  wire clk,         // 100MHz Clock (E3)
    input  wire rst_n,       // CPU RESET Button (C12, Active-LOW)
    input  wire btn_s,       // BTNL (P17, 가위)
    input  wire btn_r,       // BTNC (N17, 바위)
    input  wire btn_p,       // BTNR (M17, 보)
    output wire [7:0] an,    // 7-Seg Anodes
    output wire [6:0] seg,   // 7-Seg Cathodes
    output wire [15:0] led,  // Board LEDs
    output wire [1:0] buzzer // Pmod JA1(C17), JA2(D18)
);
    wire sys_rst = ~rst_n;
    wire btn_s_db, btn_r_db, btn_p_db;

    debounce #(.COUNT_MAX(DB_COUNT_MAX)) u_db_s (
        .clk(clk), .rst(sys_rst), .btn_in(btn_s), .btn_out(btn_s_db)
    );
    debounce #(.COUNT_MAX(DB_COUNT_MAX)) u_db_r (
        .clk(clk), .rst(sys_rst), .btn_in(btn_r), .btn_out(btn_r_db)
    );
    debounce #(.COUNT_MAX(DB_COUNT_MAX)) u_db_p (
        .clk(clk), .rst(sys_rst), .btn_in(btn_p), .btn_out(btn_p_db)
    );

    wire [1:0] ai_rand;
    lfsr_16 u_lfsr (.clk(clk), .rst(sys_rst), .rand_out(ai_rand));

    wire [1:0] user_choice;
    wire [1:0] ai_choice;
    wire [1:0] game_result;
    wire [3:0] win_streak;
    wire [1:0] current_state;

    fsm_game #(.RESULT_DELAY_MAX(RESULT_DELAY_MAX)) u_fsm (
        .clk(clk),
        .rst(sys_rst),
        .btn_s_db(btn_s_db),
        .btn_r_db(btn_r_db),
        .btn_p_db(btn_p_db),
        .ai_rand(ai_rand),
        .user_choice(user_choice),
        .ai_choice(ai_choice),
        .game_result(game_result),
        .win_streak(win_streak),
        .current_state(current_state)
    );

    seg7_decoder u_display (
        .clk(clk),
        .rst(sys_rst),
        .user_choice(user_choice),
        .ai_choice(ai_choice),
        .win_streak(win_streak),
        .state(current_state),
        .an(an),
        .seg(seg)
    );

    // 승리(game_result == 2'b01) 시 0.5초(50,000,000클록) 타이머
    reg [25:0] buzz_cnt;
    always @(posedge clk or posedge sys_rst) begin
        if (sys_rst) begin
            buzz_cnt <= 26'd0;
        end else if (current_state == 2'b11 && game_result == 2'b01) begin
            if (buzz_cnt < 26'd50000000)
                buzz_cnt <= buzz_cnt + 26'd1;
        end else begin
            buzz_cnt <= 26'd0;
        end
    end

    // 능동 부저 최대 음량 출력 (JA1: 3.3V 연속 공급, JA2: 0V 고정)
    wire win_buzz = (current_state == 2'b11 && game_result == 2'b01 && buzz_cnt < 26'd50000000);

    assign buzzer[0] = win_buzz ? 1'b1 : 1'b0; // JA1 (C17)
    assign buzzer[1] = 1'b0;                   // JA2 (D18)

    assign led[1:0]   = current_state;
    assign led[3:2]   = user_choice;
    assign led[5:4]   = ai_choice;
    assign led[11:8]  = win_streak;
    assign led[15:14] = (current_state == 2'b11) ? game_result : 2'b00;
    assign led[7:6]   = 2'b00;
    assign led[13:12] = 2'b00;

endmodule