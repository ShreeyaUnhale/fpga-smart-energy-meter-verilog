
# FPGA-Based Smart Energy Meter Using Verilog HDL

![Language](https://img.shields.io/badge/HDL-Verilog-blue)
![FPGA](https://img.shields.io/badge/FPGA-Spartan--7-orange)
![Tool](https://img.shields.io/badge/Tool-Xilinx%20Vivado-green)
![Domain](https://img.shields.io/badge/Domain-Digital%20Design-purple)
![Clock](https://img.shields.io/badge/Clock-100%20MHz-red)

## Project Overview

An FPGA-based digital Smart Energy Meter designed using Verilog HDL and demonstrated on the Real Digital Boolean Board.

The system simulates household electricity consumption through onboard appliance switches, calculates instantaneous power and accumulated energy, implements progressive tariff-based electricity billing, and generates a persistent warning when energy consumption reaches a predefined threshold.

The project demonstrates the practical application of digital electronics, RTL design, combinational and sequential logic, functional simulation, FPGA timing control and hardware interfacing.

---

## Key Features

- Real-time appliance power calculation.
- Accumulated energy monitoring in watt-hours.
- Integer kWh conversion.
- Progressive slab-based electricity billing.
- Configurable energy consumption threshold.
- Persistent LED-based threshold warning.
- Individual appliance status LEDs.
- Four automatic display modes.
- Four-digit seven-segment display multiplexing.
- Counter-based clock division.
- Active-high asynchronous reset.
- Physical FPGA hardware demonstration.

---

## Hardware and Software Specifications

- **FPGA Board** = Real Digital Boolean Board
- **FPGA Device** = Spartan-7 XC7S50-CSGA324-1
- **Design Language** = Verilog HDL
- **Development Tool** = Xilinx Vivado
- **System Clock** = 100 MHz
- **Input Interface** = Onboard switches and pushbutton
- **Output Interface** = Seven-segment display and LEDs
- **Pin Constraints** = XDC
- **Hardware Top Module** = `meter1`
- **Simulation Module** = `smart_energy_meter`
- **Testbench Module** = `tb_smart_energy_meter`

---

## System Architecture

```mermaid
flowchart TD
    A[Appliance Switches] --> B[Power Calculation]
    A --> C[Appliance Status LEDs]

    D[Clock and Reset] --> E[Timing Control]

    B --> F[Energy Accumulator]
    E --> F

    F --> G[Wh to kWh Conversion]

    G --> H[Progressive Billing]
    G --> I[Threshold Detection]

    I --> J[Alarm LED]

    B --> K[Display Mode Controller]
    G --> K
    H --> K
    I --> K

    E --> K
    E --> L[Decimal Multiplexing]

    K --> L
    L --> M[Seven-Segment Decoder]
    M --> N[Four-Digit Display]
```

For detailed architecture, timing parameters and design evolution, refer to the [System Architecture Documentation](documentation/architecture.md).

### Original System Design Flowchart

![Initial Design Flowchart](documentation/initial-design-flowchart.png)

The original flowchart represents the initial simulation-oriented design. The final hardware implementation incorporates improved timing control, decimal display multiplexing and independent display mode selection.

---

## Working Principle

### 1. Appliance Power Calculation

Five onboard FPGA switches represent household electrical appliances with predefined power ratings.

- **SW0 - Bulb** = 10 W
- **SW1 - Fan** = 75 W
- **SW2 - Television** = 120 W
- **SW3 - Refrigerator** = 200 W
- **SW4 - Heater** = 1500 W

**Maximum Combined Power = 1905 W**

The instantaneous power is calculated by summing the power ratings of all active appliances using combinational logic.

### 2. Energy Accumulation

A 32-bit register accumulates energy in watt-hours.

At the end of each simulated hour, the instantaneous appliance power is added to the energy accumulator.

**Energy (kWh) = Accumulated Energy (Wh) / 1000**

The hardware implementation uses accelerated time for demonstration purposes.

- **Real-time interval** = 4 seconds
- **Equivalent simulated time** = 1 hour

Fractional electricity units are truncated using integer division.

### 3. Progressive Electricity Billing

The electricity bill is calculated using the following demonstration tariff structure.

| Consumption Slab | Rate |
|------------------|------|
| First 2 units | ₹3/unit |
| Next 3 units | ₹5/unit |
| Next 5 units | ₹7/unit |
| Above 10 units | ₹10/unit |

Each portion of the consumed energy is charged according to its corresponding tariff slab.

For example, for a consumption of 6 kWh:

- First 2 units = 2 × ₹3 = ₹6
- Next 3 units = 3 × ₹5 = ₹15
- Remaining 1 unit = 1 × ₹7 = ₹7

**Total Electricity Bill = ₹28**

### 4. Threshold Detection

- **Energy Threshold** = 2 kWh
- **Normal Status** = 0
- **Warning Status** = 1

When accumulated energy reaches or exceeds 2 kWh, the threshold warning is activated.

The alarm LED remains active until the system is reset, even when all appliances are switched off.

### 5. Display Controller

The four-digit seven-segment display automatically cycles through four display modes.

- **Mode 0** = Total Power Consumption (W)
- **Mode 1** = Energy Consumption (kWh)
- **Mode 2** = Electricity Bill (INR)
- **Mode 3** = Threshold Status (0000 or 0001)

**Display Mode Switching Interval = 2 seconds**

Decimal digit extraction, active-low seven-segment decoding and display multiplexing are implemented using Verilog HDL.

### 6. Reset Functionality

An active-high asynchronous reset clears:

- Accumulated energy
- Electricity bill through energy reset
- Timing counters
- Display control state
- Threshold warning
- Alarm LED
- Appliance status LED registers

Instantaneous power remains dependent on the appliance switch inputs.

---

## Timing Configuration

The design operates using a 100 MHz system clock.

- **ENERGY_TICK_DIV** = 1000000
  - Generates an energy tick every 10 ms.

- **CYCLES_PER_HOUR** = 400
  - Represents 400 energy ticks per simulated hour.

- **DISPLAY_REFRESH_DIV** = 50000
  - Provides a digit switching interval of 0.5 ms.

- **MODE_CHANGE_DIV** = 200000000
  - Changes the display mode every 2 seconds.

- **THRESHOLD** = 2
  - Defines the energy warning threshold in kWh.

### Derived Timing Parameters

- **System Clock Frequency** = 100 MHz
- **Clock Period** = 10 ns
- **Energy Tick Interval** = 10 ms
- **Simulated Hour Duration** = 4 seconds
- **Individual Digit Interval** = 0.5 ms
- **Complete Display Refresh Cycle** = 2 ms
- **Display Refresh Frequency** = 500 Hz
- **Complete Display Mode Cycle** = 8 seconds

---

## Simulation and Results

Functional simulation was performed during the initial RTL development using Xilinx Vivado.

The original simulation waveforms demonstrate appliance power calculation, energy accumulation, progressive tariff billing and threshold warning behaviour.

### Power, Energy and Billing

![Power Energy and Billing Waveform](results/waveforms/power-energy-billing.png)

### Threshold Detection and Alarm Persistence

![Threshold and Alarm Waveform](results/waveforms/threshold-alarm-retention.png)

### Simulation Results

| Active Appliances | Power (W) | Energy (kWh) | Bill (INR) |
|-------------------|----------:|-------------:|-----------:|
| Heater | 1500 | 1 | 3 |
| Heater + Fan | 1575 | 3 | 11 |
| Heater + Fan | 1575 | 4 | 16 |
| Bulb + Fan | 85 | 6 | 28 |
| All Appliances OFF | 0 | 6 | 28 |

### Key Observations

- Power consumption changes according to the active appliance combination.
- Energy accumulates over simulated time.
- Electricity bills are calculated according to progressive tariff slabs.
- The threshold warning activates when the energy limit is reached.
- The alarm remains active after appliances are switched off.
- Accumulated energy is retained when instantaneous power becomes zero.

These waveforms correspond to the initial simulation-oriented implementation and do not independently validate the final hardware RTL or the revised repository testbench.

Additional information is available in the [Simulation Waveform Documentation](results/waveforms/README.md).

---

## Hardware Implementation

The project was implemented and demonstrated on a physical Real Digital Boolean FPGA Board.

The onboard switches represent appliance inputs, while the LEDs and seven-segment display provide visual indications of system operation.

### Hardware Input Interface

- **SW0** = Bulb
- **SW1** = Fan
- **SW2** = Television
- **SW3** = Refrigerator
- **SW4** = Heater
- **BTN0** = System Reset

### Hardware Output Interface

- **LED0** = Bulb Status
- **LED1** = Fan Status
- **LED2** = Television Status
- **LED3** = Refrigerator Status
- **LED4** = Heater Status
- **LED5** = Energy Threshold Warning
- **Seven-Segment Display** = Power, Energy, Bill and Threshold Status

### Hardware Demonstration Videos

- [Smart Energy Meter Hardware Demonstration](hardware/smart-energy-meter-demo.mp4)
- [Display and Alarm Demonstration](hardware/display-and-alarm-demo.mp4)

Additional information is available in the [Hardware Documentation](hardware/README.md).

---

## Repository Structure

```text
fpga-smart-energy-meter-verilog/
|
|-- constraints/
|   `-- meter1.xdc
|
|-- documentation/
|   |-- architecture.md
|   `-- initial-design-flowchart.png
|
|-- hardware/
|   |-- README.md
|   |-- display-and-alarm-demo.mp4
|   `-- smart-energy-meter-demo.mp4
|
|-- results/
|   `-- waveforms/
|       |-- README.md
|       |-- power-energy-billing.png
|       `-- threshold-alarm-retention.png
|
|-- rtl/
|   `-- meter1.v
|
|-- simulation/
|   |-- smart_energy_meter.v
|   `-- tb_smart_energy_meter.v
|
|-- .gitignore
`-- README.md
```

### Repository File Description

- **rtl/meter1.v** = Final hardware-oriented Verilog RTL implementation.
- **constraints/meter1.xdc** = Reconstructed FPGA pin assignments and clock constraints.
- **simulation/smart_energy_meter.v** = Initial simulation-oriented RTL implementation.
- **simulation/tb_smart_energy_meter.v** = Functional testbench for the initial implementation.
- **documentation/** = System architecture and original design flowchart.
- **results/** = Original simulation waveform screenshots.
- **hardware/** = Physical FPGA demonstration videos and hardware documentation.
- **.gitignore** = Vivado-specific version control configuration.

---

## Reproducing the Project

### Hardware Implementation

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Select the Spartan-7 XC7S50-CSGA324-1 FPGA device.
4. Add `rtl/meter1.v` as a design source.
5. Add `constraints/meter1.xdc` as the constraints file.
6. Set `meter1` as the top module.
7. Review the pin assignments, I/O standards and top-level ports.
8. Run synthesis.
9. Run implementation.
10. Review design-rule checks and timing reports.
11. Generate the bitstream after successful validation.
12. Connect the Boolean Board and program the FPGA.
13. Verify the display, appliance LEDs and threshold alarm.

### Functional Simulation

1. Create a separate simulation project in Vivado.
2. Add `simulation/smart_energy_meter.v` as a design source.
3. Add `simulation/tb_smart_energy_meter.v` as a simulation source.
4. Set `tb_smart_energy_meter` as the simulation top module.
5. Run behavioural simulation.
6. Observe power, energy, billing and threshold signals.
7. Compare the outputs against the expected calculations.

The included testbench targets the initial simulation module, not the final `meter1` hardware module.

---

## Technical Concepts Applied

### Digital Electronics

- Combinational Logic
- Sequential Logic
- Counters and Registers
- Arithmetic Operations
- Conditional Logic
- Seven-Segment Decoding
- Display Multiplexing

### VLSI and FPGA Design

- Verilog Hardware Description Language
- Register Transfer Level (RTL) Design
- Clock Division
- Timing Control
- FPGA Pin Constraints
- FPGA Synthesis
- FPGA Implementation
- FPGA Hardware Programming

### Functional Verification

- Verilog Testbench Development
- Clock Generation
- Input Stimulus Generation
- Behavioural Simulation
- Waveform Analysis
- Functional Output Verification

---

## Project Limitations

- Appliance power ratings are predefined rather than measured using physical voltage and current sensors.
- Energy accumulation uses accelerated simulated time.
- Power is sampled once per simulated hour rather than continuously integrated.
- Fractional electricity units are truncated using integer division.
- The four-digit display has a limited numerical range of 0000 to 9999.
- Values exceeding the display capacity may be truncated.
- The bill display uses only the lower 16 bits of the calculated bill.
- Mechanical switch debouncing and input synchronization are not implemented.
- The current tariff structure is intended for demonstration purposes.

---

## Future Improvements

- Integration of physical voltage and current sensors.
- Real-time electrical power and energy measurement.
- Fixed-point arithmetic for fractional energy units.
- Configurable electricity tariff rates.
- User-configurable consumption thresholds.
- Input synchronization and switch debouncing.
- UART-based energy monitoring.
- IoT-enabled remote energy monitoring.
- Historical energy consumption tracking.
- Automated self-checking testbenches.
- Dedicated functional verification of the final hardware RTL.
- FPGA resource utilization and timing optimization.

---

## Verification Status

- **Initial RTL Development** = Completed
- **Original Functional Simulation** = Completed
- **Original FPGA Hardware Demonstration** = Completed
- **Repository Source Code Documentation** = Completed
- **Reconstructed XDC Constraints** = Validation Pending
- **Revised Testbench Simulation** = Pending
- **Current RTL Synthesis and Implementation** = Validation Pending
- **Current Repository Hardware Validation** = Pending

The original project was simulated and demonstrated on physical FPGA hardware.

The repository preserves the initial simulation design, hardware-oriented RTL, reconstructed XDC constraints, original simulation screenshots and hardware demonstration videos.

Fresh simulation, synthesis, implementation and hardware validation of the current repository revision are pending.

---

## Author

**Shreeya Unhale**

Electronics and Telecommunication Engineering

MKSSS Cummins College of Engineering for Women, Pune

### Areas of Interest

FPGA | VLSI | Digital Electronics | Embedded Systems | IoT

### Connect with Me

- [LinkedIn](https://www.linkedin.com/in/shreeya-unhale-81723a331/)
- [GitHub](https://github.com/ShreeyaUnhale)


## Project Collaboration and Individual Contributions

This project was developed as part of an academic team project in Electronics and Telecommunication Engineering at MKSSS Cummins College of Engineering for Women, Pune.

My technical contributions spanned multiple stages of the FPGA development lifecycle, from system architecture and RTL design to functional simulation and hardware implementation.

### My Contributions

- **System Architecture:** Contributed to the functional block diagram, system architecture and design flowchart.
- **RTL Development:** Developed Verilog HDL code using combinational and sequential logic.
- **Power and Energy Calculation:** Implemented appliance power calculation and energy accumulation logic.
- **Progressive Billing:** Developed slab-based electricity tariff calculation logic.
- **Threshold Detection:** Implemented energy threshold monitoring and persistent alarm functionality.
- **Display Controller:** Developed seven-segment display decoding, decimal digit multiplexing and automatic display mode selection.
- **Testbench Development:** Developed Verilog testbenches for functional verification.
- **Simulation and Verification:** Performed behavioural simulation and waveform analysis using Xilinx Vivado.
- **FPGA Constraints:** Worked on XDC pin assignments and clock constraints.
- **Synthesis and Implementation:** Participated in FPGA synthesis, implementation and bitstream generation.
- **Hardware Testing:** Programmed the FPGA board and tested system functionality using onboard switches, LEDs and the seven-segment display.
- **Documentation and Presentation:** Contributed to technical documentation, design diagrams, project presentation and hardware demonstration.

This repository serves as a technical portfolio documenting the academic project and my contributions to its development.

---
