`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.11.2026 21:46:22
// Design Name: 
// Module Name: sal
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


module sal
    #(parameter int n = 8)
    (input [n-1:0] in,
    output [n-1:0] out
    );
    assign out[n-1:1] = in[n-2:0];
    assign out[0] = in[0];
endmodule
