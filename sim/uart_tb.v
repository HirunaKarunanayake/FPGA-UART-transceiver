`timescale 1ns/1ps

module uart_tb;

reg clk;
reg reset;
reg tx_start;
reg [7:0] tx_data;

wire tx;
wire [7:0] rx_data;
wire rx_done;

// Clock generation (50 MHz)
initial clk = 0;
always #10 clk = ~clk;

// Instantiate TX
uart_tx tx_inst (
    .clk(clk),
    .reset(reset),
    .tx_start(tx_start),
    .tx_data(tx_data),
    .tx(tx),
    .tx_busy()
);

// Instantiate RX
uart_rx rx_inst (
    .clk(clk),
    .reset(reset),
    .rx(tx),
    .rx_data(rx_data),
    .rx_done(rx_done)
);

initial begin
    // Initialize
    reset = 1;
    tx_start = 0;
    tx_data = 0;

    // Release reset
    #100;
    reset = 0;

    // Send data
    #1000;
    tx_data = 8'h42; // Data to be sent
    tx_start = 1;

    #20;
    tx_start = 0;

    // Wait for transmission
    #20000000;

    $stop;
end

endmodule

i used this code for simulte. All things work. rx wire exist. But it doesn't show any signal. BUt rx data shows the recive of the data. Why