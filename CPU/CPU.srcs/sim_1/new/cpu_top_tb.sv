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


module cpu_top_tb;
    logic clk = 1'b0;
    logic rst, halted;
    int   errors = 0;
    
    cpu_top dut (.CLK100MHZ(clk), .rst(rst), .halted(halted));
    
    always #5 clk = ~clk;          // 100 MHz clock
    
    task automatic reset_cpu(input int cycles = 2);
        rst = 1'b1;
        repeat (cycles) @(posedge clk);
        #1 rst = 1'b0;
    endtask
    
    task automatic run_until_halt(input int max_cycles,
                                  output int cycles);
        cycles = 0;
        while (!halted && cycles < max_cycles) begin
            @(posedge clk);
            cycles++;
        end
    endtask
    
    task automatic check(input string name,
                         input logic [7:0] actual, expected);
        if (actual !== expected) begin
            $error("%s = %0d, expected %0d", name, actual, expected);
            errors++;
        end
    endtask
    
    initial begin
        int cycles;
        reset_cpu();
        run_until_halt(1000, cycles);
        check("PC",     dut.CPU.pc,           8'd19);
        check("A",      dut.CPU.a,            8'd1);
        check("R0",     dut.CPU.r[0],         8'd24);
        check("SP",     dut.CPU.sp,           8'd0);
        check("Mem[0]", dut.u_dmem.Mem_data[0], 8'd1);
        check("Mem[1]", dut.u_dmem.Mem_data[1], 8'd13);
        check("Mem[16]", dut.u_dmem.Mem_data[16], 8'd1);
        $finish;
    end
endmodule : cpu_top_tb
