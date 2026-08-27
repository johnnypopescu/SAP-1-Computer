`timescale 1ns / 1ps

module TOP_tb;

    logic clk;
    logic rst_n;
    logic [7:0] out_display;
    logic hlt;

    TOP dut (
        .clk(clk),
        .rst_n(rst_n),
        .out_display(out_display),
        .hlt(hlt)
    );

 initial begin
    forever #5 clk = ~clk;
 end
    initial begin
        clk = 0;
        rst_n = 0; // Ținem procesorul în Reset
        
        #15;
        
        rst_n = 1;
        

        #960;
        
        $finish;
    end

endmodule