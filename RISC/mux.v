module mux 
#(
    parameter N = 2, 
    parameter WIDTH = 32 
)
(
    input [N*WIDTH-1:0] in, 
    input [$clog2(N)-1:0] sel,
    output [WIDTH-1:0] out 
);

    assign out = in[sel*WIDTH +: WIDTH];

endmodule 