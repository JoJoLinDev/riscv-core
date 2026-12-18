//---OPCODE command encodings---//
`define OPCODE_ANDREG   11'b10001010000
`define OPCODE_ORRREG   11'b10101010000
`define OPCODE_ADDREG   11'b10001011000
`define OPCODE_SUBREG   11'b11001011000

`define OPCODE_ADDIMM   11'b1001000100?
`define OPCODE_SUBIMM   11'b1101000100?

`define OPCODE_MOVZ     11'b110100101??

`define OPCODE_B        11'b000101?????
`define OPCODE_CBZ      11'b10110100???

`define OPCODE_LDUR     11'b11111000010
`define OPCODE_STUR     11'b11111000000

//---ALU command encodings---//
`define ALU_AND         4'b0000
`define ALU_OR          4'b0001
`define ALU_ADD         4'b0010
`define ALU_SUB         4'b0110
`define ALU_PASSB       4'b0111

//SIGNOP command encodings---//
`define SIGNOP_I_TYPE   2'b00
`define SIGNOP_D_TYPE   2'b01
`define SIGNOP_CB_TYPE  2'b10
`define SIGNOP_B_TYPE   2'b11

module SC_Control(
    output reg       Reg2Loc,
    output reg       ALUSrc,
    output reg       MemtoReg,
    output reg       RegWrite,
    output reg       MemRead,
    output reg       MemWrite,
    output reg       Branch,
    output reg       Uncondbranch,
    output reg [3:0] ALUOp,
    output reg [1:0] SignOp,
    input      [10:0] opcode
);

    always @(*) begin
        // Intitalize all output regs
        Reg2Loc      = 1'b0;
        ALUSrc       = 1'b0;
        MemtoReg     = 1'b0;
        RegWrite     = 1'b0;
        MemRead      = 1'b0;
        MemWrite     = 1'b0;
        Branch       = 1'b0;
        Uncondbranch = 1'b0;
        ALUOp        = 4'b0000;
        SignOp       = 2'b00;

        casez (opcode) // Giant switch statement for the many differnt opcodes
            `OPCODE_ANDREG: begin
                Reg2Loc  = 1'b0;
                ALUSrc   = 1'b0;
                MemtoReg = 1'b0;
                RegWrite = 1'b1;
                ALUOp    = `ALU_AND;
                SignOp   = 2'bxx;
            end

            `OPCODE_ORRREG: begin
                Reg2Loc  = 1'b0;
                ALUSrc   = 1'b0;
                MemtoReg = 1'b0;
                RegWrite = 1'b1;
                ALUOp    = `ALU_OR;
                SignOp   = 2'bxx;
            end

            `OPCODE_ADDREG: begin
                Reg2Loc  = 1'b0;
                ALUSrc   = 1'b0;
                MemtoReg = 1'b0;
                RegWrite = 1'b1;
                ALUOp    = `ALU_ADD;
                SignOp   = 2'bxx;
            end

            `OPCODE_SUBREG: begin
                Reg2Loc  = 1'b0;
                ALUSrc   = 1'b0;
                MemtoReg = 1'b0;
                RegWrite = 1'b1;
                ALUOp    = `ALU_SUB;
                SignOp   = 2'bxx;
            end

            `OPCODE_ADDIMM: begin
                Reg2Loc  = 1'bx;
                ALUSrc   = 1'b1;
                MemtoReg = 1'b0;
                RegWrite = 1'b1;
                ALUOp    = `ALU_ADD;
                SignOp   = `SIGNOP_I_TYPE;
            end

            `OPCODE_SUBIMM: begin
                Reg2Loc  = 1'bx;
                ALUSrc   = 1'b1;
                MemtoReg = 1'b0;
                RegWrite = 1'b1;
                ALUOp    = `ALU_SUB;
                SignOp   = `SIGNOP_I_TYPE;
            end

            `OPCODE_MOVZ: begin
                Reg2Loc  = 1'bx;
                ALUSrc   = 1'b1;
                MemtoReg = 1'b0;
                RegWrite = 1'b1;
                ALUOp    = `ALU_PASSB;
                SignOp   = `SIGNOP_I_TYPE; // Sign extender detects MOVZ from instruction[25:23]
            end

            `OPCODE_B: begin
                Reg2Loc      = 1'bx;
                ALUSrc       = 1'bx;
                MemtoReg     = 1'bx;
                RegWrite     = 1'b0;
                MemRead      = 1'b0;
                MemWrite     = 1'b0;
                Branch       = 1'bx;
                Uncondbranch = 1'b1;
                ALUOp        = 4'bxxxx;
                SignOp       = `SIGNOP_B_TYPE;
            end

            `OPCODE_CBZ: begin
                Reg2Loc  = 1'b1;
                ALUSrc   = 1'b0;
                MemtoReg = 1'bx;
                RegWrite = 1'b0;
                Branch   = 1'b1;
                ALUOp    = `ALU_PASSB;
                SignOp   = `SIGNOP_CB_TYPE;
            end

            `OPCODE_LDUR: begin
                Reg2Loc  = 1'bx;
                ALUSrc   = 1'b1;
                MemtoReg = 1'b1;
                RegWrite = 1'b1;
                MemRead  = 1'b1;
                ALUOp    = `ALU_ADD;
                SignOp   = `SIGNOP_D_TYPE;
            end

            `OPCODE_STUR: begin
                Reg2Loc  = 1'b1;
                ALUSrc   = 1'b1;
                MemtoReg = 1'bx;
                RegWrite = 1'b0;
                MemWrite = 1'b1;
                ALUOp    = `ALU_ADD;
                SignOp   = `SIGNOP_D_TYPE;
            end

            default: begin // Default case sets all zeros
                Reg2Loc      = 1'b0;
                ALUSrc       = 1'b0;
                MemtoReg     = 1'b0;
                RegWrite     = 1'b0;
                MemRead      = 1'b0;
                MemWrite     = 1'b0;
                Branch       = 1'b0;
                Uncondbranch = 1'b0;
                ALUOp        = 4'b0000;
                SignOp       = 2'b00;
            end
        endcase
    end

endmodule