`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.07.2026 17:45:11
// Design Name: 
// Module Name: fifo
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



`timescale 1ns / 1ps

module fifo #(
    parameter data_width = 8,
    parameter add_width = 3
)(
    input logic clk,
    input logic reset,
    input logic rd, wr,

    output logic full, empty,

    input logic [data_width-1:0] w_data,
    output logic [data_width-1:0] r_data
);

    logic [add_width-1:0] w_add, r_add;
    logic w_en;

    // Memory write enable
    assign w_en = !reset && wr &&
                  ((!rd && !full) || (rd && !empty));

    // FIFO controller
    fifo_control #(
        .add_width(add_width)
    ) ctrl (
        .clk   (clk),
        .reset (reset),
        .rd    (rd),
        .wr    (wr),
        .full  (full),
        .empty (empty),
        .w_add (w_add),
        .r_add (r_add)
    );

    // Register file
    register_file #(
        .data_width(data_width),
        .add_width(add_width)
    ) mem (
        .clk    (clk),
        .r_add  (r_add),
        .w_add  (w_add),
        .w_en   (w_en),
        .w_data (w_data),
        .r_data (r_data)
    );

endmodule
