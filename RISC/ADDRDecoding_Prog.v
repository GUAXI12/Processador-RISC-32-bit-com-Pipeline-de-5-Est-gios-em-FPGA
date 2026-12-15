module ADDRDecoding_Prog (
    input [31:0] ADDRESS_In,
    
    output wire [9:0] ADDRESS_Out,
    output reg CS
);

  
	localparam BASE_ADDR = 32'h2D00; // 2D00
    localparam LIMIT_ADDR = 32'h3CFF; // 3CFF

    reg [31:0] aux;

    assign ADDRESS_Out = aux[9:0];

    function automatic is_within_range;
        input [31:0] addr;
        begin
            is_within_range = (addr >= BASE_ADDR) && (addr <= LIMIT_ADDR);
        end
    endfunction

    always @(*) begin
        aux = 0;
        CS = 0;

        if (is_within_range(ADDRESS_In)) begin
            aux = ADDRESS_In - BASE_ADDR; 
            CS = 1;
        end
    end

endmodule
