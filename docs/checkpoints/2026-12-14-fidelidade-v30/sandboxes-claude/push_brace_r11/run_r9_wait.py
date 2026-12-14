#!/usr/bin/env python3
import os, subprocess, sys, time

GODOT = os.path.expanduser(
    "~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64"
)
PROJ = os.path.expanduser("~/workspace/claude-sandbox/push_brace_r9")
MAX_WAIT = 1200  # 20 min
POLL = 15

def other_godots():
    out = []
    for pid in os.listdir("/proc"):
        if not pid.isdigit() or int(pid) == os.getpid():
            continue
        try:
            with open(f"/proc/{pid}/cmdline", "rb") as f:
                parts = [p.decode(errors="replace") for p in f.read().split(b"\0") if p]
        except Exception:
            continue
        if parts and parts[0].endswith("Godot_v4.7.2-stable_linux.x86_64"):
            out.append((pid, " ".join(parts)))
    return out

start = time.time()
while True:
    others = other_godots()
    elapsed = time.time() - start
    print(f"[{time.strftime('%H:%M:%S')}] espera {elapsed:.0f}s, outros Godot: {len(others)}", flush=True)
    for pid, cmd in others:
        print(f"  pid {pid}: {cmd[:160]}", flush=True)
    if not others:
        print("Janela exclusiva: lançando bench.", flush=True)
        break
    if elapsed >= MAX_WAIT:
        print("Teto de espera atingido: lançando mesmo com contenção (declarar).", flush=True)
        break
    time.sleep(POLL)

cmd = [GODOT, "--headless", "--fixed-fps", "240", "--path", ".",
       "res://bench/r9.tscn", "--", "--load_k=3118"]
print("CMD:", " ".join(cmd), flush=True)
with open(os.path.join(PROJ, "r9_240_run.log"), "w") as log:
    r = subprocess.run(cmd, cwd=PROJ, stdout=log, stderr=subprocess.STDOUT, timeout=3600)
print(f"bench exit={r.returncode}", flush=True)
sys.exit(r.returncode)
