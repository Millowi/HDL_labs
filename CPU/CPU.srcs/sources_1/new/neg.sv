`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.11.2026 18:55:07
// Design Name: 
// Module Name: neg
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


module neg
    #(parameter int n = 8)
    (input [n-1:0] in,
    output [n-1:0] out
    );
    assign out = ~in + 1;
endmodule
