`timescale 1ns / 1ps

module buzzer_test_tb;

    // Inputs to the module under test (declared as registers)
    reg clk;

    // Outputs from the module under test (declared as wires)
    wire buzzer;

    // Instantiate the actual hardware module we want to test
    buzzer_test uut (
        .clk(clk),
        .buzzer(buzzer)
    );

    // Generate a virtual 50 MHz clock signal (toggles every 10ns)
    always #10 clk = ~clk;

    initial begin
        // Setup waveform file exporting for GTKWave view tracking
        $dumpfile("simulation.vcd");
        $dumpvars(0, buzzer_test_tb);

        // Initialize variables
        clk = 0;

        // Run the simulation clock loop for 1,000,000 ns (1 millisecond)
        // This is long enough to let the internal clock counter trigger a buzzer flip
        #1000000;

        $display("✅ Simulation complete. Waveform file saved.");
        $finish;
    end

endmodule
