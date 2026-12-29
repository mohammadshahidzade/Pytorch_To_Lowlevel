[Home](../README.md) / Server setup → [Compiler lab](compiler.md)

# Linux server setup

Use Bash on a Linux compute node. On a cluster, request a compute allocation before building. The commands assume a fresh working directory and Python 3.10 or newer. Keep dependencies outside this checkout.

## 1. Inspect the host

```bash
git clone https://github.com/mohammadshahidzade/Pytorch_To_Lowlevel.git
cd Pytorch_To_Lowlevel
bash scripts/check-server.sh
```

If you already cloned this repository, run only the last command from its root. The script prints versions, memory, disk space and optional Ascend tools. Missing Ascend tools are fine for the CPU lab. A missing executable can also mean the relevant environment module is unloaded.

## 2. Prepare dependencies

Use a C++20 compiler (GCC 12+ recommended), CMake 3.20+ and Ninja. On a managed server, check `module avail` and load the site's matching modules. On Ubuntu with administrator access, install missing packages with the following commands.

```bash
sudo apt update
sudo apt install git build-essential cmake ninja-build python3-dev python3-venv libgtest-dev
```

Recheck versions. Older distributions may supply an older compiler or Python. Select the newer versions before creating the environment.

Run this block from the repository root. Repeat the exports and activation when reconnecting. The venv only needs creating once.

```bash
export GUIDE="$PWD"
export LAB="$HOME/ascend-lab"
export CMAKE_BUILD_PARALLEL_LEVEL=2
mkdir -p "$LAB/results"
python3 -m venv "$LAB/venv"
source "$LAB/venv/bin/activate"
python -m pip install --upgrade pip
python -m pip install numpy
```

## 3. Run PTO on the CPU

```bash
cd "$LAB"
git clone https://github.com/hw-native-sys/pto-isa.git
cd pto-isa
git rev-parse HEAD
python tests/run_cpu.py --demo gemm --verbose
```

Look for a successful exit and no failed comparisons. For more coverage, run the following separately.

```bash
python tests/run_cpu.py --demo flash_attn --verbose
python tests/run_cpu.py --clean --verbose
```

The clean option rebuilds test artifacts. If configuration fails, inspect the first CMake error, verify C++20 support and check whether the compute node can fetch dependencies. CPU timing describes the host implementation only.

Continue to the [compiler lab](compiler.md) or skip directly to the [simulation lab](simulation.md) for an existing PTO kernel.

[Upstream PTO quick start](https://github.com/hw-native-sys/pto-isa#readme)
