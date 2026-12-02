`timescale 1ns / 1ps
 
module sevenseg_dec (
    input  wire       clk,
    input  wire [8:0] value,      // {carry_out, led} -> 0..511
    output reg  [6:0] seg,        // {g,f,e,d,c,b,a}, active low
    output reg  [3:0] an          // active low
);
 
    // Binary -> decimal digits
    wire [3:0] ones     = value % 10;
    wire [3:0] tens     = (value / 10) % 10;
    wire [3:0] hundreds = value / 100;
 
    // Refresh counter for multiplexing
    reg [17:0] cnt = 0;
    always @(posedge clk) cnt <= cnt + 1;
    wire [1:0] sel = cnt[17:16];
 
    reg [3:0] digit;
    always @(*) begin
        an    = 4'b1111;
        digit = 4'd0;
        case (sel)
            2'd0: begin an = 4'b1110; digit = ones;     end
            2'd1: begin an = 4'b1101; digit = tens;     end
            2'd2: begin an = 4'b1011; digit = hundreds; end
            2'd3: begin an = 4'b1111; digit = 4'd0;     end  // blank
        endcase
    end
 
    always @(*) begin
        case (digit)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
    end
 
endmodule
