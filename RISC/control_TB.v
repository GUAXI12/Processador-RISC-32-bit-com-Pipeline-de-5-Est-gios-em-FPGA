`timescale 1ns/100ps

module control_TB();

    // Entradas do módulo control
    reg [31:0] instruction;
    reg branch_flag; // Correspondente ao BRANCH_Flag_Input
    reg zero_flag;   // Correspondente ao ZERO_Flag_Input
    
    // Saídas do módulo control (Wires para monitorar)
    wire [4:0] R0, R1, R2;
    wire register_we;
    wire [1:0] alu_op;
    wire mux01, mux02, mux03;
    wire wr, mul_start, bne, jump;
    wire [25:0] jump_addr;
    
    // Instanciação do seu DUT (Device Under Test)
    control DUT
    (
        .CONTROL_Entrace(instruction),
        .BRANCH_Flag_Input(branch_flag),
        .ZERO_Flag_Input(zero_flag),
        
        .R0(R0),
        .R1(R1),
        .R2(R2),
        .REGISTER_WE(register_we),
        .ALU_Operation(alu_op),
        .MUX_01(mux01),
        .MUX_02(mux02),
        .MUX_03(mux03),
        .WR(wr),
        .MUL_Start(mul_start),
        .BNE(bne),
        .JUMP(jump),
        .JUMP_Address(jump_addr)
    );
    
    // Clock não é necessário no control.v (lógica combinacional), 
    // mas se precisar apenas para sincronia do TB:
    initial begin
        branch_flag = 0;
        zero_flag = 0;
        
        // Exemplo: Instrução tipo R (OPCODE 25)
        instruction = 32'h64000000; // Coloque aqui o binário real do seu MIPS
        #100;
        
        // Exemplo: LW (OPCODE 47)
        instruction = 32'b10111100000000000000000000000000; 
        #100;
        
        instruction = 32'b0;
        #100;
        
        $stop;
    end

endmodule