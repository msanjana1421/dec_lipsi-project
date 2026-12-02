`timescale 1ns / 1ps
 
module top (
    input  wire        clk,       // 100 MHz board clock
    input  wire        rst,       // reset button
    input  wire [15:0] sw,        // A = sw[7:0], B = sw[15:8]
    output wire [7:0]  led,       // LEDs show low 8 bits of the sum
    output wire [6:0]  seg,       // 7-segment segments
    output wire [3:0]  an         // 7-segment digit enables
);
 
    wire [7:0] mem_addr;
    wire [7:0] mem_data;
    wire [7:0] led_w;
    wire       carry;
 
    memory rom_inst (
        .addr(mem_addr),
        .data(mem_data)
    );
 
    lipsi_cpu cpu (
        .clk(clk),
        .rst(rst),
        .en(1'b1),
        .sw(sw),                  // all 16 switches
        .led(led_w),
        .carry_out(carry),
        .mem_addr(mem_addr),
        .mem_data(mem_data)
    );
 
    sevenseg_dec disp (
        .clk(clk),
        .value({carry, led_w}),   // 9-bit result
        .seg(seg),
        .an(an)
    );
 
    assign led = led_w;
 
endmodule
