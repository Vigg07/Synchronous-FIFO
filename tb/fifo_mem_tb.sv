`timescale 1ns / 1ps

module fifo_mem_tb;

    localparam int DATA_WIDTH = 8;
    localparam int FIFO_DEPTH = 16;

    logic clk, rd_en, wr_en, rst_n;
    logic [DATA_WIDTH-1:0] wr_data, rd_data;
    logic [$clog2(FIFO_DEPTH)-1:0] wr_addr, rd_addr;

    fifo_mem #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) inst (
        .clk(clk),
        .rst_n(rst_n),
        .rd_en(rd_en),
        .wr_en(wr_en),
        .wr_data(wr_data),
        .rd_data(rd_data),
        .wr_addr(wr_addr),
        .rd_addr(rd_addr)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin

        rst_n   = 1'b0;
        wr_en   = 1'b0;
        rd_en   = 1'b0;
        wr_addr = '0;
        rd_addr = '0;
        wr_data = '0;

        // TEST 1: Reset verification
        #20;

        if (rd_data !== '0)
            $fatal(1, "TEST 1 FAILED: Reset");
        else
            $display("TEST 1 PASSED: Reset");

        rst_n = 1'b1;

        // TEST 2: Write operation
        @(negedge clk);
        wr_en   = 1'b1;
        wr_addr = 0;
        wr_data = 8'hA5;

        @(negedge clk);
        wr_addr = 1;
        wr_data = 8'hB6;

        @(negedge clk);
        wr_addr = 2;
        wr_data = 8'hC7;

        @(negedge clk);
        wr_en = 1'b0;

        $display("TEST 2: Write operations completed");

        // TEST 3: Read operation
        rd_en   = 1'b1;
        rd_addr = 0;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hA5)
            $fatal(1, "TEST 3 FAILED: Address 0");

        @(negedge clk);
        rd_addr = 1;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hB6)
            $fatal(1, "TEST 3 FAILED: Address 1");

        @(negedge clk);
        rd_addr = 2;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hC7)
            $fatal(1, "TEST 3 FAILED: Address 2");

        $display("TEST 3 PASSED: Write and read");

        // TEST 4: Read enable verification
        @(negedge clk);
        rd_en   = 1'b0;
        rd_addr = 0;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hC7)
            $fatal(1, "TEST 4 FAILED: Read disable");
        else
            $display("TEST 4 PASSED: Read disable");

        // TEST 5: Write enable verification
        @(negedge clk);
        wr_en   = 1'b0;
        wr_addr = 0;
        wr_data = 8'hFF;

        @(negedge clk);
        rd_en   = 1'b1;
        rd_addr = 0;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hA5)
            $fatal(1, "TEST 5 FAILED: Write disable");
        else
            $display("TEST 5 PASSED: Write disable");

        // TEST 6: Simultaneous read and write
        @(negedge clk);
        wr_en   = 1'b1;
        rd_en   = 1'b1;
        wr_addr = 3;
        wr_data = 8'hD8;
        rd_addr = 1;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hB6)
            $fatal(1, "TEST 6 FAILED: Simultaneous read");

        @(negedge clk);
        wr_en   = 1'b0;
        rd_addr = 3;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hD8)
            $fatal(1, "TEST 6 FAILED: Simultaneous write");

        $display("TEST 6 PASSED: Simultaneous read/write");

        // TEST 7: Reset and memory retention
        @(negedge clk);
        rst_n   = 1'b0;
        wr_en   = 1'b1;
        wr_addr = 0;
        wr_data = 8'hFF;
        rd_en   = 1'b1;
        rd_addr = 1;

        @(posedge clk);
        #1;

        if (rd_data !== '0)
            $fatal(1, "TEST 7 FAILED: Output reset");

        @(negedge clk);
        rst_n   = 1'b1;
        wr_en   = 1'b0;
        rd_en   = 1'b1;
        rd_addr = 0;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hA5)
            $fatal(1, "TEST 7 FAILED: Memory retention");

        $display("TEST 7 PASSED: Reset and memory retention");

        // End of simulation
        @(negedge clk);
        rd_en = 1'b0;
        wr_en = 1'b0;

        $display("--------------------------------");
        $display("ALL TESTS PASSED SUCCESSFULLY");
        $display("--------------------------------");

        $finish;

    end

endmodule