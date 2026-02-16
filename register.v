`include "mux.v"
module register(
    input wire RegWrite,
    input wire clk,
    input wire [4:0] read_register1,
    input wire [4:0] read_register2,
    input wire [4:0] write_register,
    input wire [63:0] write_data,
    output wire [63:0] read_data1,
    output wire [63:0] read_data2
);

    reg [63:0] reg_file [31:0];
    
    read_data1 = assign reg_file[read_register1]; 
    read_data2 = assign reg_file[read_register2]; 
    always @(posedge clk) begin 
        if (RegWrite) begin 
            reg_file[write_register] <= write_data; 
        reg_file[0] <= 64'd0; // x0 is always 0
        end 
    end


endmodule