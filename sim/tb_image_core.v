`timescale 1ns/1ps
module tb;
  reg clk=0; always #5 clk=~clk;
  reg [31:0] ctrl=0; wire [31:0] status;
  image_core_ps dut(.clk(clk),.ctrl(ctrl),.status(status));
  reg [7:0] img [0:4095]; integer i, f, cyc, pass;
  task w(input [31:0] v); begin ctrl=v; repeat(8) @(posedge clk); end endtask
  initial begin
    $readmemh("in.hex", img);
    w(32'h400); w(0); w(32'h200);
    for (i=0;i<4096;i=i+1) begin w(32'h300|img[i]); w(32'h200|img[i]); end
    $display("image_loaded=%b output_done=%b (filter must NOT have run yet)", status[8], status[10]);
    w(0);
    for (pass=1; pass<=2; pass=pass+1) begin
      ctrl = 32'h800; repeat(3) @(posedge clk);
      $display("pass %0d: output_done right after run edge = %b", pass, status[10]);
      cyc=0; while(!status[10] && cyc<200000) begin @(posedge clk); cyc=cyc+1; end
      $display("pass %0d: output_done after %0d cycles", pass, cyc);
      f=$fopen(pass==1?"out1.hex":"out2.hex","w");
      for (i=0;i<4096;i=i+1) begin ctrl=32'h800|(i<<12); repeat(3) @(posedge clk); $fdisplay(f,"%02x",status[7:0]); end
      $fclose(f); w(0);
    end
    $finish;
  end
endmodule
