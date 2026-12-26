# AMBA APB register peripheral | RTL and verification

[![Verification](https://github.com/hrushikeshgalagali/apb-design-verification/actions/workflows/ci.yml/badge.svg)](https://github.com/hrushikeshgalagali/apb-design-verification/actions/workflows/ci.yml)

An independent AI-assisted educational RTL design for learning APB register accesses, protocol timing, byte strobes, wait states and self-checking verification. Not a claim of full AMBA compliance.

## Architecture
```mermaid
flowchart LR
 A[APB requester/testbench] --> B[Setup-phase capture]
 B --> C[Wait-state control]
 C --> D[Address decode]
 D --> E[4 x 32-bit register bank]
 D --> F[Read-only ID and error response]
 E --> A
 F --> A
```

| Address | Access | Reset |
|---|---|---|
| 0x00, 0x04, 0x08, 0x0C | Read/write, byte strobes | 0 |
| 0x10 | Read-only identification register | 0x41504234 |
| Others | Error, no write | N/A |

APB setup captures address, write data, direction and strobes. Access holds PREADY low for a configurable number of cycles, then completes once; unsupported or unaligned addresses and writes to the ID register assert PSLVERR only at completion.

## Reproduce
Install Icarus Verilog and Yosys. Run:
```sh
make sim
make synth
```
CI runs deterministic tests at wait counts 0, 2 and 4 with three seeds per configuration and uploads the final VCD waveform. View it with GTKWave. See [verification plan](docs/VERIFICATION.md) and [interview guide](docs/INTERVIEW.md).

## Executed results
All nine configurations passed (2,889 transactions). Yosys generic synthesis produced 522 cells and reported zero structural problems. See [actual test evidence](docs/RESULTS.md) and [CI waveform artifact](https://github.com/hrushikeshgalagali/apb-design-verification/actions/runs/51909245413).

## Scope
Single 32-bit, 8-bit-address peripheral; no bus bridge, PPROT, APB5 optional signals, multi-slave routing or physical validation. Immediate testbench assertions are not formal proof. A reusable [UVM environment](docs/UVM.md) and bounded formal harness have been added. Run `make formal` with Yosys; use `make uvm UVM_HOME=/path/to/uvm-core` with a compatible Verilator. [Bounded Yosys SAT verification](https://github.com/hrushikeshgalagali/apb-design-verification/actions/runs/51909753338) passed the 18-step protocol/scoreboard safety properties under documented legal-requester/reset assumptions. UVM simulator execution is a separate job; consult its actual result. Functional covergroups and target FPGA implementation remain future milestones.

Protocol reference: [Arm AMBA APB Protocol Specification, IHI 0024E](https://documentation-service.arm.com/static/63fe2c1356ea36189d4e79f3). Original RTL and tests are educational and not supplied by Arm.
