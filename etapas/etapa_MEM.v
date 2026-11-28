`timescale 1ns / 1ps
    
module Memoria_Datos #(
    parameter ADDR_BITS = 8                 // 2^8 = 256 palabras de 32 bits
)(
    input  wire        CLK,
    input  wire        MemWrite,            // 1 = sw
    input  wire        MemRead,             // 1 = lw
    input  wire [31:0] Address_In,          // direccion (viene de la ALU)
    input  wire [31:0] Data_In,             // dato a guardar (viene de registros)
    output wire [31:0] Data_Out             // dato leido (hacia etapa_WB)
);

    // Arreglo de memoria: 2^ADDR_BITS palabras de 32 bits
    reg [31:0] mem [0:(1 << ADDR_BITS) - 1];

    // Solo se usan los bits bajos de la direccion
    wire [ADDR_BITS-1:2] addr = Address_In[ADDR_BITS-1:2];

    // Inicializar en 0 para evitar 'X' en simulacion
    integer i;
    initial begin
        for (i = 0; i < (1 << ADDR_BITS); i = i + 1)
            mem[i] = 32'b0;
    end

    // Escritura sincrona (sw)
    always @(posedge CLK) begin
        if (MemWrite)
            mem[addr] <= Data_In;
    end

    // Lectura (lw): si MemRead == 0 la salida queda en 0
    assign Data_Out = MemRead ? mem[addr] : 32'b0;

endmodule


//==============================================================================
// etapa_MEM
// Etapa de acceso a memoria del datapath. Encapsula e instancia Memoria_Datos
// y entrega el dato leido a etapa_WB.
//==============================================================================
module etapa_MEM (
    input  wire        Branch,
    input  wire        zero,
    input  wire        CLK,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire [31:0] Address_In,          // resultado de la ALU
    input  wire [31:0] Data_In,             // dato del registro a escribir (sw)
    output wire [31:0] Data_Out,            // dato leido -> etapa_WB
    output wire        pc_src
);

    assign pc_src = Branch & zero;

    Memoria_Datos mem_datos (
        .CLK        (CLK),
        .MemWrite   (MemWrite),
        .MemRead    (MemRead),
        .Address_In (Address_In),
        .Data_In    (Data_In),
        .Data_Out   (Data_Out)
    );

endmodule
