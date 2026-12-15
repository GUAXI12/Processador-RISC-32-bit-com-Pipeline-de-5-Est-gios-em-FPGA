/*
Grupo 15

FELIPE BASTOS VARGAS - 2023008881
JOÃO GABRIEL MIGUEZ DA SILVA - 2023008890
MATHEUS MÁXIMO QUATIO - 2023001880

a) A arquitetura do sistema desenvolvido é baseada em um pipeline de 5 estágios. 
Sendo assim, a latência global — definida como o tempo exigido para uma instrução 
completar todo o caminho de execução, da busca até a gravação dos dados — corresponde a 5 ciclos de clock.

b) Durante a operação em regime estacionário (depois que os estágios do pipeline estão totalmente cheios),
 o processador finaliza uma instrução a cada transição de clock. Portanto, o throughput
é de 1 instrução por ciclo de clock.

c) Com o uso da FPGA EP4CGX110CF23C7, a avaliação de temporização realizada pelo TimeQuest 
apontou as seguintes restrições físicas individuais para os circuitos: Sistema (CPU) operando a 
42,81 MHz e Multiplicador a 211,64 MHz. O Timing Analyzer também identifica uma restrição interna 
pontual na máquina de estados do multiplicador operando a 193,2 MHz.

d) Para a FPGA EP4CGX110CF23C7, a frequência global máxima do sistema acaba sendo restringida 
pelo design do multiplicador sequencial, o qual demanda 34 ciclos de um clock acelerado para 
terminar uma operação dentro de um único ciclo do sistema. Por esse motivo, a frequência limite 
teórica é dada pela razão entre a frequência máxima do multiplicador e 34, resultando em: 
211,64 MHz / 34 ≈ 6,22 MHz. (Se a restrição limitante for considerada a partir da máquina de estados 
interna do multiplicador, a frequência máxima do sistema seria de 193,2 MHz / 34 ≈ 5,68 MHz).

e) Falhas de metaestabilidade não devem ocorrer. O motivo é que ambos os clocks provêm da mesma PLL 
(sendo o clock do multiplicador exatas 34 vezes mais rápido que o do sistema), 
o que assegura o alinhamento de fase. O projeto garante tempos de setup e hold adequados, 
de modo que os dados na entrada do multiplicador fiquem estáveis ao longo de todo o ciclo lento, 
e a captura do resultado seja feita de maneira síncrona no término da operação.

f) Não, a estratégia adotada apresenta baixa eficiência em termos de velocidade. 
Empregar um multiplicador sequencial que deve concluir seu cálculo no decorrer de um único ciclo de 
instrução gera um gargalo crítico. Isso obriga o clock principal do sistema a ser dezenas de vezes mais 
lento (caindo de um potencial de ~42,81 MHz para apenas ~6,22 MHz) somente para comportar a 
latência inerente à multiplicação.

g) A alteração mais eficiente consistiria em trocar a lógica sequencial de 
multiplicação por multiplicadores de hardware dedicados (blocos DSP) da própria FPGA, 
ou então adotar uma lógica puramente combinacional.

Impacto na Frequência: Essa mudança removeria a necessidade de dividir o clock, 
viabilizando que o sistema rodasse perto do seu limite físico de 42,81 MHz.

Impacto na Latência: O tempo de travessia da instrução continuaria sendo de 5 ciclos, 
preservando a organização do pipeline.

Impacto no Throughput: A taxa de finalização de instruções se manteria constante em 1 instrução por ciclo.

 
*/
module risc(
	input CLK, RST,
	input [31:0] Prog_BUS_READ, Data_BUS_READ,
	output [31:0] Data_BUS_WRITE, ADDR_Prog, ADDR,
	output CS, WE, CS_P
	
	
);

	(*keep=1*)wire CS_WB;
	(*keep=1*)wire iWE;
	(*keep=1*)wire [31:0] writeBack;
	(*keep=1*)wire [9:0] iAddress;
	(*keep=1*)wire CLK_MUL;
	(*keep=1*)wire CLK_SYS;

	//wire zeroIn;
	//wire bneIn;
	//wire [31:0] IMM;
	//wire JUMP;
	//wire [25:0]JUMP_Address;
    
   wire zeroFlag;
   wire branchFlag;
   wire [31:0] branchOffset;
   wire jmpFlag;
   wire [25:0] jmpAddress;
	
	wire [9:0] OUTPUT;
	wire [31:0] INSTMEM_Out;
	wire [31:0] EX;
	wire [15:0] GLOBAL_Offset;
	wire [13:0] CTRL_ID_EX_Out;
	wire WR;
	wire BNE;
	
	
	
   //register file 
	wire REGISTER_FILE_WE_In;
	wire [4:0] REGISTER_FILE_Address_In;
	wire [4:0] REGISTER_FILE_A_Read_In;
	wire [4:0] REGISTER_FILE_B_Read_In;
	wire [31:0] REGISTER_FILE_A_Out;
	wire [31:0] REGISTER_FILE_B_Out;
	wire [4:0] REGISTER_FILE_A_Read_Address;
	wire REGISTER_FILE_WE_CTRL_ID_EX_Output;
	wire [31:0] REGISTER_A_Out;
	wire REGISTER_FILE_WE_Tramitter;
	wire [4:0] REGISTER_FILE_Address_Tramitter;
	
	
	
   //MUX
	wire MUX_EX_00;
	wire MUX_EX_01;
	wire [31:0] MUX_IF_ID;
	wire MUX_03;
	wire MUX_EX_00_In;
	wire MUX_EX_01_In;
	wire MUX_WB_01;
	wire MUX_WB_01_In;
	
	
	
   //MUL
	wire MUL_Start;
	wire MUL_Start_In;
	wire [15:0] Multiplicando;
	wire [15:0] Multiplicador;
	wire [31:0] MUL_Out;
	
	
	
   //ALU
	wire [1:0] ALU_OP_In;
	wire [31:0] B_In;
	wire [31:0] ALU_Out;
	wire [1:0] ALU_Operation;
	
	
	
   //MEM
	wire [31:0] DATAMEM_Out;
	wire [7:0] CTRL_MEM_WB_Out;
	wire [31:0] D_MEM_WB_Out;
	wire [31:0] DATA_Tramitter; 
	
	assign MUX_WB_01_In = CTRL_ID_EX_Out[0];
	assign WE = CTRL_ID_EX_Out[1];
	assign MUX_EX_01_In = CTRL_ID_EX_Out[2];
	assign MUX_EX_00_In = CTRL_ID_EX_Out[3];
	assign ALU_OP_In = CTRL_ID_EX_Out[5:4];
	assign REGISTER_FILE_WE_Tramitter = CTRL_ID_EX_Out[6];
	assign REGISTER_FILE_Address_Tramitter = CTRL_ID_EX_Out[11:7];
	assign MUL_Start_In = CTRL_ID_EX_Out[12];
	assign branchFlag = CTRL_ID_EX_Out[13];
	
	assign Multiplicando = REGISTER_A_Out[15:0];
	assign Multiplicador = Data_BUS_WRITE[15:0];
	assign GLOBAL_Offset = MUX_IF_ID[15:0];

	
	assign REGISTER_FILE_Address_In = CTRL_MEM_WB_Out[7:3];
	assign REGISTER_FILE_WE_In = CTRL_MEM_WB_Out[2];
	assign MUX_WB_01 = CTRL_MEM_WB_Out[1];
	assign CS_WB = CTRL_MEM_WB_Out[0];
	
	PLL PLL_00 (
	.inclk0(CLK),
	.c0(CLK_SYS),
	.c1(CLK_MUL)
);

