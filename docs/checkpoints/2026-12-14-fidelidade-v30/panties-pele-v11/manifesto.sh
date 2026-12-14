#!/bin/bash
# Manifesto sha256 integral (exclui a si mesmo, cache .godot regeneravel e
# registro volatil do checkpoint: checkpoint.json/eventos.jsonl/DONE/.lock).
cd "$(dirname "$0")"
find . -type f ! -path "./proj/.godot/*" ! -name "MANIFESTO_SHA256.txt" ! -name "*.uid" \
  ! -path "./__pycache__/*" ! -path "./.ckpt/*" ! -name "checkpoint.json" \
  ! -name "eventos.jsonl" ! -name "DONE" ! -name ".lock" | sort | xargs sha256sum > MANIFESTO_SHA256.txt
wc -l MANIFESTO_SHA256.txt
