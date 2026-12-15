module ADDRDecoding (
    input [31:0] ADDRESS_In,
    input WE,
    output wire [9:0] ADDRESS_Out,
    output reg iWE,
    output reg cs
);

    
	 localparam BASE_ADDR = 32'h6900;
	 localparam LIMIT_ADDR = 32'h78FF;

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
        cs = 0;
        iWE = 0;

        if (is_within_range(ADDRESS_In)) begin
            aux = ADDRESS_In - BASE_ADDR;
            cs = 1; 
            iWE = WE ? 1 : 0;
        end
    end

endmodule
