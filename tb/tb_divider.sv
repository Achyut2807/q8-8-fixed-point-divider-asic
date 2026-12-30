// Independent integer-division oracle, with one pending transaction.
`timescale 1ns/1ps
module tb_divider;
  reg Clock = 0;
  reg [15:0] X;
  reg [1:0] Z;
  wire [15:0] Y;
  divide_q8_8_seq dut (.Clock(Clock), .X(X), .Z(Z), .Y(Y));
  always #5 Clock = ~Clock;

  integer checked = 0, errors = 0, truncated = 0;
  integer counts [0:3];
  integer i, k, seed, random_word, divisor;
  reg [15:0] previous, expected;
  reg [1:0] previous_z;
  reg pending = 0;

  // Optional short trace for the documentation, kept in the private build directory.
  initial begin
    if ($test$plusargs("TRACE")) begin
      $dumpfile("startup.vcd");
      $dumpvars(0,Clock,X,Z,Y);
      #59;
      $dumpoff;
    end
  end

  // Drive at time zero or falling edge. Sample after both nonblocking updates.
  task automatic cycle(input reg [15:0] value, input reg [1:0] sel);
    begin
      X = value;
      Z = sel;
      @(posedge Clock);
      #1;
      if ($time < 60)
        $display("TRACE edge=%0d X=%04h Z=%0d Y=%04h",($time-6)/10,X,Z,Y);
      if (!pending) begin
        if (Y !== 16'hxxxx) $fatal(1,"Expected uninitialized four-state output");
      end else begin
        checked = checked + 1;
        counts[previous_z] = counts[previous_z] + 1;
        if (Y !== expected) begin
          if (errors < 5)
            $display("Mismatch X=%h Z=%d expected=%h got=%h",previous,previous_z,expected,Y);
          errors = errors + 1;
        end
      end
      previous = value;
      previous_z = sel;
      case (sel)
        0: divisor = 1;
        1: divisor = 2;
        2: divisor = 4;
        3: divisor = 8;
      endcase
      expected = value / divisor;
      if (value % divisor != 0) truncated = truncated + 1;
      pending = 1;
      @(negedge Clock);
    end
  endtask

  initial begin
    for (k=0; k<4; k=k+1) counts[k]=0;
    // First six captures also supply the annotated timing diagram.
    cycle(16'h0180,0);
    cycle(16'h0181,1);
    cycle(16'hffff,2);
    cycle(16'h0007,3);
    cycle(16'h0000,0);
    cycle(16'h0200,1);
    // Replay all 28 original stimulus pairs.
    for (i=1; i<=8; i=i+1)
      if (i != 7)
        for (k=0; k<4; k=k+1) cycle(i*128,k);
    for (k=0; k<4; k=k+1) begin
      cycle(0,k);
      cycle(16'hffff,k);
      cycle(1,k);
      cycle(16'h00ff,k);
      cycle(16'h8001,k);
    end
    // All 262,144 legal input combinations, then back-to-back random traffic.
    for (i=0; i<65536; i=i+1)
      for (k=0; k<4; k=k+1) cycle(i,k);
    seed = 32'h001d1a1d;
    for (i=0; i<4096; i=i+1) begin
      random_word = $random(seed);
      cycle(random_word[15:0],random_word[17:16]);
    end
    cycle(0,0); // Drain the last transaction. This extra zero has no remainder.
    $display("Checked=%0d errors=%0d discarded_nonzero=%0d",checked,errors,truncated);
    for (k=0; k<4; k=k+1) begin
      $display("Z=%0d checked=%0d",k,counts[k]);
      if (counts[k] < 65536) $fatal(1,"Incomplete selector coverage");
    end
    if (errors || checked != 266294) $fatal(1,"Regression failed");
    $display("TB_RESULT: PASS");
    $finish;
  end
endmodule
