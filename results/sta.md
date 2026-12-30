# Static timing evidence

## What survived

The historical P1 and P2 PrimeTime scripts both read a routed Verilog file with a final SDC. They both redirect max and min timing to the same two files, `PT/reports/timing_setup.rpt` and `timing_hold.rpt`. The command history shows P1 followed by P2. It ends during the second timing command in P2. Overwrite is possible, but the final provenance of either surviving report cannot be assigned reliably.

Both reports have the same timestamp and a negative-slack filter. Both say there were no paths below zero. Neither establishes actual worst slack, coverage or successful parasitic annotation. No independent pair of P1/P2 analyses can be recovered from those two files.

## Extraction mismatch

For top `divide_q8_8_seq`, the original read pattern was `<top>_func::nom.spef.pN_125.spef`. The actual exports use `<top>.spef.pN_125.spef` and `<top>_final.spef.pN_125.spef`. The final scenario manifest identifies P1 as late and P2 as early in func::nom. The scenario name is not part of the exported basename.

The parasitics command log records **PARA-001** for the missing P1 path. The requested P2 path also does not exist in the retained exports. No equivalent confirmed P2 diagnostic was found. The routed and final Verilog exports differ textually. Their functional equivalence was not established. Mixing stages without checking the names and design revision is unsafe for annotation.

## Private rerun procedure

Use [sta.tcl](../scripts/sta.tcl) in independent fresh sessions. Use the final Verilog and SDC from one consistent export via `Q88_FINAL_V` and `Q88_FINAL_SDC`.

| Q88_CORNER | Library variable | Explicit SPEF variable | Historical final suffix | New output directory |
|---|---|---|---|---|
| P1 | Q88_SLOW_DB | Q88_P1_SPEF | _final.spef.p1_125.spef | sta_P1 |
| P2 | Q88_FAST_DB | Q88_P2_SPEF | _final.spef.p2_125.spef | sta_P2 |

Review linkage, active library and operating conditions, constrained endpoints, clocks and propagation, annotation coverage, analysis coverage and all tool errors before accepting timing. Record the exact file identities and retain separate setup and hold reports for both analyses. The template checks input existence and refuses reused output directories. It cannot certify annotation correctness. Independent multi-corner closure remains unverified.
