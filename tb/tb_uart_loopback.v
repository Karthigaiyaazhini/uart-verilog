`timescale 1ns/1ps

module tb_uart_loopback;
    localparam CLKS_PER_BIT = 8;

    reg        clk;
    reg        rst_n;
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       serial_line;
    wire       tx_busy;
    wire       tx_done;
    wire [7:0] rx_data;
    wire       rx_valid;

    integer errors = 0;

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_tx (
        .clk      (clk),
        .rst_n    (rst_n),
        .tx_start (tx_start),
        .tx_data  (tx_data),
        .tx_out   (serial_line),
        .tx_busy  (tx_busy),
        .tx_done  (tx_done)
    );

    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_rx (
        .clk      (clk),
        .rst_n    (rst_n),
        .rx_in    (serial_line),
        .rx_data  (rx_data),
        .rx_valid (rx_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task loopback_check(input [7:0] byte_in);
        begin
            @(negedge clk);
            tx_data  = byte_in;
            tx_start = 1'b1;
            @(negedge clk);
            tx_start = 1'b0;

            @(posedge rx_valid);
            #1;
            if (rx_data !== byte_in) begin
                $display("FAIL: Sent 8'h%02h, received 8'h%02h", byte_in, rx_data);
                errors = errors + 1;
            end else begin
                $display("PASS: Loopback 8'h%02h -> 8'h%02h", byte_in, rx_data);
            end

            repeat (3) @(posedge clk);
        end
    endtask

    initial begin
        $dumpfile("uart_loopback.vcd");
        $dumpvars(0, tb_uart_loopback);

        rst_n = 0; tx_start = 0; tx_data = 8'h00;
        repeat (3) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

        loopback_check(8'hA5);
        loopback_check(8'h3C);
        loopback_check(8'h00);
        loopback_check(8'hFF);

        if (errors == 0)
            $display("\n=== ALL UART LOOPBACK TESTS PASSED (0 errors) ===");
        else
            $display("\n=== UART LOOPBACK TESTS FAILED (%0d errors) ===", errors);
        $finish;
    end
endmodule
