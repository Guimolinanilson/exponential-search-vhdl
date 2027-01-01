# Exponential Search Processor

**Guilherme Molina Nilson** · Digital Systems II · Federal University of Santa Maria (UFSM), Brazil

I designed a dedicated processor that searches a sorted array in external memory. I built the circuit in **Logisim** and described it in **VHDL** using both structural and behavioral models.

The design reuses one datapath for both phases of the search. The controller first doubles the probe index to locate an interval, then narrows that interval by binary search.

> **Documentation preview**  
> This repository currently contains the design notes and verification plan. The source files, Logisim circuit and simulation results are still pending.

## A search by hand

Consider the key **14** in the sorted array `[2, 5, 9, 14, 19, 27]`. Each row shows one search decision using zero-based indices. A decision can span several clock cycles.

| Phase | Index | Value | Decision |
| --- | ---: | ---: | --- |
| Exponential | 1 | 5 | Double the index to 2. |
| Exponential | 2 | 9 | Double the index to 4. |
| Exponential | 4 | 19 | Switch to binary search between indices 2 and 4. |
| Binary | 3 | 14 | Match at index 3. |

The same probes also explain a miss. For a key of **13**, the search reaches index 3 and reads 14. Since 13 falls between the adjacent values 9 and 14, no candidate remains.

## Hardware architecture

```mermaid
flowchart LR
    accTitle: Exponential search control and datapath
    accDescr: The controller selects register updates and memory reads. The datapath reports comparison flags, calculates addresses and receives array values from external memory.
    C("Control unit<br/>15 states") -->|Commands| D("Datapath<br/>Registers and ALU")
    D -->|Comparison flags| C
    D -->|Address| M[("External RAM")]
    M -->|Data| D
    C -->|Read enable| M
    style C fill:#10334A,stroke:#57BEEC,color:#F0F9FF,stroke-width:2px
    style D fill:#0B403B,stroke:#45D3AE,color:#EDFFFA,stroke-width:2px
    style M fill:#382F1C,stroke:#E9B960,color:#FFF6DB,stroke-width:2px
```

The **control unit** uses 15 states (`S0` through `S14`). It selects operands, enables register writes and decides when to read memory. The **datapath** stores the base address, array length and key. It also tracks the exponential index `i`, the binary search bounds `left` and `right`, the midpoint `mid` and the result `pos`.

### One memory interface for both phases

The behavioral VHDL model selects the read index according to the current state. It enables external memory only in the two read states.

| State | Operation | Selected index | Output |
| --- | --- | --- | --- |
| `S5` | Exponential probe | Low eight bits of `i` | `ce = 1` |
| `S11` | Binary probe | `mid` | `ce = 1` |
| `S14` | Completion | — | `done = 1` |

During a read, the circuit adds the selected index to `startAddr`. With a base address of 32, a match at index 3 means reading address **35**. Keeping the index and the address distinct is an important test of the datapath.

### VHDL interface

| Port | Direction | Width | Purpose |
| --- | --- | ---: | --- |
| `clk`, `rst` | In | 1 bit each | Clock and reset |
| `data_av` | In | 1 bit | Indicates that an input value is available |
| `data` | In | 9 bits | Shared input for the base address, length and key |
| `address` | Out | 9 bits | External memory address |
| `data_in` | In | 9 bits | Value read from memory |
| `ce`, `wr` | Out | 1 bit each | Memory control. The behavioral model holds `wr` low. |
| `pos` | Out | 8 bits | Search result |
| `done` | Out | 1 bit | Signals completion |

## Verification plan

These are proposed checks for the Logisim circuit and both VHDL models. The expected indices below use zero-based array offsets. Before running the tests, confirm the input timing and the encoding of a miss on `pos` against the original design. The `done` signal indicates completion for both outcomes.

Use the six-element array above at base address 32. Valid read addresses run from 32 through 37.

| Key | Expected outcome | Check |
| ---: | --- | --- |
| 14 | Match at index 3 | Switch from exponential to binary search. |
| 13 | Absent | Finish without reporting a match between adjacent values. |
| 2 | Match at index 0 | Include the first element. |
| 27 | Match at index 5 | Keep reads in range when the next doubled index would be 8. |
| 30 | Absent | Terminate beyond the largest value without reading past the array. |

For each case, record `address` when `ce` is high and sample `pos` when `done` is high. Compare the results across the three implementations. Repeat with base address 0 to check that moving the array changes the read addresses while preserving the result index.

## Planned repository layout

| Path | Contents |
| --- | --- |
| `vhdl/structural/` | Top-level wiring, controller, datapath and shared types |
| `vhdl/behavioral/` | Behavioral model of the processor |
| `logisim/` | Circuit and subcircuits |
| `tests/` | Testbench, memory fixtures and expected results |
| `docs/` | Simulation instructions, diagrams and annotated waveforms |
