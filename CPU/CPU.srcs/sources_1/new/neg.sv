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

    ripple_carry_adder #(n) NEGATE (
        .A (~in), 
        .B (1'b1),
        .Cin (1'b0),
        .Cout ( ),
        .S (out)
    );
    
endmodule
