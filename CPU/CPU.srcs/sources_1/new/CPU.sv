`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.11.2026 16:22:14
// Design Name: 
// Module Name: cpu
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


module cpu(
    input  logic        clk, rst,
    output logic [7:0]  instr_addr,   // to instruction memory
    input  logic [13:0] instr_data,   // from instruction memory
    
    output logic [7:0]  dmem_rd_addr,
    input  logic [7:0]  dmem_rdata,
    output logic [7:0]  dmem_wr_addr,
    output logic [7:0]  dmem_wdata,
    output logic        dmem_rw,
    
    output logic        halted);

    logic [7:0]  pc, pc_next;           // program counter    ????
    logic [13:0] ir;                    // instruction register
    logic [7:0]  a;                     // accumulator
    logic [7:0]  r [0:7];               // register file R0..R7
    logic [3:0]  flags, res_flags, alu_flags;      // flags register {EQ, OV, Z, C}   ????
    logic [7:0]  sp;                    // stack pointer
    logic [7:0]  op_b, res, pc_target;  //internal: values passed from one state to the next
    logic [7:0]  alu_result;            // ????
    logic [7:0]  b_value;               // ????

    typedef enum logic [1:0] {FETCH, DECODE, EXECUTE, WRITEBACK} state_t;
    state_t state, state_next;
    
                              
    typedef enum logic [3:0] {ADD, SUB, AND_AB, OR_AB, XOR_AB, SHL, SHR, SHIFT_AR_L, SHIFT_AR_R, RLC_A, RRC_A, FLIP_A, NEG_A, ALU_PASS_A, ALU_PASS_B} alu_op_t; // !!!!
    typedef enum logic [2:0] {SRC_ZERO, SRC_REG, SRC_MEM, SRC_DIR, SRC_ONE, SRC_PC} b_src_t;
    typedef enum logic [1:0] {DST_A, DST_R0, DST_R} dest_t;
    typedef enum logic {RD_A, RD_SP} rd_sel_t;
    
    typedef enum logic [1:0] {FLAG_C, FLAG_Z, FLAG_OV, FLAG_EQ} flags_t; // ????
    
    // state register
    always_ff @(posedge clk or posedge rst) begin : state_reg
        if (rst) state <= FETCH;
        else     state <= state_next;
    end : state_reg

    // next-state logic
    always_comb begin : next_state_logic
        case (state)
            FETCH:     state_next = DECODE;
            DECODE:    state_next = EXECUTE;
            EXECUTE:   state_next = WRITEBACK;
            WRITEBACK: state_next = halted ? WRITEBACK : FETCH; // ???? was halt
            default:   state_next = FETCH;
        endcase
    end : next_state_logic


    assign instr_addr = pc; // FETCH =============================================================
    

    // DECODE ====================================================================================
    
    
    
    // instruction fields, used by separate blocks
   /* typedef enum logic [5:0] {Add_A_R, Add_A_Mem, Add_A_Dir, Sub_A_R, Sub_A_Mem, Sub_A_Dir, IncA, DecA, ShiftArithR, ShiftArithL, ShiftA_R, ShiftA_L, RRC, RLC, And_A_R, 
                              OR_A_R, XOR_A_R, FlipA, NegA, Jmp, JmpZ, JmpOV, JmpC, Jmp_rel, JmpEQ, ClearZ, ClearOV, ClearC, ClearACC, LoadPC, SavePC, Load_A_Mem, Store_A_Mem, 
                              Load_R0_Dir, Load_R0_Mem, Load_A_R, Load_R_A, Load_Ind_A, PUSH, POP, NOP, HALT} opcode_t; // !!!! should rewrite*/
    typedef enum logic [5:0] {
        Add_A_R     = 6'b000000,
        Add_A_Mem   = 6'b000001,
        Add_A_Dir   = 6'b000010,
        Sub_A_R     = 6'b000011,
        Sub_A_Mem   = 6'b000100,
        Sub_A_Dir   = 6'b000101,
        IncA        = 6'b000110,
        DecA        = 6'b000111,
        ShiftArithR = 6'b001000,
        ShiftArithL = 6'b001001,
        ShiftA_R    = 6'b001010,
        ShiftA_L    = 6'b001011,
        RRC         = 6'b001100,
        RLC         = 6'b001101,
        And_A_R     = 6'b001110,
        OR_A_R      = 6'b001111,
        XOR_A_R     = 6'b010000,
        FlipA       = 6'b010001,
        NegA        = 6'b010010,
        Jmp         = 6'b010011,
        JmpZ        = 6'b010100,
        JmpOV       = 6'b010101,
        JmpC        = 6'b010110,
        Jmp_rel     = 6'b010111,
        JmpEQ       = 6'b011000,
        ClearZ      = 6'b011001,
        ClearOV     = 6'b011010,
        ClearC      = 6'b011011,
        ClearACC    = 6'b011100,
        LoadPC      = 6'b011101,
        SavePC      = 6'b011110,
        Load_A_Mem  = 6'b011111,
        Store_A_Mem = 6'b100000,
        Load_R0_Dir = 6'b100001,
        Load_R0_Mem = 6'b100010,
        Load_A_R    = 6'b100011,
        Load_R_A    = 6'b100100,
        Load_Ind_A  = 6'b100101,
        PUSH        = 6'b111100,
        POP         = 6'b111101,
        NOP         = 6'b111110,
        HALT        = 6'b111111
    } opcode_t;
    opcode_t opcode;

    logic [7:0] operand;
    assign opcode  = opcode_t'(ir[13:8]);   // -> decoder, next PC
    assign operand = ir[7:0];               // -> B mux, addresses

    typedef struct packed {
        alu_op_t  alu_op;     // ALU operation
        b_src_t   b_src;      // source of operand B
        dest_t    dest;       // where the result is written
        logic     upd_flags;  // write ALU flags to flags register
        rd_sel_t  rd_sel;     // data memory read address
        logic     mem_we;     // data memory write
        logic     sp_inc;     // SP <- SP + 1
        logic     sp_dec;     // SP <- SP - 1
        logic     wr_at_sp;     // !!!!!!!!!!!!!!!!!
        logic     halt;
    } ctrl_t;
    ctrl_t ctrl;

    // Datapath ----------------------------------------------------------------------------------

    // operand B: input multiplexer of the ALU
    always_comb begin : operand_b_mux
        case (ctrl.b_src)
            SRC_REG:  b_value = r[operand[2:0]];  // register file
            SRC_MEM:  b_value = dmem_rdata;       // data memory
            SRC_DIR:  b_value = operand;          // constant
            SRC_ONE:  b_value = 8'd1;             // IncA, DecA
            SRC_PC:   b_value = pc;               // SavePC
            default:  b_value = '0;               // ClearACC
        endcase
    end : operand_b_mux

    // data memory read address
    always_comb begin : dmem_read_address
        case (ctrl.rd_sel)
            RD_A:    dmem_rd_addr = a;           // Load_Ind_A
            RD_SP:   dmem_rd_addr = sp - 1'b1;   // POP
            default: dmem_rd_addr = operand;     // Mem[operand]
        endcase
    end : dmem_read_address

    // data memory write address and data
    assign dmem_wr_addr = ctrl.wr_at_sp ? sp : operand;  // PUSH : Store
    assign dmem_wdata   = a;
    // -------------------------------------------------------------------------------------------


    
    // ALU result to accumulator, flags are updated
    task automatic alu_to_a(input alu_op_t f, input b_src_t src,
                            inout ctrl_t c);
        c.alu_op    = f;
        c.b_src     = src;
        c.dest      = DST_A;
        c.upd_flags = 1'b1;
    endtask
    // data move: source to destination, flags are kept
    task automatic move(input b_src_t src, input dest_t dst,
                        inout ctrl_t c);
        c.alu_op = (dst == DST_R) ? ALU_PASS_A : ALU_PASS_B;
        c.b_src  = src;
        c.dest   = dst;
    endtask

    always_comb begin : decoder
        ctrl = '0;                     // default: do nothing
        case (opcode)
            Add_A_R:     alu_to_a(ADD, SRC_REG, ctrl);
            Add_A_Mem:   alu_to_a(ADD, SRC_MEM, ctrl);
            Add_A_Dir:   alu_to_a(ADD, SRC_DIR, ctrl);
            IncA:        alu_to_a(ADD, SRC_ONE, ctrl);
            Sub_A_R:     alu_to_a(SUB, SRC_REG, ctrl);
            Sub_A_Mem:   alu_to_a(SUB, SRC_MEM, ctrl);
            Sub_A_Dir:   alu_to_a(SUB, SRC_DIR, ctrl);
            DecA:        alu_to_a(SUB, SRC_ONE, ctrl);
            ShiftArithR: alu_to_a(SHIFT_AR_R, SRC_DIR, ctrl);
            ShiftArithL: alu_to_a(SHIFT_AR_L, SRC_DIR, ctrl);
            ShiftA_R:    alu_to_a(SHR, SRC_DIR, ctrl);
            ShiftA_L:    alu_to_a(SHL, SRC_DIR, ctrl);
            RRC:         alu_to_a(RRC_A, SRC_DIR, ctrl);
            RLC:         alu_to_a(RLC_A, SRC_DIR, ctrl);
            And_A_R:     alu_to_a(AND_AB, SRC_REG, ctrl);
            OR_A_R:      alu_to_a(OR_AB, SRC_REG, ctrl);
            XOR_A_R:     alu_to_a(XOR_AB, SRC_REG, ctrl);
            FlipA:       alu_to_a(FLIP_A, SRC_DIR, ctrl);
            NegA:        alu_to_a(NEG_A, SRC_DIR, ctrl);
            
            //jumps are done in other place I believe, okay no I need to put logic here too like pc = pc_next?, actually no, they are written alr
            
            ClearZ:      flags[FLAG_Z] = 0;
            ClearOV:     flags[FLAG_OV] = 0;
            ClearC:      flags[FLAG_C] = 0;
            ClearACC:    a = 0;
            LoadPC:      a = pc;
            SavePC:      move(SRC_PC, DST_A,  ctrl);
            Load_A_Mem:  move(SRC_MEM, DST_A,  ctrl);
            Load_R0_Dir: move(SRC_DIR, DST_R0, ctrl);
            Load_R0_Mem: move(SRC_MEM, DST_R0, ctrl);
            Load_A_R:    move(SRC_REG, DST_A, ctrl);
            Load_R_A:    move(SRC_DIR, DST_R, ctrl);  // SRC_DIR is not used
            Load_Ind_A:  begin
                ctrl.rd_sel = RD_A;
                move(SRC_MEM, DST_A, ctrl);
            end
            Store_A_Mem: ctrl.mem_we = 1'b1;
            PUSH: begin
                ctrl.mem_we = 1'b1;
                ctrl.wr_at_sp = 1'b1; // !!!!!!!!!!!!!!!
                ctrl.sp_inc = 1'b1;
            end
            POP: begin
                ctrl.rd_sel = RD_SP;
                ctrl.sp_dec = 1'b1;
                move(SRC_MEM, DST_A, ctrl);
            end
            HALT:        ctrl.halt = 1'b1;
            default: ;                 // NOP, jumps
        endcase
    end : decoder
    

    // ==========================================================================================
    
    
    
    // EXECUTE ==================================================================================
    // take the jump when cond is 1
    task automatic jump_if(input logic       cond,
                           input logic [7:0] target,
                           inout logic [7:0] next);
        if (cond) next = target;

    endtask

    always_comb begin : next_pc_logic
        pc_next = pc + 1'b1;                 // default: next instruction
        case (opcode)
            Jmp:     jump_if(1'b1,           operand,      pc_next);
            JmpZ:    jump_if(flags[FLAG_Z],  operand,      pc_next);
            JmpOV:   jump_if(flags[FLAG_OV], operand,      pc_next);
            JmpC:    jump_if(flags[FLAG_C],  operand,      pc_next);
            Jmp_rel: jump_if(1'b1,           pc + operand, pc_next);
            JmpEQ:   jump_if(flags[FLAG_EQ], operand,      pc_next);
            LoadPC:  jump_if(1'b1,           a,            pc_next);
            HALT:    pc_next = pc;           // stay here
            default: ;
        endcase
    end : next_pc_logic
    
    
    alu #(.n(8)) u_alu (
        .op_a    (a),
        .op_b    (op_b),
        .op_sel  (ctrl.alu_op),
        .flags_i (flags),
        .result  (alu_result),
        .flags_o (alu_flags));
    // ==========================================================================================

    always_ff @(posedge clk or posedge rst) begin : datapath_regs
        if (rst) begin
            pc <= '0;
            ir <= '0;
            //...
            a <= '0;
            op_b <= '0;
            res <= '0;
            pc_target <= '0;
            //pc_next <= '0;
            //r <= '0;
            sp <= '0;
            flags <= '0;
            res_flags <= '0;
            //alu_flags <= '0;
            //alu_result <= '0;
            //b_value <= '0;
        end else begin
            case (state)
                FETCH:   ir <= instr_data;    // IR <- IM[PC]
                DECODE:  op_b <= b_value;     // operand B for the ALU   
                EXECUTE: begin
                    res       <= alu_result;   // ALU result
                    res_flags <= alu_flags;    // new flags
                    pc_target <= pc_next;      // next PC or jump target
                end
                WRITEBACK: begin
                    case (ctrl.dest)
                        DST_A:   a <= res;
                        DST_R0:  r[0] <= res;
                        DST_R:   r[operand[2:0]] <= res;
                        default: ;
                    endcase
                    if (ctrl.upd_flags) flags <= res_flags;
                    if (ctrl.sp_inc)    sp <= sp + 1'b1;
                    if (ctrl.sp_dec)    sp <= sp - 1'b1;
                    pc <= pc_target;
                end
                default: ;
            endcase
        end
    end : datapath_regs

    assign dmem_rw = (state == WRITEBACK) && ctrl.mem_we; //WRITEBACK
    assign halted = ctrl.halt; // ???
endmodule
