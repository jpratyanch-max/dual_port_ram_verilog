// 16 x 8 true dual-port RAM
// Two independent ports (A and B), each with its own clock, enable,
// write enable, address and data. Both ports can read or write at once.
// Note: if both ports write the same address at the same time,
// the stored value is undefined (avoid this in the system).
module dp_ram_16x8 #(
    parameter DWIDTH = 8,
    parameter AWIDTH = 4                 // depth = 2**AWIDTH = 16
)(
    // Port A
    input  wire              clk_a, en_a, we_a,
    input  wire [AWIDTH-1:0] addr_a,
    input  wire [DWIDTH-1:0] din_a,
    output reg  [DWIDTH-1:0] dout_a,
    // Port B
    input  wire              clk_b, en_b, we_b,
    input  wire [AWIDTH-1:0] addr_b,
    input  wire [DWIDTH-1:0] din_b,
    output reg  [DWIDTH-1:0] dout_b
);
    reg [DWIDTH-1:0] mem [0:(1<<AWIDTH)-1];

    // Port A
    always @(posedge clk_a)
        if (en_a) begin
            if (we_a) mem[addr_a] <= din_a;
            else      dout_a      <= mem[addr_a];
        end

    // Port B
    always @(posedge clk_b)
        if (en_b) begin
            if (we_b) mem[addr_b] <= din_b;
            else      dout_b      <= mem[addr_b];
        end
endmodule
