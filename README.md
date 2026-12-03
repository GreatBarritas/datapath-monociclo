# Procesador MIPS de 32 bits Monociclo

Implementación y verificación por simulación en Verilog HDL de un datapath monociclo MIPS de 32 bits dividido en cinco etapas (**IF, ID, EX, MEM, WB**), con soporte para 13 instrucciones (`add`, `sub`, `and`, `or`, `slt`, `addi`, `slti`, `ori`, `andi`, `lw`, `sw`, `beq`, `j`) y validación de casos borde.

- **Materia:** Arquitectura de Computadoras
- **Profesor:** Jorge Ernesto López Arce Delgado
- **Fecha de entrega:** 03 de diciembre de 2026
- **Reporte web (GitHub Pages):** https://greatbarritas.github.io/datapath-monociclo/

## Integrantes del equipo

| Integrante | Responsabilidad |
| :--- | :--- |
| **Angel Isaac Vazquez Romero** | Etapa IF, Etapa MEM y reporte |
| **Xavier Alejandro Rodríguez Ramírez** | Etapa EX, Etapa WB y reporte |
| **Diego Arian Molina Anaya** | Etapa ID, integración del datapath y reporte |

---

## Herramienta, versión y dependencias

- **Herramienta de simulación:** Mentor Graphics ModelSim (Intel FPGA Starter Edition 10.5b / 20.1 o equivalente)
- **Lenguaje de descripción de hardware:** Verilog HDL (`IEEE 1364-2001`, escala de tiempo `` `timescale 1ns / 1ns ``)
- **Dependencias externas:** Ninguna librería propietaria ni IP externa; todos los módulos están descritos en Verilog estándar sintetizable/simulable.
- **Archivos de inicialización requeridos (`$readmemb`):**
  - `instruc.txt`: programa principal de 20 palabras en binario de 32 bits para `datapath_32bits_tb`.
  - `instruc_test.txt`: programa de prueba aislado para `etapa_IF_tb`.

---

## Estructura del repositorio

```text
datapath-monociclo/
├── datapath_32bits.v              # Módulo superior (Top-Level) que interconecta las 5 etapas
├── datapath_32bits_tb.v           # Testbench de integración completa (13 instrucciones y casos borde)
├── instruc.txt                    # Memoria de instrucciones en binario para el datapath completo
├── componentes/
│   ├── MIPSALU.v                  # Unidad Aritmético-Lógica de 32 bits
│   ├── ROM_Instruc.v              # Memoria de instrucciones de 256 x 32 bits
│   ├── banco_registros.v          # Banco de 32 registros de 32 bits ($zero protegido)
│   └── mux2_1.v                   # Multiplexor 2 a 1 parametrizado en ancho (WIDTH)
├── etapas/
│   ├── etapa_IF.v                 # Instruction Fetch (PC, PC+4, ROM, Mux4/Mux5)
│   ├── etapa_ID.v                 # Instruction Decode (Unidad_Control, Banco_Registros, Sign_Ext)
│   ├── etapa_EX.v                 # Execute (ALU_Control, Mux3, ShiftLeft2, Adder32, MIPSALU)
│   ├── etapa_MEM.v                # Memory Access (Memoria_Datos y lógica de salto Branch & zero)
│   └── etapa_WB.v                 # Write Back (Mux1 controlado por MemtoReg)
├── simulaciones - testbenches/
│   ├── etapa_IF_tb.v
│   ├── etapa_ID_tb.v
│   ├── etapa_EX_tb.v
│   ├── etapa_MEM_tb.v
│   └── etapa_WB_tb.v
└── docs/                          # Reporte técnico web y capturas de simulación
```

## Pasos para reproducir las simulaciones

### 1. Simulación del datapath completo (`datapath_32bits_tb`)

1. Abre **ModelSim** y establece como directorio de trabajo la carpeta raíz del repositorio (donde se ubica `instruc.txt`, necesario para la carga mediante `$readmemb`).
2. Compila los módulos de componentes, etapas, el módulo superior y el testbench:
   - `componentes/mux2_1.v`
   - `componentes/ROM_Instruc.v`
   - `componentes/banco_registros.v`
   - `componentes/MIPSALU.v`
   - `etapas/etapa_IF.v`
   - `etapas/etapa_ID.v`
   - `etapas/etapa_EX.v`
   - `etapas/etapa_MEM.v`
   - `etapas/etapa_WB.v`
   - `datapath_32bits.v`
   - `datapath_32bits_tb.v`
3. Inicia la simulación sobre `work.datapath_32bits_tb` (desactivando optimización `vopt` si vas a revisar señales internas en *Wave*).
4. En la consola *Transcript*, ejecuta:
   ```tcl
   add wave -recursive /*
   run -all
