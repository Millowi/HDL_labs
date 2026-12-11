`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.12.2026 11:51:15
// Design Name: 
// Module Name: cpu_top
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


module cpu_top(
    input  logic CLK100MHZ, rst,
    output logic halted);
    
    logic [7:0] instr_addr, rd_addr, wdata, wr_addr, rdata;
    logic [13:0] instr_data;
    logic rw;
    
    InstMem #(.BitWidth(8), .InstructionWidth(14)) u_imem (
        .address (instr_addr),
        .data    (instr_data));

    Mem #(.BitWidth(8)) u_dmem (
        .RdAddress  (rd_addr),
        .Data_in    (wdata),
        .WrtAddress (wr_addr),
        .clk        (CLK100MHZ),
        .RW         (rw),
        .rst        (rst),
        .Data_Out   (rdata));
    
    cpu CPU (
        .clk            (CLK100MHZ), 
        .rst            (rst),
        .instr_addr     (instr_addr),
        .instr_data     (instr_data),
        .dmem_rd_addr   (rd_addr),
        .dmem_rdata     (rdata),
        .dmem_wr_addr   (wr_addr),
        .dmem_wdata     (wdata),
        .dmem_rw        (rw),
        .halted         (halted));
endmodule
