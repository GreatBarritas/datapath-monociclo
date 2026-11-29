`timescale 1ns / 1ps

//==============================================================================
// etapa_IF  (Instruction Fetch)
//x
//   PC --> ROM_Instruc --> instruccion
//    |
//    +--> PC + 4 --> Mux4 (Branch & zf) --> Mux5 (Jump) --> siguiente PC
//
// Mux4: sel = Branch & zf   A = PC+4        B = dir_branch
// Mux5: sel = Jump          A = salida Mux4 B = dir_jump
//
// Usa el modulo mux2_1 (mismo que etapa_ID): sel = 0 -> A, sel = 1 -> B.
// dir_branch (PC+4 + inmediato<<2) llega de afuera; no se calcula aqui.
//==============================================================================
module etapa_IF #(
    parameter ARCHIVO_ROM = "instruc.txt"
)(
    input  wire        clk,
    input  wire        reset,         // activo en alto, sincrono
    input  wire        Branch,        // de la unidad de control
    input  wire        zf,            // bandera zero de la ALU
    input  wire        Jump,          // de la unidad de control
    input  wire [31:0] dir_branch,    // direccion destino del beq

    output wire [31:0] instruccion,   // hacia etapa_ID
    output wire [31:0] pc_mas_4,      // hacia etapa_ID
    output wire [31:0] pc_actual      // PC actual (depuracion)
);

    //--------------------------------------------------------------------------
    // 1) Registro PC de 32 bits (inicializa y se resetea en 0)
    //--------------------------------------------------------------------------
    reg  [31:0] PC;
    wire [31:0] pc_siguiente;

    initial PC = 32'b0;

    always @(posedge clk) begin
        if (reset)
            PC <= 32'b0;
        else
            PC <= pc_siguiente;
    end

    assign pc_actual = PC;

    //--------------------------------------------------------------------------
    // 2) Sumador PC + 4
    //--------------------------------------------------------------------------
    assign pc_mas_4 = PC + 32'd4;

    //--------------------------------------------------------------------------
    // 3) Memoria de instrucciones (lee instruc.txt)
    //--------------------------------------------------------------------------
    ROM_Instruc #(.ARCHIVO(ARCHIVO_ROM)) u_rom (
        .Address     (PC),
        .Instruccion (instruccion)
    );

    //--------------------------------------------------------------------------
    // 4) Direccion de Jump: Shift Left 2 (26 -> 28 bits) y concatenacion con
    //    (PC+4)[31:28]
    //--------------------------------------------------------------------------
    wire [27:0] jump_shift2 = {instruccion[25:0], 2'b00};
    wire [31:0] dir_jump    = {pc_mas_4[31:28], jump_shift2};

    //--------------------------------------------------------------------------
    // 5) Mux4 (salto condicional) y Mux5 (salto incondicional)
    //--------------------------------------------------------------------------
    wire        sel_branch = Branch & zf;
    wire [31:0] salida_mux4;

    mux2_1 #(.WIDTH(32)) Mux4 (
        .sel    (sel_branch),
        .A      (pc_mas_4),
        .B      (dir_branch),
        .Salida (salida_mux4)
    );

    mux2_1 #(.WIDTH(32)) Mux5 (
        .sel    (Jump),
        .A      (salida_mux4),
        .B      (dir_jump),
        .Salida (pc_siguiente)
    );

endmodule
