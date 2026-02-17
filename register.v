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
    integer file_handle;
    integer i;

    initial begin
        file_handle = $fopen("register_file.txt", "w");
        for (i = 0; i < 32; i = i + 1) begin
            reg_file[i] = 64'd0;
        end
    end

    assign read_data1 = reg_file[read_register1];
    assign read_data2 = reg_file[read_register2];
    
    always @(posedge clk) begin 
        if (RegWrite) begin 
            reg_file[write_register] <= write_data; 
            reg_file[0] <= 64'd0; // x0 is always 0
            
            //Clear file and write all 32 registers
            $fclose(file_handle);
            file_handle = $fopen("register_file.txt", "w");
            
            for (i = 0; i < 32; i = i + 1) begin
                if (i == write_register && i != 0)
                    $fwrite(file_handle, "%016h\n", write_data);
                else
                    $fwrite(file_handle, "%016h\n", reg_file[i]);
            end
            $fflush(file_handle);
        end 
    end


endmodule