`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////

// Module Name: read_ptr
// Project Name: Synchronous FIFO

//////////////////////////////////////////////////////////////////////////////////

module read_ptr #(
    parameter int FIFO_DEPTH
    )(
    input logic clk,
    input logic rst_n,
    input logic rd_en,
    output logic [$clog2(FIFO_DEPTH)-1 : 0] rd_addr
    );
    
    always_ff @(posedge clk) begin
        if(!rst_n)
            rd_addr <= '0;
        else if(rd_en)
        begin
            if(rd_addr == FIFO_DEPTH - 1)
                rd_addr <= '0;
            else
                rd_addr <= rd_addr + 1'b1;
        end
    end
endmodule
