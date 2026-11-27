`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.11.2026 21:46:22
// Design Name: 
// Module Name: sar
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


module sar
    #(parameter int n = 8)
    (input [n-1:0] in,
    output [n-1:0] out
    );
    assign out[n-2:0] = in[n-1:1];
    assign out[n-1] = in[n-1];
endmodule
