`include "mux.v"
module register(
    input wire RegWrite,
    input wire [4:0] read_register1,
    input wire [4:0] read_register2,
    input wire [4:0] write_register,
    input wire [63:0] write_data,
    output wire [63:0] read_data1,
    output wire [63:0] read_data2
);

    reg [63:0] reg_file [31:0];
    wire [63:0] w [31:0];
    file_handle = $fopen("register_file.txt","w");
    assign w = reg_file;

    mux32to1x64 read_mux1(.select(read_register1), .in(w), .out(read_data1));
    mux32to1x64 read_mux2(.select(read_register2), .in(w), .out(read_data2));


    reg_file[0] = 64'd0; // x0 is always 0

endmodule