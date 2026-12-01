
// 1. Declaracion del modulo y sus puertos I/O
module datapath_32bits(
    input  wire        clk,
    input  wire        reset,
    output wire [31:0] pc_actual,
    output wire [31:0] instruccion_actual,
    output wire [31:0] resultado_alu
);

// 2. Definicion de componentes internos (wires de interconexion entre etapas)

// --- Cables de la Etapa IF (Instruction Fetch) ---
wire [31:0] pc_mas_4;
wire [31:0] instruccion;

// --- Cables de la Etapa ID (Instruction Decode) ---
wire [31:0] dato_lectura_1;
wire [31:0] dato_lectura_2;
wire [31:0] inmediato_ext;
wire [31:0] dir_salto_jump;

// Señales de Control generadas en ID
wire        RegDst;
wire        Jump;
wire        Branch;
wire        MemRead;
wire        MemtoReg;
wire [2:0]  ALUOp;
wire        MemWrite;
wire        ALUSrc;
wire        RegWrite;

// --- Cables de la Etapa EX (Execute) ---
wire [31:0] alu_resultado;
wire [31:0] dir_salto_branch;
wire        zero_flag;

// --- Cables de la Etapa MEM (Memory Access) ---
wire [31:0] dato_leido_mem;
wire        pc_src; // Señal AND entre Branch y zero_flag

// --- Cables de la Etapa WB (Write Back) ---
wire [31:0] dato_escribir_reg;

// 3. Cuerpo del modulo: asignaciones e instancias de las 5 etapas

// Salidas de monitoreo para el testbench
assign instruccion_actual = instruccion;
assign resultado_alu      = alu_resultado;

// Instancia 1: Etapa IF (PC, Sumador +4, MUX de Branch/Jump, Memoria de Instrucciones)
etapa_IF IF_stage (
    .clk         (clk),
    .reset       (reset),
    .Branch      (Branch),
    .zf          (zero_flag),
    .Jump        (Jump),
    .dir_branch  (dir_salto_branch),
    .instruccion (instruccion),
    .pc_mas_4    (pc_mas_4),
    .pc_actual   (pc_actual)
);

// Instancia 2: Etapa ID (Unidad de Control, Banco de Registros, Sign Extend, MUX RegDst)
etapa_ID ID_stage (
    .clk(clk),
    .reset(reset),
    .instruccion(instruccion),
    .pc_mas_4(pc_mas_4),
    .dato_escribir(dato_escribir_reg),
    .reg_write_in(RegWrite),
    // Salidas de datos
    .dato_1(dato_lectura_1),
    .dato_2(dato_lectura_2),
    .inmediato_ext(inmediato_ext),
    .dir_jump(dir_salto_jump),
    // Salidas de control
    .RegDst(RegDst),
    .Jump(Jump),
    .Branch(Branch),
    .MemRead(MemRead),
    .MemtoReg(MemtoReg),
    .ALUOp(ALUOp),
    .MemWrite(MemWrite),
    .ALUSrc(ALUSrc),
    .RegWrite(RegWrite)
);

// Instancia 3: Etapa EX (MUX ALUSrc, ALU Control, ALU, Sumador de Branch)
etapa_EX EX_stage (
    .pc_mas_4(pc_mas_4),
    .dato_1(dato_lectura_1),
    .dato_2(dato_lectura_2),
    .inmediato_ext(inmediato_ext),
    .funct(instruccion[5:0]),
    .ALUSrc(ALUSrc),
    .ALUOp(ALUOp),
    .alu_resultado(alu_resultado),
    .dir_branch(dir_salto_branch),
    .zero(zero_flag)
);

// Instancia 4: Etapa MEM (Memoria de Datos y compuerta AND para Branch)
etapa_MEM MEM_stage (
    .CLK(clk),
    .MemRead(MemRead),
    .MemWrite(MemWrite),
    .Branch(Branch),
    .zero(zero_flag),
    .Address_In(alu_resultado),
    .Data_In(dato_lectura_2),
    .Data_Out(dato_leido_mem),
    .pc_src(pc_src)
);

// Instancia 5: Etapa WB (MUX MemtoReg para decidir entre ALU o Memoria)
etapa_WB WB_stage (
    .MemtoReg      (MemtoReg),
    .alu_resultado (alu_resultado),
    .mem_dato      (dato_leido_mem),
    .DW            (dato_escribir_reg)
);

endmodule
