# SWYNEX-Write-Verilog

Task 2 of the SWYNEX Technologies VLSI Design Internship: a small synthesizable Verilog module for a **simulated** digital controller, with a self-checking simulation and a synthesis check.

It implements the logic specified in Task 1: [SWYNEX-Specify-logic](https://github.com/yaswanthowk/SWYNEX-Specify-logic).

All data here is fictional or synthetic. This is a practice case, not a client project.

## The module

Source: [`rtl/digital_controller.v`](rtl/digital_controller.v)

```verilog
assign out = ~reset & enable & input_a & input_b;
```

| Mode | `reset` | `enable` | `out` |
|---|---|---|---|
| RESET | 1 | either | 0 |
| DISABLED | 0 | 0 | 0 |
| ACTIVE | 0 | 1 | `input_a AND input_b` |

All ports are 1 bit wide. The module is combinational, because the supplied data defines no clock.

## Result

![Simulation waveform of the 16 practice cases; out is 1 only in case T08](output/waveform.png)

| Check | Expected | Observed | Result |
|---|---|---|---|
| T01 Normal input | 16 of 16 practice rows match | 16 of 16 match | PASS |
| T02 Missing or empty input | S01 and S02 rejected, field named | Rejected, field named | PASS |
| T03 Constraint violation | S03 and S04 rejected, field named | Rejected, field named | PASS |
| Synthesis (Yosys) | No latch or flip-flop, no errors | 3 logic cells, no storage | PASS |

Evidence: [validation report](docs/validation-report.md), [completed template](output/validation-results.csv), [simulation log](output/simulation-log.txt), [synthesis report](output/synthesis-report.txt).

## Reproduce the check

| Tool | Version used | Needed for |
|---|---|---|
| Icarus Verilog | 12.0 | Simulation (required) |
| Yosys | 0.33 | Synthesis check (optional) |
| Python with matplotlib | 3.13 with 3.11.2 | Waveform image (optional) |

Run these from the repository folder:

```
iverilog -g2005 -o sim.vvp rtl/digital_controller.v tb/tb_digital_controller.v
vvp sim.vvp
```

The run prints all test rows and ends with:

```
  16 of 16 rows match
  ...
[TEMPLATE] validation-template.csv, completed
  T01  Normal input            PASS
  T02  Missing or empty input  PASS
  T03  Constraint violation    PASS
OVERALL PASS
```

Optional steps:

```
yosys -q scripts/synth.ys
python scripts/plot_waveform.py
```

You can also open `output/waveform.vcd` in GTKWave.

## Original-to-output workflow

| Step | Input | Action | Output |
|---|---|---|---|
| 1 | Task 1 truth table | Write the module | `rtl/digital_controller.v` |
| 2 | `practice-data.csv` | Simulate and compare each row | `output/practice-data-results.csv` |
| 3 | `synthetic-cases.csv` | Check that invalid records are rejected | `output/synthetic-results.csv` |
| 4 | `validation-template.csv` | Record the results | `output/validation-results.csv` |
| 5 | The module | Synthesize | `output/synthesis-report.txt`, `output/netlist.v` |

**Changes to the supplied data:** none. The files in `input/original/` are exact copies. Results go to new files.

## Repository contents

```
SWYNEX-Write-Verilog/
├── README.md
├── rtl/digital_controller.v          the design
├── tb/tb_digital_controller.v        self-checking test (simulation only)
├── docs/
│   ├── design-notes.md               assumptions, decisions, limitations
│   └── validation-report.md          expected, observed, evidence
├── input/
│   ├── original/                     supplied CSV files, unchanged
│   ├── from-task1/truth-table.csv    output of Task 1
│   └── synthetic/                    four invalid records made for this task
├── output/                           logs, results, waveform, netlist
└── scripts/                          synthesis and waveform scripts
```

## Limitations

- No timing is covered: no clock, delay or target device is defined in the supplied files.
- The module has not been run on an FPGA or any hardware.
- The Task 1 rules came from the same 16 rows used here, so a match is not independent proof of intent.

More detail: [design notes](docs/design-notes.md).
