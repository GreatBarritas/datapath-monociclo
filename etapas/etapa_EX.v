module ALU_Control (
    input  wire [2:0] ALUOp,
    input  wire [5:0] funct,
    output reg  [2:0] alu_ctrl
);

    always @(*) begin
        case (ALUOp)
            3'b000: alu_ctrl = 3'b010; // ADD (lw, sw, addi)
            3'b001: alu_ctrl = 3'b110; // SUB (beq)
            3'b011: alu_ctrl = 3'b111; // SLT (slti)
            3'b100: alu_ctrl = 3'b000; // AND (andi)
            3'b101: alu_ctrl = 3'b001; // OR  (ori)

            3'b010: begin // Tipo R: depende de funct
                case (funct)
                    6'b100000: alu_ctrl = 3'b010; // add
                    6'b100010: alu_ctrl = 3'b110; // sub
                    6'b100100: alu_ctrl = 3'b000; // and
                    6'b100101: alu_ctrl = 3'b001; // or
                    6'b101010: alu_ctrl = 3'b111; // slt
                    default:   alu_ctrl = 3'b010;
                endcase
            end

            default: alu_ctrl = 3'b010;
        endcase
    end

endmodule

