`timescale 1ns/1ps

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

//---SIGNOP command encodings---//
`define SIGNOP_I_TYPE   2'b00
`define SIGNOP_D_TYPE   2'b01
`define SIGNOP_CB_TYPE  2'b10
`define SIGNOP_B_TYPE   2'b11

module SC_Control_tb;
    //---DUT inputs and outputs---//
    wire            Reg2Loc;
    wire            ALUSrc;
    wire            MemtoReg;
    wire            RegWrite;
    wire            MemRead;
    wire            MemWrite;
    wire            Branch;
    wire            Uncondbranch;
    wire    [3:0]   ALUOp;
    wire    [1:0]   SignOp;
    reg     [10:0]  opcode;

    //---Testbench specific variables---//
    integer         errors;
    integer         i;
    integer         j;
    integer         tests;
    reg     [10:0]  rnd;
    reg     [13:0]  got;

    SC_Control dut ( // Device under test
        .Reg2Loc      (Reg2Loc),
        .ALUSrc       (ALUSrc),
        .MemtoReg     (MemtoReg),
        .RegWrite     (RegWrite),
        .MemRead      (MemRead),
        .MemWrite     (MemWrite),
        .Branch       (Branch),
        .Uncondbranch (Uncondbranch),
        .ALUOp        (ALUOp),
        .SignOp       (SignOp),
        .opcode       (opcode)
    );

    //---Expected vector bit order (MSB to LSB)---//
    // {Reg2Loc, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite,
    //  Branch, Uncondbranch, ALUOp[3:0], SignOp[1:0]}
    // A 1'bx in the expected vector means "don't care" (not checked).

    task check(input [10:0] op, input [13:0] exp, input [8*20:1] name);
        integer b;
        begin
            opcode = op;
            #1;
            got = {Reg2Loc, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite,
                   Branch, Uncondbranch, ALUOp, SignOp};
            tests = tests + 1;
            for (b = 0; b < 14; b = b + 1) begin
                // skip don't-care bits; !== also catches x/z on the DUT side
                if (exp[b] !== 1'bx && got[b] !== exp[b]) begin
                    errors = errors + 1;
                    $display("ERROR %0s: opcode=%b got=%b expected=%b (bit %0d)",
                             name, op, got, exp, b);
                end
            end
        end
    endtask

    // Independent "is this opcode supported?" function (explicit masks, no casez)
    function is_supported(input [10:0] op);
        begin
            is_supported =
                (op                 === 11'b10001010000) ||  // AND
                (op                 === 11'b10101010000) ||  // ORR
                (op                 === 11'b10001011000) ||  // ADD
                (op                 === 11'b11001011000) ||  // SUB
                (op[10:1]           === 10'b1001000100)  ||  // ADDIMM
                (op[10:1]           === 10'b1101000100)  ||  // SUBIMM
                (op[10:2]           === 9'b110100101)    ||  // MOVZ
                (op[10:5]           === 6'b000101)       ||  // B
                (op[10:3]           === 8'b10110100)     ||  // CBZ
                (op                 === 11'b11111000010) ||  // LDUR
                (op                 === 11'b11111000000);    // STUR
        end
    endfunction

    initial begin
        $dumpfile("SC_Control.vcd");     // Dumping into vcd
        $dumpvars(0, SC_Control_tb);

        errors = 0;
        tests  = 0;
        opcode = 11'b0;

        //---Fixed-bit opcodes---//
        //                                  R2L  ALUSrc M2R  RegW MemR MemW Br   UBr  ALUOp      SignOp
        check(`OPCODE_LDUR,    {1'bx, 1'b1, 1'b1, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0, `ALU_ADD,   `SIGNOP_D_TYPE}, "LDUR");
        check(`OPCODE_STUR,    {1'b1, 1'b1, 1'bx, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, `ALU_ADD,   `SIGNOP_D_TYPE}, "STUR");
        check(`OPCODE_ADDREG,  {1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, `ALU_ADD,   2'bxx},          "ADDREG");
        check(`OPCODE_SUBREG,  {1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, `ALU_SUB,   2'bxx},          "SUBREG");
        check(`OPCODE_ANDREG,  {1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, `ALU_AND,   2'bxx},          "ANDREG");
        check(`OPCODE_ORRREG,  {1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, `ALU_OR,    2'bxx},          "ORRREG");

        //---Opcodes with don't-care bits: sweep every combination---//
        // NOTE: the `define versions contain '?', so we write the fixed
        // bits out by hand and sweep the don't-care bits with a loop.

        for (i = 0; i < 2; i = i + 1) begin        // ADDIMM: 1 don't-care bit
            check({10'b1001000100, i[0]},
                  {1'bx, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, `ALU_ADD, `SIGNOP_I_TYPE}, "ADDIMM");
        end

        for (i = 0; i < 2; i = i + 1) begin        // SUBIMM: 1 don't-care bit
            check({10'b1101000100, i[0]},
                  {1'bx, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, `ALU_SUB, `SIGNOP_I_TYPE}, "SUBIMM");
        end

        for (i = 0; i < 4; i = i + 1) begin        // MOVZ: 2 don't-care bits
            check({9'b110100101, i[1:0]},
                  {1'bx, 1'b1, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, `ALU_PASSB, `SIGNOP_I_TYPE}, "MOVZ");
        end

        for (i = 0; i < 8; i = i + 1) begin        // CBZ: 3 don't-care bits
            check({8'b10110100, i[2:0]},
                  {1'b1, 1'b0, 1'bx, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, `ALU_PASSB, `SIGNOP_CB_TYPE}, "CBZ");
        end

        for (i = 0; i < 32; i = i + 1) begin       // B: 5 don't-care bits
            check({6'b000101, i[4:0]},
                  {1'bx, 1'bx, 1'bx, 1'b0, 1'b0, 1'b0, 1'bx, 1'b1, 4'bxxxx, `SIGNOP_B_TYPE}, "B");
        end

        //---10 random opcodes that match NO supported opcode---//
        j = 0;
        while (j < 10) begin
            rnd = $urandom;                          // random 11-bit value
            if (!is_supported(rnd)) begin
                check(rnd, 14'b0, "UNDEFINED(random)");  // all outputs must be 0
                j = j + 1;
            end
        end

        //---Summary---//
        if (errors == 0)
            $display("ALL %0d TESTS PASSED", tests);
        else
            $display("%0d ERRORS in %0d TESTS", errors, tests);

        $finish;
    end

endmodule