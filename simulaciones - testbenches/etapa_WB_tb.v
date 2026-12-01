`timescale 1ns / 1ns

module etapa_WB_tb;

    // Registros y cables
    reg  [31:0] alu_resultado;
    reg  [31:0] mem_dato;
    reg         MemtoReg;

    wire [31:0] DW;

    integer errores;

    etapa_WB DUV (
        .alu_resultado (alu_resultado),
        .mem_dato      (mem_dato),
        .MemtoReg      (MemtoReg),
        .DW            (DW)
    );

    initial begin
        $display("=== Iniciando Testbench de etapa_WB ===");
        errores       = 0;
        alu_resultado = 32'hAAAA_1111;
        mem_dato      = 32'h5555_9999;

        // 1. MemtoReg = 0 (Tipo R, addi, slti, andi, ori): debe salir alu_resultado
        MemtoReg = 1'b0;
        #20;
        if (DW === 32'hAAAA_1111)
            $display("[PASS] MemtoReg=0 -> DW = 0x%h (alu_resultado)", DW);
        else begin
            $display("[ERROR] MemtoReg=0 -> Esperado: 0xAAAA1111 | Obtenido: 0x%h", DW);
            errores = errores + 1;
        end

        // 2. MemtoReg = 1 (lw): debe salir mem_dato
        MemtoReg = 1'b1;
        #20;
        if (DW === 32'h5555_9999)
            $display("[PASS] MemtoReg=1 -> DW = 0x%h (mem_dato)", DW);
        else begin
            $display("[ERROR] MemtoReg=1 -> Esperado: 0x55559999 | Obtenido: 0x%h", DW);
            errores = errores + 1;
        end

        if (errores == 0) $display("\n=== TODAS LAS PRUEBAS DE etapa_WB PASARON ===");
        else              $display("\n=== %0d ERROR(ES) EN etapa_WB ===", errores);
        $stop;
    end

endmodule