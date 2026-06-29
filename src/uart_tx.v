module uart_tx (
    input clk,
    input reset,
    input tx_start,
    input [7:0] tx_data,
    output reg tx,
    output reg tx_busy
);

parameter CLKS_PER_BIT = 5208;

reg [12:0] clk_count = 0;
reg [3:0] bit_index = 0;
reg [9:0] tx_shift = 10'b1111111111;

reg [1:0] state = 0;

localparam IDLE = 0;
localparam TRANSMIT = 1;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        state <= IDLE;
        tx <= 1;
        tx_busy <= 0;
    end else begin
        case (state)
            IDLE: begin
                tx <= 1;
                tx_busy <= 0;
                if (tx_start) begin
                    tx_shift <= {1'b1, tx_data, 1'b0}; // stop, data, start
                    state <= TRANSMIT;
                    tx_busy <= 1;
                    bit_index <= 0;
                    clk_count <= 0;
                end
            end

            TRANSMIT: begin
                if (clk_count < CLKS_PER_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    tx <= tx_shift[bit_index];
                    bit_index <= bit_index + 1;

                    if (bit_index == 9) begin
                        state <= IDLE;
                    end
                end
            end
        endcase
    end
end

endmodule