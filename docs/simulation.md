[Home](../README.md) / [Server setup](server.md) → Simulation and profiling

# Simulate a 64 × 64 tile addition

Use the PTO-ISA checkout and main Python environment from [server setup](server.md). This exercise uses an existing C++ kernel. PyPTO and a local LLVM build are optional here.

## 1. Select a CANN installation

On the compute node, check `module avail` for CANN or Ascend. Prefer a site installation when available. Otherwise use the [Ascend download portal](https://www.hiascend.com/) and select a Linux CANN Toolkit matching the host CPU, OS and PTO-ISA revision. Check that the release supplies A3 simulator libraries and the matching profiler. Install any separately packaged simulator or profiling components listed for that release.

For a downloaded .run toolkit installer, verify the vendor checksum and inspect its options first. Replace the path with the actual installer. Use the second command only if the release supports this user installation option.

```bash
installer="$HOME/downloads/REPLACE_WITH_TOOLKIT_FILENAME.run"
bash "$installer" --help
bash "$installer" --install --install-path="$HOME/Ascend"
```

Use the environment script printed by the installer. For example, a system installation may use `source /usr/local/Ascend/cann/set_env.sh`. Skip manual sourcing if the site's module already configured CANN.

## 2. Verify the tools

```bash
source "$LAB/venv/bin/activate"
bash "$GUIDE/scripts/check-server.sh"
bisheng --version
ls "${ASCEND_HOME_PATH:?Load CANN first}/tools/simulator"
msopprof simulator --help
```

If BiSheng is absent, check the toolkit environment. If the target library is missing, check the installed simulator package and release. A missing profiler blocks detailed profiling even if the test harness works.

## 3. Run one test before a suite

```bash
cd "$LAB/pto-isa"
set -o pipefail
python tests/script/run_st.py -r sim -v a3 -t tadd \
  -g TADDTest.case_float_64x64_64x64 2>&1 | tee "$LAB/results/tadd.log"
```

Check for one executed and passing case. Zero matched tests do not establish correctness. If the filter has changed, search `git grep TADDTest` and use the case name from the checkout. For broader testing use `./build.sh --run_all --a3 --sim`.

## 4. Capture a profile

Use an executable built for the simulator with its required data files. Set SOC_VERSION to an exact supported chip identifier and APP to the absolute launcher path. The A3 family label alone is insufficient.

```bash
msopprof simulator --soc-version="${SOC_VERSION:?Set the chip model}" \
  --output="$LAB/results/profile" "${APP:?Set the simulator executable}"
```

Append any input arguments required by the launcher. Look for a new profile directory and check available pipeline or instruction reports. Metrics depend on the target. Compare two runs with the same dimensions, dtype and simulator version. Keep simulated cycle estimates separate from measured device time.

[Upstream simulation tests](https://github.com/hw-native-sys/pto-isa#readme) · [Huawei simulator profiler guide](https://www.hiascend.com/en-sg/document/detail/en/mindstudio/2620/optools/Operatordevelopmenttools/docs/en/user_guide/msopprof_simulator_user_guide.md)
