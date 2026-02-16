`define IMEM_SIZE 4096 // 1024 instructions * 4 bytes/instruction

module instruction_mem(
    input wire clk,
    input wire reset,
    input wire [63:0] address,
    output reg [31:0] instr
);

    reg [7:0] mem [0:`IMEM_SIZE-1];

    initial begin
        $readmemh("instructions.txt", mem);
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            instr <= 32'd0;
        end else begin
            // for a given address computes 4 bytes into 32-bit instruction (big-endian)
            // at each address we have 8 bits(1 byte)
            // at each clock cycle we read 4 bytes to form a complete instruction
            instr <= {mem[address], mem[address+1], mem[address+2], mem[address+3]};
        end
    end

endmodule
