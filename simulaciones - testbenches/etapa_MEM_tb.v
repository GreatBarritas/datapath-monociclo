`timescale 1ns / 1ns

module etapa_MEM_tb;

    reg         Branch;
    reg         zero;
    reg         CLK;
    reg         MemRead;
    reg         MemWrite;
    reg  [31:0] Address_In;
    reg  [31:0] Data_In;
    wire [31:0] Data_Out;
    wire        pc_src;

    integer errores;

    etapa_MEM DUV (
        .Branch     (Branch),
        .zero       (zero),
        .CLK        (CLK),
        .MemRead    (MemRead),
        .MemWrite   (MemWrite),
        .Address_In (Address_In),
        .Data_In    (Data_In),
        .Data_Out   (Data_Out),
        .pc_src     (pc_src)
    );

    // Reloj de 100 ns
    initial CLK = 0;
    always #50 CLK = ~CLK;

    // sw: escribe en el flanco de subida
    task sw;
        input [31:0] addr;
        input [31:0] data;
        begin
            Address_In = addr;
            Data_In    = data;
            MemWrite   = 1;
            MemRead    = 0;
            @(posedge CLK);
            #10 MemWrite = 0;
        end
    endtask

    // lw: lee y compara contra lo esperado
    task lw_check;
        input [31:0] addr;
        input [31:0] esperado;
        begin
            Address_In = addr;
            MemWrite   = 0;
            MemRead    = 1;
            #100;
            if (Data_Out !== esperado) begin
                $display("[ERROR]  lw [0x%h]: obtuvo 0x%h, esperaba 0x%h", addr, Data_Out, esperado);
                errores = errores + 1;
            end else
                $display("[PASS]     lw [0x%h] = 0x%h", addr, Data_Out);
        end
    endtask

    initial begin
        $display("=== Iniciando Testbench de etapa_MEM ===");
        errores    = 0;
        Branch     = 0;
        zero       = 0;
        MemRead    = 0;
        MemWrite   = 0;
        Address_In = 0;
        Data_In    = 0;
        #100;

        // 1) Memoria inicia en 0
        lw_check(32'd0, 32'h0000_0000);

        // 2) sw seguido de lw en distintas direcciones
        sw(32'd0,  32'hDEAD_BEEF);
        sw(32'd4,  32'h1234_5678);
        sw(32'd60, 32'hCAFE_F00D);
        lw_check(32'd0,  32'hDEAD_BEEF);
        lw_check(32'd4,  32'h1234_5678);
        lw_check(32'd60, 32'hCAFE_F00D);

        // 3) Sobrescribir una direccion
        sw(32'd4, 32'hFFFF_0000);
        lw_check(32'd4, 32'hFFFF_0000);

        // 4) Con MemRead == 0 la salida es 0
        Address_In = 32'd0; MemRead = 0; MemWrite = 0;
         #100;
        if (Data_Out !== 32'b0) begin
            $display("[ERROR]  MemRead=0 deberia dar 0, dio 0x%h", Data_Out);
            errores = errores + 1;
        end else
            $display("[PASS]     MemRead=0 -> salida 0");

        // 5) Con MemWrite == 0 NO se escribe aunque haya flanco de reloj
        @(negedge CLK);
        Address_In = 32'd0; Data_In = 32'hBAD0_BAD0; MemWrite = 0;
        @(posedge CLK); #10;
        lw_check(32'd0, 32'hDEAD_BEEF);

        // 6) La escritura es sincrona: sin flanco no cambia el dato
        Address_In = 32'd8; Data_In = 32'hAAAA_5555; MemWrite = 1; MemRead = 1;
        #20;
        if (Data_Out !== 32'b0) begin
            $display("[ERROR]  escritura no deberia ser visible antes del flanco");
            errores = errores + 1;
        end else
            $display("[PASS]     escritura no visible antes del flanco");
        @(posedge CLK); #10 MemWrite = 0;
        lw_check(32'd8, 32'hAAAA_5555);

        // 7) Verificar logica de Branch (pc_src = Branch & zero)
        Branch = 1; zero = 0; #100;
        if (pc_src !== 1'b0) begin
            $display("[ERROR] pc_src con Branch=1, zero=0 dio %b", pc_src);
            errores = errores + 1;
        end
        Branch = 1; zero = 1; #100;
        if (pc_src === 1'b1)
            $display("[PASS]  pc_src = 1 cuando Branch=1 y zero=1");
        else begin
            $display("[ERROR] pc_src con Branch=1, zero=1 dio %b", pc_src);
            errores = errores + 1;
        end

        if (errores == 0) $display("\n=== TODAS LAS PRUEBAS PASARON ===");
        else              $display("\n=== %0d ERROR(ES) ===", errores);
        $stop;
    end

endmodule
