module TOP(
    // 1. Ce vine din exteriorul "carcasei"
    input  logic       clk,
    input  logic       rst_n,
    
    // 2. Ce iese din "carcasă" către ochii utilizatorului
    output logic [7:0] out_display 
);

    // ==========================================
    // AICI DECLARĂM "CABLAJUL" INTERN
    // ==========================================
    
    // Firele de control (Cuvântul de control de 12 biți)
    logic cp, ep, lm_n, ce_n, li_n, ei_n, la_n, ea, su, eu, lb_n, lo_n;
    
    // Magistrala principală de 8 biți
    logic [7:0] bus_w;
    
    // Alte cabluri private
    logic [3:0] opcode_wire;
    logic [3:0] mar_to_ram_wire; 
    logic [7:0] alu_out_A;
    logic [7:0] alu_out_B;

    
    // ==========================================
    // AICI VOM ADUCE MODULELE ȘI LE VOM MUFA (Instanțiere)
    // ==========================================


    ProgramCounter Program_counter(
        .cp(cp),
        .clk_n(clk),
        .rst_n(rst_n),
        .ep(ep),
        .bus_w(bus_w)
    );

    AccumulatorA Accumulator_A(
            .clk(clk),
            .rst_n(rst_n),
            .la_n(la_n),     
            .ea(ea),       
            .bus_read(bus_w), 
            .bus_write(bus_w),
            .alu_out(alu_out_A)   
    );

    RegisterB Register_B(
            .clk(clk),
            .rst_n(rst_n),
            .lb_n(lb_n),     
            .bus_read(bus_w), 
            .alu_out(alu_out_B)   
    );

    AdderSubtractor ALU(
            .su(su),
            .eu(eu),
            .reg_a(alu_out_A),
            .reg_b(alu_out_B),
            .bus_write(bus_w)
    );

    Memory_Address_Register MAR(
            .clk(clk),
            .rst_n(rst_n),
            .lm_n(lm_n), 
            .bus_w(bus_w),      
            .mar_to_ram(mar_to_ram_wire)
    );

    RAM RAM(
            .ce_n(ce_n), 
            .address(mar_to_ram_wire), 
            .bus_w(bus_w)    
     );

    
    InstructionRegister IR(
        .clk(clk),
        .rst_n(rst_n),
        .li_n(li_n),              
        .ei_n(ei_n),              
        .bus_read(bus_w), 
        .bus_write_data_adress(bus_w[3:0]),     
        .controller_op_code(opcode_wire)
    );

    Controller Controller(
        .clk(clk),
        .rst_n(rst_n),
        .opcode(opcode_wire),
        .cp(cp), 
        .ep(ep), 
        .lm_n(lm_n), 
        .ce_n(ce_n), 
        .li_n(li_n), 
        .ei_n(ei_n), 
        .la_n(la_n), 
        .ea(ea), 
        .su(su), 
        .eu(eu), 
        .lb_n(lb_n), 
        .lo_n(lo_n)
    );

    OutputRegister Output_Register(
        .clk(clk),
        .rst_n(rst_n),
        .lo_n(lo_n),     
        .bus_read(bus_w), 
        .out_display(out_display)   
    );



endmodule