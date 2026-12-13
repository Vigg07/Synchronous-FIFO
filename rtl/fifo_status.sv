`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////

// Module Name: fifo_status
// Project Name: Synchronous FIFO

//////////////////////////////////////////////////////////////////////////////////

module fifo_status #(
    parameter int FIFO_DEPTH
    )(
    input logic clk,
    input logic rst_n,
    input logic rd_en,
    input logic wr_en,
    output logic full,
    output logic empty
    );
    
    logic [$clog2(FIFO_DEPTH) : 0] count;
    
    always_ff @(posedge clk) begin
        if(!rst_n)
            count <= '0;
        else begin
            case({wr_en, rd_en})
                2'b00, 2'b11 : count <= count;
                2'b01 : count <= count - 1'b1;
                2'b10 : count <= count + 1'b1;
                default : ;
            endcase
        end
    end
    
    always_comb begin
        full = (count == FIFO_DEPTH);
        empty = (count == 0);
    end
    
endmodule
