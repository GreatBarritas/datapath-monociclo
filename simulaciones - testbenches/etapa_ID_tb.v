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
    wire       ZeroExt;

    integer errores;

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
        .en_BR    (en_BR),
        .ZeroExt  (ZeroExt)
    );

    // Tarea auxiliar para verificar el vector completo de 12 bits de control
    // Orden: {RegDst, Jump, Branch, MemRead, MemtoReg, ALUOp[2:0], MemWrite, ALU_Src, en_BR, ZeroExt}
    task check_ctrl;
        input [5:0]  opcode;
        input [11:0] esperado;
        input [8*10:1] nombre_inst;
        reg   [11:0] actual;
        begin
            op = opcode;
            #20;
            actual = {RegDst, Jump, Branch, MemRead, MemtoReg, ALUOp, MemWrite, ALU_Src, en_BR, ZeroExt};
            if (actual === esperado)
                $display("[PASS] %s (op=%b) -> Control = %b", nombre_inst, op, actual);
            else begin
                $display("[ERROR] %s (op=%b) -> Esperado: %b | Obtenido: %b", nombre_inst, op, esperado, actual);
                errores = errores + 1;
            end
        end
    endtask

    initial begin
        $display("=== Iniciando Testbench de Unidad_Control ===");
        errores = 0;
        op      = 6'b000000;
        #20;

        //            opcode      {RegDst, Jump, Branch, MemRead, MemtoReg, ALUOp, MemWrite, ALU_Src, en_BR, ZeroExt}
        check_ctrl(6'b000000, 12'b1_0_0_0_0_010_0_0_1_0, "Tipo R");
        check_ctrl(6'b100011, 12'b0_0_0_1_1_000_0_1_1_0, "lw");
        check_ctrl(6'b101011, 12'b0_0_0_0_0_000_1_1_0_0, "sw");
        check_ctrl(6'b000100, 12'b0_0_1_0_0_001_0_0_0_0, "beq");
        check_ctrl(6'b001000, 12'b0_0_0_0_0_000_0_1_1_0, "addi");
        check_ctrl(6'b001010, 12'b0_0_0_0_0_011_0_1_1_0, "slti");
        check_ctrl(6'b001100, 12'b0_0_0_0_0_100_0_1_1_1, "andi");
        check_ctrl(6'b001101, 12'b0_0_0_0_0_101_0_1_1_1, "ori");
        check_ctrl(6'b000010, 12'b0_1_0_0_0_000_0_0_0_0, "j (Jump)");
        check_ctrl(6'b111111, 12'b0_0_0_0_0_000_0_0_0_0, "Default");

        if (errores == 0) $display("\n=== TODAS LAS PRUEBAS DE Unidad_Control PASARON ===");
        else              $display("\n=== %0d ERROR(ES) EN Unidad_Control ===", errores);
        $stop;
    end

endmodule


