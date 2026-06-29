module uart_top (
    input CLOCK_50,
    input reset,          // push button
    input tx_start,       // push button
	 input rx,

    output tx,
    output [7:0] LED,

    output [6:0] HEX0,    // right digit (LSB)
    output [6:0] HEX1     // left digit (MSB)
);


wire [7:0] data_in = 8'b00001111; // data to transmit


// BUTTON HANDLING
wire reset_n = ~reset;
wire tx_btn  = ~tx_start;

// Synchronize button
reg tx_sync_0, tx_sync_1;

always @(posedge CLOCK_50) begin
    tx_sync_0 <= tx_btn;
    tx_sync_1 <= tx_sync_0;
end

// Edge detect (1 pulse)
reg tx_sync_prev;

always @(posedge CLOCK_50) begin
    tx_sync_prev <= tx_sync_1;
end

wire tx_start_pulse = tx_sync_1 & ~tx_sync_prev;


// UART

wire [7:0] rx_data;
wire rx_done;

// TX
uart_tx tx_inst (
    .clk(CLOCK_50),
    .reset(reset_n),
    .tx_start(tx_start_pulse),
    .tx_data(data_in),
    .tx(tx),
    .tx_busy()
);

// RX
uart_rx rx_inst (
    .clk(CLOCK_50),
    .reset(reset_n),
    .rx(rx),
    .rx_data(rx_data),
    .rx_done(rx_done)
);

// LED OUTPUT

assign LED = rx_data;


// SPLIT DATA INTO 2 HEX DIGITS

wire [3:0] lower = rx_data[3:0];  // right digit
wire [3:0] upper = rx_data[7:4];  // left digit


// 7-SEGMENT DECODERS

seven_seg_decoder disp0 (
    .hex(lower),
    .seg(HEX0)
);

seven_seg_decoder disp1 (
    .hex(upper),
    .seg(HEX1)
);

endmodule