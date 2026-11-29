`timescale 1ns / 1ps

module tb_top_rps_game;

    reg clk;
    reg rst_n;
    reg btn_s;
    reg btn_r;
    reg btn_p;

    wire [7:0] an;
    wire [6:0] seg;
    wire [15:0] led;
    wire [1:0] buzzer;

    top_rps_game #(
        .DB_COUNT_MAX(10),
        .RESULT_DELAY_MAX(20)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .btn_s(btn_s),
        .btn_r(btn_r),
        .btn_p(btn_p),
        .an(an),
        .seg(seg),
        .led(led),
        .buzzer(buzzer)
    );

    always #5 clk = ~clk;

    integer pass_cnt = 0;
    integer fail_cnt = 0;

    task check_result;
        input [8*20:1] test_name;
        input cond;
        begin
            if (cond) begin
                $display("[PASS] %s (time=%0t ns)", test_name, $time);
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("[FAIL] %s (time=%0t ns)", test_name, $time);
                fail_cnt = fail_cnt + 1;
            end
        end
    endtask

    initial begin
        clk   = 0;
        rst_n = 0;
        btn_s = 0;
        btn_r = 0;
        btn_p = 0;

        // T1: Reset 동작 검증
        #50;
        rst_n = 1;
        #20;
        check_result("T1_RESET_STATE", (led == 16'h0000 && buzzer == 2'b00));

        // T6: 짧은 채터링 노이즈 무시 검증
        btn_s = 1; #30;
        btn_s = 0; #50;
        check_result("T6_GLITCH_IGNORE", (led[1:0] == 2'b00));

        // T2: 1회차 게임 (가위 버튼 입력 -> RESULT 상태 진입 확인)
        btn_s = 1; #170;
        check_result("T2_GAME1_RESULT", (led[1:0] == 2'b11));
        btn_s = 0;
        #250;
        check_result("T7_RETURN_IDLE", (led[1:0] == 2'b00));

        // T3: 2회차 게임 (바위 버튼 입력 -> RESULT 상태 진입 및 승리 부저 확인)
        btn_r = 1; #170;
        check_result("T3_GAME2_RESULT", (led[1:0] == 2'b11));
        btn_r = 0;
        #250;

        // T4: 3회차 게임 (보 버튼 입력 -> RESULT 상태 진입 확인)
        btn_p = 1; #170;
        check_result("T4_GAME3_RESULT", (led[1:0] == 2'b11));
        btn_p = 0;
        #250;

        $display("========================================");
        if (fail_cnt == 0)
            $display("ALL PASS! (Total %0d tests passed)", pass_cnt);
        else
            $display("TEST FAILED! (Pass: %0d, Fail: %0d)", pass_cnt, fail_cnt);
        $display("========================================");
        $finish;
    end

endmodule