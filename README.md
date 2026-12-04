# COA Lab Experiments (1–8) — MATLAB, Simulink & Interactive Web Simulator

Implementations, automated assertions, and verified simulation results for Experiments 1–8 from `COA_Lab_Handout_Complete.pdf` (Course Code: `CSEL204`), built and tested on **MATLAB / Simulink R2026b**, plus a zero-dependency **Interactive Web Lab Simulator** in [`docs/`](docs/index.html) for GitHub Pages / offline browser use.

## Quick Start

### 1. Run Full MATLAB & Simulink Verification Suite
```powershell
matlab -batch "verify_all"
```
To run only the pure-MATLAB experiments (without Simulink):
```powershell
matlab -batch "verify_all(false)"
```

### 2. Interactive Web Simulator (No MATLAB Required)
Open [`docs/index.html`](docs/index.html) directly in any modern browser (or serve via GitHub Pages) to interactively simulate all 8 experiments:
- Toggle PIPO register bits, `!CLR`, and clock pulses
- Switch Common Bus selection lines (`S1`, `S0`) and edit registers `A–D`
- Read/write `4×4` RAM and inspect `4×4` ROM
- Compute Cache Memory bit-fields with visual address breakdown bars
- Test Basic I/O address decoding and control gating
- Scrub/animate Interrupt-Driven I/O polling waveforms on a live canvas
- Run all 8 `uint8` ALU operations and step through Booth's Multiplication trace

## Experiments Index

| Exp | Title | Files |
| :-: | :--- | :--- |
| 1 | 4-bit Parallel-In Parallel-Out (PIPO) Register | [`exp01_4bit_pipo_register/`](exp01_4bit_pipo_register/) (`exp1_pipo_register_sim.slx`, `build_and_run_exp1.m`, `exp1_pipo_register.m`) |
| 2 | 4-bit Common Bus System | [`exp02_common_bus_system/`](exp02_common_bus_system/) (`exp02_common_bus_system.slx`, `build_and_run_exp2.m`) |
| 3 | Main Memory (4×4 RAM and ROM) | [`exp03_main_memory_ram_rom/`](exp03_main_memory_ram_rom/) (`exp03_ram.slx`, `exp03_rom.slx`, `build_and_run_exp3.m`) |
| 4 | Cache Memory Mapping Techniques | [`exp04_cache_memory_mapping/`](exp04_cache_memory_mapping/) (`exp04_cache_mapping.m`) |
| 5 | Basic I/O Interface | [`exp05_basic_io_interface/`](exp05_basic_io_interface/) (`exp05_basic_io_interface.slx`, `build_and_run_exp5.m`) |
| 6 | Interrupt-Driven I/O using Software Polling | [`exp06_interrupt_driven_io/`](exp06_interrupt_driven_io/) (`exp06_interrupt_driven_io.slx`, `build_and_run_exp6.m`) |
| 7 | 8-Operation Arithmetic Logic Unit (ALU) | [`exp07_alu/`](exp07_alu/) (`exp07_alu.slx`, `build_and_run_exp7.m`) |
| 8 | Booth's Multiplication Algorithm | [`exp08_booths_multiplier/`](exp08_booths_multiplier/) (`exp08_booths_multiplier.m`) |

---

## Verified Results Summary

### Experiment 1: 4-bit PIPO Register
- **1011** (`CLR=1`) → `1 0 1 1`
- **0110** (`CLR=1`) → `0 1 1 0`
- **0000** (`CLR=1`) → `0 0 0 0`
- **1111** (`CLR=1`) → `1 1 1 1`
- **1011** (`CLR=0`) → `0 0 0 0` (Cleared)

### Experiment 2: Common Bus System
| S1 | S0 | Address | Selected Register | Common Bus Output |
| :-: | :-: | :-: | :-: | :-: |
| 0 | 0 | 0 | A | `[1 0 1 1]` |
| 0 | 1 | 1 | B | `[1 0 0 1]` |
| 1 | 0 | 2 | C | `[1 0 0 0]` |
| 1 | 1 | 3 | D | `[0 0 1 1]` |

### Experiment 3: Main Memory RAM & ROM
- **RAM (`exp03_ram.slx`):** Writing `[0 0 1 1]` with `WE=1` updates the decoded RAM cell (`0..3`); with `WE=0`, existing cell data is preserved.
- **ROM (`exp03_rom.slx`):**
  - `00` (Addr 0) → `[1 0 0 0]`
  - `01` (Addr 1) → `[1 0 0 1]`
  - `10` (Addr 2) → `[1 0 1 0]`
  - `11` (Addr 3) → `[1 0 1 1]`

### Experiment 4: Cache Memory Mapping (2 GB Main Memory, 8 MB Cache, 128 B Block)
- **Address Size:** `31 bits`, **Main Memory Blocks:** $2^{24}$ (`16,777,216`), **Cache Lines:** $2^{16}$ (`65,536`)
- **Direct Mapped:** `Tag = 8 bits | Line = 16 bits | Word = 7 bits`
- **Associative Mapped:** `Tag = 24 bits | Word = 7 bits`
- **4-Way Set-Associative (16,384 Sets, 4 Lines/Set):** `Tag = 10 bits | Set = 14 bits | Word = 7 bits`

### Experiment 5: Basic I/O Interface
| A1 | A0 | Data Input | Control | Output Display |
| :-: | :-: | :-: | :-: | :-: |
| 0 | 0 | `[1 1 0 0]` | 1 | `[1 1 0 0]` |
| 0 | 1 | `[0 0 1 1]` | 1 | `[0 0 1 1]` |
| 1 | 0 | `[1 0 1 0]` | 1 | `[1 0 1 0]` |
| 1 | 1 | `[0 1 0 1]` | 1 | `[0 1 0 1]` |
| 0 | 1 | `[1 1 1 0]` | 1 | `[1 1 1 0]` |
| 0 | 1 | `[1 1 1 0]` | 0 | `[0 0 0 0]` |

### Experiment 6: Interrupt-Driven I/O (Software Polling)
| Time (s) | `Common_IRQ` | `ISR_Active` | `D1_ID / ACK1` | `D2_ID / ACK2` | `D3_ID / ACK3` |
| :-: | :-: | :-: | :-: | :-: | :-: |
| 0.5 | 0 | 0 | 0 | 0 | 0 |
| 2.1 | 1 | 1 | 1 | 0 | 0 |
| 4.1 | 1 | 1 | 0 | 1 | 0 |
| 6.1 | 1 | 1 | 0 | 0 | 1 |
| 8.5 | 0 | 0 | 0 | 0 | 0 |

### Experiment 7: Arithmetic Logic Unit (`A = 4`, `B = 3`, `uint8`)
| S2 | S1 | S0 | Operation | Decimal | 8-bit Binary |
| :-: | :-: | :-: | :--- | :-: | :-: |
| 0 | 0 | 0 | AND | 0 | `00000000` |
| 0 | 0 | 1 | OR | 7 | `00000111` |
| 0 | 1 | 0 | XOR | 7 | `00000111` |
| 0 | 1 | 1 | NOT | 251 | `11111011` |
| 1 | 0 | 0 | Addition | 7 | `00000111` |
| 1 | 0 | 1 | Subtraction | 1 | `00000001` |
| 1 | 1 | 0 | Multiplication | 12 | `00001100` |
| 1 | 1 | 1 | Division | 1 | `00000001` |

### Experiment 8: Booth's Multiplication Algorithm (4-bit Signed)
- **Example 1 (`+6 × +5`):** `A Q = 0001 1110` = `+30`
- **Example 2 (`-6 × +5`):** `A Q = 1110 0010` = `-30`
