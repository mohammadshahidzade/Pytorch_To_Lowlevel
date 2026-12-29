[Home](../README.md) / Experiment log

# Reproduce an experiment

Copy this template for each comparison. Keep large generated files and profiles outside Git. Record failures and skipped tests as well as successful runs.

| Field | Baseline | Variant |
| --- | --- | --- |
| Question and single change | | |
| Host architecture, OS, target chip | | |
| CPU, simulator or device | | |
| Git revisions and package versions | | |
| Command and compiler flags | | |
| Shapes, dtype, seed and tile sizes | | |
| Reference and error tolerance | | |
| Tests run, passed, skipped | | |
| Metric, units and repetitions | | |
| Log and output locations | | |
| Conclusion and limitations | | |

Run in each active environment with a distinct output filename.

```bash
for repo in pto-isa pypto PTOAS llvm-project; do
  if test -d "$LAB/$repo/.git"; then
    echo "$repo $(git -C "$LAB/$repo" rev-parse HEAD)"
  fi
done
python -m pip list --format=freeze
```

A useful first comparison is the same kernel with two tile sizes. Verify both results before comparing times. Keep the total problem size fixed.
