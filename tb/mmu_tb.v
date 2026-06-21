`timescale 1ns / 1ps

module mmu_tb;

    reg clk;
    reg rst;
    reg enable;
    reg access_type;

    reg [15:0] virtual_addr;

    wire [15:0] physical_addr;
    wire page_fault;
    wire protection_fault;
    wire translation_valid;

    //----------------------------------
    // DUT
    //----------------------------------

    mmu DUT(

        .clk(clk),
        .rst(rst),
        .enable(enable),
        .access_type(access_type),

        .virtual_addr(virtual_addr),

        .physical_addr(physical_addr),
        .page_fault(page_fault),
        .protection_fault(protection_fault),
        .translation_valid(translation_valid)

    );

    //----------------------------------
    // Clock Generation
    //----------------------------------

    initial begin

        clk = 0;

        forever #5 clk = ~clk;

    end

    //----------------------------------
    // Monitor
    //----------------------------------

    initial begin

        $monitor(
            "TIME=%0t VA=%h ACCESS=%b PA=%h PF=%b PROT=%b VALID=%b",
            $time,
            virtual_addr,
            access_type,
            physical_addr,
            page_fault,
            protection_fault,
            translation_valid
        );

    end

    //----------------------------------
    // Test Cases
    //----------------------------------

    initial begin

        rst = 1;
        enable = 0;
        access_type = 0;
        virtual_addr = 16'h0000;

        #20;

        rst = 0;
        enable = 1;

        //----------------------------------
        // Valid Read
        //----------------------------------

        virtual_addr = 16'h1234;
        access_type = 0;

        #20;

        //----------------------------------
        // Valid Write
        //----------------------------------

        virtual_addr = 16'h1234;
        access_type = 1;

        #20;

        //----------------------------------
        // Invalid Page
        //----------------------------------

        virtual_addr = 16'h4001;
        access_type = 0;

        #20;

        //----------------------------------
        // Read Only Page
        //----------------------------------

        virtual_addr = 16'h2010;
        access_type = 0;

        #20;

        //----------------------------------
        // Protection Fault
        //----------------------------------

        virtual_addr = 16'h2010;
        access_type = 1;

        #20;

        //----------------------------------
        // Write Only Page
        //----------------------------------

        virtual_addr = 16'h3005;
        access_type = 1;

        #20;

        //----------------------------------
        // Read Fault
        //----------------------------------

        virtual_addr = 16'h3005;
        access_type = 0;

        #20;

        //----------------------------------
        // Boundary Address
        //----------------------------------

        virtual_addr = 16'hFFFF;
        access_type = 0;

        #20;

        //----------------------------------
        // Disable MMU
        //----------------------------------

        enable = 0;
        virtual_addr = 16'h1234;

        #20;

        $finish;

    end

    //---------------------
    // Waveform Dump
    //---------------------

    initial begin
        $dumpfile("waveforms/waveform.vcd");
        $dumpvars(0, mmu_tb);
    end

endmodule