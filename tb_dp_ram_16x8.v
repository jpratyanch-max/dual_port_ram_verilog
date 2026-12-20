`timescale 1ns/1ps
// Self-checking testbench for dp_ram_16x8
// Port A: 100 MHz, Port B: 66.7 MHz (independent clocks)
module tb_dp_ram_16x8;
    reg        clk_a = 0, en_a = 0, we_a = 0;
    reg        clk_b = 0, en_b = 0, we_b = 0;
    reg  [3:0] addr_a = 0, addr_b = 0;
    reg  [7:0] din_a = 0, din_b = 0;
    wire [7:0] dout_a, dout_b;

    dp_ram_16x8 dut (
        .clk_a(clk_a), .en_a(en_a), .we_a(we_a), .addr_a(addr_a), .din_a(din_a), .dout_a(dout_a),
        .clk_b(clk_b), .en_b(en_b), .we_b(we_b), .addr_b(addr_b), .din_b(din_b), .dout_b(dout_b));

    always #5   clk_a = ~clk_a;   // 100 MHz
    always #7.5 clk_b = ~clk_b;   // 66.7 MHz

    reg [7:0] model [0:15];       // reference copy
    integer i, errors = 0;

    task write_a(input [3:0] a, input [7:0] d);
        begin
            @(negedge clk_a); en_a = 1; we_a = 1; addr_a = a; din_a = d;
            @(negedge clk_a); en_a = 0; we_a = 0;
            model[a] = d;
        end
    endtask

    task write_b(input [3:0] a, input [7:0] d);
        begin
            @(negedge clk_b); en_b = 1; we_b = 1; addr_b = a; din_b = d;
            @(negedge clk_b); en_b = 0; we_b = 0;
            model[a] = d;
        end
    endtask

    task read_a(input [3:0] a);
        begin
            @(negedge clk_a); en_a = 1; we_a = 0; addr_a = a;
            @(negedge clk_a); en_a = 0;
            if (dout_a !== model[a]) begin
                $display("ERROR port A: addr %0d read %h, expected %h", a, dout_a, model[a]);
                errors = errors + 1;
            end
        end
    endtask

    task read_b(input [3:0] a);
        begin
            @(negedge clk_b); en_b = 1; we_b = 0; addr_b = a;
            @(negedge clk_b); en_b = 0;
            if (dout_b !== model[a]) begin
                $display("ERROR port B: addr %0d read %h, expected %h", a, dout_b, model[a]);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("dp_ram_16x8.vcd"); $dumpvars(0, tb_dp_ram_16x8);

        // Test 1: write all locations through port A, read back through port B
        for (i = 0; i < 16; i = i + 1) write_a(i, i * 8'h11);
        for (i = 0; i < 16; i = i + 1) read_b(i);
        $display("Test 1 done: write on port A, read on port B");

        // Test 2: write through port B, read back through port A
        for (i = 0; i < 16; i = i + 1) write_b(i, $random);
        for (i = 0; i < 16; i = i + 1) read_a(i);
        $display("Test 2 done: write on port B, read on port A");

        // Test 3: both ports at the same time - A writes the lower half,
        // B writes the upper half; then A reads upper, B reads lower
        fork
            for (i = 0; i < 8; i = i + 1) write_a(i, 8'hA0 + i);
            begin : wb
                integer j;
                for (j = 8; j < 16; j = j + 1) write_b(j, 8'hB0 + j);
            end
        join
        fork
            begin : ra
                integer k;
                for (k = 8; k < 16; k = k + 1) read_a(k);
            end
            begin : rb
                integer m;
                for (m = 0; m < 8; m = m + 1) read_b(m);
            end
        join
        $display("Test 3 done: simultaneous access on both ports");

        // Test 4: en = 0 blocks writes on both ports
        @(negedge clk_a); en_a = 0; we_a = 1; addr_a = 4'd3; din_a = 8'hFF;
        @(negedge clk_a); we_a = 0;
        @(negedge clk_b); en_b = 0; we_b = 1; addr_b = 4'd12; din_b = 8'hFF;
        @(negedge clk_b); we_b = 0;
        read_a(3); read_b(12);
        $display("Test 4 done: writes blocked when en = 0");

        if (errors == 0) $display("TEST PASSED: all reads matched on both ports");
        else             $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
