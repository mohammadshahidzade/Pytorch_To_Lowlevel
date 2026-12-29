# PyTorch to Low Level

A hands-on guide to Ascend kernel compilation. Start with a PyTorch reference, run a tile operation on the CPU, then follow the generated code down to an Ascend device kernel.

**[Server setup](docs/server.md) · [Compiler lab](docs/compiler.md) · [Simulation and profiling](docs/simulation.md) · [Experiment log](docs/experiment.md)**

![PyPTO emits PTO IR. PTOAS lowers it to C++, BiSheng compiles it, and a host application runs the kernel on a simulator or device.](assets/path.svg)

The diagram follows one kernel through the PTO C++ path. It omits PyPTO orchestration and shows a typical host build. Some toolchains package the device code differently. **An ordinary torch.nn.Module does not automatically enter this pipeline.** The lab uses PyTorch as a numerical reference and PyPTO as a separate programming interface.

## Choose a starting point

| Goal | Start here | Evidence of success |
| --- | --- | --- |
| Check a shared Linux server | [Inventory](docs/server.md#1-inspect-the-host) | Compiler versions and available tools |
| Try PTO without CANN | [CPU demo](docs/server.md#3-run-pto-on-the-cpu) | GEMM demo passes its checks |
| Explore the Python frontend | [PyPTO](docs/compiler.md#1-build-pypto) | Import and unit test pass |
| Inspect generated C++ | [PTOAS](docs/compiler.md#2-build-ptoas) | A nonempty C++ file |
| Test simulated hardware | [CANN](docs/simulation.md) | A single TADD test passes |

## What is a tile?

A tile is a rectangular block of tensor elements. Each square below represents one block. To compute the gold output block, multiply the first highlighted block of A by the first highlighted block of B, then repeat for each position along the shared dimension and add the products.

![Four blocks in a row of A pair with four blocks in a column of B to form one output block in C.](assets/tiles.svg)

Try the [PyTorch reference](examples/tiled_mm.py) after installing CPU PyTorch in the [compiler lab](docs/compiler.md). It computes all 16 output blocks, checks them against `A @ B`, and prints the maximum absolute error. It runs independently of the PTO tests.

## Where LLVM fits

- **PyPTO** parses a Python DSL and transforms its own intermediate representation (IR).
- **PTOAS** uses MLIR, part of LLVM, to transform PTO operations. The path shown above emits C++ through EmitC. PTO-ISA provides C++ headers. There is no required rewrite into high-level `AscendC::` calls.
- **BiSheng** uses an LLVM-based backend for Ascend code generation. The upstream host LLVM build in the compiler lab does not include that device backend. A readable LLVM IR dump is not guaranteed.
- **CANN** provides the Ascend toolchain and runtime. CPU functional tests, simulator traces and device measurements answer different questions.

## Scope and verification

This repository contains instructions, a server inventory script and a numerical example. The stages are independent smoke tests. Passing them does not establish end-to-end PyTorch conversion or hardware performance. Record the versions and results of each run in the [experiment log](docs/experiment.md). The Linux and Ascend procedures have not yet been validated on the target server.

### Primary references

[PyPTO](https://www.pypto.ai/pypto/) · [PTOAS](https://github.com/hw-native-sys/PTOAS) · [PTO-ISA](https://github.com/hw-native-sys/pto-isa) · [BiSheng](https://www.hiascend.com/en-sg/document/detail/en/CANNCommunityEdition/920/programug/Ascendcopdevg/asc-devkit/docs/en/guide/programming_guide/compilation_and_execution/operator_compilation/bisheng_compiler.md) · [Ascend LLVM backend talk](https://www.youtube.com/watch?v=E0ZsSSy01Q0)
