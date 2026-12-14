
# ============================================================
# Project: FPGA-Based Smart Energy Meter
# Author: Shreeya Unhale
# Board: Real Digital Boolean Board
# FPGA: Spartan-7 XC7S50-CSGA324-1
# Top Module: meter1
# Clock Frequency: 100 MHz
#
# Reconstructed from project pin-mapping records.
# Vivado implementation validation pending.
# ============================================================


# ============================================================
# 1. System Clock - 100 MHz
# ============================================================

set_property -dict {PACKAGE_PIN F14 IOSTANDARD LVCMOS33} [get_ports {clk}]

create_clock -name sys_clk -period 10.000 -waveform {0.000 5.000} [get_ports {clk}]


# ============================================================
# 2. Reset Pushbutton - BTN0
# ============================================================

set_property -dict {PACKAGE_PIN J2 IOSTANDARD LVCMOS33} [get_ports {reset}]


# ============================================================
# 3. Appliance Input Switches
# ============================================================

# SW0 - Bulb (10 W)
set_property -dict {PACKAGE_PIN V2 IOSTANDARD LVCMOS33} [get_ports {bulb}]

# SW1 - Fan (75 W)
set_property -dict {PACKAGE_PIN U2 IOSTANDARD LVCMOS33} [get_ports {fan}]

# SW2 - Television (120 W)
set_property -dict {PACKAGE_PIN U1 IOSTANDARD LVCMOS33} [get_ports {tv}]

# SW3 - Refrigerator (200 W)
set_property -dict {PACKAGE_PIN T2 IOSTANDARD LVCMOS33} [get_ports {refrigerator}]

# SW4 - Heater (1500 W)
set_property -dict {PACKAGE_PIN T1 IOSTANDARD LVCMOS33} [get_ports {heater}]


# ============================================================
# 4. Appliance Status LEDs
# ============================================================

# LED0 - Bulb
set_property -dict {PACKAGE_PIN G1 IOSTANDARD LVCMOS33} [get_ports {appliance_leds[0]}]

# LED1 - Fan
set_property -dict {PACKAGE_PIN G2 IOSTANDARD LVCMOS33} [get_ports {appliance_leds[1]}]

# LED2 - Television
set_property -dict {PACKAGE_PIN F1 IOSTANDARD LVCMOS33} [get_ports {appliance_leds[2]}]

# LED3 - Refrigerator
set_property -dict {PACKAGE_PIN F2 IOSTANDARD LVCMOS33} [get_ports {appliance_leds[3]}]

# LED4 - Heater
set_property -dict {PACKAGE_PIN E1 IOSTANDARD LVCMOS33} [get_ports {appliance_leds[4]}]


# ============================================================
# 5. Energy Threshold Alarm - LED5
# ============================================================

set_property -dict {PACKAGE_PIN E2 IOSTANDARD LVCMOS33} [get_ports {alarm_led}]


# ============================================================
# 6. Seven-Segment Display - Right-Hand Group (D1)
# Active-low segment outputs
# ============================================================

# Segment a
set_property -dict {PACKAGE_PIN F4 IOSTANDARD LVCMOS33} [get_ports {seg[0]}]

# Segment b
set_property -dict {PACKAGE_PIN J3 IOSTANDARD LVCMOS33} [get_ports {seg[1]}]

# Segment c
set_property -dict {PACKAGE_PIN D2 IOSTANDARD LVCMOS33} [get_ports {seg[2]}]

# Segment d
set_property -dict {PACKAGE_PIN C2 IOSTANDARD LVCMOS33} [get_ports {seg[3]}]

# Segment e
set_property -dict {PACKAGE_PIN B1 IOSTANDARD LVCMOS33} [get_ports {seg[4]}]

# Segment f
set_property -dict {PACKAGE_PIN H4 IOSTANDARD LVCMOS33} [get_ports {seg[5]}]

# Segment g
set_property -dict {PACKAGE_PIN D1 IOSTANDARD LVCMOS33} [get_ports {seg[6]}]


# ============================================================
# 7. Seven-Segment Digit Selection
# Active-low anode outputs
# ============================================================

set_property -dict {PACKAGE_PIN H3 IOSTANDARD LVCMOS33} [get_ports {an[0]}]

set_property -dict {PACKAGE_PIN J4 IOSTANDARD LVCMOS33} [get_ports {an[1]}]

set_property -dict {PACKAGE_PIN F3 IOSTANDARD LVCMOS33} [get_ports {an[2]}]

set_property -dict {PACKAGE_PIN E4 IOSTANDARD LVCMOS33} [get_ports {an[3]}]


# ============================================================
# End of Constraints
# ============================================================
