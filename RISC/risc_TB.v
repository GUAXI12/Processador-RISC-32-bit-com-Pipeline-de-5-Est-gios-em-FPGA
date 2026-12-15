`timescale 1ns/100ps

module risc_TB();

	reg CLK;
	reg RST;
	reg [31:0] Data_BUS_READ, Prog_BUS_READ;
	
	reg CLK_MUL, CLK_SYS;
	reg [31:0] writeBack;
	reg CS_WB;
	reg iWE;
	reg [9:0] iAddress;
	
	wire [31:0] Data_BUS_WRITE, ADDR_Prog, ADDR;
	wire WE, CS, CS_P;

	risc dut (
			.CLK(CLK),
			.RST(RST),
			.Prog_BUS_READ(Prog_BUS_READ),
			.Data_BUS_READ(Data_BUS_READ),
			.Data_BUS_WRITE(Data_BUS_WRITE),
			.ADDR_Prog(ADDR_Prog),
			.ADDR(ADDR),
			.WE(WE),
			.CS(CS),
			.CS_P(CS_P)
		);
		
		// Clock de 50 MHz (inversão a cada 10ns, gerando período de 20ns)
		always #10 CLK = ~CLK;

		initial begin
			$init_signal_spy("dut/CLK_SYS","CLK_SYS",1);
			$init_signal_spy("dut/CLK_MUL","CLK_MUL",1);
			$init_signal_spy("dut/writeBack","writeBack",1);
			$init_signal_spy("dut/CS_WB","CS_WB",1);
			$init_signal_spy("dut/iWE","iWE",1);
			$init_signal_spy("dut/iAddress","iAddress",1);
			
				CLK = 0;
				
				Prog_BUS_READ = 32'd0;
				Data_BUS_READ = 32'd0;
				
				RST = 1;
				#15;
				RST = 0;
				#15;
				RST = 1;
				
				#300000;
				$stop;
			end

endmodule