`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.09.2026 19:53:03
// Design Name: 
// Module Name: alu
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


module alu
    #(parameter int n = 8)
    (input [3:0] op_sel,
    input [n-1:0] op_a,
    input [n-1:0] op_b,
    output logic [n-1:0] result,
    
    input logic [3:0] flags_i,
    output logic [3:0] flags_o
    );
    logic [n-1:0] add_r, sub_r, and_r, or_r, xor_r, inv_r, shl_r, shr_r, sal_r, sar_r, rlc_r, rrc_r, neg_r;
    logic add_c, sub_c, rlc_c, rrc_c;
    
    typedef enum logic [3:0] {ADD, SUB, AND_AB, OR_AB, XOR_AB, SHL, SHR, SHIFT_AR_L, SHIFT_AR_R, RLC_A, RRC_A, FLIP_A, NEG_A, ALU_PASS_A, ALU_PASS_B} op_t;
    typedef enum logic [1:0] {FLAG_C, FLAG_Z, FLAG_OV, FLAG_EQ} flags_t;
    

    ripple_carry_adder #(8) ADD8 (
        .A (op_a), 
        .B (op_b),
        .Cin (1'b0),
        .Cout (add_c),
        .S (add_r)
    );

    substractor #(8) SUB8(
        .A (op_a),
        .B (op_b),
        .Cin (1'b1),
        .Cout (sub_c),
        .S (sub_r)
    );

    and8 #(8) AND8(
        .a (op_a),
        .b (op_b),
        .out (and_r)
    );
    
    or8 #(8) OR8(
        .a (op_a),
        .b (op_b),
        .out (or_r)
    );
    
    xor8 #(8) XOR8(
        .a (op_a),
        .b (op_b),
        .out (xor_r)
    );

    inv8 #(8) INV8(
        .in (op_a),
        .out (inv_r)
    );
    
    neg #(8) NEG8(
        .in (op_a),
        .out (neg_r)
    );

    shl8 #(8) SHL8(
        .in (op_a),
        .out (shl_r)
    );

    shr8 #(8) SHR8(
        .in (op_a),
        .out (shr_r)
    );
    
    sal #(8) SAL8(
        .in (op_a),
        .out (sal_r)
    );

    sar #(8) SAR8(
        .in (op_a),
        .out (sar_r)
    );
    
    rlc #(8) RLC8(
        .in (op_a),
        .c_in (flags_i[FLAG_C]),
        .out (rlc_r),
        .c_out (rlc_c)
    );
    
    rrc #(8) RRC8(
        .in (op_a),
        .c_in (flags_i[FLAG_C]),
        .out (rrc_r),
        .c_out (rrc_c)
    );

    always_comb begin
        flags_o = flags_i;           // keep flags by default
        case (op_sel)
            ADD: begin
                result = add_r;
                flags_o[FLAG_C]  = add_c;
                flags_o[FLAG_OV] = (op_a[n-1] == op_b[n-1]) &&
                                   (result[n-1] != op_a[n-1]);
            end
            SUB: begin
                result = sub_r;
                flags_o[FLAG_C]  = sub_c;    // 1 = no borrow
                flags_o[FLAG_OV] = (op_a[n-1] != op_b[n-1]) &&
                                   (result[n-1] != op_a[n-1]);
                flags_o[FLAG_EQ] = (op_a == op_b);
            end
            
            AND_AB: result = and_r;
            OR_AB:  result = or_r;
            XOR_AB: result = xor_r;
            
            SHL: result = shl_r; 
            SHR: result = shr_r; 
            
            SHIFT_AR_L: result = sal_r;
            SHIFT_AR_R: result = sar_r;

            RLC_A: begin
                result = rlc_r;
                flags_o[FLAG_C]  = rlc_c;
            end
            RRC_A: begin
                result = rrc_r;
                flags_o[FLAG_C]  = rrc_c;
            end

            FLIP_A: result = inv_r;
            NEG_A: begin
                result = neg_r;
                flags_o[FLAG_OV] = (op_a[n-1] == result[n-1] != '0);
            end
            ALU_PASS_A: result = op_a;
            ALU_PASS_B: result = op_b;

        endcase
        flags_o[FLAG_Z] = (result == '0);
    end
endmodule

