import json, socket, subprocess, time, sys
mode=sys.argv[1]
cmd=(["xvfb-run","-a"] if mode=="xvfb" else [])+[
 "/home/hatch/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64",
 "--path","/home/hatch/workspace/claude-sandbox/pipeline-iteracao/godot-proj",
 "--rendering-method","gl_compatibility","res://render_server.tscn","--","--port","47101"]
if mode=="headless": cmd.insert(1,"--headless")
t0=time.time()
p=subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
sock=None
for _ in range(600):
    try: sock=socket.create_connection(("127.0.0.1",47101),timeout=1); break
    except OSError: time.sleep(0.1)
sock.settimeout(60); f=sock.makefile("rw",encoding="utf-8")
print(mode,"ready_s",round(time.time()-t0,2),f.readline().strip())
req={"op":"render","id":0,"prims":[{"pa":[0,0.2,0],"pb":[0,1.6,0],"r":0.18}],
 "camera":{"yaw":0,"elev":5},"resolution":256,
 "out":f"/home/hatch/workspace/claude-sandbox/pipeline-iteracao/godot-out/{mode}.png"}
t=time.time(); f.write(json.dumps(req)+"\n"); f.flush()
print(mode,"render_wall_s",round(time.time()-t,2),f.readline().strip())
f.write(json.dumps({"op":"quit"})+"\n"); f.flush(); print(mode,"exit",p.wait(timeout=30))
