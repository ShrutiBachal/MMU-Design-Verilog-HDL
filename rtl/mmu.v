`timescale 1ns / 1ps

module mmu(

    input wire clk,
    input wire rst,
    input wire enable,

    // 0 = READ
    // 1 = WRITE
    input wire access_type,

    input wire [15:0] virtual_addr,

    output reg [15:0] physical_addr,
    output reg page_fault,
    output reg protection_fault,
    output reg translation_valid

);

    //------------------------------------------
    // Address Breakdown
    //------------------------------------------

    wire [7:0] vpn;
    wire [7:0] offset;

    assign vpn    = virtual_addr[15:8];
    assign offset = virtual_addr[7:0];

    //------------------------------------------
    // Page Table Outputs
    //------------------------------------------

    wire valid;
    wire read_perm;
    wire write_perm;
    wire [7:0] pfn;

    //------------------------------------------
    // Permission Checker Output
    //------------------------------------------

    wire permission_fault;

    //------------------------------------------
    // Page Table Instance
    //------------------------------------------

    page_table PT (

        .vpn(vpn),

        .valid(valid),
        .read_perm(read_perm),
        .write_perm(write_perm),
        .pfn(pfn)

    );

    //------------------------------------------
    // Permission Checker Instance
    //------------------------------------------

    permission_checker PC (

        .access_type(access_type),
        .read_perm(read_perm),
        .write_perm(write_perm),

        .protection_fault(permission_fault)

    );

    //------------------------------------------
    // MMU Logic
    //------------------------------------------

    always @(*) begin

        physical_addr     = 16'h0000;
        page_fault        = 1'b0;
        protection_fault  = 1'b0;
        translation_valid = 1'b0;

        if(enable) begin

            //----------------------------------
            // Valid Bit Check
            //----------------------------------

            if(valid == 1'b0) begin

                page_fault = 1'b1;

            end

            //----------------------------------
            // Permission Check
            //----------------------------------

            else if(permission_fault == 1'b1) begin

                protection_fault = 1'b1;

            end

            //----------------------------------
            // Translation Success
            //----------------------------------

            else begin

                physical_addr = {pfn, offset};

                translation_valid = 1'b1;

            end

        end

    end

endmodule