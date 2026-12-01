`timescale 1ns / 1ns

// Testbench para ALU_Control
module ALU_Control_tb();

    // Registros y cables
    reg  [2:0] ALUOp;
    reg  [5:0] funct;

    wire [3:0] alu_ctrl;

    // Instancia del módulo bajo prueba
    ALU_Control DUV (
        .ALUOp    (ALUOp),
        .funct    (funct),
        .alu_ctrl (alu_ctrl)
    );

    task check_alu_ctrl;
        input [2:0]    op_in;
        input [5:0]    funct_in;
        input [3:0]    esperado;
        input [8*14:1] nombre;
        begin
            ALUOp = op_in;
            funct = funct_in;
            #100;
            if (alu_ctrl === esperado)
                $display("[PASS] %s (ALUOp=%b, funct=%b) -> alu_ctrl=%b", nombre, ALUOp, funct, alu_ctrl);
            else
                $display("[ERROR] %s (ALUOp=%b, funct=%b) -> Esperado: %b | Obtenido: %b", nombre, ALUOp, funct, esperado, alu_ctrl);
        end
    endtask

    initial begin
        $display("=== Iniciando Testbench de ALU_Control ===");
        ALUOp = 3'b000;
        funct = 6'b000000;
        #100;

        // Operaciones dictadas por ALUOp (no importa funct)
        check_alu_ctrl(3'b000, 6'bxxxxxx, 4'b0010, "lw/sw/addi");
        check_alu_ctrl(3'b001, 6'bxxxxxx, 4'b0110, "beq (SUB)");
        check_alu_ctrl(3'b011, 6'bxxxxxx, 4'b0111, "slti (SLT)");
        check_alu_ctrl(3'b100, 6'bxxxxxx, 4'b0000, "andi (AND)");
        check_alu_ctrl(3'b101, 6'bxxxxxx, 4'b0001, "ori (OR)");

        // Operaciones Tipo R (ALUOp = 010 + funct)
        check_alu_ctrl(3'b010, 6'b100000, 4'b0010, "R: add");
        check_alu_ctrl(3'b010, 6'b100010, 4'b0110, "R: sub");
        check_alu_ctrl(3'b010, 6'b100100, 4'b0000, "R: and");
        check_alu_ctrl(3'b010, 6'b100101, 4'b0001, "R: or");
        check_alu_ctrl(3'b010, 6'b101010, 4'b0111, "R: slt");

        $display("=== Fin de simulacion ALU_Control ===");
        $stop;
    end

endmodule

// Testbench para MIPSALU
module MIPSALU_tb();

    // Registros y cables
    reg  [3:0]  ALUctl;
    reg  [31:0] A;
    reg  [31:0] B;

    wire [31:0] ALUOut;
    wire        Zero;

    // Instancia del módulo bajo prueba
    MIPSALU DUV (
        .ALUctl (ALUctl),
        .A      (A),
        .B      (B),
        .ALUOut (ALUOut),
        .Zero   (Zero)
    );

    task check_alu;
        input [3:0]    ctl;
        input [31:0]   in_a;
        input [31:0]   in_b;
        input [31:0]   exp_out;
        input          exp_zero;
        input [8*14:1] nombre;
        begin
            ALUctl = ctl;
            A      = in_a;
            B      = in_b;
            #100;
            if (ALUOut === exp_out && Zero === exp_zero)
                $display("[PASS] %s -> ALUOut=0x%h | Zero=%b", nombre, ALUOut, Zero);
            else
                $display("[ERROR] %s -> Esperado: 0x%h (Z=%b) | Obtenido: 0x%h (Z=%b)",
                         nombre, exp_out, exp_zero, ALUOut, Zero);
        end
    endtask

    initial begin
        $display("=== Iniciando Testbench de MIPSALU ===");
        ALUctl = 4'd0;
        A      = 32'd0;
        B      = 32'd0;
        #100;

        //        ALUctl   A              B              ALUOut         Zero  Nombre
        check_alu(4'd0,    32'h0000_00FF, 32'h0000_0F0F, 32'h0000_000F, 1'b0, "AND");
        check_alu(4'd1,    32'h0000_00F0, 32'h0000_000F, 32'h0000_00FF, 1'b0, "OR");
        check_alu(4'd2,    32'd15,        32'd25,        32'd40,        1'b0, "ADD");
        check_alu(4'd6,    32'd30,        32'd10,        32'd20,        1'b0, "SUB != 0");
        check_alu(4'd6,    32'd50,        32'd50,        32'd0,         1'b1, "SUB == 0 (Z=1)");
        check_alu(4'd7,    32'd5,         32'd10,        32'd1,         1'b0, "SLT (A < B)");
        check_alu(4'd7,    32'd10,        32'd5,         32'd0,         1'b1, "SLT (A > B)");
        check_alu(4'd12,   32'h0000_0000, 32'h0000_0000, 32'hFFFF_FFFF, 1'b0, "NOR");
        check_alu(4'd15,   32'd99,        32'd88,        32'd0,         1'b1, "Default");

        $display("=== Fin de simulacion MIPSALU ===");
        $stop;
    end

endmodule

// Testbench para etapa_EX
module etapa_EX_tb;

    // Registros y cables
    reg  [2:0]  ALUOp;
    reg         ALUSrc;
    reg  [31:0] pc_mas_4;
    reg  [31:0] dato_1;
    reg  [31:0] dato_2;
    reg  [31:0] inmediato_ext;
    reg  [5:0]  funct;

    wire [31:0] dir_branch;
    wire [31:0] alu_resultado;
    wire        zero;

    integer errores;

    etapa_EX DUV (
        .ALUOp         (ALUOp),
        .ALUSrc        (ALUSrc),
        .pc_mas_4      (pc_mas_4),
        .dato_1        (dato_1),
        .dato_2        (dato_2),
        .inmediato_ext (inmediato_ext),
        .funct         (funct),
        .dir_branch    (dir_branch),
        .alu_resultado (alu_resultado),
        .zero          (zero)
    );

    task check_ex;
        input [2:0]    op_in;
        input          src_in;
        input [31:0]   pc4_in;
        input [31:0]   d1_in;
        input [31:0]   d2_in;
        input [31:0]   imm_in;
        input [5:0]    fn_in;
        input [31:0]   exp_alu;
        input          exp_z;
        input [31:0]   exp_br;
        input [8*16:1] nombre;
        begin
            ALUOp         = op_in;
            ALUSrc        = src_in;
            pc_mas_4      = pc4_in;
            dato_1        = d1_in;
            dato_2        = d2_in;
            inmediato_ext = imm_in;
            funct         = fn_in;
            #20;
            if (alu_resultado === exp_alu && zero === exp_z && dir_branch === exp_br)
                $display("[PASS] %s -> ALU=0x%h | Z=%b | dir_branch=0x%h",
                         nombre, alu_resultado, zero, dir_branch);
            else begin
                $display("[ERROR] %s -> Esperado: ALU=0x%h, Z=%b, BR=0x%h | Obtenido: ALU=0x%h, Z=%b, BR=0x%h",
                         nombre, exp_alu, exp_z, exp_br, alu_resultado, zero, dir_branch);
                errores = errores + 1;
            end
        end
    endtask

    initial begin
        $display("=== Iniciando Testbench de etapa_EX ===");
        errores = 0;

        // 1. Tipo R: add (ALUSrc=0 elige dato_2, ALUOp=010, funct=100000)
        check_ex(3'b010, 1'b0, 32'h0000_0008, 32'd10, 32'd25, 32'd4, 6'b100000,
                 32'd35, 1'b0, 32'h0000_0018, "R: add");

        // 2. Tipo R: sub (ALUSrc=0, ALUOp=010, funct=100010)
        check_ex(3'b010, 1'b0, 32'h0000_000C, 32'd30, 32'd12, 32'd0, 6'b100010,
                 32'd18, 1'b0, 32'h0000_000C, "R: sub");

        // 3. Tipo R: slt con signo (-5 < 10 -> 1)
        check_ex(3'b010, 1'b0, 32'h0000_0010, -32'sd5, 32'sd10, 32'd0, 6'b101010,
                 32'd1, 1'b0, 32'h0000_0010, "R: slt (-5 < 10)");

        // 4. Tipo R: AND (ALUOp=010, funct=100100)
        check_ex(3'b010, 1'b0, 32'h0000_0008, 32'h0000_00FF, 32'h0000_0F0F,
                 32'd0, 6'b100100, 32'h0000_000F, 1'b0, 32'h0000_0008, "R: and");

        // 5. Tipo R: OR (ALUOp=010, funct=100101)
        check_ex(3'b010, 1'b0, 32'h0000_000C, 32'h0000_00F0, 32'h0000_000F,
                 32'd0, 6'b100101, 32'h0000_00FF, 1'b0, 32'h0000_000C, "R: or");

        // 6. Tipo I: lw/sw/addi (ALUSrc=1 elige inmediato_ext, ALUOp=000 -> suma)
        check_ex(3'b000, 1'b1, 32'h0000_0014, 32'd100, 32'd999, 32'd16, 6'bxxxxxx,
                 32'd116, 1'b0, 32'h0000_0054, "I: lw/sw/addi");

        // 7. Tipo I: ori con inmediato alto (ALUSrc=1, ALUOp=101)
        check_ex(3'b101, 1'b1, 32'h0000_0018, 32'h0000_00F0, 32'd0, 32'h0000_8001, 6'bxxxxxx,
                 32'h0000_80F1, 1'b0, 32'h0002_001C, "I: ori");

        // 8. Tipo I: andi (ALUSrc=1, ALUOp=100)
        check_ex(3'b100, 1'b1, 32'h0000_001C, 32'h0000_800F, 32'd0, 32'h0000_8001, 6'bxxxxxx,
                 32'h0000_8001, 1'b0, 32'h0002_0020, "I: andi");

        // 9. Tipo I: beq tomado (dato_1 == dato_2 -> Z=1, dir_branch = 0x20 + (3 << 2) = 0x2C)
        check_ex(3'b001, 1'b0, 32'h0000_0020, 32'd42, 32'd42, 32'd3, 6'bxxxxxx,
                 32'd0, 1'b1, 32'h0000_002C, "I: beq tomado");

        // 10. Tipo I: beq hacia atrás con inmediato negativo (-2 -> -8 bytes: 0x20 - 8 = 0x18)
        check_ex(3'b001, 1'b0, 32'h0000_0020, 32'd7, 32'd7, -32'sd2, 6'bxxxxxx,
                 32'd0, 1'b1, 32'h0000_0018, "I: beq atras");

        if (errores == 0) $display("\n=== TODAS LAS PRUEBAS DE etapa_EX PASARON ===");
        else              $display("\n=== %0d ERROR(ES) EN etapa_EX ===", errores);
        $stop;
    end

endmodule