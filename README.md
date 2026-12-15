# Processador RISC 32-bit com Pipeline de 5 Estágios em FPGA
Implementação em Verilog HDL de um processador de arquitetura RISC de 32 bits com pipeline clássico de 5 estágios, sintetizado e validado em FPGA Altera/Intel Cyclone IV GX (`EP4CGX110CF23C7`).

## Arquitetura e Destaques Técnicos

* **Pipeline de 5 Estágios:** `IF` (Busca), `ID` (Decodificação), `EX` (Execução), `MEM` (Acesso à Memória) e `WB` (Write Back).
* **Desempenho:** Latência de 5 ciclos de clock e *throughput* de 1 instrução por ciclo em regime estacionário.
* **Multiplicador Sequencial com Domínio de Clock Acelerado:** Para evitar *stalls* no pipeline durante operações de multiplicação (34 ciclos internos), foi utilizada uma **PLL (ALTPLL)** a partir do cristal de 50 MHz da placa, gerando dois domínios de clock sincronizados e em fase (evitando metaestabilidade):
  * `c0`: Clock principal do sistema (CPU).
  * `c1`: Clock acelerado (34x) dedicado ao multiplicador sequencial.
* **Memórias:** ROM de instruções inicializada via arquivo `.hex`/`.mif` e RAM de dados externa com controle síncrono (`WE`).

## Análise de Temporização (TimeQuest Timing Analyzer)

Resultados obtidos na síntese para a FPGA **EP4CGX110CF23C7** (modelo *Slow 1200mV 85°C*):

| Domínio / Bloco | Fmax (TimeQuest) |
| :--- | :--- |
| **Sistema / CPU (`c0`)** | 47,15 MHz |
| **Multiplicador (`c1`)** | 249,38 MHz |
| **FSM Interna do Multiplicador** | 196,31 MHz |

* **Frequência máxima teórica do sistema:** ~7,33 MHz ($249,38 \div 34$) ou ~5,77 MHz considerando a restrição da máquina de estados interna.

## Ferramentas Utilizadas

* **Linguagem:** Verilog HDL
* **Síntese e Análise de Timing:** Intel Quartus Prime & TimeQuest Timing Analyzer
* **Verificação:** ModelSim (Simulação Gate-Level nos modelos *Slow 85°C* e *Fast 0°C*)

## Melhorias Futuras

* Substituição do multiplicador sequencial por blocos **DSP** dedicados da FPGA, eliminando a necessidade de divisão de clock e elevando a frequência operacional do sistema para próximo dos 47,15 MHz mantendo a latência de 5 ciclos e o *throughput* de 1 instrução/ciclo.