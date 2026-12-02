`timescale 1ns / 1ps
 
module memory (
    input  wire [7:0] addr,    // line number from the CPU (pc)
    output wire [7:0] data     // byte stored on that line
);
 
    reg [7:0] rom [0:255];
    integer i;
 
    initial begin
        // Fill every line with 00 first
        for (i = 0; i < 256; i = i + 1) rom[i] = 8'h00;
 
        // ============ ADD TWO NUMBERS: A + B ============
        rom[0] = 8'hE1;   // in A    : acc = A (SW0-SW7)
        rom[1] = 8'h90;   // st r0   : r0 = A
        rom[2] = 8'hE2;   // in B    : acc = B (SW8-SW15)
        rom[3] = 8'h00;   // add r0  : acc = B + A, carry = 9th bit
        rom[4] = 8'hE0;   // out     : show the sum
        rom[5] = 8'hF0;   // br      : jump always
        rom[6] = 8'h00;   //           to address 0
    end
 
    assign data = rom[addr];
 
endmodule

