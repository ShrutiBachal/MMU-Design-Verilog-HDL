`timescale 1ns / 1ps

module page_table(
    input  wire [7:0] vpn,

    output reg        valid,
    output reg        read_perm,
    output reg        write_perm,
    output reg [7:0]  pfn
);

always @(*) begin

    // Default Entry
    valid      = 1'b0;
    read_perm  = 1'b0;
    write_perm = 1'b0;
    pfn        = 8'h00;

    case(vpn)

        // Read + Write Page
        8'h12:
        begin
            valid      = 1'b1;
            read_perm  = 1'b1;
            write_perm = 1'b1;
            pfn        = 8'h52;
        end

        // Read Only Page
        8'h20:
        begin
            valid      = 1'b1;
            read_perm  = 1'b1;
            write_perm = 1'b0;
            pfn        = 8'h60;
        end

        // Write Only Page
        8'h30:
        begin
            valid      = 1'b1;
            read_perm  = 1'b0;
            write_perm = 1'b1;
            pfn        = 8'h70;
        end

        // Boundary Page
        8'hFF:
        begin
            valid      = 1'b1;
            read_perm  = 1'b1;
            write_perm = 1'b1;
            pfn        = 8'hAA;
        end

        default:
        begin
            valid      = 1'b0;
            read_perm  = 1'b0;
            write_perm = 1'b0;
            pfn        = 8'h00;
        end

    endcase

end

endmodule