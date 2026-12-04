`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04.12.2026 16:16:46
// Design Name: 
// Module Name: neg_tb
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


module neg_tb(
    );
    logic [8-1:0] in, out;
    
    assign in = 8'b00010111;
    
    neg #(8) NEG(
        .in (in),
        .out (out)
    );
    
endmodule
