`timescale 1ns/1ps
module tb_Vrbarrel16;
    reg  [15:0] DIN;
    reg  [3:0]  S;
    reg  [2:0]  C;
    wire [15:0] DOUT;
    integer k;

    Vrbarrel16 dut(.DIN(DIN), .S(S), .C(C), .DOUT(DOUT));

    initial begin
        $dumpfile("tb_Vrbarrel16.vcd");
        $dumpvars(0, tb_Vrbarrel16);
    end

    initial begin
        DIN = 16'b1001011101010011; // assignment value
        S   = 4'b0011;              // shift by 3
        // iterate all six codes 000..101
        for (k=0; k<6; k=k+1) begin
            C = k[2:0];
            #1;
            $display("C=%03b  ->  DOUT=%b (0x%h)", C, DOUT, DOUT);
        end
        $finish;
    end
endmodule