pc PROGRAM_COUNTER (
	.clk(CLK_SYS),
	.rst(RST),
	.Flag_Zero(zeroFlag),
	.BNE_On(branchFlag),
	.BNE_Offset(branchOffset),
	.JUMP_Flag(jmpFlag),
	.JUMP_Address(jmpAddress),
	.PC_Out(ADDR_Prog)
);

ADDRDecoding_Prog PROG_MEM_ADDRESS_DECODER (
	.ADDRESS_In(ADDR_Prog),
	.ADDRESS_Out(OUTPUT),
	.CS(CS_P)
);

mux MUX00 (
	.in({INSTMEM_Out, Prog_BUS_READ}),
	.sel(CS_P),
	.out(MUX_IF_ID)
);

InstMem INSTRUCTION_MEMORY (
	.clock(CLK_SYS),
	.address(OUTPUT),
	.q(INSTMEM_Out)
);

extend EXTEND_00 (
	.OFFSET_In(GLOBAL_Offset),
	.OFFSET_Out(EX)
);

register REGISTER_00 (
	.Clk(CLK_SYS),
	.rst(RST),
	.d(EX),
	.q(branchOffset)
);

registerfile REGISTER_BANK (
	.clk(CLK_SYS),
	.rst(RST),
	.wr(REGISTER_FILE_WE_In),
	.dataIn(writeBack),
	.wrAddress(REGISTER_FILE_Address_In),
	.rdAddress1(REGISTER_FILE_A_Read_In),
	.rdAddress2(REGISTER_FILE_B_Read_In),
	.dataOut1(REGISTER_FILE_A_Out),
	.dataOut2(REGISTER_FILE_B_Out)
);

