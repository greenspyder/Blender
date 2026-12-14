from twist_v3 import build,twist
from build_v3 import *
for label,d in [('OHv3',build((1,-0.55,0.05))),('tw-45',twist(build((1,-0.55,0.05)),-45,45)),
                ('OHv2',json.load(open('proj/dicts/depois_bracosOH.json')))]:
    posed,_=sim.posed(d,MW_O)
    cl=np.linalg.norm(posed[edges[:,0]]-posed[edges[:,1]],axis=1); ratio=cl/np.maximum(rl,1e-9)
    idx=np.argsort(-ratio)[:8]
    print(label)
    for i in idx:
        a,b=edges[i]
        print(f" ratio{ratio[i]:.2f} restlen{rl[i]*1000:.1f}mm dom {dom[a]}->{dom[b]} rest{np.round(sim.rest[a],3)}->{np.round(sim.rest[b],3)} posed{np.round(posed[a],3)}->{np.round(posed[b],3)}")
