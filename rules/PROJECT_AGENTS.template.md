# Project Context (<项目名>)

## Project Type
- `research` (lightweight, clean, no excessive checks or unit tests) | `oss` (follow repo CI & test conventions): `<research 或 oss>`

## Environment & Verification Commands
- Conda / Python env: `<e.g. ~/miniconda3/envs/urban/bin/python>`
- Minimal sanity check (1-batch / script run / pytest): `<command>`
- Full experiment / training entry: `<command>`
- Paper build (if any): `<e.g. cd paper && latexmk -pdf main.tex>`

## Protected Paths (Never Delete / Overwrite)
- Raw datasets: `<e.g. data/raw/>`
- Checkpoints & official logs: `<e.g. outputs/final/>`

## High-Risk Files (Use `codex-worker --review -p review-deep`)
- `<e.g. src/data/split.py, src/metrics/eval.py>`

## Sync Map (Keep Consistent When Changing A -> B)
- `<e.g. configs/, src/models/, src/datasets/, scripts/plot.py, paper/tables/main.tex>`
