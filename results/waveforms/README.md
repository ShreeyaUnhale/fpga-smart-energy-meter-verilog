
# Simulation Waveforms

These waveforms were captured using Xilinx Vivado during
the initial simulation-oriented RTL development.

## Observed Results

- Appliance power calculation: 1500 W, 1575 W, 85 W and 0 W.
- Energy accumulation and integer kWh conversion.
- Progressive tariff-based electricity billing.
- Threshold detection and alarm persistence.
- Appliance status LED operation.
- Energy retention when all appliances are switched off.

## Simulation Files

- Design: `simulation/smart_energy_meter.v`
- Testbench: `simulation/tb_smart_energy_meter.v`

## Verification Note

These screenshots correspond to the earlier simulation
implementation. They do not independently validate the
final hardware-oriented meter1 module or the revised
repository testbench.
