# Design notes

## Ports

| Port | Direction | Width | Meaning |
|---|---|---|---|
| `reset` | Input | 1 bit | Active-high; forces `out` to 0; highest priority |
| `enable` | Input | 1 bit | Active-high; 0 forces `out` to 0 |
| `input_a` | Input | 1 bit | Data input A |
| `input_b` | Input | 1 bit | Data input B |
| `out` | Output | 1 bit | Compared with `expected_output` in the practice data |

There are no parameters, and signals have no units. `case_id` is a test label, not a port.

## Assumptions

| ID | Assumption | Basis |
|---|---|---|
| A1 | The design is combinational. | The supplied data has no clock or previous-state field. |
| A2 | `enable = 0` forces the output to 0; it does not hold the last value. | Carried over from Task 1. |
| A3 | Each practice row is a separate, settled case. | The files give the row order no meaning. |
| A4 | Valid inputs are 0 and 1 only. | These are the only values in the supplied data. |
| A5 | An empty value is an error, not a 0. | The learning guide says not to silently replace missing values. |

## Decisions

| ID | Decision | Reason |
|---|---|---|
| D1 | Use one `assign` statement instead of an `always` block. | It cannot create a latch. An unknown input also shows up as an unknown output instead of being hidden by an `if`. |
| D2 | Name the output `out`. | `output` is a reserved word in Verilog. It also matches Task 1. |
| D3 | Reject missing and invalid records in the test, not in the module. | Hardware sees voltage levels, not empty CSV cells. |
| D4 | Do not add a clock or register. | Nothing in the supplied data could validate one. |
| D5 | Use `` `default_nettype none ``. | A mistyped signal name becomes an error instead of a silent new wire. |
| D6 | Write the design in Verilog-2001 and the test in Verilog-2005. | Most simulators and synthesis tools support both. |

## Limitations

- **L1. No timing.** Delay, clock frequency and glitches are not analyzed. The 10 ns per test case is only a simulation step.
- **L2. No hardware.** Synthesis was run to generic logic cells, not to an FPGA or a cell library.
- **L3. Same data for rules and checks.** The Task 1 rules came from these 16 rows. A match shows agreement with the data, not independent proof of intent.
- **L4. "Disable forces 0" is still an assumption.** The practice data would also fit "disable holds the last value" if the rows were a time sequence.
- **L5. One simulator.** The files were run with Icarus Verilog 12.0 only.
