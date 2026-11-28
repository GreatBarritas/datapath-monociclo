module Banco_Registros (
    input  wire clk,
    input  wire RegWrite,           // Reg Write
    input  wire reset
    input  wire [25:21] read_reg_1, // Dirección rs (instr[25:21])
    input  wire [20:16] read_reg_2, // Dirección rt (instr[20:16])
    input  wire [4:0] write_reg,    // Adress Write (rd o rt)
    input  wire [31:0] write_data,  // Data Write
    output wire [31:0] read_data_1, // Dato leído 1
    output wire [31:0] read_data_2  // Dato leído 2
);

    reg [31:0] registros [0:31];
    integer i;

    // Lectura asíncrona asegurando que $zero (registro 0) siempre devuelva 0
    assign dato_1 = (dir_dato1 == 5'd0) ? 32'b0 : registros[dir_dato1];
    assign dato_2 = (dir_dato2 == 5'd0) ? 32'b0 : registros[dir_dato2];

    // Escritura síncrona con reset
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1)
                registros[i] <= 32'b0;
        end else if (en_BR && (AW != 5'd0)) begin
            registros[AW] <= DW;
        end
    end

endmodule
