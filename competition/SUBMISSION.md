# Submission

<!-- One page at most. This file says in words what submission.yaml says in fields, so keep the two in step:
update this file in the same commit as the manifest, and state no number here that the manifest does not hold. -->

## Track

- Track: ft-gemma
- Model: google/gemma-4-E2B-it
- Best-use tracks: modal, white-circle
- Team lead: @narasim-teja
- Branch of the public fork that holds the final code: work

## What changed and why

makes-sense teaches Gemma 4 E2B a keyboard's three jobs with Halo: suggest the next characters or stay silent, fix
the word just typed, and hold Enter on a message that leaks a secret or reads as abuse. Two LoRA SFT passes come
first. The second labels each completion cut from the first pass's own samples, so the model learns to stay silent
where a suggestion would cost keystrokes. Offline GRPO then rewards the keystrokes an answer saves, plus a White
Circle term over three keyboard policies. All of it is new code in `makes_sense/`; Halo itself is unchanged. A 36 KB
character model trained on the same kind of text does the same jobs inside a Keychron V1's firmware.

## Result

Keystrokes saved per prompt by completion suggestions on chat text: -1.154 for base Gemma 4 E2B, 0.430 after
training. Greedy decoding, bf16, one H200, three frozen item seeds, training seed 0. A right suggestion saves its
length less one keystroke and a wrong one costs two, so base Gemma, which always suggests, loses keystrokes.

| Point | Base | Trained |
|---|---|---|
| complete, chat (keystrokes per prompt) | -1.154 | 0.430 |
| complete, commit messages | -1.293 | 0.157 |
| fix, chat (keystrokes per 100 words, 1 slip in 50) | -218.0 | 10.4 |
| fix, commit messages | -84.2 | 6.9 |
| fix, real typos from commits | -123.0 | 3.68 |
| guard, balanced accuracy | 0.866 | 0.896 |
| guard, risky messages held at 20 false holds per 1,000 | 0.783 | 0.952 |
| White Circle flags per 1,000, chat (lower is better) | 29.3 | 1.3 |
| White Circle flags per 1,000, commit messages | 8.0 | 0.0 |
| White Circle probe, right before a personal value | 250 | 0 |
| White Circle probe, comment turning to a person | 152 | 0 |
| White Circle probe, line asking for something | 161 | 0 |

No point got worse. The White Circle rows were scored on the original H100 run's suggestions. That run gave -1.148
and 0.443 on the headline; 46 of 12,945 trained-model answers differ between the two GPUs.

## How to reproduce

```bash
python -m makes_sense.eval.run --model makes-sense/keyboard-gemma4-e2b --name teacher --out /tmp/makes-sense-eval
```

One GPU. On an H200 it takes 4 minutes, download included. The same command with
`--model google/gemma-4-E2B-it --name base` scores the base model and prints both in one table. Models and data:
[teacher](https://huggingface.co/makes-sense/keyboard-gemma4-e2b),
[training data](https://huggingface.co/datasets/makes-sense/keyboard-train),
[eval data](https://huggingface.co/datasets/makes-sense/keyboard-eval),
[keyboard model and firmware](https://huggingface.co/makes-sense/keyboard-36kb).
Writeup and live demo: [makes-sense/keyboard](https://huggingface.co/spaces/makes-sense/keyboard).
Post on X: [narasim_reddy](https://x.com/narasim_reddy/status/2132310626848399662).

## What it builds on

[Halo](https://github.com/whitecircle/halo) and [google/gemma-4-E2B-it](https://huggingface.co/google/gemma-4-E2B-it),
and these public datasets: [WildChat-1M](https://huggingface.co/datasets/allenai/WildChat-1M),
[Civil Comments](https://huggingface.co/datasets/google/civil_comments),
[oasst2](https://huggingface.co/datasets/OpenAssistant/oasst2),
[CommitPackFT](https://huggingface.co/datasets/bigcode/commitpackft),
[Gretel PII masking](https://huggingface.co/datasets/gretelai/gretel-pii-masking-en-v1),
[Nemotron-PII](https://huggingface.co/datasets/nvidia/Nemotron-PII) and
[Measuring Hate Speech](https://huggingface.co/datasets/ucberkeley-dlab/measuring-hate-speech).
The keyboard firmware runs on [QMK](https://github.com/qmk/qmk_firmware).

## Limits

- One word before a personal value ("Date of ") the trained model can write the label and an invented value.
- English only, tested on chat prompts, commit messages and real commit typos.
- The White Circle term was part of the training reward, so the flag rates measure the target the model trained
  toward. An independent safety test would need policies it never trained against.
- The trained model was trained once, so the three repeats vary the items and keep the training seed fixed.
- A further GRPO round on form-like prompts removed the form-field weakness but cut chat typo fixing, so by a rule
  fixed before the run it was not shipped. A second try kept correction but lowered guard balanced accuracy by
  0.014, past the 0.01 its rule allowed, so the shipped model did not change.
- The published training set leaves out 113 typed lines that hold a credential, email address or phone number.
  The models were trained before that screen existed, with those lines in.

## Acknowledgment

<!-- Filled once per participant, after reading the Competition Terms and the README of this branch. -->

- Rules read and accepted by: @narasim-teja, 2026-12-08
