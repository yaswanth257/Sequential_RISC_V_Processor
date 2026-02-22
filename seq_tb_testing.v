`include "processor.v"

module seq_tb;

reg clk;
reg reset;
reg signed [63:0] mem_value;
integer cycle;
integer instr_num;
integer i;
integer dyn_instr_count;
integer rf_handle;
reg [63:0] rf_dummy;
integer rf_cycle;
integer expected_rf_cycle;
reg [63:0] pc_snap;
reg [31:0] instr_snap;
reg signed [63:0] alu_a_snap;
reg signed [63:0] alu_b_snap;
reg signed [63:0] alu_res_snap;
integer instr_num_snap;
reg halt_seen;
reg done;

processor dut(
    .clk(clk),
    .reset(reset)
);

always #5 clk = ~clk;

initial begin
    clk = 0;
    reset = 1;

    repeat (1) @(posedge clk);
    @(negedge clk);
    reset = 0;
end

initial begin
    cycle = 0;
    dyn_instr_count = 0;
    halt_seen = 0;
    done = 0;
    
    // Wait for reset to complete
    @(negedge reset);
    
    begin : TB_LOOP
    forever begin
        @(posedge clk);
        pc_snap      = dut.pc_current;
        instr_snap   = dut.instruction;
        alu_a_snap   = dut.register_read_data1;
        alu_b_snap   = dut.alu_input_b;
        alu_res_snap = dut.alu_result;
        instr_num_snap = (pc_snap / 4)+1;
        
        $display("Cycle: %0d", cycle);
        $display("PC: %0d", pc_snap);
        $display("Instruction: %0d", instr_snap==32'b0 ? 0 : instr_num_snap);
        $display("ALU input A: %0d", $signed(alu_a_snap));
        $display("ALU input B: %0d", $signed(alu_b_snap));
        $display("ALU result: %0d", $signed(alu_res_snap));
        
        // Display non-zero memory locations (8 bytes at a time)
        $display("Memory file (non-zero values):");
        for (i = 0; i < 1024; i = i + 8) begin
            mem_value = {dut.data_mem.datamem[i], dut.data_mem.datamem[i+1],
                         dut.data_mem.datamem[i+2], dut.data_mem.datamem[i+3],
                         dut.data_mem.datamem[i+4], dut.data_mem.datamem[i+5],
                         dut.data_mem.datamem[i+6], dut.data_mem.datamem[i+7]};
            if (mem_value !== 64'd0) begin
                $display("  mem[%0d] = %0d", i, $signed(mem_value));
            end
        end
        
        // Display non-zero register values
        $display("Register file (non-zero values):");
        for (i = 0; i < 32; i = i + 1) begin
            if (dut.register_file.reg_file[i] !== 64'd0) begin
                $display("  x%0d = %0d", i, $signed(dut.register_file.reg_file[i]));
            end
        end
        $display("");

        // Dynamic instruction count: count every non-zero instruction word
        // observed after reset deasserts (branches included when executed).
        if (instr_snap !== 32'h00000000) begin
            dyn_instr_count = dyn_instr_count + 1;
        end

        // Count cycles after reset (includes the 0x00000000 cycle and the extra cycle).
        cycle = cycle + 1;

        // do/while-style stop condition:
        // - stop when instruction becomes 0x00000000
        // - but run ONE extra cycle after first seeing it
        if (halt_seen) begin
            done = 1;
            disable TB_LOOP;
        end
        if (instr_snap === 32'h00000000) begin
            halt_seen = 1;
        end
    end
    end
end

// Finish on a later edge so other posedge file I/O completes.
// Also verify `register_file.txt` cycle count vs expected.
initial begin
    wait (done);
    @(negedge clk);
    #1;

    expected_rf_cycle = cycle + 1; // +1 posedge occurred while reset was asserted
    rf_cycle = -1;

    rf_handle = $fopen("register_file.txt", "r");
    if (rf_handle == 0) begin
        $display("TB SUMMARY: Error: could not open register_file.txt for verification");
    end else begin
        for (i = 0; i < 32; i = i + 1) begin
            if ($fscanf(rf_handle, "%h", rf_dummy) != 1) begin
                $display("TB SUMMARY: Error: could not read reg line %0d from register_file.txt", i);
            end
        end
        if ($fscanf(rf_handle, "%d", rf_cycle) != 1) begin
            $display("TB SUMMARY: Error: could not read cycle count from register_file.txt");
        end
        $fclose(rf_handle);
    end

    $display("TB SUMMARY: dynamic instructions executed = %0d", dyn_instr_count);
    $display("TB SUMMARY: cycles after reset (including halt+extra) = %0d", cycle);
    $display("TB SUMMARY: expected register.v cycle_count = %0d", expected_rf_cycle);
    $display("TB SUMMARY: register_file.txt last line (cycle_count) = %0d", rf_cycle);
    if (rf_cycle == expected_rf_cycle) begin
        $display("TB SUMMARY: PASS (cycle_count matches expected)");
    end else begin
        $display("TB SUMMARY: FAIL (cycle_count mismatch)");
    end

    // Optional consistency check for this stop condition.
    if (cycle == (dyn_instr_count + 2)) begin
        $display("TB SUMMARY: PASS (cycle == dyn_instr + 2: halt cycle + extra cycle)");
    end else begin
        $display("TB SUMMARY: NOTE (cycle != dyn_instr + 2)" );
    end

    $finish;
end

endmodule