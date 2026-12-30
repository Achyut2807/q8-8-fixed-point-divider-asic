# Unsigned Q8.8 power-of-two divider · RTL to GDSII

**PDEU workshop project.** This repository documents an ASIC implementation exercise undertaken at Pandit Deendayal Energy University. Individual contributions and ownership of the workshop materials remain unconfirmed. See [provenance](PROVENANCE.md).

The circuit divides by **1, 2, 4 or 8** with a registered logical right shift. A fresh Icarus regression checked all **262,144** legal input pairs and additional directed and random traffic. Historical implementation reports show positive ICC2 setup and hold slack at a 10 ns target. Independent PrimeTime closure remains unverified.

![Two register banks with a logical right shift between them](images/architecture.svg)

## Representation and datapath

Unsigned Q8.8 interprets a 16-bit word as its integer code divided by 256. The step is 0.00390625 and the representable range is 0 through 255.99609375.

| Z | Divisor | Raw output for X = 0x0181 | Decoded output |
|---|---:|---:|---:|
| 00 | 1 | 0x0181 | 1.50390625 |
| 01 | 2 | 0x00C0 | 0.75 |
| 10 | 4 | 0x0060 | 0.375 |
| 11 | 8 | 0x0030 | 0.1875 |

The [RTL](rtl/divide_q8_8_seq_rtl.v) captures X and Z together on every rising edge. The output register captures the previous pair's quotient on the next rising edge. In integer codes, **Y[n+1] = floor(X[n] / 2^Z[n])**. The logical shift fills with zeros and discards low bits. The truncation error is strictly less than one output step. Arbitrary divisors, signed inputs, rounding and saturation are outside the interface.

Two register stages give one period of capture-to-result latency (10 ns at the target) and an initiation interval of one clock. There is no reset, valid flag, enable or backpressure. A consumer must ignore the first output. The initial unknown in four-state simulation represents unspecified startup state, not a guaranteed physical power-up value.

## Reproduce the functional check

Use Bash and Icarus Verilog with VVP on PATH. Python 3 is optional for drawing the waveform. Run from the repository root.

```bash
./scripts/test.sh
./scripts/test.sh +TRACE
```

Each invocation prints its private temporary build directory. The second command records the first 59 ns in `startup.vcd`. To regenerate the figure outside the repository, substitute the printed path below.

```bash
python3 scripts/waveform.py /path/to/build/startup.vcd > /tmp/q88-waveform.svg
```

![VCD waveform showing six rising edges, pipeline fill and truncation](images/waveform.svg)

At E1 the DUT captures 0x0181 with Z = 1. At E2 the output becomes 0x00C0. At E3 the input is seven raw steps divided by eight, which produces zero at E4. E5 also produces zero.

### What the regression establishes

The [new testbench](tb/tb_divider.sv) drives inputs before each rising edge and checks the previous transaction 1 ns after the edge, after nonblocking updates. A one-entry scoreboard uses integer division by an explicit divisor instead of the RTL shift expression. Four-state comparisons catch unexpected unknowns. The final drain clock checks the last pending transaction.

| Input set | Checked transactions |
|---|---:|
| Startup and latency sequence | 6 |
| Replay of original directed stimulus | 28 |
| Zero, maximum, one LSB, fractional and high-bit cases across all selectors | 20 |
| Every X from 0 through 65,535 crossed with all four Z values | 262,144 |
| Seeded pseudorandom back-to-back inputs | 4,096 |
| **Total** | **266,294** |

Icarus Verilog 11.0 returned **zero mismatches**. The exhaustive count covers the complete binary input domain, not every possible sequence of transactions or gate-level timing. Reset testing is inapplicable. The [original workshop bench](tb/divide_q8_8_seq_tb.v) uses FSDB tasks and directed stimulus without an oracle. It is preserved for reference and excluded from the portable build.

## Historical ASIC flow

The [original SDC](constraints/divide_q8_8_seq.sdc) defines a 10 ns clock, 0.2 ns uncertainty, 0.1 ns transition and 2 ns I/O delays. Its input delay targets all inputs, including the clock collection. Review clock-port handling before reuse. The commented reset exception does not apply. The DUT's 10 ns timescale has no effect on its delay-free edge logic. The testbench generates the actual 10 ns stimulus clock.

1. Design Compiler mapped the RTL with `compile_ultra` and a NAND-cell restriction.
2. ICC2 imported the mapped design, initialized a 30% utilization floorplan, assigned pins and built the power network.
3. Placement, legalization, clock tree optimization and routing preceded final timing and layout export. A historical GDSII artifact exists privately.
4. PrimeTime attempted separate slow/late and fast/early analyses. An extraction input error and shared reports prevent independent confirmation. See [STA investigation](results/sta.md).

| Historical measurement | Value |
|---|---:|
| Target period / frequency | 10 ns / 100 MHz |
| Synthesis cell area | 318.696583 library area units |
| Synthesis setup / hold slack | +6.72 / +0.61 ns |
| ICC2 final netlist cell area | 433.57 library area units |
| ICC2 final setup / hold slack | +7.72 / +0.01 ns |
| Route-check violations / open nets | 0 / 0 |

These are saved tool results. The 10 ps hold margin is narrow. Antenna rules were undefined and tie-to-rail checks were skipped. Zero route-check violations do not establish full DRC, LVS, fabrication readiness or independent signoff. See the [evidence table](results/summary.csv).

## Optional commercial flow templates

The [scripts](scripts/) are sanitized reconstructions for review. Only the functional runner and waveform renderer have been executed against the design during staging. The Tcl files were structurally checked without commercial execution. Use authorized tools and inputs in a separate empty working directory per stage. Launch with an absolute script path via `dc_shell -f`, `icc2_shell -f` or `pt_shell -f`. The scripts refuse existing output directories.

| Script | Required environment variables |
|---|---|
| synthesis.tcl | `Q88_SLOW_DB`, `Q88_FAST_DB` |
| physical.tcl | `Q88_NETLIST`, `Q88_SDC`, `Q88_REF_NDM`, `Q88_PG_TCL`, `Q88_RC_LATE`, `Q88_RC_EARLY`, `Q88_LAYER_MAP` |
| sta.tcl | `Q88_FINAL_V`, `Q88_FINAL_SDC`, `Q88_CORNER` plus the corresponding DB and SPEF in the STA notes |

Supply absolute paths. The physical template expects a compatible reference library and authorized site-specific power-grid Tcl. Optional `Q88_EXPORT_TCL` provides authorized stream-out configuration. Review technology initialization, floorplan units, PG rules, clock setup, extraction, routing options and export mapping locally. No process-specific implementation package is included. These templates cannot reproduce the historical flow on their own.
