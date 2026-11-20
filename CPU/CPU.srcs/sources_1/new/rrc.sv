`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.11.2026 18:29:33
// Design Name: 
// Module Name: rrc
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


module rrc
    #(parameter int n = 8)
    (input [n-1:0] in,
    output [n-1:0] out,
    output carry
    );
    assign out[n-2:0] = in[n-1:1];
    assign out[n-1] = in[0];
    assign carry = in[0];
endmodule
