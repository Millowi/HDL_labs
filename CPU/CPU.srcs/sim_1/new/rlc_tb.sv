`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 20.11.2026 18:34:55
// Design Name: 
// Module Name: rlc_tb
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


module rlc_tb(
    );
    logic [7:0] in;
    logic [7:0] out;
    logic carry;
    
    assign in = 8'b00010011;
    
    rrc #(8) RLC(
    .in (in),
    .out (out),
    .carry (carry)
    );
    
endmodule
