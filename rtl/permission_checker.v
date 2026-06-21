`timescale 1ns / 1ps

module permission_checker(

    input wire access_type,
    input wire read_perm,
    input wire write_perm,

    output reg protection_fault

);

always @(*) begin

    protection_fault = 1'b0;

    // READ
    if(access_type == 1'b0) begin

        if(read_perm == 1'b0)
            protection_fault = 1'b1;

    end

    // WRITE
    else begin

        if(write_perm == 1'b0)
            protection_fault = 1'b1;

    end

end

endmodule