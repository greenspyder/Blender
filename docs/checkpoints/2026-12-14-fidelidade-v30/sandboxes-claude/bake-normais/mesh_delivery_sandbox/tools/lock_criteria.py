#!/usr/bin/env python3
"""Trava os critérios: grava sha256 de criteria/*.{json,md} em results/criteria_lock.json.
Recusa sobrescrever um lock existente (o lock é feito uma vez, antes de rodar)."""
import hashlib, json, os, sys, datetime

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def digest():
    out = {}
    for name in ("criteria.json", "CRITERIA.md"):
        with open(os.path.join(ROOT, "criteria", name), "rb") as f:
            out[name] = hashlib.sha256(f.read()).hexdigest()
    return out

def main():
    os.makedirs(os.path.join(ROOT, "results"), exist_ok=True)
    lock = os.path.join(ROOT, "results", "criteria_lock.json")
    if os.path.exists(lock) and "--force" not in sys.argv:
        print("lock já existe; não sobrescrevo:", lock)
        return
    data = {"locked_at_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(), "sha256": digest()}
    with open(lock, "w") as f:
        json.dump(data, f, indent=2)
    print("critérios travados:", data)

if __name__ == "__main__":
    main()
