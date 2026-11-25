
// MUX de 32 y 5 bits(parametrizado)


// 1. Declaracion del modulo y sus puertos I/O
module mux2_1 #(
    parameter WIDTH = 32
)(
    input wire sel,
    input wire [WIDTH-1:0] A,
    input wire [WIDTH-1:0] B,
    output reg [WIDTH-1:0] Salida
);

// 2. Definicion de componentes internos wires y regs (N/A)

// 3. Cuerpo del modulo: combinacional always para seleccionar la salida
always @(*) 
begin
    case(sel)
        1'b0:    Salida = A;
        1'b1:    Salida = B;
        default: Salida = {WIDTH{1'b0}};
    endcase
end

endmodule
