module registerfile 

(
	 input clk,
	 input rst,
	 input wr,
	 input [31:0] dataIn,
	 input [4:0] wrAddress,
	 input [4:0] rdAddress1, 
	 input [4:0] rdAddress2, 
	 
	 output reg [31:0] dataOut1,
	 output reg [31:0] dataOut2 
);

 integer i;
 
 
 reg [31:0] registers [0:31];
 
 always @(posedge clk or negedge rst) 
	 begin
		 if (~rst) 
			 begin
				 for (i = 1; i < 32; i = i + 1)
					registers[i] <= {32{1'b0}};
			 end else if (wr && wrAddress != 0) 
							 begin
								registers[wrAddress] <= dataIn; 
							 end
	 end
 
 always @(*) 
	 begin
		 if (rdAddress1 == 0) dataOut1 <= {32{1'b0}};
		 else dataOut1 <= registers[rdAddress1];
	 end
 
 always @(*) 
	 begin
		 if (rdAddress2 == 0) dataOut2 <= {32{1'b0}};
		 else dataOut2 <= registers[rdAddress2]; 
	 end
endmodule
