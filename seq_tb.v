`timescale 1ns/1ps
`include "processor.v"

module processor_tb;
    reg clk, reset;
    integer cycle_count;
    integer i;
    
    // Instruction descriptions array - expanded for comprehensive test
    reg [700:0] instr_desc [0:47];
    
    processor uut(
        .clk(clk),
        .reset(reset)
    );

    initial begin
        // Initialize instruction descriptions for comprehensive test
        instr_desc[0] = "addi x1, x0, 10         # x1 = 10";
        instr_desc[1] = "addi x2, x0, 20         # x2 = 20";
        instr_desc[2] = "addi x3, x0, -5         # x3 = -5 (0xFFFFFFFFFFFFFFFB)";
        instr_desc[3] = "addi x4, x0, 0          # x4 = 0";
        instr_desc[4] = "add x5, x1, x2          # x5 = 10 + 20 = 30";
        instr_desc[5] = "add x6, x1, x3          # x6 = 10 + (-5) = 5";
        instr_desc[6] = "add x7, x0, x1          # x7 = 0 + 10 = 10 (test x0)";
        instr_desc[7] = "sub x8, x2, x1          # x8 = 20 - 10 = 10";
        instr_desc[8] = "sub x9, x1, x2          # x9 = 10 - 20 = -10 (0xFFFFFFFFFFFFFFF6)";
        instr_desc[9] = "sub x10, x5, x5         # x10 = 30 - 30 = 0 (zero result)";
        instr_desc[10] = "addi x11, x0, 15        # x11 = 15 (0b1111)";
        instr_desc[11] = "addi x12, x0, 7         # x12 = 7  (0b0111)";
        instr_desc[12] = "and x13, x11, x12       # x13 = 15 & 7 = 7";
        instr_desc[13] = "and x14, x11, x11       # x14 = 15 & 15 = 15";
        instr_desc[14] = "or x15, x11, x12        # x15 = 15 | 7 = 15";
        instr_desc[15] = "or x16, x3, x0          # x16 = -5 | 0 = -5";
        instr_desc[16] = "or x17, x4, x4          # x17 = 0 | 0 = 0";
        instr_desc[17] = "addi x18, x0, 100       # x18 = 100 (base address)";
        instr_desc[18] = "sd x1, 0(x18)           # Store x1(10) at mem[100]";
        instr_desc[19] = "sd x2, 8(x18)           # Store x2(20) at mem[108]";
        instr_desc[20] = "sd x5, 16(x18)          # Store x5(30) at mem[116]";
        instr_desc[21] = "sd x3, 24(x18)          # Store x3(-5) at mem[124]";
        instr_desc[22] = "ld x19, 0(x18)          # x19 = mem[100] = 10";
        instr_desc[23] = "add x0, x0, x0          # NOP (wait for memory)";
        instr_desc[24] = "ld x20, 8(x18)          # x20 = mem[108] = 20";
        instr_desc[25] = "add x0, x0, x0          # NOP (wait for memory)";
        instr_desc[26] = "ld x21, 16(x18)         # x21 = mem[116] = 30";
        instr_desc[27] = "add x0, x0, x0          # NOP (wait for memory)";
        instr_desc[28] = "ld x22, 24(x18)         # x22 = mem[124] = -5";
        instr_desc[29] = "add x0, x0, x0          # NOP (wait for memory)";
        instr_desc[30] = "beq x1, x19, 12          # x1 == x19 (10 == 10), branch taken, skip next 2 instructions";
        instr_desc[31] = "add x23, x0, x0         # SKIPPED (should not execute)";
        instr_desc[32] = "add x24, x0, x0         # SKIPPED (should not execute)";
        instr_desc[33] = "beq x1, x2, 4           # x1 != x2 (10 != 20), branch not taken";
        instr_desc[34] = "add x25, x1, x2         # EXECUTED: x25 = 10 + 20 = 30";
        instr_desc[35] = "addi x26, x25, 5        # x26 = 30 + 5 = 35";
        instr_desc[36] = "sub x27, x26, x25       # x27 = 35 - 30 = 5";
        instr_desc[37] = "and x28, x26, x27       # x28 = 35 & 5 = 1";
        instr_desc[38] = "or x29, x26, x27        # x29 = 35 | 5 = 39";
        instr_desc[39] = "add x30, x0, x26        # x30 = 0 + 35 = 35";
        instr_desc[40] = "add x31, x29, x0        # x31 = 39 + 0 = 39";
        instr_desc[41] = "addi x1, x0, 200        # x1 = 200 (new base)";
        instr_desc[42] = "sd x30, 0(x1)           # Store x30(35) at mem[200]";
        instr_desc[43] = "sd x31, 8(x1)           # Store x31(39) at mem[208]";
        instr_desc[44] = "ld x2, 0(x1)            # x2 = mem[200] = 35";
        instr_desc[45] = "add x0, x0, x0          # NOP (wait for memory)";
        instr_desc[46] = "ld x3, 8(x1)            # x3 = mem[208] = 39";
        instr_desc[47] = "add x0, x0, x0          # NOP (wait for memory)";
        
        cycle_count = 0;
        clk = 0;
        reset = 1;
        
        $display("\n========================================");
        $display("   RISC-V PROCESSOR SIMULATION START");
        $display("========================================\n");
        #1; // Hold reset for 20 time units
        reset = 0; // Release reset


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
            $display("PC (next): 0x%0h (%0d)", uut.pc_current, uut.pc_current);
            
            // Display instruction being executed (from previous PC)
            // Since instruction fetch is synchronous, the instruction signal contains
            // the instruction from PC-4
            if ((uut.pc_current-4)/4 < 48 && uut.pc_current >= 4) begin
                $display("INSTRUCTION %0d: %s", (uut.pc_current-4)/4, instr_desc[(uut.pc_current-4)/4]);
            end else if (uut.pc_current < 4) begin
                $display("INSTRUCTION: [Initial cycle]");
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
            if (cycle_count >= 58) begin
                $display("========================================");
                $display("Simulation stopped after %0d cycles", cycle_count);
                $display("========================================\n");
                $finish;
            end
        end
    end

endmodule

