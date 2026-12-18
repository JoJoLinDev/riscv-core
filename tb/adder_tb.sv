module adder_tb;
    logic [31:0] a, b, y;

    adder dut(
        .a(a),
        .b(b),
        .y(y)
    );

    initial begin
        $dumpfile("adder.vcd");
        $dumpvars(0, adder_tb);

        a = 5; b = 7; #10;
        if (y !== 12)   $display("FAIL: got %0d", y);
        else            $display("PASS: 5 + 7 = %0d", y);

        a = 32'hFFFFFFFF; b = 1; #10;
        if (y !== 0)   $display("FAIL: overflow gave %h", y);
        else            $display("PASS: overflow wraps to 0");

        $finish;
    end
endmodule