module mux2to1(
    input wire sel,
    input in0,
    input in1,
    output wire out
);

    wire w1, w2, w3;

    not (w1, sel);
    and (w2, w1, in0);
    and (w3, sel, in1);
    or  (out, w2, w3);

endmodule

module mux4to1(
    input wire [1:0] select,
    input [3:0] in0,
    output wire out
);

    wire w0, w1;
    mux2to1 mux0(.sel(select[0]), .in0(in0[0]), .in1(in0[1]), .out(w0));
    mux2to1 mux1(.sel(select[0]), .in0(in0[2]), .in1(in0[3]), .out(w1));
    mux2to1 mux2(.sel(select[1]), .in0(w0), .in1(w1), .out(out));

endmodule

module mux8to1(
    input wire [2:0] select,
    input [7:0] in0,
    output wire out
);

    wire w0, w1;
    mux4to1 mux0(.select(select[1:0]), .in0(in0[3:0]), .out(w0));
    mux4to1 mux1(.select(select[1:0]), .in0(in0[7:4]), .out(w1));
    mux2to1 mux2(.sel(select[2]), .in0(w0), .in1(w1), .out(out));

endmodule

module mux16to1(
    input wire [3:0] select,
    input [15:0] in0,
    output wire out
);

    wire w0, w1;
    mux8to1 mux0(.select(select[2:0]), .in0(in0[7:0]), .out(w0));
    mux8to1 mux1(.select(select[2:0]), .in0(in0[15:8]), .out(w1));
    mux2to1 mux2(.sel(select[3]), .in0(w0), .in1(w1), .out(out));

endmodule

module mux32x1(
    input wire [4:0] select,
    input wire [31:0] in,
    output wire out
);

    wire w0, w1;
    mux16to1 mux0(.select(select[3:0]), .in0(in[15:0]), .out(w0));
    mux16to1 mux1(.select(select[3:0]), .in0(in[31:16]), .out(w1));
    mux2to1 mux2(.sel(select[4]), .in0(w0), .in1(w1), .out(out));
endmodule

module mux32to1x64(
    input wire [4:0] select,
    input wire [63:0] in [31:0],
    output wire [63:0] out
);

    genvar i;
    generate
        for (i = 0; i < 64; i = i + 1) begin : mux_loop
            wire [31:0] in_bit;
            integer j;
            for (j = 0; j < 32; j = j + 1) begin
                assign in_bit[j] = in[j][i];
            end
            mux32x1 mux(.select(select), .in(in_bit), .out(out[i]));
        end
    endgenerate

endmodule

module muxlayer64(
    input [63:0] in0,
    input [63:0] in1,
    input select,
    output [63:0] out
);
genvar i;
generate
    for (i=0;i<64;i=i+1) begin
        mux2to1 mux_inst (
            .select(select),
            .in0(in0[i]),
            .in1(in1[i]),
            .out(out[i])
        );
    end
endgenerate
endmodule

module demux1to2(
    input wire sel,
    input wire in,
    output wire [1:0] out
);

    wire w1;

    not (w1, sel);
    and (out[0], w1, in);
    and (out[1], sel, in);

endmodule

module demux1to4(
    input wire [1:0] select,
    input wire in,
    output wire [3:0] out
);

    wire [1:0] w;
    demux1to2 d0(.sel(select[1]), .in(in), .out(w));
    demux1to2 d1(.sel(select[0]), .in(w[0]), .out(out[1:0]));
    demux1to2 d2(.sel(select[0]), .in(w[1]), .out(out[3:2]));

endmodule

module demux1to8(
    input wire [2:0] select,
    input wire in,
    output wire [7:0] out
);

    wire [1:0] w;
    demux1to2 d0(.sel(select[2]), .in(in), .out(w));
    demux1to4 d1(.select(select[1:0]), .in(w[0]), .out(out[3:0]));
    demux1to4 d2(.select(select[1:0]), .in(w[1]), .out(out[7:4]));

endmodule

module demux1to16(
    input wire [3:0] select,
    input wire in,
    output wire [15:0] out
);

    wire [1:0] w;
    demux1to2 d0(.sel(select[3]), .in(in), .out(w));
    demux1to8 d1(.select(select[2:0]), .in(w[0]), .out(out[7:0]));
    demux1to8 d2(.select(select[2:0]), .in(w[1]), .out(out[15:8]));

endmodule

module demux1to32(
    input wire [4:0] select,
    input wire in,
    output wire [31:0] out
);

    wire [1:0] w;
    demux1to2 d0(.sel(select[4]), .in(in), .out(w));
    demux1to16 d1(.select(select[3:0]), .in(w[0]), .out(out[15:0]));
    demux1to16 d2(.select(select[3:0]), .in(w[1]), .out(out[31:16]));

endmodule