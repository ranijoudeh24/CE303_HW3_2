`timescale 1ns/1ps
module Vrbarrel16 (DIN, S, C, DOUT);
    input  [15:0] DIN;   // data in
    input  [3:0]  S;     // shift amount (0..15)
    input  [2:0]  C;     // mode code
    output [15:0] DOUT;  // data out
    reg    [15:0] DOUT;

    // Codes (match your table)
    parameter Lrotate = 3'b000; // left rotate (wrap-around)
    parameter Rrotate = 3'b001; // right rotate (wrap-around)
    parameter Llogical= 3'b010; // left logical  (0 into LSB)
    parameter Rlogical= 3'b011; // right logical (0 into MSB)
    parameter Larith  = 3'b100; // left arithmetic (0 into LSB)
    parameter Rarith  = 3'b101; // right arithmetic (replicate MSB)

    // Left rotate (Vrol)
    function [15:0] Vrol;
        input [15:0] D; input [3:0] S;
        integer i; reg [15:0] TMP;
        begin
            TMP = D;
            for (i=0; i<S; i=i+1) TMP = {TMP[14:0], TMP[15]};
            Vrol = TMP;
        end
    endfunction

    // Right rotate (Vror)
    function [15:0] Vror;
        input [15:0] D; input [3:0] S;
        integer i; reg [15:0] TMP;
        begin
            TMP = D;
            for (i=0; i<S; i=i+1) TMP = {TMP[0], TMP[15:1]};
            Vror = TMP;
        end
    endfunction

    // Left logical (Vsll): zeros shift into LSB
    function [15:0] Vsll;
        input [15:0] D; input [3:0] S;
        integer i; reg [15:0] TMP;
        begin
            TMP = D;
            for (i=0; i<S; i=i+1) TMP = {TMP[14:0], 1'b0};
            Vsll = TMP;
        end
    endfunction

    // Right logical (Vslr): zeros shift into MSB
    function [15:0] Vslr;
        input [15:0] D; input [3:0] S;
        integer i; reg [15:0] TMP;
        begin
            TMP = D;
            for (i=0; i<S; i=i+1) TMP = {1'b0, TMP[15:1]};
            Vslr = TMP;
        end
    endfunction

    // Left arithmetic (Vsla): same as logical left for unsigned data
    function [15:0] Vsla;
        input [15:0] D; input [3:0] S;
        begin
            Vsla = Vsll(D,S);
        end
    endfunction

    // Right arithmetic (Vsra): replicate MSB on the left
    function [15:0] Vsra;
        input [15:0] D; input [3:0] S;
        integer i; reg [15:0] TMP;
        begin
            TMP = D;
            for (i=0; i<S; i=i+1) TMP = {TMP[15], TMP[15:1]};
            Vsra = TMP;
        end
    endfunction

    // Mode select
    always @ (DIN or S or C) begin
        case (C)
            Lrotate:  DOUT = Vrol(DIN,S);
            Rrotate:  DOUT = Vror(DIN,S);
            Llogical: DOUT = Vsll(DIN,S);
            Rlogical: DOUT = Vslr(DIN,S);
            Larith:   DOUT = Vsla(DIN,S);
            Rarith:   DOUT = Vsra(DIN,S);
            default:  DOUT = DIN;
        endcase
    end
endmodule
