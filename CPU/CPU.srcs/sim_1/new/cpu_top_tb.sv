`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.12.2026 12:14:26
// Design Name: 
// Module Name: cpu_top_tb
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


module cpu_top_tb(
    );
    logic clock = 0;
    logic reset = 0;

    cpu_top CPU(
        .clk (clock),
        .rst (reset),
        .halted ()
    );

    initial begin
        #10;
        reset = 1;
        #10;
        reset = 0;
        for (int i = 0; i <= 300; i++) begin
            #20;
            clock = !clock;
        end
    end
    
endmodule
