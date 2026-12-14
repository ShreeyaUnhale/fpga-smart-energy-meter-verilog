
`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Project: FPGA-Based Smart Energy Meter
// Author: Shreeya Unhale
// Module: tb_smart_energy_meter
// Language: Verilog HDL
// Design Tool: Xilinx Vivado
//
// Description:
// Functional testbench for the initial simulation-oriented
// smart_energy_meter RTL implementation.
//
// Test scenarios:
// 1. Appliance power calculation
// 2. Energy accumulation
// 3. Progressive tariff billing
// 4. Threshold detection
// 5. Alarm persistence
// 6. Reset functionality
// 7. Appliance input combinations
//
// DUT: smart_energy_meter.v
// Note: This testbench does not verify the final meter1 module.
// Repository revision: Formatting, comments and stimulus timing
// updated. Revised testbench simulation pending.
//////////////////////////////////////////////////////////////////////////////////

module tb_smart_energy_meter;

    // Inputs
    reg clk;
    reg reset;
    reg bulb;
    reg fan;
    reg tv;
    reg refrigerator;
    reg heater;

    // Outputs
    wire [15:0] total_power;
    wire [15:0] energy_units;
    wire [31:0] bill_amount;
    wire over_threshold;
    wire [6:0] seg;
    wire [3:0] an;
    wire alarm_led;
    wire [4:0] appliance_leds;

    // Instantiate Device Under Test (DUT)
    smart_energy_meter DUT (
        .clk(clk),
        .reset(reset),
        .bulb(bulb),
        .fan(fan),
        .tv(tv),
        .refrigerator(refrigerator),
        .heater(heater),
        .total_power(total_power),
        .energy_units(energy_units),
        .bill_amount(bill_amount),
        .over_threshold(over_threshold),
        .seg(seg),
        .an(an),
        .alarm_led(alarm_led),
        .appliance_leds(appliance_leds)
    );

    // Clock generation: 100 MHz
    // Clock period = 10 ns
    // 100 clock cycles = 1 simulated hour
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test scenarios
    initial begin

        // Initialize inputs
        reset = 1;
        bulb = 0;
        fan = 0;
        tv = 0;
        refrigerator = 0;
        heater = 0;

        #20;
        reset = 0;

        $display("=== Smart Energy Meter Testbench ===");
        $display("Time\tPower\tEnergy\tBill\tOver\tAlarm");

        // =================================================
        // TEST 1: Heater only
        // Power = 1500 W
        // After 2 simulated hours: 3000 Wh = 3 kWh
        // Expected bill = Rs. 11
        // =================================================

        heater = 1;

        repeat (200) @(negedge clk);

        $display("T=2hr\t%d\t%d\t%d\t%b\t%b",
                 total_power, energy_units, bill_amount,
                 over_threshold, alarm_led);

        // =================================================
        // TEST 2: Heater + Fan
        // Power = 1575 W
        // After 2 additional hours: 6150 Wh total
        // Whole energy units = 6 kWh
        // Expected bill = Rs. 28
        // =================================================

        fan = 1;

        repeat (200) @(negedge clk);

        $display("T=4hr\t%d\t%d\t%d\t%b\t%b",
                 total_power, energy_units, bill_amount,
                 over_threshold, alarm_led);

        // =================================================
        // TEST 3: Fan + Bulb
        // Power = 85 W
        // After 4 additional hours: 6490 Wh total
        // Whole energy units remain 6 kWh
        // =================================================

        heater = 0;
        bulb = 1;

        repeat (400) @(negedge clk);

        $display("T=8hr\t%d\t%d\t%d\t%b\t%b",
                 total_power, energy_units, bill_amount,
                 over_threshold, alarm_led);

        // =================================================
        // TEST 4: All appliances OFF
        // Verify energy retention and alarm persistence
        // =================================================

        bulb = 0;
        fan = 0;

        repeat (100) @(negedge clk);

        $display("T=9hr (all off)\t%d\t%d\t%d\t%b\t%b",
                 total_power, energy_units, bill_amount,
                 over_threshold, alarm_led);

        // =================================================
        // TEST 5: Reset functionality
        // Verify accumulated energy, bill and alarm clear
        // =================================================

        reset = 1;
        #20;
        reset = 0;

        #1;

        $display("After reset\t%d\t%d\t%d\t%b\t%b",
                 total_power, energy_units, bill_amount,
                 over_threshold, alarm_led);

        // =================================================
        // TEST 6: Appliance power truth table spot checks
        // =================================================

        $display("\n=== Truth Table Spot Checks ===");

        // All appliances OFF
        bulb = 0;
        fan = 0;
        tv = 0;
        refrigerator = 0;
        heater = 0;

        #10;

        $display("All OFF: Power = %d W (expected 0)",
                 total_power);

        // Heater only
        heater = 1;

        #10;

        $display("Heater only: Power = %d W (expected 1500)",
                 total_power);

        // Fan + Television + Refrigerator
        heater = 0;
        fan = 1;
        tv = 1;
        refrigerator = 1;

        #10;

        $display("Fan+TV+Fridge: Power = %d W (expected 395)",
                 total_power);

        // All appliances ON
        bulb = 1;
        heater = 1;

        #10;

        $display("All appliances: Power = %d W (expected 1905)",
                 total_power);

        $display("\n=== Testbench Complete ===");

        $finish;

    end

endmodule