control CONTROL_00 (
	.CONTROL_Entrace(MUX_IF_ID),
	.BRANCH_Flag_Input(branchFlag),
	.ZERO_Flag_Input(zeroFlag),
	.R0(REGISTER_FILE_A_Read_In),
	.R1(REGISTER_FILE_B_Read_In),
	.R2(REGISTER_FILE_A_Read_Address),
	.REGISTER_WE(REGISTER_FILE_WE_CTRL_ID_EX_Output),
	.ALU_Operation(ALU_Operation),
	.MUX_01(MUX_EX_00),
	.MUX_02(MUX_EX_01),
	.MUX_03(MUX_03),
	.WR(WR),
	.MUL_Start(MUL_Start),
	.BNE(BNE),
	.JUMP(jmpFlag),
	.JUMP_Address(jmpAddress)
);

register #(14) REGISTER_03 (
	.Clk(CLK_SYS),
	.rst(RST),
	.d({BNE, MUL_Start, REGISTER_FILE_A_Read_Address,
	    REGISTER_FILE_WE_CTRL_ID_EX_Output,
	    ALU_Operation, MUX_EX_00, MUX_EX_01, WR, MUX_03}),
	.q(CTRL_ID_EX_Out)
);

register REGISTER_01 (
	.Clk(CLK_SYS),
	.rst(RST),
	.d(REGISTER_FILE_A_Out),
	.q(REGISTER_A_Out)
);

register REGISTER_02 (
	.Clk(CLK_SYS),
	.rst(RST),
	.d(REGISTER_FILE_B_Out),
	.q(Data_BUS_WRITE)
);

mux MUX_01 (
	.in({branchOffset, Data_BUS_WRITE}),
	.sel(MUX_EX_00_In),
	.out(B_In)
);

alu ALU_00 (
	.a(REGISTER_A_Out),
	.b(B_In),
	.sel(ALU_OP_In),
	.out(ALU_Out),
	.zeroFlag(zeroFlag)
);

Multiplicador MULTIPLIER (
	.Clk(CLK_MUL),
	.rst(RST),
	.St(MUL_Start_In),
	.Multiplicando(Multiplicando),
	.Multiplicador(Multiplicador),
	.Produto(MUL_Out)
);

mux MUX_02 (
	.in({ALU_Out, MUL_Out}),
	.sel(MUX_EX_01_In),
	.out(ADDR)
);

ADDRDecoding MEM_PROG_ADDRESS_DECODER (
	.ADDRESS_In(ADDR),
	.ADDRESS_Out(iAddress),
	.WE(WE),
	.iWE(iWE),
	.cs(CS)
);

datamemory DATA_MEMORY (
	.address(iAddress),
	.clock(CLK_SYS),
	.data(Data_BUS_WRITE),
	.wren(iWE),
	.q(DATAMEM_Out)
);

mux MUX_003 (
	.in({DATAMEM_Out, Data_BUS_READ}),
	.sel(CS_WB),
	.out(DATA_Tramitter)
);

mux MUX_04 (
	.in({DATA_Tramitter, D_MEM_WB_Out}),
	.sel(MUX_WB_01),
	.out(writeBack)
);

register #(8) REGISTER_04 (
	.Clk(CLK_SYS),
	.rst(RST),
	.d({REGISTER_FILE_Address_Tramitter,
	    REGISTER_FILE_WE_Tramitter,
	    MUX_WB_01_In,
	    CS}),
	.q(CTRL_MEM_WB_Out)
);

register REGISTER_05 (
	.Clk(CLK_SYS),
	.rst(RST),
	.d(ADDR),
	.q(D_MEM_WB_Out)
);

endmodule
