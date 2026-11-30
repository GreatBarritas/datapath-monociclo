module etapa_WB (
    input  wire [31:0] alu_resultado,  // Resultado de 32 bits de la ALU
    input  wire [31:0] mem_dato,      // Salida de Memoria_Datos
    input  wire        MemtoReg,       // Señal de control (0: ALU, 1: Memoria)
    output wire [31:0] DW              // Dato final hacia Banco_Registros
);

// Componentes internos: (N/A)

// Instancia de Mux1 (32 bits)
mux2_1 #(.WIDTH(32)) Mux1 (
    .sel (MemtoReg),
    .A (alu_resultado),
    .B (mem_dato),
    .Salida (DW)
);

endmodule
