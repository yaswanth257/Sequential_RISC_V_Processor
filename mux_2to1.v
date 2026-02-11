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
