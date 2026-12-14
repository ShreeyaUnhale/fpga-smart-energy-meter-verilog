
`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////
// Project: FPGA-Based Smart Energy Meter
// Author: Shreeya Unhale
// Target Board: Real Digital Boolean Board
// Target FPGA: Spartan-7 XC7S50-CSGA324-1
// Design Tool: Xilinx Vivado
// Language: Verilog HDL
// Top Module: meter1
// Clock Frequency: 100 MHz
//
// Description:
// Simulates appliance power consumption, accumulates energy,
// calculates progressive electricity bills, and generates
// threshold warnings using LEDs and a four-digit seven-segment
// display.
//
// Note: Energy accumulation uses accelerated simulated time.
// Repository revision: Comments updated and threshold signal
// made internal. Revised version awaits Vivado validation.
//////////////////////////////////////////////////////////////////////////////////

module meter1 (
    input wire clk,
    input wire reset,

    input wire bulb,
    input wire fan,
    input wire tv,
    input wire refrigerator,
    input wire heater,

    output reg [6:0] seg,
    output reg [3:0] an,
    output reg alarm_led,
    output reg [4:0] appliance_leds
);

    // Timing parameters for a 100 MHz clock
    // One simulated hour = 4 real seconds
    parameter integer ENERGY_TICK_DIV = 1000000;     // 10 ms
    parameter integer CYCLES_PER_HOUR = 400;          // 400 ticks = 4 seconds
    parameter integer DISPLAY_REFRESH_DIV = 50000;   // 0.5 ms per digit
    parameter integer MODE_CHANGE_DIV = 200000000;   // 2 seconds per mode

    // Appliance power ratings in watts
    parameter integer BULB_POWER = 10;
    parameter integer FAN_POWER = 75;
    parameter integer TV_POWER = 120;
    parameter integer FRIDGE_POWER = 200;
    parameter integer HEATER_POWER = 1500;

    // Energy warning threshold in kWh
    parameter integer THRESHOLD = 2;

    // Progressive electricity tariff slabs
    parameter integer SLAB1_LIMIT = 2;
    parameter integer SLAB2_LIMIT = 5;
    parameter integer SLAB3_LIMIT = 10;

    // Tariff rates in INR per unit
    parameter integer RATE1 = 3;
    parameter integer RATE2 = 5;
    parameter integer RATE3 = 7;
    parameter integer RATE4 = 10;

    // Internal power, energy and billing signals
    reg [15:0] power_calc;
    wire [15:0] total_power;
    wire [15:0] energy_units;
    wire [31:0] bill_amount;
    reg [31:0] energy_accum_Wh;
    reg [31:0] bill_calc;
    reg over_threshold;

    // Timing counters
    reg [31:0] energy_div_counter;
    reg [31:0] hour_counter;
    reg [31:0] refresh_counter;
    reg [31:0] mode_counter;

    // Display control signals
    reg [1:0] display_mode;
    reg [1:0] digit_select;

    reg [15:0] display_value;
    reg [3:0] digit_value;

    // =====================================================
    // 1. Instantaneous Power Calculation
    // =====================================================

    always @(*) begin
        power_calc = 0;

        if (bulb)
            power_calc = power_calc + BULB_POWER;
        if (fan)
            power_calc = power_calc + FAN_POWER;
        if (tv)
            power_calc = power_calc + TV_POWER;
        if (refrigerator)
            power_calc = power_calc + FRIDGE_POWER;
        if (heater)
            power_calc = power_calc + HEATER_POWER;
    end

    assign total_power = power_calc;

    // =====================================================
    // 2. Energy Conversion: Wh to Whole kWh Units
    // =====================================================

    assign energy_units = energy_accum_Wh / 1000;

    // =====================================================
    // 3. Progressive Electricity Bill Calculation
    // =====================================================

    always @(*) begin
        if (energy_units <= SLAB1_LIMIT) begin
            bill_calc = energy_units * RATE1;
        end
        else if (energy_units <= SLAB2_LIMIT) begin
            bill_calc = (SLAB1_LIMIT * RATE1)
                      + ((energy_units - SLAB1_LIMIT) * RATE2);
        end
        else if (energy_units <= SLAB3_LIMIT) begin
            bill_calc = (SLAB1_LIMIT * RATE1)
                      + ((SLAB2_LIMIT - SLAB1_LIMIT) * RATE2)
                      + ((energy_units - SLAB2_LIMIT) * RATE3);
        end
        else begin
            bill_calc = (SLAB1_LIMIT * RATE1)
                      + ((SLAB2_LIMIT - SLAB1_LIMIT) * RATE2)
                      + ((SLAB3_LIMIT - SLAB2_LIMIT) * RATE3)
                      + ((energy_units - SLAB3_LIMIT) * RATE4);
        end
    end

    assign bill_amount = bill_calc;

    // =====================================================
    // 4. Timing Control, Energy Accumulation and Alarm
    // =====================================================

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            energy_div_counter <= 0;
            hour_counter <= 0;
            energy_accum_Wh <= 0;
            refresh_counter <= 0;
            mode_counter <= 0;
            display_mode <= 0;
            digit_select <= 0;
            over_threshold <= 0;
            alarm_led <= 0;
            appliance_leds <= 0;
        end
        else begin

            // Appliance status LEDs
            appliance_leds[0] <= bulb;
            appliance_leds[1] <= fan;
            appliance_leds[2] <= tv;
            appliance_leds[3] <= refrigerator;
            appliance_leds[4] <= heater;

            // Accelerated energy accumulation
            if (energy_div_counter >= ENERGY_TICK_DIV - 1) begin
                energy_div_counter <= 0;

                if (hour_counter >= CYCLES_PER_HOUR - 1) begin
                    hour_counter <= 0;
                    energy_accum_Wh <= energy_accum_Wh + power_calc;
                end
                else begin
                    hour_counter <= hour_counter + 1;
                end
            end
            else begin
                energy_div_counter <= energy_div_counter + 1;
            end

            // Automatic display mode switching
            if (mode_counter >= MODE_CHANGE_DIV - 1) begin
                mode_counter <= 0;
                display_mode <= display_mode + 1'b1;
            end
            else begin
                mode_counter <= mode_counter + 1;
            end

            // Latched energy threshold detection
            if (energy_units >= THRESHOLD)
                over_threshold <= 1'b1;

            // Alarm LED remains active until reset
            if (over_threshold || energy_units >= THRESHOLD)
                alarm_led <= 1'b1;
            else
                alarm_led <= 1'b0;

            // Seven-segment digit refresh control
            if (refresh_counter >= DISPLAY_REFRESH_DIV - 1) begin
                refresh_counter <= 0;
                digit_select <= digit_select + 1'b1;
            end
            else begin
                refresh_counter <= refresh_counter + 1;
            end
        end
    end

    // =====================================================
    // 5. Display Mode Selection
    // =====================================================
    // Mode 0: Total power (W)
    // Mode 1: Energy consumption (kWh)
    // Mode 2: Electricity bill (INR)
    // Mode 3: Threshold status (0000 or 0001)

    always @(*) begin
        case (display_mode)
            2'd0: display_value = total_power;
            2'd1: display_value = energy_units;
            2'd2: display_value = bill_amount[15:0];
            2'd3: display_value = over_threshold ? 16'd1 : 16'd0;
            default: display_value = 0;
        endcase
    end

    // =====================================================
    // 6. Four-Digit Decimal Display Multiplexing
    // =====================================================

    always @(*) begin
        case (digit_select)
            2'd0: begin
                digit_value = display_value % 10;
                an = 4'b1110;
            end
            2'd1: begin
                digit_value = (display_value / 10) % 10;
                an = 4'b1101;
            end
            2'd2: begin
                digit_value = (display_value / 100) % 10;
                an = 4'b1011;
            end
            2'd3: begin
                digit_value = (display_value / 1000) % 10;
                an = 4'b0111;
            end
            default: begin
                digit_value = 0;
                an = 4'b1111;
            end
        endcase
    end

    // =====================================================
    // 7. Active-Low Seven-Segment Decoder
    // =====================================================
    // Bit order: seg[6:0] = g,f,e,d,c,b,a

    always @(*) begin
        case (digit_value)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
    end

endmodule
