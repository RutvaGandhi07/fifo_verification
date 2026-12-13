# Synchronous FIFO Design and Verification using SystemVerilog

## Project Overview

This project implements a parameterized synchronous First-In First-Out (FIFO) buffer using SystemVerilog, along with a class-based verification environment. The design follows a modular RTL architecture, separating FIFO control logic from memory storage.

The verification environment uses constrained-random stimulus, mailbox-based communication, event synchronization, and a queue-based reference model to verify FIFO functionality and data integrity.

## Design Specifications

| Parameter | Specification |
|---|---|
| FIFO Type | Synchronous FIFO |
| Data Width | 8 bits (parameterized) |
| FIFO Depth | 8 entries (parameterized) |
| Address Width | 3 bits |
| Clock Domains | Single |
| Reset | Active-high asynchronous reset |
| Memory Write | Synchronous |
| Memory Read | Asynchronous |
| Status Flags | Full and Empty |
| HDL | SystemVerilog |
| Simulation Tool | Xilinx Vivado |

## RTL Architecture

```text
                 Synchronous FIFO
        +--------------------------------+
        |                                |
wr ---->|     FIFO Control Unit          |----> full
rd ---->|                                |----> empty
        |     Write Pointer              |
clk --->|     Read Pointer               |
reset ->|     Occupancy Counter          |
        |          |       |             |
        |        w_add   r_add           |
        |          |       |             |
        |     +------------------+       |
w_data->|     |  Register File   |       |----> r_data
        |     |   FIFO Memory    |       |
        |     +------------------+       |
        +--------------------------------+
```

### FIFO Control Unit

- Manages read and write pointers.
- Tracks FIFO occupancy using a counter.
- Generates full and empty status flags.
- Prevents overflow and underflow.
- Supports simultaneous read and write operations when the FIFO is not empty.
- Implements circular addressing through pointer wraparound.

### Register File

- Parameterized memory storage.
- Synchronous write operation.
- Asynchronous read operation.
- Independent read and write addresses.

### FIFO Top Module

Integrates the FIFO controller and register file and generates the appropriate memory write-enable signal.

## Verification Architecture

A reusable, class-based SystemVerilog verification environment is implemented without UVM.

```text
       Generator
           |
        Mailbox
           |
         Driver
           |
       Interface
           |
        FIFO DUT
           |
       Interface
           |
         Monitor
           |
        Mailbox
           |
       Scoreboard
           |
     Reference Queue
```

The scoreboard communicates with the generator through an event to synchronize consecutive transactions.

## Testbench Components

| Component | Function |
|---|---|
| Transaction | Defines transaction data and randomization constraints |
| Generator | Generates randomized read and write operations |
| Driver | Drives stimulus to the DUT through a virtual interface |
| Monitor | Samples DUT signals and captures transactions |
| Scoreboard | Compares DUT behavior against a reference queue |
| Environment | Instantiates and connects verification components |
| Interface | Groups DUT and testbench signals |
| Testbench Top | Instantiates the DUT and controls simulation |

## Verification Methodology

The testbench generates randomized read and write transactions with equal probability weights using SystemVerilog constraints.

A SystemVerilog queue acts as an independent reference model:

- `push_front()` stores incoming write data.
- `pop_back()` retrieves the oldest stored data.
- Queue occupancy determines the expected full and empty flags.
- DUT read data is compared against the expected reference data.
- An error counter tracks data and status flag mismatches.

## Verification Features

- Constrained-random stimulus generation
- FIFO data ordering verification
- Full and empty flag verification
- Overflow and underflow handling checks when encountered
- Mailbox-based inter-process communication
- Event-based transaction synchronization
- Virtual interface communication
- Independent queue-based reference model
- Automated mismatch detection
- Simulation timeout protection

## Project Structure

```text
Synchronous-FIFO/
|
|-- RTL/
|   |-- fifo.sv
|   |-- fifo_control.sv
|   |-- register_file.sv
|
|-- Testbench/
|   |-- fifo_if.sv
|   |-- tb.sv
|
|-- README.md
```

## Simulation Instructions

1. Create a new RTL project in Xilinx Vivado.
2. Add all RTL files under Design Sources.
3. Add `fifo_if.sv` and `tb.sv` under Simulation Sources.
4. Set `fifo` as the design top module.
5. Set `tb` as the simulation top module.
6. Run Behavioral Simulation.
7. Observe the FIFO signals, scoreboard messages and final error count.

## Expected Simulation Output

```text
[DRV] : RESET DONE
[GEN] : OPER : 1
[DRV] : WRITE DATA : 5
[SCO] : DATA STORED : 5

[GEN] : OPER : 0
[DRV] : READ DATA
[SCO] : DATA MATCH

--------------------------------
ERROR COUNT : 0
--------------------------------
```

The default testbench generates 100 randomized transactions. Successful verification is indicated by an error count of zero.

## Current Verification Scope

The current testbench verifies separate randomized read and write operations. Although the RTL supports simultaneous read and write operations, dedicated verification of this functionality is not yet implemented.

Random stimulus does not guarantee exhaustive coverage of all boundary conditions.

## Future Enhancements

- Directed boundary-condition testing
- Simultaneous read and write verification
- SystemVerilog Assertions (SVA)
- Functional coverage
- BRAM-based FIFO implementation
- FPGA hardware implementation
- Asynchronous FIFO using Gray-coded pointers and two-flip-flop synchronizers
- UVM-based verification environment

## Key Concepts Demonstrated

`RTL Design` `SystemVerilog` `FIFO Architecture` `Digital Design` `FPGA` `Functional Verification` `Constrained Random Verification` `Object-Oriented Programming` `Mailboxes` `Virtual Interfaces` `Scoreboarding`

