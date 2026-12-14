#!/bin/bash
# Score base Gemma 4 E2B and the teacher on the frozen benchmark, from a clean checkout, in the public Halo image.
set -euo pipefail
OUT=/outputs/eval-537e234c
mkdir -p "$OUT" /tmp/checkout
tar xzf /outputs/checkout.tar.gz -C /tmp/checkout
cd /tmp/checkout
nvidia-smi -L
python -c "import halo, torch, transformers; print('halo', halo.__version__ if hasattr(halo, '__version__') else '?', 'torch', torch.__version__, 'transformers', transformers.__version__)"
for spec in "google/gemma-4-E2B-it base" "narasim-reddy/makes-sense-teacher-gemma4-e2b teacher"; do
  set -- $spec
  start=$(date +%s)
  python -m makes_sense.eval.run --model "$1" --name "$2" --out "$OUT/preds" 2>&1 | tee "$OUT/$2.log"
  echo "$2 took $(( $(date +%s) - start )) s" | tee -a "$OUT/timing.txt"
done
