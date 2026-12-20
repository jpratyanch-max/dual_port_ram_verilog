# 16x8 True Dual-Port RAM (Verilog)

Dual-port RAM with 16 locations × 8 bits. Port A and port B each have their
own clock, enable, write enable, address and data, so both can read or
write at the same time.

**Ports (per side):** clk, en, we, addr[3:0], din[7:0], dout[7:0]
**Note:** simultaneous writes to the same address from both ports are undefined.

## Verification
Self-checking testbench with a reference model. Port A runs at 100 MHz,
port B at 66.7 MHz.
1. Write on port A, read back on port B
2. Write on port B, read back on port A
3. Simultaneous access: each port writes half the memory, then reads the other half
4. Writes blocked when en = 0

Result: **TEST PASSED**, all reads matched on both ports.



*Port A reads b8–bd (written by B) while port B reads a0–a3 (written by A),
on independent clocks.*

**Tools:** Verilog, Vivado
