`timescale 1ns / 1ps

module sync_fifo_tb;

    localparam int DATA_WIDTH = 8;
    localparam int FIFO_DEPTH = 16;
    
    logic clk;
    logic rst_n;
    logic wr_en;
    logic rd_en;
    logic [DATA_WIDTH-1 : 0] rd_data;
    logic [DATA_WIDTH-1 : 0] wr_data;
    logic full;
    logic empty;
    
    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
        ) fifo_inst(
        .clk(clk),
        .rst_n(rst_n),
        .rd_en(rd_en),
        .wr_en(wr_en),
        .rd_data(rd_data),
        .wr_data(wr_data),
        .full(full),
        .empty(empty)
        );
        
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
   
    initial begin
        rst_n = 1'b0;
        wr_en = 1'b0;
        rd_en = 1'b0;
        wr_data = '0;
        
        #20;
        if(full !== 1'b0)
            $fatal(1,"TEST 1 FAILDED : FULL");
        else
            $display("TEST 1 PASSED : FULL");
        
        if(empty !== 1'b1)
            $fatal(1,"TEST 2 FAILDED : EMPTY");
        else
            $display("TEST 2 PASSED : EMPTY");
       
        if(rd_data !== '0)
            $fatal(1,"TEST 3 FAILDED : READ DATA");
        else
            $display("TEST 3 PASSED : READ DATA");
      
        rst_n = 1'b1;
        #20;    
        
        @(negedge clk);
        wr_en = 1;
        wr_data = 8'hA5;
        
        @(negedge clk);
        wr_data = 8'hB6;
        
        @(negedge clk);
        wr_data = 8'hC7;
        
        @(negedge clk);
        wr_en = 1'b0;
        
        if(full !== 1'b0)
            $fatal(1,"TEST 4 FAILDED : FULL");
        else
            $display("TEST 4 PASSED : FULL");
        
        if(empty !== 1'b0)
            $fatal(1,"TEST 5 FAILDED : EMPTY");
        else
            $display("TEST 5 PASSED : EMPTY");
            
        @(negedge clk)
        rd_en = 1'b1;
        
        @(posedge clk)
        #1;
        
        if(rd_data !== 8'hA5)
            $fatal(1,"TEST 6 FAILED : Expected A5");
               
        @(posedge clk)
        #1;
        
        if(rd_data !== 8'hB6)
            $fatal(1,"TEST 7 FAILED : Expected B6");
       
        @(posedge clk)
        #1;
        
        if(rd_data !== 8'hC7)
            $fatal(1,"TEST 8 FAILED : Expected C7");
         
        @(negedge clk);
        rd_en = 1'b0;   
        
        if (full !== 1'b0)
            $fatal(1, "TEST 9 FAILED : FULL");

        if (empty !== 1'b1)
            $fatal(1, "TEST 10 FAILED : EMPTY");

        $display("SEQUENTIAL WRITE AND READ TEST PASSED");
        
        
        for(int i=0; i < FIFO_DEPTH; i++) begin
            @(negedge clk)
            wr_en = 1'b1;
            rd_en = 1'b0;
            wr_data = DATA_WIDTH'(i);
        end
        
        @(negedge clk)
        wr_en = 1'b0;
        
        if(full !== 1'b1)
            $fatal(1, "TEST 11 FAILED : FULL");

        if(empty !== 1'b0)
            $fatal(1, "TEST 12 FAILED : EMPTY");
            
        $display("FIFO FULL CONDITION TEST PASSED");
        
        
        @(negedge clk)
        wr_en = 1'b1;
        wr_data = 8'hFF;
        
        @(negedge clk)
        wr_en = 1'b0;
        
        if(full !== 1'b1)
            $fatal(1, "TEST 13 FAILED : FULL");

        if(empty !== 1'b0)
            $fatal(1, "TEST 14 FAILED : EMPTY");
            
        $display("OVERFLOW TEST PASSED");
            
        @(negedge clk)
            rd_en = 1'b1;
            wr_en = 1'b0;
        
        
        for(int i = 0; i < FIFO_DEPTH; i++) begin
            @(posedge clk);
            #1;
            if(rd_data !== DATA_WIDTH'(i))
                  $fatal(1, "READBACK FAILED: Expected %h, Received %h", DATA_WIDTH'(i), rd_data);
        end
        
        @(negedge clk)
            rd_en = 1'b0;
        
        if(full !== 1'b0)
            $fatal(1, "TEST 15 FAILED : FULL");

        if(empty !== 1'b1)
            $fatal(1, "TEST 16 FAILED : EMPTY");
            
        $display("FIFO READBACK PASSED");
        
        
        @(negedge clk);
        rd_en = 1'b1;
        wr_en = 1'b0;

        @(negedge clk);
        rd_en = 1'b0;

        if(full !== 1'b0)
            $fatal(1, "TEST 17 FAILED : FULL");

        if(empty !== 1'b1)
            $fatal(1, "TEST 18 FAILED : EMPTY");

        if(rd_data !== DATA_WIDTH'(FIFO_DEPTH-1))
            $fatal(1, "TEST 19 FAILED : READ DATA");

        $display("UNDERFLOW TEST PASSED");


        @(negedge clk);
        wr_en = 1'b1;
        wr_data = 8'h11;

        @(negedge clk);
        wr_data = 8'h22;

        @(negedge clk);
        wr_en = 1'b1;
        rd_en = 1'b1;
        wr_data = 8'h33;

        @(posedge clk);
        #1;

        if(rd_data !== 8'h11)
            $fatal(1, "TEST 20 FAILED : READ DATA");

        if(full !== 1'b0 || empty !== 1'b0)
            $fatal(1, "TEST 21 FAILED : STATUS FLAGS");

        @(negedge clk);
        wr_data = 8'h44;

        @(posedge clk);
        #1;

        if(rd_data !== 8'h22)
            $fatal(1, "TEST 22 FAILED : READ DATA");

        @(negedge clk);
        wr_en = 1'b0;

        @(posedge clk);
        #1;

        if(rd_data !== 8'h33)
            $fatal(1, "TEST 23 FAILED : READ DATA");

        @(posedge clk);
        #1;

        if(rd_data !== 8'h44)
            $fatal(1, "TEST 24 FAILED : READ DATA");

        @(negedge clk);
        rd_en = 1'b0;

        if(full !== 1'b0 || empty !== 1'b1)
            $fatal(1, "TEST 25 FAILED : STATUS FLAGS");

        $display("SIMULTANEOUS READ AND WRITE TEST PASSED");

        @(negedge clk);
        wr_en = 1'b1;
        rd_en = 1'b1;
        wr_data = 8'h55;

        @(posedge clk);
        #1;

        if(rd_data !== 8'h44)
            $fatal(1, "TEST 26 FAILED : UNEXPECTED READ");

        if(empty !== 1'b0 || full !== 1'b0)
            $fatal(1, "TEST 27 FAILED : STATUS FLAGS");

        @(negedge clk);
        wr_en = 1'b0;

        @(posedge clk);
        #1;

        if(rd_data !== 8'h55)
            $fatal(1, "TEST 28 FAILED : READ DATA");

        @(negedge clk);
        rd_en = 1'b0;

        if(empty !== 1'b1)
            $fatal(1, "TEST 29 FAILED : EMPTY");

        $display("SIMULTANEOUS READ/WRITE AT EMPTY PASSED");

        for(int i = 0; i < FIFO_DEPTH; i++) begin
            @(negedge clk);
            wr_en = 1'b1;
            rd_en = 1'b0;
            wr_data = DATA_WIDTH'(i);
        end

        @(negedge clk);

        if(full !== 1'b1)
            $fatal(1, "TEST 30 FAILED : FULL");

        wr_en = 1'b1;
        rd_en = 1'b1;
        wr_data = 8'hFF;

        @(posedge clk);
        #1;

        if(rd_data !== '0)
            $fatal(1, "TEST 31 FAILED : READ DATA");

        if(full !== 1'b0 || empty !== 1'b0)
            $fatal(1, "TEST 32 FAILED : STATUS FLAGS");

        @(negedge clk);
        wr_en = 1'b0;

        // Verify remaining stored values
        for(int i = 1; i < FIFO_DEPTH; i++) begin
            @(posedge clk);
            #1;

            if(rd_data !== DATA_WIDTH'(i))
                $fatal(1, "TEST 33 FAILED : Expected %h, Received %h",
                       DATA_WIDTH'(i), rd_data);
        end

        @(negedge clk);
        rd_en = 1'b0;

        if(empty !== 1'b1 || full !== 1'b0)
            $fatal(1, "TEST 34 FAILED : STATUS FLAGS");

        $display("SIMULTANEOUS READ/WRITE AT FULL PASSED");


        @(negedge clk);
        wr_en = 1'b1;
        wr_data = 8'hAA;

        @(negedge clk);
        wr_data = 8'hBB;

        @(negedge clk);
        wr_en = 1'b0;

        if(empty !== 1'b0)
            $fatal(1, "TEST 35 FAILED : EMPTY BEFORE RESET");

        // Reset the non-empty FIFO
        rst_n = 1'b0;

        @(posedge clk);
        #1;

        if(full !== 1'b0)
            $fatal(1, "TEST 36 FAILED : FULL");

        if(empty !== 1'b1)
            $fatal(1, "TEST 37 FAILED : EMPTY");

        if(rd_data !== '0)
            $fatal(1, "TEST 38 FAILED : READ DATA");

        @(negedge clk);
        rst_n = 1'b1;

        $display("RESET DURING OPERATION TEST PASSED");


        @(negedge clk);
        wr_en = 1'b1;
        wr_data = 8'hDD;

        @(negedge clk);
        wr_en = 1'b0;
        rd_en = 1'b1;

        @(posedge clk);
        #1;

        if(rd_data !== 8'hDD)
            $fatal(1, "TEST 39 FAILED : POST-RESET READ DATA");

        @(negedge clk);
        rd_en = 1'b0;

        if(empty !== 1'b1 || full !== 1'b0)
            $fatal(1, "TEST 40 FAILED : STATUS FLAGS");

        $display("POST-RESET VERIFICATION PASSED");


        $display("========================================");
        $display("ALL SYNCHRONOUS FIFO TESTS PASSED");
        $display("========================================");

        $finish;
    end
endmodule

