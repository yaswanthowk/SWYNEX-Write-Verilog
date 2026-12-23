# Validation report

**Expected** values are read from the CSV files. **Observed** values come from the Verilog module in simulation, or from the record check for invalid rows.

## Completed validation template

The test IDs come from the supplied template. They are separate from practice records T01–T03, which happen to use the same labels.

| Test | Case | Expected | Observed | Result | Evidence |
|---|---|---|---|---|---|
| T01 | Normal input | 16 of 16 practice rows match | 16 of 16 match | PASS | `practice-data-results.csv`, log `[PRACTICE]` |
| T02 | Missing or empty input | S01: `INVALID_MISSING:input_b`; S02: `INVALID_MISSING:reset` | Same as expected | PASS | `synthetic-results.csv`, log `[SYNTHETIC]` |
| T03 | Constraint violation | S03: `INVALID_VALUE:enable`; S04: `INVALID_VALUE:input_a` | Same as expected | PASS | `synthetic-results.csv`, log `[SYNTHETIC]` |

Machine-readable version: [`output/validation-results.csv`](../output/validation-results.csv)

## Waveform

![Simulation waveform of the 16 practice cases](../output/waveform.png)

`out` is 1 only during T08, when `reset = 0`, `enable = 1` and both data inputs are 1.

## Extra checks

**Unknown inputs.** An `x` driven into the module reaches the output unless another input forces 0. This confirms design decision D1.

| `reset` | `enable` | `input_a` | `input_b` | Expected `out` | Observed `out` | Result |
|---|---|---|---|---|---|---|
| 0 | 1 | 1 | x | x | x | PASS |
| x | 1 | 1 | 1 | x | x | PASS |
| 1 | x | x | x | 0 | 0 | PASS |

**Synthesis.** Yosys 0.33 maps the module to 3 logic cells, with no latch and no flip-flop. The generated `output/netlist.v` passes the same test and gives an identical log.

**Can the test fail?** Yes. Each version below has one signal removed from the `assign` line, and the run ends in `OVERALL FAIL`.

| Signal removed | First practice row that fails |
|---|---|
| `reset` | T16 |
| `enable` | T04 |
| `input_a` | T06 |
| `input_b` | T07 |

To repeat this, delete one signal from the `assign` line and run the simulation again.

## Full simulation log

```
SWYNEX Task 2 - Write Verilog - simulation log
[PRACTICE] expected_output from file vs output of the Verilog module
  T01  reset=0 enable=0 input_a=0 input_b=0  expected=0 observed=0  PASS
  T02  reset=0 enable=0 input_a=0 input_b=1  expected=0 observed=0  PASS
  T03  reset=0 enable=0 input_a=1 input_b=0  expected=0 observed=0  PASS
  T04  reset=0 enable=0 input_a=1 input_b=1  expected=0 observed=0  PASS
  T05  reset=0 enable=1 input_a=0 input_b=0  expected=0 observed=0  PASS
  T06  reset=0 enable=1 input_a=0 input_b=1  expected=0 observed=0  PASS
  T07  reset=0 enable=1 input_a=1 input_b=0  expected=0 observed=0  PASS
  T08  reset=0 enable=1 input_a=1 input_b=1  expected=1 observed=1  PASS
  T09  reset=1 enable=0 input_a=0 input_b=0  expected=0 observed=0  PASS
  T10  reset=1 enable=0 input_a=0 input_b=1  expected=0 observed=0  PASS
  T11  reset=1 enable=0 input_a=1 input_b=0  expected=0 observed=0  PASS
  T12  reset=1 enable=0 input_a=1 input_b=1  expected=0 observed=0  PASS
  T13  reset=1 enable=1 input_a=0 input_b=0  expected=0 observed=0  PASS
  T14  reset=1 enable=1 input_a=0 input_b=1  expected=0 observed=0  PASS
  T15  reset=1 enable=1 input_a=1 input_b=0  expected=0 observed=0  PASS
  T16  reset=1 enable=1 input_a=1 input_b=1  expected=0 observed=0  PASS
  16 of 16 rows match
[SYNTHETIC] invalid records must be rejected, not repaired
  S01  reset=0 enable=1 input_a=1 input_b=<empty>  expected=INVALID_MISSING:input_b observed=INVALID_MISSING:input_b  PASS
  S02  reset=<empty> enable=1 input_a=1 input_b=1  expected=INVALID_MISSING:reset observed=INVALID_MISSING:reset  PASS
  S03  reset=0 enable=2 input_a=1 input_b=1  expected=INVALID_VALUE:enable observed=INVALID_VALUE:enable  PASS
  S04  reset=0 enable=1 input_a=X input_b=1  expected=INVALID_VALUE:input_a observed=INVALID_VALUE:input_a  PASS
[UNKNOWN] x on a module input (extra check, synthetic)
  reset=0 enable=1 input_a=1 input_b=x  expected=x observed=x  PASS
  reset=x enable=1 input_a=1 input_b=1  expected=x observed=x  PASS
  reset=1 enable=x input_a=x input_b=x  expected=0 observed=0  PASS
[TEMPLATE] validation-template.csv, completed
  T01  Normal input            PASS
  T02  Missing or empty input  PASS
  T03  Constraint violation    PASS
OVERALL PASS
```
