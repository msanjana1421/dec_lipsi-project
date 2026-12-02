`timescale 1ns / 1ps
 
module lipsi_cpu (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire [15:0] sw,            // 16 switches: A = sw[7:0], B = sw[15:8]
    output wire [7:0]  led,
    output wire        carry_out,     // 9th bit of the result
    output wire [7:0]  mem_addr,
    input  wire [7:0]  mem_data
);
 
    // ---------- Registers ----------
    reg [7:0] regs [0:15];        // 16 data registers
    reg [7:0] pc;                 // program counter
    reg [7:0] acc;                // accumulator
    reg [7:0] outr;               // LED output register
    reg       outc;               // carry latched with output
    reg [7:0] ir;                 // instruction register
    reg       z, c;               // zero and carry flags
    reg       state;              // 0 = FETCH, 1 = SECOND
 
    localparam FETCH  = 1'b0;
    localparam SECOND = 1'b1;
 
    integer i;
    initial begin
        for (i = 0; i < 16; i = i + 1) regs[i] = 8'h00;
        pc = 0; acc = 0; outr = 0; outc = 0; ir = 0; z = 0; c = 0; state = FETCH;
    end
 
    // ---------- Connections ----------
    assign mem_addr  = pc;
    assign led       = outr;
    assign carry_out = outc;
    wire [7:0] ins   = mem_data;
 
    // ---------- ALU ----------
    function [8:0] alu;
        input [2:0] op;
        input [7:0] a;
        input [7:0] b;
        input       cin;
        begin
            case (op)
                3'b000: alu = {1'b0, a} + {1'b0, b};            // add
                3'b001: alu = {1'b0, a} - {1'b0, b};            // sub
                3'b010: alu = {1'b0, a} + {1'b0, b} + cin;      // adc
                3'b011: alu = {1'b0, a} - {1'b0, b} - cin;      // sbb
                3'b100: alu = {1'b0, a & b};                    // and
                3'b101: alu = {1'b0, a | b};                    // or
                3'b110: alu = {1'b0, a ^ b};                    // xor
                default: alu = {1'b0, b};                       // ld
            endcase
        end
    endfunction
 
    // ---------- Control ----------
    reg [8:0] res;
 
    always @(posedge clk) begin
        if (rst) begin
            pc    <= 8'h00;
            acc   <= 8'h00;
            outr  <= 8'h00;
            outc  <= 1'b0;
            z     <= 1'b0;
            c     <= 1'b0;
            state <= FETCH;
        end else if (en) begin
            case (state)
 
                FETCH: begin
                    ir <= ins;
                    pc <= pc + 8'd1;
 
                    if (ins[7] == 1'b0) begin                      // ALU with register
                        res = alu(ins[6:4], acc, regs[ins[3:0]], c);
                        acc <= res[7:0];
                        c   <= res[8];
                        z   <= (res[7:0] == 8'h00);
                    end
                    else if (ins[7:3] == 5'b10000 || ins[7:4] == 4'b1111)
                        state <= SECOND;                           // needs 2nd byte
                    else if (ins[7:4] == 4'b1001)                  // st
                        regs[ins[3:0]] <= acc;
                    else if (ins == 8'hE0) begin                   // out
                        outr <= acc;
                        outc <= c;
                    end
                    else if (ins == 8'hE1)                         // in A
                        acc <= sw[7:0];
                    else if (ins == 8'hE2)                         // in B
                        acc <= sw[15:8];
                end
 
                SECOND: begin
                    pc    <= pc + 8'd1;
                    state <= FETCH;
 
                    if (ir[7:3] == 5'b10000) begin                 // ALU immediate
                        res = alu(ir[2:0], acc, ins, c);
                        acc <= res[7:0];
                        c   <= res[8];
                        z   <= (res[7:0] == 8'h00);
                    end
                    else if (ir == 8'hF0)              pc <= ins;  // br
                    else if (ir == 8'hF1 && z == 1'b1) pc <= ins;  // brz
                    else if (ir == 8'hF2 && z == 1'b0) pc <= ins;  // brnz
                end
 
            endcase
        end
    end
 
endmodule
