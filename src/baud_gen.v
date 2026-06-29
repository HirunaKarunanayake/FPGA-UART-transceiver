module baud_gen #(
    parameter CLK_FREQ = 50000000,   // FPGA clock frequency
    parameter BAUD_RATE = 9600       // UART baud rate
)(
    input  wire clk,
    input  wire rst,
    output reg  baud_tick
);

    // Number of clock cycles for one baud period
    localparam integer BAUD_DIV = CLK_FREQ / BAUD_RATE;

    // Counter size
    reg [31:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count     <= 32'd0;
            baud_tick <= 1'b0;
        end
        else begin
            if (count == BAUD_DIV - 1) begin
                count     <= 32'd0;
                baud_tick <= 1'b1;   // pulse for one clock cycle
            end
            else begin
                count     <= count + 1'b1;
                baud_tick <= 1'b0;
            end
        end
    end

endmodule