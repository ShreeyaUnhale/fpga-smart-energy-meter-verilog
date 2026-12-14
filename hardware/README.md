
# FPGA Hardware Implementation

The Smart Energy Meter was implemented and demonstrated
on a Real Digital Boolean FPGA Board.

## Hardware Specifications

- Board: Real Digital Boolean Board
- FPGA: Spartan-7 XC7S50-CSGA324-1
- System clock: 100 MHz
- Design tool: Xilinx Vivado
- HDL: Verilog

## Hardware Demonstration

The onboard switches represent five electrical appliances.
The seven-segment display presents calculated power,
energy consumption, electricity bill and threshold status.

Onboard LEDs indicate active appliances and the energy
threshold warning.

## Demonstration Videos

- [Smart Energy Meter Hardware Demo](smart-energy-meter-demo.mp4)
- [Display and Alarm Demo](display-and-alarm-demo.mp4)

## Verification Note

The videos document the original physical FPGA implementation.

The repository contains a minimally revised RTL source
and reconstructed XDC constraints that require fresh
Vivado implementation and hardware validation.

## Note

This is an FPGA-based educational energy meter prototype
using predefined appliance power ratings and accelerated
simulated time, rather than physical electrical sensors.
