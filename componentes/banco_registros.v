module Banco_Registros (
    input  wire clk,
    input  wire reset,
    input  wire RegWrite,           // Reg Write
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
    assign read_data_1 = (read_reg_1 == 5'd0) ? 32'b0 : registros[read_reg_1];
    assign read_data_2 = (read_reg_2 == 5'd0) ? 32'b0 : registros[read_reg_2];

    // Escritura síncrona con reset
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1)
                registros[i] <= 32'b0;
        end else if (RegWrite && (write_reg != 5'd0)) begin
            registros[write_reg] <= write_data;
        end
    end

endmodule
