`timescale 1ns/1ns

// Testbench para Unidad_Control
module Unidad_Control_tb();

    // registros y cables
    reg [5:0] op;

    wire       RegDst;
    wire       Jump;
    wire       Branch;
    wire       MemRead;
    wire       MemtoReg;
    wire [2:0] ALUOp;
    wire       MemWrite;
    wire       ALU_Src;
    wire       en_BR;

    // Instancia del módulo bajo prueba (DUV)
    Unidad_Control DUV (
        .op       (op),
        .RegDst   (RegDst),
        .Jump     (Jump),
        .Branch   (Branch),
        .MemRead  (MemRead),
        .MemtoReg (MemtoReg),
        .ALUOp    (ALUOp),
        .MemWrite (MemWrite),
        .ALU_Src  (ALU_Src),
        .en_BR    (en_BR)
    );

    // Tarea auxiliar para verificar el vector completo de 11 bits de control
    // Orden: {RegDst, Jump, Branch, MemRead, MemtoReg, ALUOp[2:0], MemWrite, ALU_Src, en_BR}
    task check_ctrl;
        input [5:0]  opcode;
        input [10:0] esperado;
        input [8*10:1] nombre_inst;
        reg   [10:0] actual;
        begin
            op = opcode;
            #100;
            actual = {RegDst, Jump, Branch, MemRead, MemtoReg, ALUOp, MemWrite, ALU_Src, en_BR};
            if (actual === esperado)
                $display("[PASS] %s (op=%b) -> Control = %b", nombre_inst, op, actual);
            else
                $display("[ERROR] %s (op=%b) -> Esperado: %b | Obtenido: %b", nombre_inst, op, esperado, actual);
        end
    endtask

    initial begin
        $display("=== Iniciando Testbench de Unidad_Control ===");
        op = 6'b000000;
        #100;

        //            opcode      {RegDst, Jump, Branch, MemRead, MemtoReg, ALUOp, MemWrite, ALU_Src, en_BR}
        check_ctrl(6'b000000, 11'b1_0_0_0_0_010_0_0_1, "Tipo R");
        check_ctrl(6'b100011, 11'b0_0_0_1_1_000_0_1_1, "lw");
        check_ctrl(6'b101011, 11'b0_0_0_0_0_000_1_1_0, "sw");
        check_ctrl(6'b000100, 11'b0_0_1_0_0_001_0_0_0, "beq");
        check_ctrl(6'b001000, 11'b0_0_0_0_0_000_0_1_1, "addi");
        check_ctrl(6'b001010, 11'b0_0_0_0_0_011_0_1_1, "slti");
        check_ctrl(6'b001100, 11'b0_0_0_0_0_100_0_1_1, "andi");
        check_ctrl(6'b001101, 11'b0_0_0_0_0_101_0_1_1, "ori");
        check_ctrl(6'b000010, 11'b0_1_0_0_0_000_0_0_0, "j (Jump)");
        check_ctrl(6'b111111, 11'b0_0_0_0_0_000_0_0_0, "Default");

        $display("=== Fin de simulacion Unidad_Control ===");
        $stop;
    end

endmodule


// Testbench para Sign_Ext
module Sign_Ext_tb();


    // registros y cables
    reg  [15:0] Immediate;
    wire [31:0] Immediate_Ext;

    Sign_Ext DUV (
        .Immediate     (Immediate),
        .Immediate_Ext (Immediate_Ext)
    );

    initial begin
        $display("=== Iniciando Testbench de Sign_Ext ===");

        // Caso 1: Cero
        Immediate = 16'h0000;
        #10;
        $display("In: 0x%h -> Out: 0x%h (Esperado: 0x00000000)", Immediate, Immediate_Ext);

        // Caso 2: Positivo (+25)
        Immediate = 16'h0019;
        #100;
        $display("In: 0x%h -> Out: 0x%h (Esperado: 0x00000019)", Immediate, Immediate_Ext);

        // Caso 3: Máximo positivo de 16 bits (+32767)
        Immediate = 16'h7FFF;
        #100;
        $display("In: 0x%h -> Out: 0x%h (Esperado: 0x00007FFF)", Immediate, Immediate_Ext);

        // Caso 4: Negativo (-1)
        Immediate = 16'hFFFF;
        #100;
        $display("In: 0x%h -> Out: 0x%h (Esperado: 0xFFFFFFFF)", Immediate, Immediate_Ext);

        // Caso 5: Negativo (-16, típico desplazamiento de branch hacia atrás)
        Immediate = 16'hFFF0;
        #100;
        $display("In: 0x%h -> Out: 0x%h (Esperado: 0xFFFFFFF0)", Immediate, Immediate_Ext);

        // Caso 6: Mínimo negativo de 16 bits (-32768)
        Immediate = 16'h8000;
        #100;
        $display("In: 0x%h -> Out: 0x%h (Esperado: 0xFFFF8000)", Immediate, Immediate_Ext);

        $display("=== Fin de simulacion Sign_Ext ===");
        $stop;
    end

endmodule


// Testbench para Banco_Registros
module Banco_Registros_tb();

    // Entradas
    reg         clk;
    reg         reset;
    reg         RegWrite;
    reg  [25:21] read_reg_1;
    reg  [20:16] read_reg_2;
    reg  [4:0]  write_reg;
    reg  [31:0] write_data;

    // Salidas
    wire [31:0] read_data_1;
    wire [31:0] read_data_2;

    // Instancia del módulo bajo prueba
    Banco_Registros DUV (
        .clk         (clk),
        .reset       (reset),
        .RegWrite    (RegWrite),
        .read_reg_1  (read_reg_1),
        .read_reg_2  (read_reg_2),
        .write_reg   (write_reg),
        .write_data  (write_data),
        .read_data_1 (read_data_1),
        .read_data_2 (read_data_2)
    );

    // Generador de reloj: periodo = 100 ns (flanco de subida en 50, 150, 250...)
    always #50 clk = ~clk;

    initial begin
        $display("=== Iniciando Testbench de Banco_Registros ===");
        clk        = 1'b0;
        reset      = 1'b1;
        RegWrite   = 1'b0;
        read_reg_1 = 5'd0;
        read_reg_2 = 5'd0;
        write_reg  = 5'd0;
        write_data = 32'd0;

        // 1. Mantener reset activo durante 1 ciclo
        #100;
        reset = 1'b0;
        $display("[INFO] Reset liberado.");

        // 2. Escribir 0x000000AA en $t0 (registro 8)
        @(negedge clk);
        RegWrite   = 1'b1;
        write_reg  = 5'd8;
        write_data = 32'h0000_00AA;
        @(posedge clk); #1; // Esperar flanco de subida + 1ns de propagación

        // 3. Escribir 0x12345678 en $t1 (registro 9)
        @(negedge clk);
        write_reg  = 5'd9;
        write_data = 32'h1234_5678;
        @(posedge clk); #1;

        // 4. Lectura asíncrona simultánea de $t0 (8) y $t1 (9)
        RegWrite   = 1'b0;
        read_reg_1 = 5'd8;
        read_reg_2 = 5'd9;
        #20;
        if (read_data_1 === 32'h0000_00AA && read_data_2 === 32'h1234_5678)
            $display("[PASS] Lectura doble ($t0=0x%h, $t1=0x%h)", read_data_1, read_data_2);
        else
            $display("[ERROR] Lectura doble -> Esperado: 0x000000AA y 0x12345678 | Obtenido: 0x%h y 0x%h", read_data_1, read_data_2);

        // 5. Intentar sobrescribir $t0 (8) con RegWrite = 0 (debe bloquearse)
        @(negedge clk);
        RegWrite   = 1'b0;
        write_reg  = 5'd8;
        write_data = 32'hDEAD_BEEF;
        @(posedge clk); #1;
        if (read_data_1 === 32'h0000_00AA)
            $display("[PASS] Bloqueo con RegWrite=0 ($t0 mantiene 0x%h)", read_data_1);
        else
            $display("[ERROR] Se escribio en $t0 con RegWrite=0 -> Obtenido: 0x%h", read_data_1);

        // 6. Intentar escribir en $zero (registro 0) con RegWrite = 1 (debe ignorarse)
        @(negedge clk);
        RegWrite   = 1'b1;
        write_reg  = 5'd0;
        write_data = 32'hFFFF_FFFF;
        @(posedge clk); #1;
        RegWrite   = 1'b0;
        read_reg_1 = 5'd0;
        #20;
        if (read_data_1 === 32'h0000_0000)
            $display("[PASS] Proteccion de $zero (reg[0] = 0x%h)", read_data_1);
        else
            $display("[ERROR] $zero fue modificado -> Obtenido: 0x%h", read_data_1);

        // 7. Reset en caliente para comprobar que borra todo
        reset      = 1'b1;
        read_reg_1 = 5'd8;
        read_reg_2 = 5'd9;
        #50;
        if (read_data_1 === 32'h0000_0000 && read_data_2 === 32'h0000_0000)
            $display("[PASS] Reset limpia registros ($t0=0x%h, $t1=0x%h)", read_data_1, read_data_2);
        else
            $display("[ERROR] Reset no limpio registros -> Obtenido: 0x%h y 0x%h", read_data_1, read_data_2);

        #50;
        $display("=== Fin de simulacion Banco_Registros ===");
        $stop;
    end

endmodule