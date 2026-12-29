[Home](../README.md) / [Server setup](server.md) → Compiler lab → [Simulation](simulation.md)

# Inspect the compiler stages

Start with the exports and activated virtual environment from [server setup](server.md#2-prepare-dependencies). These exercises use separate inputs so a failure can be isolated to one tool.

## 1. Build PyPTO

```bash
cd "$LAB"
git clone https://github.com/hw-native-sys/pypto.git
cd pypto
python -m pip install torch --index-url https://download.pytorch.org/whl/cpu
python "$GUIDE/examples/tiled_mm.py"
python -m pip install -e '.[dev]'
python -c 'import pypto; print(pypto.__file__)'
python -m pytest tests/ut/core/test_error.py -v
```

Expect a PASS line from the numerical reference, a PyPTO location and a passing test. This checks the Python installation independently of device execution. For broader coverage run `python -m pytest tests/ut -n 2 -v`. Check individual failures for backend dependencies.

## 2. Build PTOAS

Choose **one** installation route. Use a separate environment to isolate the LLVM Python bindings.

```bash
cd "$LAB"
git clone https://github.com/hw-native-sys/PTOAS.git
cd PTOAS
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -U pip
export PYTHON_BIN="$(command -v python3)"
```

### A. Try the upstream nightly wheel first

```bash
python tools/install_nightly_wheel.py --dry-run
python tools/install_nightly_wheel.py
```

Check the proposed platform and Python version before installing. Nightlies change over time. Save the selected wheel name and version. If unavailable, use route B.

### B. Build from source to modify passes

Check the [PTOAS build instructions](https://github.com/hw-native-sys/PTOAS#readme) for the branch required by your checkout. The following recipe targets the LLVM 19 VPTO branch. Building LLVM can consume substantial memory and disk. Reduce parallel jobs if needed.

```bash
python -m pip install 'scikit-build-core>=0.12.2,<2' 'pybind11<3' numpy
cd "$LAB"
git clone --single-branch -b feature-vpto https://github.com/vpto-dev/llvm-project.git
export LLVM_BUILD_DIR="$LAB/llvm-build"
cmake -G Ninja -S llvm-project/llvm -B "$LLVM_BUILD_DIR" \
  -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON \
  -DLLVM_ENABLE_PROJECTS='mlir;clang' -DLLVM_TARGETS_TO_BUILD=host \
  -DLLVM_ENABLE_ASSERTIONS=ON -DMLIR_ENABLE_BINDINGS_PYTHON=ON \
  -DPython3_EXECUTABLE="$PYTHON_BIN" -DPython_EXECUTABLE="$PYTHON_BIN" \
  -Dpybind11_DIR="$(python -m pybind11 --cmakedir)"
ninja -C "$LLVM_BUILD_DIR" -j 2
cd "$LAB/PTOAS"
PTO_BUILD_DIR="$PWD/build" ./quick_install.sh
```

Keep the LLVM build directory in place for the editable install. Use `ninja -C build -j 2 check-pto` to run the compiler tests.

## 3. Inspect the output

```bash
cd "$LAB/PTOAS"
source .venv/bin/activate
ptoas --version
input=test/lit/pto/empty_func.pto
out="$LAB/results"
cat "$input"
ptoas "$input" -o "$out/empty.cpp"
test -s "$out/empty.cpp" && head -n 40 "$out/empty.cpp"
ptoas "$input" --enable-insert-sync -o "$out/sync.cpp"
diff -u "$out/empty.cpp" "$out/sync.cpp"
```

An empty function verifies parsing and emission. Identical output is expected if there are no dependencies to synchronize. A diff exit code of 1 means the files differ. For a follow-up, locate a computational example with `git grep -l 'pto.tadd' -- '*.pto'` and inspect its RUN line for required flags. Some tests deliberately contain invalid IR.

These files contain kernel code only. The [next lab](simulation.md) uses a complete test harness with inputs and a launcher.

[PyPTO installation](https://github.com/hw-native-sys/pypto#readme) · [PTOAS releases](https://github.com/hw-native-sys/PTOAS/releases)
