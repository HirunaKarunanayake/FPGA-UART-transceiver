module uart_rx (
    input clk,
    input reset,
    input rx,
    output reg [7:0] rx_data,
    output reg rx_done
);

parameter CLKS_PER_BIT = 5208;

reg [12:0] clk_count = 0;
reg [3:0] bit_index = 0;
reg [7:0] rx_shift = 0;

reg [1:0] state = 0;

localparam IDLE = 0;
localparam START = 1;
localparam RECEIVE = 2;
localparam STOP = 3;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        state <= IDLE;
        rx_done <= 0;
    end else begin
        case (state)

            IDLE: begin
                rx_done <= 0;
                if (rx == 0) begin
                    state <= START;
                    clk_count <= 0;
                end
            end

            START: begin
                if (clk_count == (CLKS_PER_BIT/2)) begin
                    if (rx == 0) begin
                        state <= RECEIVE;
                        clk_count <= 0;
                        bit_index <= 0;
                    end else begin
                        state <= IDLE;
                    end
                end else begin
                    clk_count <= clk_count + 1;
                end
            end

            RECEIVE: begin
                if (clk_count < CLKS_PER_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    rx_shift[bit_index] <= rx;
                    bit_index <= bit_index + 1;

                    if (bit_index == 7) begin
                        state <= STOP;
                    end
                end
            end

            STOP: begin
                if (clk_count < CLKS_PER_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    rx_data <= rx_shift;
                    rx_done <= 1;
                    state <= IDLE;
                end
            end

        endcase
    end
end

endmodule