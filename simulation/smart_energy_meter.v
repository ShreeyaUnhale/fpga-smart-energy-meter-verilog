// Project: FPGA-Based Smart Energy Meter
// Author: Shreeya Unhale
// Module: smart_energy_meter
//
// Description:
// Initial simulation-oriented RTL implementation for
// appliance power calculation, energy accumulation,
// progressive tariff billing and threshold detection.
//
// This is an earlier design iteration.
// The final hardware implementation is in rtl/meter1.v.
// Associated testbench: tb_smart_energy_meter.v

`timescale 1ns / 1ps


module smart_energy_meter (
    input  wire        clk,
    input  wire        reset,

    // Appliance switches
    input  wire        bulb,
    input  wire        fan,
    input  wire        tv,
    input  wire        refrigerator,
    input  wire        heater,

    // Power & energy outputs (all derived values are wires)
    output wire [15:0] total_power,
    output wire [15:0] energy_units,   // derived from energy_accum_Wh
    output wire [31:0] bill_amount,    // derived from energy_units
    output reg         over_threshold, // latched alarm state

    // Seven-segment display outputs (4-digit multiplexed)
    output reg  [6:0]  seg,            // a-g segments (active-low)
    output reg  [3:0]  an,             // Anode select (active-low)

    // LED outputs
    output reg         alarm_led,      // Over-threshold indicator
    output reg  [4:0]  appliance_leds  // Active-appliance indicators
);

    // Power ratings of appliances in Watts
    parameter BULB_POWER     = 10;
    parameter FAN_POWER      = 75;
    parameter TV_POWER       = 120;
    parameter FRIDGE_POWER   = 200;
    parameter HEATER_POWER   = 1500;

    // Threshold in units
    parameter THRESHOLD = 2;

    // Simulation time: 100 clock cycles = 1 simulated hour
    parameter CYCLES_PER_HOUR = 100;

    // Tariff slabs (units and Rs/unit)
    parameter SLAB1_LIMIT = 2;
    parameter SLAB2_LIMIT = 5;
    parameter SLAB3_LIMIT = 10;

    parameter RATE1 = 3;
    parameter RATE2 = 5;
    parameter RATE3 = 7;
    parameter RATE4 = 10;

    // Internal registers
    reg [15:0] hour_counter;
    reg [15:0] calculated_power;
    reg [31:0] calculated_bill;
    reg [31:0] energy_accum_Wh;  // Running Watt-hour accumulator (the real state)

    // Display multiplexing
    reg [1:0]  display_sel;
    reg [15:0] display_value;
    reg [15:0] refresh_counter;

    // =====================================================
    // 1. Instantaneous power (COMBINATIONAL)
    // =====================================================
    always @(*) begin
        calculated_power = 0;

        if (bulb)
            calculated_power = calculated_power + BULB_POWER;
        if (fan)
            calculated_power = calculated_power + FAN_POWER;
        if (tv)
            calculated_power = calculated_power + TV_POWER;
        if (refrigerator)
            calculated_power = calculated_power + FRIDGE_POWER;
        if (heater)
            calculated_power = calculated_power + HEATER_POWER;
    end

    assign total_power = calculated_power;

    // =====================================================
    // 2. Derived values (COMBINATIONAL, module level)
    //    units come from the accumulator; bill comes from units
    // =====================================================
    assign energy_units = energy_accum_Wh / 1000;   // integer kWh

    always @(*) begin
        if (energy_units <= SLAB1_LIMIT) begin
            calculated_bill = energy_units * RATE1;
        end
        else if (energy_units <= SLAB2_LIMIT) begin
            calculated_bill = (SLAB1_LIMIT * RATE1) +
                              ((energy_units - SLAB1_LIMIT) * RATE2);
        end
        else if (energy_units <= SLAB3_LIMIT) begin
            calculated_bill = (SLAB1_LIMIT * RATE1) +
                              ((SLAB2_LIMIT - SLAB1_LIMIT) * RATE2) +
                              ((energy_units - SLAB2_LIMIT) * RATE3);
        end
        else begin
            calculated_bill = (SLAB1_LIMIT * RATE1) +
                              ((SLAB2_LIMIT - SLAB1_LIMIT) * RATE2) +
                              ((SLAB3_LIMIT - SLAB2_LIMIT) * RATE3) +
                              ((energy_units - SLAB3_LIMIT) * RATE4);
        end
    end

    assign bill_amount = calculated_bill;

    // =====================================================
    // 3. Sequential block: only true state lives here
    //    (hour counter, accumulator, alarm latch, display)
    // =====================================================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            hour_counter     <= 0;
            energy_accum_Wh  <= 0;
            over_threshold   <= 0;
            alarm_led        <= 0;
            appliance_leds   <= 0;
            display_sel      <= 0;
            refresh_counter  <= 0;
            display_value    <= 0;
            seg              <= 7'b0000000;
            an               <= 4'b1111;
        end
        else begin
            // --- Appliance LED indicators ---
            appliance_leds[0] <= bulb;
            appliance_leds[1] <= fan;
            appliance_leds[2] <= tv;
            appliance_leds[3] <= refrigerator;
            appliance_leds[4] <= heater;

            // --- Hour counter & energy accumulation ---
            if (hour_counter == CYCLES_PER_HOUR - 1) begin
                hour_counter    <= 0;
                energy_accum_Wh <= energy_accum_Wh + calculated_power;
            end
            else begin
                hour_counter <= hour_counter + 1;
            end

            // --- Threshold comparison (LATCHING: stays high until reset) ---
            if (energy_units >= THRESHOLD)
                over_threshold <= 1;
            // No else -> latches high

            alarm_led <= over_threshold;

            // --- 7-segment display multiplexing ---
            refresh_counter <= refresh_counter + 1;

            if (refresh_counter == 16'd250) begin
                refresh_counter <= 0;
                display_sel     <= display_sel + 1;
            end

            case (display_sel[1:0])
                2'd0: display_value <= total_power;      // Show power (W)
                2'd1: display_value <= energy_units;     // Show energy (kWh)
                2'd2: display_value <= bill_amount / 10; // Show bill/10
                2'd3: display_value <= 16'd0;            // Blank / debug
            endcase

            // Decode display_value to 7-segment (hex decoder, active-low)
            case (display_value[3:0])
                4'd0:  seg <= 7'b1000000;
                4'd1:  seg <= 7'b1111001;
                4'd2:  seg <= 7'b0100100;
                4'd3:  seg <= 7'b0110000;
                4'd4:  seg <= 7'b0011001;
                4'd5:  seg <= 7'b0010010;
                4'd6:  seg <= 7'b0000010;
                4'd7:  seg <= 7'b1111000;
                4'd8:  seg <= 7'b0000000;
                4'd9:  seg <= 7'b0010000;
                4'd10: seg <= 7'b0001000;
                4'd11: seg <= 7'b0000011;
                4'd12: seg <= 7'b1000110;
                4'd13: seg <= 7'b0100001;
                4'd14: seg <= 7'b0000110;
                4'd15: seg <= 7'b0001110;
                default: seg <= 7'b1111111;
            endcase

            // Activate one digit at a time (multiplexing)
            case (display_sel[1:0])
                2'd0: an <= 4'b1110;
                2'd1: an <= 4'b1101;
                2'd2: an <= 4'b1011;
                2'd3: an <= 4'b0111;
                default: an <= 4'b1111;
            endcase
        end
    end
endmodule



