`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////

// Module Name: sync_fifo
// Project Name: Synchronous FIFO
//////////////////////////////////////////////////////////////////////////////////

module sync_fifo #(
    parameter int DATA_WIDTH,
    parameter int FIFO_DEPTH
    )(
    input logic clk,
    input logic rst_n,
    input logic wr_en,
    input logic rd_en,
    input logic [DATA_WIDTH-1:0] wr_data,
    output logic [DATA_WIDTH-1:0] rd_data,
    output logic full,
    output logic empty
    );
    
    logic [$clog2(FIFO_DEPTH)-1 : 0] rd_addr;
    logic [$clog2(FIFO_DEPTH)-1 : 0] wr_addr;
    logic write;
    logic read;
    
    assign write = (wr_en && (!full));
    assign read  = (rd_en && (!empty));
    
    fifo_mem #(.DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
        ) fifo_mem_inst(
            .clk(clk),
            .rst_n(rst_n),
            .wr_en(write),
            .rd_en(read),
            .wr_addr(wr_addr),
            .rd_addr(rd_addr),
            .wr_data(wr_data),
            .rd_data(rd_data)
            );
    
    write_ptr #(.FIFO_DEPTH(FIFO_DEPTH)
        ) write_ptr_inst(
            .clk(clk),
            .rst_n(rst_n),
            .wr_en(write),
            .wr_addr(wr_addr)
            );
      
    read_ptr #(.FIFO_DEPTH(FIFO_DEPTH)
        ) read_ptr_inst(
            .clk(clk),
            .rst_n(rst_n),
            .rd_en(read),
            .rd_addr(rd_addr)
            );
    
    fifo_status #(.FIFO_DEPTH(FIFO_DEPTH)
        ) fifo_status_inst(
            .clk(clk),
            .rst_n(rst_n),
            .rd_en(read),
            .wr_en(write),
            .empty(empty),
            .full(full)
            );   
               
endmodule
