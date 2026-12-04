`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.11.2026 18:29:33
// Design Name: 
// Module Name: rlc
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


module rlc
    #(parameter int n = 8)
    (input  [n-1:0] in,
    input   c_in,
    output  [n-1:0] out,
    output  c_out
    );
    assign out[n-1:1] = in[n-2:0];
    assign out[0] = c_in;
    assign c_out = in[n-1];
endmodule
