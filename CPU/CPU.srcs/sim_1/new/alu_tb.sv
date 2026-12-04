`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04.12.2026 18:07:02
// Design Name: 
// Module Name: alu_tb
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


module alu_tb(
    );
    typedef enum logic [3:0] {ADD, SUB, AND_AB, OR_AB, XOR_AB, SHL, SHR, SHIFT_AR_L, SHIFT_AR_R, RLC_A, RRC_A, FLIP_A, NEG_A, ALU_PASS_A, ALU_PASS_B} alu_op_t;
    
    alu_op_t op_sel;
    logic [8-1:0] op_a;
    logic [8-1:0] op_b;
    logic [8-1:0] result_tb;
    
    logic [3:0] flags_i;
    logic [3:0] flags_o;
    
    int errors = 0;
    
    alu #(8) ALU(
        .op_sel     (op_sel),
        .op_a       (op_a),
        .op_b       (op_b),
        .result     (result_tb),
        .flags_i    (flags_i),
        .flags_o    (flags_o)        
    );
    
    task automatic check_alu(input alu_op_t op,
        input logic [7:0] a, b,
        input logic [3:0] f_in,
        input logic [7:0] exp_res,
        input logic [3:0] exp_flags);
            op_sel = op; op_a = a; op_b = b; flags_i = f_in;
            #1;   
        // task may wait: let the logic settle
        if (result_tb !== exp_res || flags_o !== exp_flags) begin
                $error("%s %0d, %0d: result=%0d flags=%b",
                       op.name(), a, b, result_tb, flags_o);
                errors++;
        end
    endtask
    
    initial begin
        //         op         A     B       flags   result   flags
        //                                  EQOVZC           EQOVZC
        check_alu(ADD,      8'd127, 8'd1,  4'b0000, 8'd128, 4'b0100);
        check_alu(ADD,      8'd255, 8'd1,  4'b0000, 8'd0,   4'b0011);
        check_alu(SUB,      8'd5,   8'd5,  4'b0000, 8'd0,   4'b1011);
        check_alu(SUB,      8'd0,   8'd1,  4'b0000, 8'd255, 4'b0000);
        check_alu(SUB,      8'h80,  8'd1,  4'b0000, 8'h7F,  4'b0101);
        check_alu(NEG_A,    8'h80,  8'd0,  4'b0000, 8'h80,  4'b0100);
        check_alu(RLC_A,    8'h00,  8'd0,  4'b0001, 8'h01,  4'b0000);
        check_alu(RLC_A,    8'h80,  8'd0,  4'b0000, 8'h00,  4'b0011);
        check_alu(RRC_A,    8'h00,  8'd0,  4'b0001, 8'h80,  4'b0000);
        check_alu(RRC_A,    8'h01,  8'd0,  4'b0000, 8'h00,  4'b0011);
        check_alu(SHIFT_AR_L,8'h05, 8'd0,  4'b0000, 8'h0A,  4'b0000);
        check_alu(SHIFT_AR_R,8'hA0, 8'd0,  4'b0000, 8'hD0,  4'b0000);
    end
endmodule
