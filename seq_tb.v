`timescale 1ns/1ps
`include "processor.v"

module processor_tb;
    reg clk, reset;
    integer cycle_count;
    integer i;
    
    // Instruction descriptions array - expanded for comprehensive test
    reg [700:0] instr_desc [0:23];
    
    processor uut(
        .clk(clk),
        .reset(reset)
    );

    initial begin 
        // Initialize instruction descriptions for comprehensive test
        instr_desc[0] = "addi x2, x0, 5          # x2 = 5";
        instr_desc[1] = "addi x3, x0, 10         # x3 = 10";
        instr_desc[2] = "add x1, x2, x3          # x1 = x2 + x3 = 15";
        instr_desc[3] = "sub x2, x2, x3          # x2 = x2 - x3 = -5";
        instr_desc[4] = "and x4, x3, x3          # x4 = x3 & x3 = 10";
        instr_desc[5] = "and x5, x3, x4          # x5 = x3 & x4 = 10";
        instr_desc[6] = "or x6, x2, x4           # x6 = x2 | x4 = -5";
        instr_desc[7] = "or x7, x2, x3           # x7 = x2 | x3 = -5";
        instr_desc[8] = "sd x1, 0(x5)            # x1 is stored at memory address x5 + 0 (10 + 0 = 10)";
        instr_desc[9] = "ld x10, 0(x5)           # x10 = memory[x5 + 0] = memory[10] = 15";
        instr_desc[10] = "sd x6, 24(x5)            # x6 is stored at memory address x5 + 24 (10 + 24 = 34)";
        instr_desc[11] = "ld x11, 24(x5)           # x11 = memory[x5 + 24] = memory[34] = -5";
        instr_desc[12] = "beq x4, x5, 12          # if x4 == x5, branch to PC + 12 (so skip the next two instructions)";
        instr_desc[13] = "beq x0, x1, 0           # if x0 == x0, branch to PC + 0 (infinite loop) not executed bcz of beq";
        instr_desc[14] = "sub x13, x1, x2        # not executed bcz of beq";
        instr_desc[15] = "add x14, x1, x10        # x14 = x1 + x10 = 30";
        instr_desc[16] = "addi x14, x1, 20        # x14 = x1 + 20 = 35";
        instr_desc[17] = "add x15, x13, x14       # x15 = x13 + x14 = 35";
        instr_desc[18] = "sub x16, x15, x2        # x16 = x15 - x2 = 40";
        instr_desc[19] = "and x17, x15, x16       # x17 = x15 & x16 = 32";
        instr_desc[20] = "or x18, x2, x16         # x18 = x2 | x16 = -5";
        instr_desc[21] = "sd x15, 16(x5)          # store x15 at memory[x5 + 16] = memory[26]";
        instr_desc[22] = "ld x19, 16(x5)          # x19 = memory[x5 + 16] = memory[26] = 35";
        instr_desc[23] = "beq x13, x19, 8         # if x13 == x19, not executed bcz x19 is 35 and x13 is 0";
        
        cycle_count = 0;
        clk = 0;
        reset = 1;
        
        $display("\n========================================");
        $display("   RISC-V PROCESSOR SIMULATION START");
        $display("========================================\n");

        // At t=0: reset=1, pc_reg=0, instruction mem combinatorially shows instr 0
        #1; // let signals settle with reset high
        reset = 0; // Release reset — instruction mem now shows real instr 0 (no longer gated by reset)
        #1; // let combinational signals settle after reset=0
        $display("========================================");
        $display("CYCLE 0 | Time: %0t ns", $time);
        $display("========================================");
        $display("PC (current): 0x%0h (%0d)", uut.pc_current, uut.pc_current);
        $display("INSTRUCTION 0: %s", instr_desc[0]);
        $display("Machine Code: 0x%h", uut.instruction);
        $display("\n--- Control Signals ---");
        $display("Branch=%b MemRead=%b MemtoReg=%b MemWrite=%b ALUSrc=%b RegWrite=%b ALUOp=%b",
                 uut.Branch, uut.MemRead, uut.MemtoReg, uut.MemWrite, uut.ALUSrc, uut.RegWrite, uut.ALUOp);
        $display("ALU Opcode: 0x%h, Zero Flag: %b", uut.alu_opcode, uut.zero_flag);
        $display("\n--- ALU Information ---");
        $display("ALU Input A: 0x%h (%0d)", uut.alu_unit.a, $signed(uut.alu_unit.a));
        $display("ALU Input B: 0x%h (%0d)", uut.alu_unit.b, $signed(uut.alu_unit.b));
        $display("ALU Result:  0x%h (%0d)", uut.alu_result, $signed(uut.alu_result));
        $display("\n--- Register File (Non-Zero) ---");
        $display("(all zero - first instruction not yet written)\n");
        // first posedge clk at t=10 will execute instr 0 and advance PC to 4


    end

    always #10 clk = ~clk; // Clock with a period of 20 time units

    // Monitor processor state after each positive clock edge
    always @(posedge clk) begin
        if (!reset) begin
            cycle_count = cycle_count + 1;
            
            #1; // Small delay to allow signals to settle
            
            $display("========================================");
            $display("CYCLE %0d | Time: %0t ns", cycle_count, $time);
            $display("========================================");
            $display("PC (current): 0x%0h (%0d)", uut.pc_current, uut.pc_current);
            
            // instruction_mem is COMBINATIONAL — instruction always matches pc_current.
            // So the executing instruction index is simply pc_current/4.
            // Register file shows state written by the PREVIOUS instruction
            // (current instruction's write happens at end of this posedge).
            if (uut.pc_current/4 < 24) begin
                $display("INSTRUCTION %0d: %s", uut.pc_current/4, instr_desc[uut.pc_current/4]);
            end else begin
                $display("INSTRUCTION: [Program Counter beyond instruction range]");
            end
            
            $display("Machine Code: 0x%h", uut.instruction);
            
            // Display control signals
            $display("\n--- Control Signals ---");
            $display("Branch=%b MemRead=%b MemtoReg=%b MemWrite=%b ALUSrc=%b RegWrite=%b ALUOp=%b", 
                     uut.Branch, uut.MemRead, uut.MemtoReg, uut.MemWrite, uut.ALUSrc, uut.RegWrite, uut.ALUOp);
            $display("ALU Opcode: 0x%h, Zero Flag: %b", uut.alu_opcode, uut.zero_flag);
            
            // Display ALU information
            $display("\n--- ALU Information ---");
            $display("ALU Input A: 0x%h (%0d)", uut.alu_unit.a, $signed(uut.alu_unit.a));
            $display("ALU Input B: 0x%h (%0d)", uut.alu_unit.b, $signed(uut.alu_unit.b));
            $display("ALU Result:  0x%h (%0d)", uut.alu_result, $signed(uut.alu_result));
            
            // Display memory operations
            if (uut.MemWrite) begin
                $display("\n--- Memory Write ---");
                $display("Address: 0x%h, Data: 0x%h", uut.alu_result, uut.register_read_data2);
            end
            if (uut.MemRead) begin
                $display("\n--- Memory Read ---");
                $display("Address: 0x%h, Data: 0x%h", uut.alu_result, uut.data_memory_read_data);
            end
            
            // Display register file contents (only non-zero registers)
            $display("\n--- Register File (Non-Zero) ---");
            for (i = 0; i < 32; i = i + 1) begin
                if (uut.register_file.reg_file[i] != 0) begin
                    $display("x%02d = 0x%016h (%0d)", i, uut.register_file.reg_file[i], $signed(uut.register_file.reg_file[i]));
                end
            end
            
            $display("\n");
            
            // Stop simulation after reasonable number of cycles or infinite loop detection
            if (cycle_count >= 34) begin
                $display("========================================");
                $display("Simulation stopped after %0d cycles", cycle_count);
                $display("========================================\n");
                $finish;
            end
        end
    end

endmodule