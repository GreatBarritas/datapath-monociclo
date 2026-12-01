
// 1. Unidad de Control Principal
module Unidad_Control (
    input  wire [5:0] op,
    output reg        RegDst,
    output reg        Jump,
    output reg        Branch,
    output reg        MemRead,
    output reg        MemtoReg,
    output reg  [2:0] ALUOp,
    output reg        MemWrite,
    output reg        ALU_Src,
    output reg        en_BR,
    output reg        ZeroExt
);

    always @(*) begin
        // Valores por defecto en 0 para evitar latches
        RegDst   = 1'b0;
        Jump     = 1'b0;
        Branch   = 1'b0;
        MemRead  = 1'b0;
        MemtoReg = 1'b0;
        ALUOp    = 3'b000;
        MemWrite = 1'b0;
        ALU_Src  = 1'b0;
        en_BR    = 1'b0;
        ZeroExt  = 1'b0;

        case (op)
            6'b000000: begin // Tipo R (add, sub, and, or, slt, nor)
                RegDst   = 1'b1;
                ALUOp    = 3'b010;
                en_BR    = 1'b1;
            end

            6'b100011: begin // lw
                MemRead  = 1'b1;
                MemtoReg = 1'b1;
                ALUOp    = 3'b000;
                ALU_Src  = 1'b1;
                en_BR    = 1'b1;
            end

            6'b101011: begin // sw
                ALUOp    = 3'b000;
                MemWrite = 1'b1;
                ALU_Src  = 1'b1;
            end

            6'b000100: begin // beq
                Branch   = 1'b1;
                ALUOp    = 3'b001;
            end

            6'b001000: begin // addi
                ALUOp    = 3'b000;
                ALU_Src  = 1'b1;
                en_BR    = 1'b1;
            end

            6'b001010: begin // slti (opcional, ya soportado en ALU_Control)
                ALUOp    = 3'b011;
                ALU_Src  = 1'b1;
                en_BR    = 1'b1;
            end

            6'b001100: begin // andi (opcional, ya soportado en ALU_Control)
                ALUOp    = 3'b100;
                ALU_Src  = 1'b1;
                en_BR    = 1'b1;
                ZeroExt  = 1'b1;
            end

            6'b001101: begin // ori (opcional, ya soportado en ALU_Control)
                ALUOp    = 3'b101;
                ALU_Src  = 1'b1;
                en_BR    = 1'b1;
                ZeroExt  = 1'b1;
            end

            6'b000010: begin // j (Jump)
                Jump     = 1'b1;
            end

            default: begin
                // Mantiene todo en 0
            end
        endcase
    end

endmodule

// 2. Extensor de Signo (16 bits -> 32 bits)
module Sign_Ext (
    input  wire [15:0] Immediate,
    input  wire        ZeroExt,
    output wire [31:0] Immediate_Ext
);
    assign Immediate_Ext = ZeroExt ? {16'b0, Immediate} : {{16{Immediate[15]}}, Immediate};
endmodule

// 3. Módulo Contenedor de la Etapa ID
module etapa_ID (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] instruccion,
    input  wire [31:0] pc_mas_4,
    input  wire [31:0] dato_escribir,
    input  wire        reg_write_in,

    // Salidas de datos
    output wire [31:0] dato_1,
    output wire [31:0] dato_2,
    output wire [31:0] inmediato_ext,
    output wire [31:0] dir_jump,

    // Salidas de control
    output wire        RegDst,
    output wire        Jump,
    output wire        Branch,
    output wire        MemRead,
    output wire        MemtoReg,
    output wire [2:0]  ALUOp,
    output wire        MemWrite,
    output wire        ALUSrc,
    output wire        RegWrite
);

    // Cable interno de 5 bits para la dirección del registro destino (AW)
    wire [4:0] registro_destino;
    wire       zero_ext_ctrl;

    // Cálculo de dirección destino para instrucción Jump (j)
    assign dir_jump = {pc_mas_4[31:28], instruccion[25:0], 2'b00};

    // Instancia de Unidad de Control
    Unidad_Control u_control (
        .op       (instruccion[31:26]),
        .RegDst   (RegDst),
        .Jump     (Jump),
        .Branch   (Branch),
        .MemRead  (MemRead),
        .MemtoReg (MemtoReg),
        .ALUOp    (ALUOp),
        .MemWrite (MemWrite),
        .ALU_Src  (ALUSrc),
        .en_BR    (RegWrite),
        .ZeroExt  (zero_ext_ctrl)
    );

    // Instancia de Mux2 (5 bits) para elegir entre rt [20:16] y rd [15:11]
    mux2_1 #(.WIDTH(5)) Mux2 (
        .sel    (RegDst),
        .A      (instruccion[20:16]),
        .B      (instruccion[15:11]),
        .Salida (registro_destino)
    );

    // Instancia del Banco de Registros
    Banco_Registros u_banco_reg (
        .clk         (clk),
        .reset       (reset),
        .RegWrite    (reg_write_in),
        .read_reg_1  (instruccion[25:21]), // rs
        .read_reg_2  (instruccion[20:16]), // rt
        .write_reg   (registro_destino),   // AW
        .write_data  (dato_escribir),
        .read_data_1 (dato_1),
        .read_data_2 (dato_2)
    );

    // Instancia del Extensor de Signo
    Sign_Ext u_sign_ext (
        .Immediate     (instruccion[15:0]),
        .ZeroExt       (zero_ext_ctrl),
        .Immediate_Ext (inmediato_ext)
    );

endmodule