`timescale 1ns / 1ns

// Simular desde la carpeta que contiene instruc_test.txt
module etapa_IF_tb();

    reg         clk;
    reg         reset;
    reg         Branch, zf, Jump;
    reg  [31:0] dir_branch;
    wire [31:0] instruccion, pc_mas_4, pc_actual;

    integer errores, paso;

    etapa_IF #(.ARCHIVO_ROM("instruc_test.txt")) DUV (
        .clk         (clk),
        .reset       (reset),
        .Branch      (Branch),
        .zf          (zf),
        .Jump        (Jump),
        .dir_branch  (dir_branch),
        .instruccion (instruccion),
        .pc_mas_4    (pc_mas_4),
        .pc_actual   (pc_actual)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    // Emula lo que entregarian la unidad de control y la ALU
    always @(*) begin
        Jump       = (instruccion[31:26] == 6'b000010);               // j
        Branch     = (instruccion[31:26] == 6'b000100);               // beq
        zf         = (instruccion[25:21] == instruccion[20:16]);      // rs == rt
        dir_branch = pc_mas_4 + {{14{instruccion[15]}}, instruccion[15:0], 2'b00};
    end

    // Programa esperado y secuencia esperada del PC
    reg [31:0] prog [0:8];
    reg [31:0] exp_pc [0:7];
    initial begin
        $readmemb("instruc_test.txt", prog);
        exp_pc[0] = 32'h00;  // addi
        exp_pc[1] = 32'h04;  // addi
        exp_pc[2] = 32'h08;  // beq NO tomado  -> 0x0C
        exp_pc[3] = 32'h0C;  // beq tomado     -> 0x14
        exp_pc[4] = 32'h14;  // j 0x1C
        exp_pc[5] = 32'h1C;  // addi
        exp_pc[6] = 32'h20;  // j 0x20
        exp_pc[7] = 32'h20;  // sigue en el ciclo
    end

    initial begin
        errores = 0;
        reset   = 1;

        // Con reset activo el PC debe ser 0
        repeat (2) @(posedge clk);
        #1;
        if (pc_actual !== 32'b0) begin
            $display("ERROR  reset: PC = %h, esperaba 0", pc_actual);
            errores = errores + 1;
        end else
            $display("OK     reset -> PC = 0");

        @(negedge clk);
        reset = 0;

        for (paso = 0; paso < 8; paso = paso + 1) begin
            #1;
            if (pc_actual !== exp_pc[paso]) begin
                $display("ERROR  paso %0d: PC = %h, esperaba %h", paso, pc_actual, exp_pc[paso]);
                errores = errores + 1;
            end else
                $display("OK     paso %0d: PC = %h", paso, pc_actual);

            if (instruccion !== prog[exp_pc[paso] >> 2]) begin
                $display("ERROR  paso %0d: instruccion = %h, esperaba %h",
                         paso, instruccion, prog[exp_pc[paso] >> 2]);
                errores = errores + 1;
            end

            if (pc_mas_4 !== pc_actual + 32'd4) begin
                $display("ERROR  paso %0d: pc_mas_4 = %h", paso, pc_mas_4);
                errores = errores + 1;
            end
            @(negedge clk);
        end

        // Reset en medio de la ejecucion
        reset = 1;
        @(posedge clk); #1;
        if (pc_actual !== 32'b0) begin
            $display("ERROR  reset a mitad de ejecucion: PC = %h", pc_actual);
            errores = errores + 1;
        end else
            $display("OK     reset a mitad de ejecucion -> PC = 0");

        if (errores == 0) $display("\n*** TODAS LAS PRUEBAS PASARON ***");
        else              $display("\n*** %0d ERROR(ES) ***", errores);
        $finish;
    end

endmodule