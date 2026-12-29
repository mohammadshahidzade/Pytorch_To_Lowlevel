#!/usr/bin/env bash
# Read-only inventory. Missing optional tools are expected on CPU hosts.
set -u
uname -sm
if test -r /etc/os-release; then grep '^PRETTY_NAME=' /etc/os-release; fi
df -h "$HOME"
if command -v free >/dev/null; then free -h; fi
for tool in git python3 g++ cmake ninja; do
  if command -v "$tool" >/dev/null; then
    "$tool" --version | head -n 1
  else
    echo "Missing: $tool"
  fi
done
for tool in ptoas bisheng msopprof npu-smi; do
  echo "$tool: $(command -v "$tool" || echo 'not on PATH')"
done
if [[ -n ${ASCEND_HOME_PATH:-} && -d "$ASCEND_HOME_PATH/tools/simulator" ]]; then
  ls -1 "$ASCEND_HOME_PATH/tools/simulator"
else
  echo 'No simulator directory detected under ASCEND_HOME_PATH.'
fi
