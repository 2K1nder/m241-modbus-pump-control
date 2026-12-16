# Single-pump control with Modicon M241

**Industrial Network and Fieldbuses · KBTU · 2026**

A Schneider Electric Modicon M241 coordinates a single pump, an Altivar ATV630 drive and a Harmony HMIST6400 operator panel. The project follows the pressure signal from the PLC input to the HMI and a MATLAB data log.

[PLC source](plc) · [Signal table](data/10_Variable_table.csv) · [Recorded data](data/SIS3_MATLAB_OPCUA.csv) · [Report excerpts](docs/report-excerpts.pdf)

![Harmony HMI design with pressure, drive frequency, operating mode and alarm indications](docs/hmi.png)

*Operator screen design from the team presentation. The numbers in the layout are placeholders.*

## What the recorded run shows

The [OPC UA trace](data/SIS3_MATLAB_OPCUA.csv) contains **160 samples**. The final reading at 51.25 s was **1.53 bar at 35 Hz**, while the setpoint stayed at 2.50 bar. Why did the two pressure lines stay apart? The simulated pump was in manual mode. The operator chose the drive frequency directly, so this run demonstrates data exchange. Automatic setpoint tracking requires a separate test.

![Pressure, setpoint and drive frequency plotted against recorded sample times](docs/trace.svg)

The team designed 14 operating scenarios. The final presentation identifies six in the video demonstration. The report leaves the formal test tables unfilled. The bench work did not validate the independent emergency-stop function.

## Follow a signal through the project

| Stage | Where to look | What to inspect |
| --- | --- | --- |
| Field input | [Global variables](plc/GVL.xml) and [63-variable table](data/10_Variable_table.csv) | PT01 pressure feedback and the PIC01 setpoint |
| Control | [CONTROL](plc/CONTROL.xml), [AUTO](plc/AUTO.xml), [MANU](plc/MANU.xml) | Mode selection, automatic sequence and manual commands |
| Stop and recovery | [STOP](plc/STOP.xml) and [ALARM](plc/ALARM.xml) | Stop priority, latched faults and reset conditions |
| Simulation | [SIM_PLANT](plc/SIM_PLANT.xml) | Simulated pressure and frequency feedback |
| Data collection | [OPC UA symbols](plc/OPCUASymbolConfiguration.xml) and [MATLAB client](matlab/SIS3.m) | Pressure, setpoint and frequency exposed to MATLAB |

The M241 exchanges drive data over Modbus TCP. MATLAB uses a separate OPC UA connection. The HMI sends operator requests to the PLC.

## Explore offline

Open the CSV directly on GitHub or run `python plot_trace.py` with Python 3.10+ to regenerate the plot using only the standard library. The plot uses the recorded timestamps because the actual run lasted longer than the nominal 40-second acquisition window.

The XML files are EcoStruxure Machine Expert exports. The public copy uses a documentation address in CONTROL. The MATLAB client requires an explicit simulator host and defaults to read-only operation. Use the supplied trace for offline review. The exports are coursework for simulation and do not constitute a commissioned control system.

The [selected report pages](docs/report-excerpts.pdf) retain their original numbering. They cover architecture, control flow, timing, recovery, the recorded run and HMI mapping. The public edition excludes the original workstation settings, project binaries and network configuration.

## Team

Zhanabay Aishuak · Yermekuly Akhmediyar · Zhaisanbayev Abilbek · Kairbulatov Bekzat  
Kazakh-British Technical University, School of IT and Engineering

**Related project** · [Two-pump pressure control with Siemens S7-1200](https://github.com/2K1nder/s7-1200-pumping-station)
