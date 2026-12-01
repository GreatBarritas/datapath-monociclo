`timescale 1ns / 1ns

module datapath_32bits_tb;

    // Entradas del UUT (reg)
    reg clk;
    reg reset;

    // Salidas del UUT (wire)
    wire [31:0] pc_actual;
    wire [31:0] instruccion_actual;
    wire [31:0] resultado_alu;

    // Instancia del procesador monociclo (UUT)
    datapath_32bits DUV (
        .clk                (clk),
        .reset              (reset),
        .pc_actual          (pc_actual),
        .instruccion_actual (instruccion_actual),
        .resultado_alu      (resultado_alu)
    );

    // Generador de reloj: periodo de 10 ns (100 MHz)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Estímulos y monitoreo de simulación
    initial begin
        // 1. Aplicar reset inicial para limpiar PC y Banco de Registros
        reset = 1'b1;
        #12;
        reset = 1'b0;

        // 2. Ejecutar 18 ciclos efectivos (20 palabras en ROM menos 2 saltadas)
        repeat (18) @(posedge clk);
        #2;

        // 3. Reporte automático de verificación completa
        $display("==================================================================");
        $display(" VALIDACION COMPLETA - 13 INSTRUCCIONES Y CASOS BORDE MIPS 32B");
        $display("==================================================================");
        $display("PC final       : 0x%h (Esperado: 0x00000050)", pc_actual);
        $display("$zero (reg[0]) : %0d (Esperado: 0 - escritura bloqueada)", DUV.ID_stage.u_banco_reg.registros[0]);
        $display("$t0 (reg[8])   : %0d (Esperado: 10 - addi / no alterado por beq)", $signed(DUV.ID_stage.u_banco_reg.registros[8]));
        $display("$t1 (reg[9])   : %0d (Esperado: -5 - addi neg / no alterado por j)",$signed(DUV.ID_stage.u_banco_reg.registros[9]));
        $display("$t2 (reg[10])  : %0d (Esperado: 5  - add)",  $signed(DUV.ID_stage.u_banco_reg.registros[10]));
        $display("$t3 (reg[11])  : %0d (Esperado: 15 - sub)",  $signed(DUV.ID_stage.u_banco_reg.registros[11]));
        $display("$t4 (reg[12])  : %0d (Esperado: 10 - and)",  $signed(DUV.ID_stage.u_banco_reg.registros[12]));
        $display("$t5 (reg[13])  : %0d (Esperado: -5 - or)",   $signed(DUV.ID_stage.u_banco_reg.registros[13]));
        $display("$t6 (reg[14])  : %0d (Esperado: 1  - slt verdadero: -5 < 10)", DUV.ID_stage.u_banco_reg.registros[14]);
        $display("$t7 (reg[15])  : %0d (Esperado: 0  - slt falso: 10 < -5)",     DUV.ID_stage.u_banco_reg.registros[15]);
        $display("$s0 (reg[16])  : %0d (Esperado: 0  - slti falso: 10 < -1)",    DUV.ID_stage.u_banco_reg.registros[16]);
        $display("$s1 (reg[17])  : 0x%h (Esperado: 0x00008001 - ori ext. ceros)",  DUV.ID_stage.u_banco_reg.registros[17]);
        $display("$s2 (reg[18])  : 0x%h (Esperado: 0x00008001 - andi ext. ceros)", DUV.ID_stage.u_banco_reg.registros[18]);
        $display("$s3 (reg[19])  : 0x%h (Esperado: 0x00008001 - lw)",              DUV.ID_stage.u_banco_reg.registros[19]);
        $display("$s4 (reg[20])  : %0d (Esperado: 20 - add final tras jump)",      DUV.ID_stage.u_banco_reg.registros[20]);
        $display("MemDatos[1]    : 0x%h (Esperado: 0x00008001 - sw)",              DUV.MEM_stage.mem_datos.mem[1]);
        $display("==================================================================");

        $stop;
    end

    // Monitor ciclo por ciclo en cada flanco positivo de reloj
    always @(posedge clk) begin
        if (!reset) begin
            $display("T=%0t ns | PC=0x%02h | Instr=%b | ALU_Out=%0d",
                     $time, pc_actual, instruccion_actual, $signed(resultado_alu));
        end
    end

endmodule