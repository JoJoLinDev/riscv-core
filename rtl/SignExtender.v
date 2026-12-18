//---SignOp Encodings---//
`define Itype 2'b00
`define Dtype 2'b01
`define CBtype 2'b10
`define Btype 2'b11

module SignExtender(
    output reg [63:0] SignExOut,
    input      [25:0] Instruction,
    input      [1:0]  SignOp
);

    always @(*) begin // Run on any change in inputs
        case (SignOp)
            `Itype: begin
                if (Instruction[25:23] == 3'b101) // MOVZ: imm16 shifted left by hw*16
                    SignExOut = {48'b0, Instruction[20:5]} << (Instruction[22:21] * 16);
                else
                    SignExOut = {{52{1'b0}}, Instruction[21:10]}; // Total bits should add up to 64
            end
            `Dtype: SignExOut = {{55{Instruction[20]}}, Instruction[20:12]};
            `CBtype: SignExOut = {{43{Instruction[23]}}, {Instruction[23:5], 2'b00}}; // Two concatenations for shifting and extending
            `Btype: SignExOut = {{36{Instruction[25]}}, {Instruction[25:0], 2'b00}};
            default: SignExOut = 64'b0; // Default all zeros to indicate issues, watch out if the actual answer is actually all zeros
        endcase
    end
endmodule