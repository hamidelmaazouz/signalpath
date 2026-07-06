module buzzer_test (
    input  wire clk,        // Bound to PIN_23 (50 MHz Clock)
    output reg  buzzer      // Bound to PIN_110 (Buzzer Output)
);

    // To get a 1 kHz tone, the pin must toggle every 500 microseconds.
    // 500 microseconds at 50 MHz requires a count threshold of 25,000.
    reg [14:0] clock_counter = 0;

    always @(posedge clk) begin
        if (clock_counter >= 25000 - 1) begin
            clock_counter <= 0;
            buzzer        <= ~buzzer; // Flip the speaker pin state to oscillate
        end else begin
            clock_counter <= clock_counter + 1'b1;
        end
    end

endmodule
