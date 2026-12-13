`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////

// Module Name: write_ptr
// Project Name: Synchronous FIFO

//////////////////////////////////////////////////////////////////////////////////

module write_ptr #(
    parameter int FIFO_DEPTH)
    (
    input logic clk,
    input logic rst_n,
    input logic wr_en,
    output logic [$clog2(FIFO_DEPTH)-1 : 0] wr_addr
    );
    
    always_ff @(posedge clk) begin
        if(!rst_n)
            wr_addr <= '0;
        else if(wr_en)
        begin
            if(wr_addr == FIFO_DEPTH - 1)
                wr_addr <= '0;
            else
                wr_addr <= wr_addr + 1'b1;
        end
    end
       
endmodule
