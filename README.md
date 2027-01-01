# Exponential Search Processor

**Guilherme Molina Nilson** · Digital Systems II · Federal University of Santa Maria (UFSM), Brazil

I designed a processor that finds a key in a sorted array stored in external memory. I built the circuit in [Logisim](Logisim/ExponentialSearch.circ) and described it in VHDL at two levels. The [structural model](Estrutural/ExponentialSearch.vhd) connects a controller to a datapath. The [behavioral model](Comportamental/ExponentialSearch.vhd) describes the same sequence of operations in a clocked process.

[Run in ModelSim](#run-in-modelsim) · [Open in Logisim](#open-in-logisim) · [Instruções em português](LEIA-ME.txt)

## Why does the processor read index 4 twice?

The first search in the [testbench](ExponentialSearch_tb.vhd) looks for **3** in this array, starting at address 0.

```text
[-16, -2, -1, 1, 2, 3, 4, 5, 6, 7, 171]
```

| Phase | Indices read | Values read | Decision |
| --- | --- | --- | --- |
| Exponential | `1, 2, 4, 8` | `-2, -1, 2, 6` | The value at index 8 exceeds the key. Switch to binary search in the inclusive interval [4, 8]. |
| Binary | `6` | `4` | Keep indices 4 and 5. |
| Binary | `4` | `2` | Only index 5 remains. |
| Binary | `5` | `3` | Return `pos = 5`. |

The controller keeps the previous probe as the lower bound. When the interval shrinks to [4, 5], rounding the midpoint down selects index 4 again. That extra read is visible in the address trace.

## Architecture

```mermaid
flowchart LR
    accTitle: Exponential search control and datapath
    accDescr: The controller selects register updates and memory reads. The datapath reports comparison flags, calculates addresses and receives array values from external memory.
    C("15-state controller") -->|Commands| D("Datapath and ALU")
    D -->|Comparison flags| C
    D -->|Address| M[("External RAM")]
    M -->|Data| D
    C -->|Read enable| M
    style C fill:#10334A,stroke:#57BEEC,color:#F0F9FF,stroke-width:2px
    style D fill:#0B403B,stroke:#45D3AE,color:#EDFFFA,stroke-width:2px
    style M fill:#382F1C,stroke:#E9B960,color:#FFF6DB,stroke-width:2px
```

The [controller](Estrutural/ControlPath.vhd) sequences 15 states. The [datapath](Estrutural/DataPath.vhd) uses eight registers, a shared arithmetic unit and a separate address adder. Both search phases share the same memory port.

| States | Operation |
| --- | --- |
| `S0–S2` | Capture the base address, length and key on successive rising edges with `data_av = 1`. |
| `S3–S6` | Initialize the result to `0xFF` and double the probe index while the value is below the key and the index is in range. |
| `S7–S8` | Set the lower bound to half the probe index and clamp the upper bound to the last valid index. |
| `S9–S13` | Compute the midpoint, compare the key and narrow the interval. |
| `S14` | Assert `done` for one cycle and return to `S0`. |

The 9-bit input bus `data` carries one parameter at a time. The processor asserts `ce` for reads in `S5` and `S11`, places the base address plus the selected index on `address` and reads the value on `data_in`. It holds `wr` low. Sample `pos` when `done` is high. A hit returns a zero-based index and a miss returns `0xFF`.

## Run in ModelSim

Open the repository root in ModelSim and enter this command in the Transcript window.

```tcl
do executar.do
```

The [compile script](compilar.do) builds the VHDL-2008 models in separate libraries because both entities are named `ExponentialSearch`. The [run script](executar.do) starts the shared testbench and opens the [waveform layout](wave.do).

| Key | Expected `pos` | Case |
| ---: | ---: | --- |
| 3 | `0x05` | Match inside the array |
| 8 | `0xFF` | Missing value between 7 and 171 |
| 171 | `0x0A` | Match at the last index |

The testbench drives both processors with a 10 ns clock and identical inputs. Each processor has its own 32 × 12-bit RAM initialized from [the same image](Memoria/image.txt). The assertions compare control signals, positions and active reads, reject writes and out-of-range reads, and check the one-cycle completion pulse. Each search has a 100-cycle timeout.

The expected final message is `TODOS OS 3 TESTES PASSARAM NAS DUAS ARCHITECTURES`.

## Open in Logisim

1. Open [ExponentialSearch.circ](Logisim/ExponentialSearch.circ) in Logisim 2.7.1 and select `Main`.
2. Load [search.hex](Logisim/search.hex) into the RAM. It contains the low nine bits of each word from the VHDL memory image.
3. Pulse `rst` high and then release it. With `data_av` high, present the base address `0`, length `11` and one key from the table on three successive rising clock edges.
4. Lower `data_av`, advance the clock and read `pos` when `done` goes high.

## Data representation

The processor reads signed 9-bit values. For example, the last word of the test array is `0xAAB` in the 12-bit RAM. Its low nine bits are `0x0AB`, or **171**. The ALU uses the sign of a 9-bit subtraction for ordering, so comparisons can overflow if the difference falls outside −256 to 255. The 8-bit result reserves index 255 for a miss.

The [memory model](Memoria/Memory.vhd) and its [conversion package](Memoria/Util_pkg.vhd) come from the BubbleSort exercise used in the course.
