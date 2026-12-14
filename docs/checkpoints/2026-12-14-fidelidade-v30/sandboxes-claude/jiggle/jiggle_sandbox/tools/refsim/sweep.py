import refsim as R, json
out={}
for z in (0.10,0.18,0.30):
    p=dict(R.DEFAULT); p["damping_ratio"]=z
    r=R.run_test("impulse",p,full_metrics=False)
    out[f"zeta={z}"]=R.analyse_impulse(r["rec"],4,1.0)
for hz,ss in ((30,8),(60,4),(144,2)):
    R.PHYS_HZ, R.SUBSTEPS = hz, ss
    r=R.run_test("impulse",dict(R.DEFAULT),full_metrics=False)
    out[f"phys={hz}Hz x{ss}"]=R.analyse_impulse(r["rec"],4,1.0)
R.PHYS_HZ,R.SUBSTEPS=60,1
r=R.run_test("impulse",dict(R.DEFAULT),full_metrics=False)
out["phys=60Hz x1 (sem substeps)"]=R.analyse_impulse(r["rec"],4,1.0)
for k,v in out.items(): print(k,{a:round(float(b),3) for a,b in v.items()})
json.dump(out,open("sweep.json","w"),indent=1,default=float)
