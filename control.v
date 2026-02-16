module control(
    input wire [6:0] opcode,
    output reg Branch,MemRead,MemtoReg,MemWrite,ALUSrc,RegWrite,
    output reg [1:0]ALUOp
);
    //assuming '00' is strict add '01' is strict subtract and '10' is for choosing R-type like and/or/sub/add.(depending on fun3 and fun7)
    always @(*) begin
        case (opcode)

            7'b0110011:begin //R type
                Branch=1'b0;
                MemRead=1'b0;
                MemtoReg=1'b0;
                ALUOp=2'b10;
                MemWrite=1'b0;
                ALUSrc=1'b0;
                RegWrite=1'b1;
            end

            7'b0010011:begin // I type (addi)
                Branch=1'b0;
                MemRead=1'b0;
                MemtoReg=1'b0;
                ALUOp=2'b00;
                MemWrite=1'b0;
                ALUSrc=1'b1;
                RegWrite=1'b1;
            end

            7'b0000011:begin //ld
                Branch=1'b0;
                MemRead=1'b1;
                MemtoReg=1'b1;
                ALUOp=2'b00;
                MemWrite=1'b0;
                ALUSrc=1'b1;
                RegWrite=1'b1;
            end

            7'b0100011:begin //sd
                Branch=1'b0;
                MemRead=1'b0;
                MemtoReg=1'b0;
                ALUOp=2'b00;
                MemWrite=1'b1;
                ALUSrc=1'b1;
                RegWrite=1'b0;
            end

            7'b1100011:begin  //beq
                Branch=1'b1;
                MemRead =1'b0;
                MemtoReg=1'b0;
                ALUOp=2'b01;
                MemWrite=1'b0;
                ALUSrc=1'b0;
                RegWrite=1'b0;
            end

            default:begin
                Branch=1'b0;
                MemRead=1'b0;
                MemtoReg=1'b0;
                ALUOp=2'b00;
                MemWrite=1'b0;
                ALUSrc=1'b0;
                RegWrite=1'b0;
            end

        endcase
    end

endmodule