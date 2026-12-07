`timescale 1ps/1ps
module tb;
  reg clk;
  reg rst;
  reg [7:0] dividend;
  reg [7:0] divisor;
  reg sign;
  reg opn_valid;
  wire res_valid;
  reg res_ready;
  wire [15:0] result;
  verified_radix2_div dut(
    .clk(clk),
    .rst(rst),
    .dividend(dividend),
    .divisor(divisor),
    .sign(sign),
    .opn_valid(opn_valid),
    .res_valid(res_valid),
    .res_ready(res_ready),
    .result(result)
  );
  integer k, cyc;
  reg [31:0] rnd;
  task run_div(input [7:0] dvnd, input [7:0] dvsr, input sgn, input reenter, input integer hold_ready);
    begin
      dividend = dvnd;
      divisor = dvsr;
      sign = sgn;
      opn_valid = 1'b1;
      res_ready = 1'b0;
      #5; clk = 1'b1; #5; clk = 1'b0;
      opn_valid = reenter;
      for (cyc = 0; cyc < 16 && !res_valid; cyc = cyc + 1) begin
        if (cyc == 2) opn_valid = 1'b0;
        #5; clk = 1'b1; #5; clk = 1'b0;
      end
      opn_valid = 1'b0;
      repeat (hold_ready) begin
        #5; clk = 1'b1; #5; clk = 1'b0;
      end
      res_ready = 1'b1;
      #5; clk = 1'b1; #5; clk = 1'b0;
      res_ready = 1'b0;
      #5; clk = 1'b1; #5; clk = 1'b0;
    end
  endtask
  initial begin
    $dumpfile("__VCD__");
    rnd = __SEED__;
    clk = 1'b0;
    rst = 1'b1;
    dividend = 8'd0;
    divisor = 8'd1;
    sign = 1'b0;
    opn_valid = 1'b0;
    res_ready = 1'b0;
    repeat (2) begin #5; clk = 1'b1; #5; clk = 1'b0; end
    rst = 1'b0;
    $dumpvars(1, dut);
    // Directed cases: even divisors, divisor=0, signed quadrants, re-asserted opn_valid, res_ready backpressure
    run_div(8'd100, 8'd2,   1'b0, 1'b1, 2);
    run_div(8'd255, 8'd16,  1'b0, 1'b0, 0);
    run_div(8'd42,  8'd0,   1'b0, 1'b0, 0);
    run_div(8'h80,  8'hFE,  1'b1, 1'b0, 1);
    run_div(8'h80,  8'hFF,  1'b1, 1'b0, 0);
    run_div(8'd17,  8'hFC,  1'b1, 1'b0, 0);
    run_div(8'd7,   8'd100, 1'b0, 1'b0, 0);
    rst = 1'b1; #5; clk = 1'b1; #5; clk = 1'b0; rst = 1'b0;
    for (k = 0; k < 40; k = k + 1) begin
      rnd = (rnd * 1103515245 + 12345) & 32'hFFFFFFFF;
      run_div(rnd[7:0], (rnd[19:16] == 4'd0) ? 8'd0 : rnd[15:8], rnd[20], 1'b0, 0);
    end
    $finish;
  end
endmodule
