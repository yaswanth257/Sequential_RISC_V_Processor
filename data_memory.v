module data_memory(
    input wire clk, reset, MemWrite, MemRead,
    input wire [63:0] address, write_data,
    output reg [63:0] read_data
);

reg [7:0] datamem[0:1023];
integer i;

integer file_handle;
initial begin
    file_handle = $fopen("data_mem.txt", "w");
end

always @(posedge clk) begin
    if(reset) begin
        for(i=0;i<1024;i=i+1)begin
            datamem[i]<=8'd0;
        end
        read_data <= 64'd0;
    end

    else begin
        // Write has priority over read
        if (MemWrite) begin
            datamem[address]   <= write_data[63:56];
            datamem[address+1] <= write_data[55:48];
            datamem[address+2] <= write_data[47:40];
            datamem[address+3] <= write_data[39:32];
            datamem[address+4] <= write_data[31:24];
            datamem[address+5] <= write_data[23:16];
            datamem[address+6] <= write_data[15:8];
            datamem[address+7] <= write_data[7:0];

            // Dump memory contents to file after each write
            $fclose(file_handle);
            file_handle = $fopen("data_mem.txt", "w");
            for (i = 0; i < 1024; i = i + 8) begin
                $fwrite(file_handle, "%02h%02h%02h%02h%02h%02h%02h%02h\n",
                    datamem[i], datamem[i+1], datamem[i+2], datamem[i+3],
                    datamem[i+4], datamem[i+5], datamem[i+6], datamem[i+7]);
            end
            $fflush(file_handle);
        end 
        else if (MemRead) begin
            read_data <= {datamem[address], datamem[address+1], datamem[address+2], datamem[address+3],
                         datamem[address+4], datamem[address+5], datamem[address+6], datamem[address+7]};
        end
    end

end

endmodule