`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.07.2026 17:12:26
// Design Name: 
// Module Name: register_file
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

module register_file #(
    parameter data_width = 8,
    parameter add_width = 3
)(
    input logic clk,

    input logic [add_width-1:0] r_add, w_add,
    input logic w_en,

    input logic [data_width-1:0] w_data,
    output logic [data_width-1:0] r_data
);

    logic [data_width-1:0] memory [0:2**add_width-1];

    always_ff @(posedge clk) begin

        if(w_en)
            memory[w_add] <= w_data;

    end

    assign r_data = memory[r_add];

endmodule