module RegisterFile(
    output wire [63:0]  BusA,
    output wire [63:0]  BusB,
    input wire  [63:0]  BusW,
    input wire  [4:0]   RA,
    input wire  [4:0]   RB,
    input wire  [4:0]   RW,
    input wire          RegWr,
    input wire          Clk
);
    reg [63:0]  mem [0:31];
    reg [63:0]  readOutA; // Temp reg to store values in always block
    reg [63:0]  readOutB;

    always @(posedge Clk) begin
        if (RegWr && (RW != 5'd31)) // Blocks writes to Reg 31/XZR
            mem[RW] <= BusW; // Non-blocking write
    end

    always @(*) begin
        if (RA == 5'd31) // Read for BusA
            readOutA = 64'd0;
        else
            readOutA = mem[RA];

        if (RB == 5'd31) // Read for BusB
            readOutB = 64'd0;
        else
            readOutB = mem[RB]; 
    end

    assign #3 BusA = readOutA; // Load temp regs into actual outputs
    assign #3 BusB = readOutB;

endmodule