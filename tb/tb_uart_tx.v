`timescale 1ns/1ps

module tb_uart_tx;
    localparam CLKS_PER_BIT = 8;

    reg        clk;
    reg        rst_n;
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx_out;
    wire       tx_busy;
    wire       tx_done;

    integer errors = 0;

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .tx_start (tx_start),
        .tx_data  (tx_data),
        .tx_out   (tx_out),
        .tx_busy  (tx_busy),
        .tx_done  (tx_done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task send_and_check(input [7:0] byte_in);
        integer i;
        begin
            @(negedge clk);
            tx_data  = byte_in;
            tx_start = 1'b1;
            @(negedge clk);
            tx_start = 1'b0;

            // Sample middle of start bit
            repeat (CLKS_PER_BIT / 2) @(posedge clk);
            if (tx_out !== 1'b0) begin
                $display("FAIL: Start bit expected 0, got %b", tx_out);
                errors = errors + 1;
            end

            // Sample middle of each of the 8 data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                repeat (CLKS_PER_BIT) @(posedge clk);
                if (tx_out !== byte_in[i]) begin
                    $display("FAIL: Bit %0d expected %b, got %b", i, byte_in[i], tx_out);
                    errors = errors + 1;
                end
            end

            // Sample middle of stop bit
            repeat (CLKS_PER_BIT) @(posedge clk);
            if (tx_out !== 1'b1) begin
                $display("FAIL: Stop bit expected 1, got %b", tx_out);
                errors = errors + 1;
            end else begin
                $display("PASS: Transmitted 8'h%02h cleanly", byte_in);
            end

            @(posedge tx_done);
            repeat (2) @(posedge clk);
        end
    endtask

    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);

        rst_n = 0; tx_start = 0; tx_data = 8'h00;
        repeat (3) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

        send_and_check(8'hA5);
        send_and_check(8'h3C);

        if (errors == 0)
            $display("\n=== ALL UART TX TESTS PASSED (0 errors) ===");
        else
            $display("\n=== UART TX TESTS FAILED (%0d errors) ===", errors);
        $finish;
    end
endmodule
