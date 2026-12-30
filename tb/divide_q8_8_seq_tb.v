`timescale 1ns/1ns

module testbench;

    reg Clock;
    reg [15:0] X;
    reg [1:0]  Z;
    wire [15:0] Y;

    // Instantiate DUT
    divide_q8_8_seq dut (.Clock(Clock), .X(X), .Z(Z), .Y(Y));

    // Clock generation
    always #5 Clock = ~Clock;

    // Stimulus
    initial begin
        $fsdbDumpfile("divide_q8_8_seq.fsdb");
        $fsdbDumpvars();

        Clock = 0;
        X   = 0;
        Z   = 0;

        // -------- X = 0.5 --------
        X = 16'd128; Z = 2'b00; #10;
        X = 16'd128; Z = 2'b01; #10;
        X = 16'd128; Z = 2'b10; #10;
        X = 16'd128; Z = 2'b11; #10;

        // -------- X = 1.0 --------
        X = 16'd256; Z = 2'b00; #10;
        X = 16'd256; Z = 2'b01; #10;
        X = 16'd256; Z = 2'b10; #10;
        X = 16'd256; Z = 2'b11; #10;

        // -------- X = 1.5 --------
        X = 16'd384; Z = 2'b00; #10;
        X = 16'd384; Z = 2'b01; #10;
        X = 16'd384; Z = 2'b10; #10;
        X = 16'd384; Z = 2'b11; #10;

        // -------- X = 2.0 --------
        X = 16'd512; Z = 2'b00; #10;
        X = 16'd512; Z = 2'b01; #10;
        X = 16'd512; Z = 2'b10; #10;
        X = 16'd512; Z = 2'b11; #10;

        // -------- X = 2.5 --------
        X = 16'd640; Z = 2'b00; #10;
        X = 16'd640; Z = 2'b01; #10;
        X = 16'd640; Z = 2'b10; #10;
        X = 16'd640; Z = 2'b11; #10;

        // -------- X = 3.0 --------
        X = 16'd768; Z = 2'b00; #10;
        X = 16'd768; Z = 2'b01; #10;
        X = 16'd768; Z = 2'b10; #10;
        X = 16'd768; Z = 2'b11; #10;

        // -------- X = 4.0 --------
        X = 16'd1024; Z = 2'b00; #10;
        X = 16'd1024; Z = 2'b01; #10;
        X = 16'd1024; Z = 2'b10; #10;
        X = 16'd1024; Z = 2'b11; #10;

        #20;
        $finish;
    end

endmodule
