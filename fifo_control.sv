`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.07.2026 17:20:56
// Design Name: 
// Module Name: fifo_control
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

module fifo_control #(
    parameter add_width = 3
)(
    input logic clk,
    input logic reset,
    input logic rd, wr,

    output logic full, empty,
    output logic [add_width-1:0] w_add, r_add
);

    localparam DEPTH = 2**add_width;

    logic [add_width-1:0] w_ptr, r_ptr;
    logic [add_width:0] count;

    always_ff @(posedge clk or posedge reset) begin

        if(reset) begin

            w_ptr <= 0;
            r_ptr <= 0;
            count <= 0;

        end
        else begin

            case({wr, rd})

                // Read only
                2'b01: begin
                    if(!empty) begin
                        r_ptr <= r_ptr + 1;
                        count <= count - 1;
                    end
                end

                // Write only
                2'b10: begin
                    if(!full) begin
                        w_ptr <= w_ptr + 1;
                        count <= count + 1;
                    end
                end

                // Simultaneous read and write
                2'b11: begin
                    if(!empty) begin
                        w_ptr <= w_ptr + 1;
                        r_ptr <= r_ptr + 1;
                    end
                end

                // Idle
                default: begin
                end

            endcase

        end

    end

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    assign w_add = w_ptr;
    assign r_add = r_ptr;

endmodule