// Testbench para Sign_Ext
module Sign_Ext_tb();


    // registros y cables
    reg  [15:0] Immediate;
    reg         ZeroExt;

    wire [31:0] Immediate_Ext;

    integer errores;

    Sign_Ext DUV (
        .Immediate     (Immediate),
        .ZeroExt       (ZeroExt),
        .Immediate_Ext (Immediate_Ext)
    );

    task check_ext;
        input [15:0]   imm_in;
        input          zext_in;
        input [31:0]   esperado;
        input [8*18:1] descripcion;
        begin
            Immediate = imm_in;
            ZeroExt   = zext_in;
            #20;
            if (Immediate_Ext === esperado)
                $display("[PASS] %s: In=0x%h, ZeroExt=%b -> Out=0x%h",
                         descripcion, Immediate, ZeroExt, Immediate_Ext);
            else begin
                $display("[ERROR] %s: In=0x%h, ZeroExt=%b -> Esperado: 0x%h | Obtenido: 0x%h",
                         descripcion, Immediate, ZeroExt, esperado, Immediate_Ext);
                errores = errores + 1;
            end
        end
    endtask

    initial begin
        $display("=== Iniciando Testbench de Sign_Ext ===");
        errores = 0;

        // Extensión con signo (ZeroExt = 0): addi, slti, lw, sw, beq
        check_ext(16'h0000, 1'b0, 32'h0000_0000, "SignExt: Cero");
        check_ext(16'h0019, 1'b0, 32'h0000_0019, "SignExt: +25");
        check_ext(16'h7FFF, 1'b0, 32'h0000_7FFF, "SignExt: +32767");
        check_ext(16'hFFFF, 1'b0, 32'hFFFF_FFFF, "SignExt: -1");
        check_ext(16'hFFF0, 1'b0, 32'hFFFF_FFF0, "SignExt: -16");
        check_ext(16'h8000, 1'b0, 32'hFFFF_8000, "SignExt: -32768");

        // Extensión con ceros (ZeroExt = 1): andi, ori (bit 15 en 1)
        check_ext(16'h8001, 1'b1, 32'h0000_8001, "ZeroExt: 0x8001");
        check_ext(16'hFFFF, 1'b1, 32'h0000_FFFF, "ZeroExt: 0xFFFF");

        if (errores == 0) $display("\n=== TODAS LAS PRUEBAS DE Sign_Ext PASARON ===");
        else              $display("\n=== %0d ERROR(ES) EN Sign_Ext ===", errores);
        $stop;
    end

endmodule


// Testbench para Banco_Registros
module Banco_Registros_tb();

    // Cables y registros
    reg         clk;
    reg         reset;
    reg         RegWrite;
    reg  [25:21] read_reg_1;
    reg  [20:16] read_reg_2;
    reg  [4:0]  write_reg;
    reg  [31:0] write_data;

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


// Testbench para etapa_ID
module etapa_ID_tb();

    // Cables y Registros
    reg         clk;
    reg         reset;
    reg  [31:0] instruccion;
    reg  [31:0] pc_mas_4;
    reg  [31:0] dato_escribir;
    reg         reg_write_in;

    wire [31:0] dato_1;
    wire [31:0] dato_2;
    wire [31:0] inmediato_ext;
    wire [31:0] dir_jump;

    // Salidas de control
    wire        RegDst;
    wire        Jump;
    wire        Branch;
    wire        MemRead;
    wire        MemtoReg;
    wire [2:0]  ALUOp;
    wire        MemWrite;
    wire        ALUSrc;
    wire        RegWrite;

    integer errores;

    etapa_ID DUV (
        .clk           (clk),
        .reset         (reset),
        .instruccion   (instruccion),
        .pc_mas_4      (pc_mas_4),
        .dato_escribir (dato_escribir),
        .reg_write_in  (reg_write_in),
        .dato_1        (dato_1),
        .dato_2        (dato_2),
        .inmediato_ext (inmediato_ext),
        .dir_jump      (dir_jump),
        .RegDst        (RegDst),
        .Jump          (Jump),
        .Branch        (Branch),
        .MemRead       (MemRead),
        .MemtoReg      (MemtoReg),
        .ALUOp         (ALUOp),
        .MemWrite      (MemWrite),
        .ALUSrc        (ALUSrc),
        .RegWrite      (RegWrite)
    );

    // Reloj de 10 ns
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $display("=== Iniciando Testbench de etapa_ID ===");
        errores       = 0;
        reset         = 1'b1;
        instruccion   = 32'b0;
        pc_mas_4      = 32'h1000_0004;
        dato_escribir = 32'b0;
        reg_write_in  = 1'b0;

        #12;
        reset = 1'b0;

        // 1. Tipo I (addi $t0, $zero, -5): RegDst=0 -> escribe en rt ($t0 = reg[8])
        @(negedge clk);
        instruccion   = 32'b001000_00000_01000_1111111111111011; // addi $t0, $zero, -5
        dato_escribir = 32'hFFFF_FFFB; // -5
        reg_write_in  = RegWrite;
        #1;
        if (inmediato_ext !== 32'hFFFF_FFFB || RegDst !== 1'b0 || ALUSrc !== 1'b1 || RegWrite !== 1'b1) begin
            $display("[ERROR] addi decodificacion/sign-ext -> imm_ext=0x%h", inmediato_ext);
            errores = errores + 1;
        end else
            $display("[PASS] addi decodificacion y Sign_Ext (-5 -> 0x%h)", inmediato_ext);
        @(posedge clk); #1;
        reg_write_in = 1'b0;

        // 2. Tipo I con extensión con ceros (ori $t1, $zero, 0x8001 -> reg[9])
        @(negedge clk);
        instruccion   = 32'b001101_00000_01001_1000000000000001; // ori $t1, $zero, 0x8001
        dato_escribir = 32'h0000_8001;
        reg_write_in  = RegWrite;
        #1;
        if (inmediato_ext !== 32'h0000_8001) begin
            $display("[ERROR] ori ZeroExt -> Esperado: 0x00008001 | Obtenido: 0x%h", inmediato_ext);
            errores = errores + 1;
        end else
            $display("[PASS] ori ZeroExt (0x8001 -> 0x%h)", inmediato_ext);
        @(posedge clk); #1;
        reg_write_in = 1'b0;

        // 3. Tipo R (add $t2, $t0, $t1): lee rs=$t0(8) y rt=$t1(9), RegDst=1 -> escribe en rd=$t2(10)
        @(negedge clk);
        instruccion   = 32'b000000_01000_01001_01010_00000_100000; // add $t2, $t0, $t1
        dato_escribir = 32'h0000_7FFC; // -5 + 0x8001
        reg_write_in  = RegWrite;
        #1;
        if (dato_1 !== 32'hFFFF_FFFB || dato_2 !== 32'h0000_8001 || RegDst !== 1'b1 || ALUOp !== 3'b010) begin
            $display("[ERROR] Tipo R lectura -> dato_1=0x%h, dato_2=0x%h, RegDst=%b", dato_1, dato_2, RegDst);
            errores = errores + 1;
        end else
            $display("[PASS] Tipo R lectura doble ($t0=0x%h, $t1=0x%h) y RegDst=1", dato_1, dato_2);
        @(posedge clk); #1;
        reg_write_in = 1'b0;

        // Verificar que se escribió en rd=$t2 (reg[10])
        if (DUV.u_banco_reg.registros[10] !== 32'h0000_7FFC) begin
            $display("[ERROR] Escritura en rd ($t2) fallo -> 0x%h", DUV.u_banco_reg.registros[10]);
            errores = errores + 1;
        end else
            $display("[PASS] Escritura en rd ($t2 = 0x%h) exitosa", DUV.u_banco_reg.registros[10]);

        // 4. Protección de $zero (addi $zero, $zero, 99)
        @(negedge clk);
        instruccion   = 32'b001000_00000_00000_0000000001100011;
        dato_escribir = 32'd99;
        reg_write_in  = RegWrite;
        @(posedge clk); #1;
        reg_write_in  = 1'b0;
        if (dato_1 !== 32'd0) begin
            $display("[ERROR] $zero fue alterado -> %0d", dato_1);
            errores = errores + 1;
        end else
            $display("[PASS] $zero protegido (mantiene 0)");

        // 5. Cálculo de dirección Jump (j 0x000000E con pc_mas_4 = 0x10000004 -> 0x10000038)
        instruccion = 32'b000010_00000000000000000000001110;
        #1;
        if (Jump !== 1'b1 || dir_jump !== 32'h1000_0038) begin
            $display("[ERROR] Jump -> Jump=%b, dir_jump=0x%h (Esperado: 0x10000038)", Jump, dir_jump);
            errores = errores + 1;
        end else
            $display("[PASS] Jump -> Jump=1, dir_jump=0x%h", dir_jump);

        if (errores == 0) $display("\n=== TODAS LAS PRUEBAS DE etapa_ID PASARON ===");
        else              $display("\n=== %0d ERROR(ES) EN etapa_ID ===", errores);
        $stop;
    end

endmodule