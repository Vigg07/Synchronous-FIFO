# Synchronous FIFO Design and Verification

## Overview

This project implements a parameterized synchronous First-In
First-Out (FIFO) buffer using SystemVerilog. The FIFO operates
with a common clock for both read and write operations and
supports configurable data width and storage depth.

The design follows a modular RTL architecture and is verified
using self-checking SystemVerilog testbenches in Xilinx Vivado.

## Design Specifications

| Parameter | Specification |
|---|---|
| HDL | SystemVerilog |
| FIFO type | Synchronous FIFO |
| Data width | Parameterized (tested with 8 bits) |
| FIFO depth | Parameterized (tested with 16 entries) |
| Clock frequency in simulation | 100 MHz |
| Reset | Active-low synchronous reset |
| Read operation | Registered read |
| Memory architecture | Simple dual-port memory |
| Full and empty detection | Occupancy counter |
| Overflow protection | Supported |
| Underflow protection | Supported |
| Simultaneous read/write | Supported |

## Architecture

```mermaid
flowchart TD
    WE[wr_en] --> CTRL
    RE[rd_en] --> CTRL

    subgraph FIFO [Synchronous FIFO]
        CTRL["Read / Write Enable Control"]

        CTRL -->|write| WP[Write Pointer]
        CTRL -->|read| RP[Read Pointer]

        CTRL -->|write| STATUS[FIFO Status Counter]
        CTRL -->|read| STATUS

        STATUS -->|full| CTRL
        STATUS -->|empty| CTRL

        WP -->|wr_addr| MEM[Dual-Port FIFO Memory]
        RP -->|rd_addr| MEM

        CTRL -->|write| MEM
        CTRL -->|read| MEM
    end

    WD[wr_data] --> MEM
    MEM --> RD[rd_data]

    STATUS --> FULL[full]
    STATUS --> EMPTY[empty]
```

All RTL submodules operate using a common clock (`clk`)
and an active-low synchronous reset (`rst_n`).

The FIFO is divided into five RTL modules:

| Module | Description |
|---|---|
| `fifo_mem.sv` | Stores and retrieves data from FIFO memory. |
| `write_ptr.sv` | Generates the write address with pointer wraparound. |
| `read_ptr.sv` | Generates the read address with pointer wraparound. |
| `fifo_status.sv` | Tracks occupancy and generates full and empty flags. |
| `sync_fifo.sv` | Integrates all submodules and controls read/write operations. |

## Interface Description

| Signal | Direction | Width | Description |
|---|---|---|---|
| `clk` | Input | 1 | System clock |
| `rst_n` | Input | 1 | Active-low synchronous reset |
| `wr_en` | Input | 1 | Write enable |
| `rd_en` | Input | 1 | Read enable |
| `wr_data` | Input | DATA_WIDTH | Input data |
| `rd_data` | Output | DATA_WIDTH | Registered output data |
| `full` | Output | 1 | FIFO full indication |
| `empty` | Output | 1 | FIFO empty indication |

## Functional Operation

### Write Operation

A write operation is accepted when the write enable is asserted
and the FIFO is not full. The input data is stored at the
current write address, and the write pointer advances.

### Read Operation

A read operation is accepted when the read enable is asserted
and the FIFO is not empty. The data at the current read address
is transferred to the registered output, and the read pointer
advances.

### Read and Write Control

The internal read and write enables are generated using:

```systemverilog
assign write = wr_en && (!full);
assign read  = rd_en && (!empty);
```

### Occupancy Management

| Accepted Write | Accepted Read | Counter Operation |
|---|---|---|
| 0 | 0 | Hold |
| 0 | 1 | Decrement |
| 1 | 0 | Increment |
| 1 | 1 | Hold |

The FIFO asserts the full flag when the occupancy reaches
FIFO_DEPTH and asserts the empty flag when the occupancy
reaches zero.

### Boundary Conditions

- Write requests are rejected when the FIFO is full.
- Read requests are rejected when the FIFO is empty.
- Both operations are accepted simultaneously when the FIFO
  is neither full nor empty.
- During simultaneous requests at full, only the read is accepted.
- During simultaneous requests at empty, only the write is accepted.
- Read and write pointers wrap around at the final memory address.
- The read output retains its previous value when no read is accepted.

## Verification

The design is verified using two self-checking SystemVerilog
testbenches.

- `fifo_mem_tb.sv`: Individual memory module verification.
- `sync_fifo_tb.sv`: Integrated FIFO functional verification.

The integrated testbench uses directed stimulus, clock-edge
synchronization, case inequality comparisons and `$fatal`
statements to detect functional failures.

### Test Results

| Test Scenario | Result |
|---|---|
| Initial reset | PASS |
| Sequential write and read | PASS |
| FIFO data ordering | PASS |
| Full condition | PASS |
| Empty condition | PASS |
| Overflow prevention | PASS |
| Underflow prevention | PASS |
| Pointer wraparound | PASS |
| Simultaneous read and write | PASS |
| Simultaneous read/write at empty | PASS |
| Simultaneous read/write at full | PASS |
| Reset during operation | PASS |
| Post-reset functionality | PASS |

All directed integrated testbench checks passed for the
8-bit, 16-entry configuration.

## Simulation Results

The behavioural simulation was performed using Vivado XSim.

Final simulation output:

```text
========================================
ALL SYNCHRONOUS FIFO TESTS PASSED
========================================
```

## Repository Structure

```text
Synchronous-FIFO/
├── rtl/
│   ├── fifo_mem.sv
│   ├── fifo_status.sv
│   ├── read_ptr.sv
│   ├── write_ptr.sv
│   └── sync_fifo.sv
├── tb/
│   ├── fifo_mem_tb.sv
│   └── sync_fifo_tb.sv
├── docs/
├── .gitignore
└── README.md
```

## Running the Simulation

1. Create an RTL project in Vivado.
2. Add all files from the rtl directory as design sources.
3. Add the testbench files as simulation sources.
4. Set sync_fifo_tb as the simulation top.
5. Run behavioural simulation.
6. Select Run All and verify the console output.

The data width and FIFO depth are configured through
parameters supplied during module instantiation.

## Tools Used

- SystemVerilog
- Xilinx Vivado 2025.2
- Vivado XSim
- Ubuntu Linux
- Git

## Current Status

- RTL implementation: Completed
- Directed functional verification: Completed
- Behavioural simulation: Passed
- Synthesis: Not yet performed
- FPGA hardware validation: Not yet performed

## Design Limitations

- A common clock is required for read and write operations.
- No data bypass or pass-through functionality is implemented.
- FIFO depth must be at least two entries.
- Verification is based on directed functional tests.
