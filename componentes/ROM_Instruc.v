
module ROM_Instruc #(
    parameter ARCHIVO = "instruc.txt"
)(
    input  wire [31:0] Address,
    output wire [31:0] Instruccion
);

    // 256 palabras de 32 bits (1 KB de memoria de programa)
    reg [31:0] mem [0:255];
    integer i;

    initial begin
        // Inicializa en NOP (0x00000000) para evitar 'X' en posiciones vacías
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'b0;

        // Carga el programa en binario (una instrucción de 32 bits por línea)
        $readmemb(ARCHIVO, mem);
    end

    // Alineación a palabra: PC avanza de 4 en 4, por eso se indexa con [9:2]
    assign Instruccion = mem[Address[9:2]];

endmodule