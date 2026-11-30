`timescale 1ns / 1ns

// Testbench para ALU_Control
module ALU_Control_tb();

    // Entradas
    reg  [2:0] ALUOp;
    reg  [5:0] funct;

    // Salida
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

    // Entradas
    reg  [3:0]  ALUctl;
    reg  [31:0] A;
    reg  [31:0] B;

    // Salidas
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