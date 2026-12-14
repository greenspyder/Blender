import json, subprocess, sys, time, os
ROOT="/home/hatch/workspace/claude-sandbox/pipeline-iteracao"
os.makedirs(f"{ROOT}/godot-out", exist_ok=True)
t0=time.time()
p=subprocess.Popen([f"{ROOT}/venv-local/bin/python", f"{ROOT}/godot_bridge_fix.py",
 "--project", f"{ROOT}/godot-out", "--godot", "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64",
 "--godot-project", f"{ROOT}/godot-proj", "--port", "47099"],
 stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
ready=p.stdout.readline(); t_ready=time.time()-t0
print("ready", round(t_ready,2), ready.strip())
for i,(yaw,out) in enumerate([(0,"frente"),(35,"tres_quartos"),(90,"lado")]):
    t=time.time()
    req={"op":"render","id":i,"scene":{"pose":{},"defects":[]},"camera":{"yaw":yaw,"elev":5},
         "resolution":256,"out":f"{ROOT}/godot-out/{out}.png"}
    p.stdin.write(json.dumps(req)+"\n"); p.stdin.flush()
    print(out, round(time.time()-t,2), p.stdout.readline().strip())
p.stdin.write(json.dumps({"op":"quit"})+"\n"); p.stdin.flush()
print("exit", p.wait(timeout=30))
