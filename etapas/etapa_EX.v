module ALU_Control (
    input  wire [2:0] ALUOp,
    input  wire [5:0] funct,
    output reg  [3:0] alu_ctrl
);

    always @(*) begin
        case (ALUOp)
            3'b000: alu_ctrl = 4'b0010; // ADD (lw, sw, addi)
            3'b001: alu_ctrl = 4'b0110; // SUB (beq)
            3'b011: alu_ctrl = 4'b0111; // SLT (slti)
            3'b100: alu_ctrl = 4'b0000; // AND (andi)
            3'b101: alu_ctrl = 4'b0001; // OR  (ori)

            3'b010: begin // Tipo R: depende de funct
                case (funct)
                    6'b100000: alu_ctrl = 4'b0010; // add
                    6'b100010: alu_ctrl = 4'b0110; // sub
                    6'b100100: alu_ctrl = 4'b0000; // and
                    6'b100101: alu_ctrl = 4'b0001; // or
                    6'b101010: alu_ctrl = 4'b0111; // slt
                    default:   alu_ctrl = 4'b0010;
                endcase
            end

            default: alu_ctrl = 4'b0010;
        endcase
    end

endmodule

// Shift Left 2 de 32 bits
module ShiftLeft2 (
    input  wire [31:0] A,
    output wire [31:0] Salida
);
    assign Salida = {A[29:0], 2'b00};
endmodule

// Sumador de 32 bits (para Branch)
module Adder32 (
    input  wire [31:0] A,
    input  wire [31:0] B,
    output wire [31:0] Suma
);
    assign Suma = A + B;
endmodule

// ------------------------- Etapa EX -----------------------------------------------------

module etapa_EX (
    input  wire [2:0]  ALUOp,
    input  wire        ALUSrc,
    input  wire [31:0] pc_mas_4,
    input  wire [31:0] dato_1,
    input  wire [31:0] dato_2,
    input  wire [31:0] inmediato_ext,
    input  wire [5:0]  funct,        

    output wire [31:0] dir_branch,   // Dirección destino del Branch (PC + 4 + imm*4)
    output wire [31:0] alu_resultado,     // Resultado de 32 bits de MIPSALU
    output wire zero                  // Bandera Zero de MIPSALU
);

// --- Cables necesarios para esta etapa ---
wire [3:0]  alu_ctrl;        // Salida de 4 bits de ALU_Control
wire [31:0] mux3_out;        // Salida de Mux3 (segundo operando de la ALU)
wire [31:0] inmediato_shifted;     // Salida del Shift Left 2

// --- Instancias --------

// 1. Instancia de ALU_Control
ALU_Control u_alu_control (
     .ALUOp    (ALUOp),        // [2:0] desde Unidad de Control
     .funct    (funct),   // [5:0] desde Memoria de Instrucciones
     .alu_ctrl (alu_ctrl)      // [2:0] hacia MIPSALU
);

// 2. Instancia de Mux3 (32 bits): elige entre dato_2 (0) e inmediato_ext (1)
mux2_1 #(.WIDTH(32)) Mux3 (
     .A (dato_2),
     .B (inmediato_ext),
     .sel (ALUSrc),
     .Salida (mux3_out)
);

// 3. Shift Left 2 (32 bits) + Adder con pc_mas_4 para Branch
ShiftLeft2 u_shift_branch (
     .A  (inmediato_ext),
     .Salida (inmediato_shifted)
);

Adder32 u_adder_branch (
     .A   (pc_mas_4),
     .B   (inmediato_shifted),
     .Suma (dir_branch)
);

// 4. Instancia de MIPSALU
MIPSALU u_alu (
     .A            (dato_1),            // Operando A (desde Banco de Registros)
     .B            (mux3_out),       // Operando B (desde Mux3)
     .ALUctl          (alu_ctrl),       // Código de operación de 4 bits
     .ALUOut    (alu_resultado),     // Resultado de 32 bits
     .Zero    (zero)              // Bandera Zero
    );

endmodule
