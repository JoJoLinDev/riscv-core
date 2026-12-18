module NextPClogic (
    output reg [63:0] NextPC,
    input      [63:0] CurrentPC,
    input      [63:0] SignExtImm64,
    input             Branch,
    input             ALUZero,
    input             Uncondbranch
);
    always @(*) begin
        if (Uncondbranch || (Branch && ALUZero)) begin 
            NextPC = CurrentPC + SignExtImm64; // Branch to different address
        end
        
        else begin
            NextPC = CurrentPC + 4; // Next line instruction
        end
    end

endmodule
