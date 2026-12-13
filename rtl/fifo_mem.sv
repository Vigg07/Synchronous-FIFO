`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////

// Module Name: fifo_mem
// Project Name: Synchronous FIFO 

//////////////////////////////////////////////////////////////////////////////////

module fifo_mem #(
    parameter int DATA_WIDTH,
    parameter int FIFO_DEPTH )
    (
        input logic clk,
        input logic rst_n,
        input logic wr_en,
        input logic rd_en,
        input logic [$clog2(FIFO_DEPTH)-1 : 0] wr_addr,
        input logic [$clog2(FIFO_DEPTH)-1 : 0] rd_addr,
        input logic [DATA_WIDTH-1 : 0] wr_data,
        output logic [DATA_WIDTH-1 : 0] rd_data
        );

    logic [DATA_WIDTH-1 : 0] mem [0 : FIFO_DEPTH-1];

    always_ff @(posedge clk) begin
        if(rst_n && wr_en)
            mem[wr_addr] <= wr_data;
    end
    
    always_ff @(posedge clk) begin
        if(!rst_n)
            rd_data <= '0;
        else if(rd_en)
            rd_data <= mem[rd_addr];
        end
    
 endmodule
