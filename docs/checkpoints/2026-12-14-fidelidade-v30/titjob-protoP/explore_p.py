"""Explora maos dele P vs malha P (indent4+underbulge2+medial, dose1, b2):
oclusao real = verts da mao a frente da superficie do peito (grade xy 6mm,
zmax) y .58-.82; nos laterais; contato malha<8; dentro elipsoide e<0.8;
contato elipsoide; dist bico. Base U/Q do O."""
import subprocess, json, sys
import numpy as np
from harness import Sim, MW
from deltas_p import make_deltas
from scipy.spatial import cKDTree

sim=Sim('proj/cage_O20.glb'); dO=json.load(open('proj/dicts/depoisO1.json'))
def mw_of(var='b2',thigh='a',indent3=0,under=0):
    mw=dict(MW); mw.update({'protoG_thigh':1,'protoH_cap':1,'protoH_thigh2':1,
      'protoI_squeeze':1,'protoI_thigh3':1,'protoJ_capdome':1,'protoJ_squeeze2':1,
      'protoJ_thigh4':1,'protoK_capdome2':1,'protoM_fingervol':1,'protoN_indent2':0,
      'protoG_breast_b':1 if var=='b' else 0,'protoH_breast_b2':1 if var=='b2' else 0,
      'protoG_breast_c':1 if var=='c' else 0,
      'protoM_thigh6a':1 if thigh=='a' else 0,'protoM_thigh6b':1 if thigh=='b' else 0,
      'protoN_grointopo_a':1 if thigh=='a' else 0,'protoN_grointopo_b':1 if thigh=='b' else 0,
      'protoN_fingershort':1,'protoO_thumbtuck':1,'protoO_indent3':indent3,'protoO_underbulge':under})
    return mw
base,_=sim.posed(dO,mw_of())
deltas=make_deltas(sim.rest,base,sim.idx)
for k,dl in deltas.items():
    print(k,'disp max mm',round(float(np.linalg.norm(dl,axis=1).max()*1000),1),
          'verts>2mm',int((np.linalg.norm(dl,axis=1)>0.002).sum()))
pP=base+sum(deltas.values())
pO,_=sim.posed(dO,mw_of(indent3=1,under=1))
breast=(sim.rest[:,1]>1.24)&(sim.rest[:,1]<1.48)&(np.abs(sim.rest[:,0])<0.13)
def grid_of(p):
    cell=0.006; grid={}
    for x,y,z in p[breast]:
        k=(int(np.floor(x/cell)),int(np.floor(y/cell)))
        if z>grid.get(k,-9): grid[k]=z
    return grid
GRIDS={'P':grid_of(pP),'O':grid_of(pO)}
def front_overlay(hp,grid):
    cell=0.006; n=tot=0
    sel=hp[(hp[:,1]>0.58)&(hp[:,1]<0.82)&(np.abs(hp[:,0])<0.16)]
    for x,y,z in sel:
        tot+=1; kx,ky=int(np.floor(x/cell)),int(np.floor(y/cell))
        zmax=max([grid.get((kx+dx,ky+dy),-9) for dx in (-1,0,1) for dy in (-1,0,1)])
        if zmax>-9 and z>zmax-0.004: n+=1
    return n,tot
def metrics(label,npz):
    hp=np.load(npz)['pos']; out=[label]
    for side in (1,-1):
        sel=hp[np.sign(hp[:,0])==side]
        q=(sel-np.array([side*0.055,0.71,0.185]))/np.array([0.06,0.075,0.065]); ee=np.linalg.norm(q,axis=1)
        bsel=breast&(np.sign(sim.rest[:,0])==side)
        dmesh,_=cKDTree(pP[bsel]).query(sel)
        nod=sel[(sel[:,1]>0.66)&(sel[:,1]<0.76)&(np.abs(sel[:,0])>0.105)&(sel[:,2]>0.19)]
        nod2=sel[(sel[:,1]>0.62)&(sel[:,1]<0.78)&(np.abs(sel[:,0])>0.10)&(sel[:,2]>0.185)]
        nip=np.array([side*0.033,0.712,0.246]); front=sel[sel[:,2]>nip[2]]
        dxy=np.linalg.norm(front[:,:2]-nip[:2],axis=1).min()*1000 if len(front) else 999
        tip=sel[(sel[:,1]>0.66)&(np.abs(sel[:,0])<0.14)&(sel[:,2]>0.13)&(sel[:,2]<0.26)]
        out.append(f"s{side} dentro{int((ee<0.8).sum())} contatoE{int(((ee>0.92)&(ee<1.18)).sum())} "
          f"malhaP<8:{int((dmesh<0.008).sum())} perto<20:{int((dmesh<0.02).sum())} nos{len(nod)}/{len(nod2)} "
          f"bico{dxy:.0f}mm tip|x|{np.abs(tip[:,0]).mean():.3f} y{tip[:,1].mean():.3f} z{tip[:,2].mean():.3f}")
    fo,tot=front_overlay(hp,GRIDS['P']); foO,_=front_overlay(hp,GRIDS['O'])
    out.append(f"frenteP {fo}/{tot} frenteO {foO}")
    print(' | '.join(out),flush=True)
    return fo
# U = principal O; Q = alt O (palm_z .230)
BASE=dict(curl=1.08,scale=0.98,palm_x=0.090,palm_y=0.660,palm_z=0.224,
          tip_tuck=0.028,tip_medial=0.038,distal_e=0.89,thumb_lift=0.006,
          finger_dir=[-0.60,0.62,-0.55],palm_normal=[-0.55,-0.10,-0.82])
VARIANTS={
 'U_O':{},
 'Q_O':dict(palm_z=0.230),
 'P1_baixo646_tras':dict(palm_y=0.646,palm_x=0.088,palm_z=0.212,finger_dir=[-0.50,0.42,-0.75],curl=1.14,tip_tuck=0.036,tip_medial=0.042,distal_e=0.88),
 'P2_baixo640_tras':dict(palm_y=0.640,palm_x=0.086,palm_z=0.208,finger_dir=[-0.48,0.36,-0.80],curl=1.16,tip_tuck=0.040,tip_medial=0.045,distal_e=0.87),
 'P3_652_curl120':dict(palm_y=0.652,palm_x=0.088,palm_z=0.214,finger_dir=[-0.52,0.45,-0.72],curl=1.20,tip_tuck=0.038,tip_medial=0.044,distal_e=0.87,scale=0.97),
 'P4_646_medial':dict(palm_y=0.646,palm_x=0.082,palm_z=0.210,finger_dir=[-0.44,0.40,-0.80],curl=1.14,tip_tuck=0.038,tip_medial=0.048,distal_e=0.87),
 'P5_638_cup':dict(palm_y=0.638,palm_x=0.084,palm_z=0.206,finger_dir=[-0.46,0.30,-0.84],curl=1.18,tip_tuck=0.042,tip_medial=0.046,distal_e=0.86,thumb_lift=0.004),
 'P6_650_z218':dict(palm_y=0.650,palm_x=0.090,palm_z=0.218,finger_dir=[-0.54,0.48,-0.69],curl=1.12,tip_tuck=0.034,tip_medial=0.040,distal_e=0.88),
 'P7_Qbase_tras':dict(palm_y=0.654,palm_z=0.230,finger_dir=[-0.52,0.45,-0.72],curl=1.14,tip_tuck=0.036,tip_medial=0.042,distal_e=0.88),
 'P8_644_x94':dict(palm_y=0.644,palm_x=0.094,palm_z=0.210,finger_dir=[-0.52,0.38,-0.76],curl=1.16,tip_tuck=0.040,tip_medial=0.044,distal_e=0.87),
 'P9_646_palmnorm':dict(palm_y=0.646,palm_x=0.088,palm_z=0.212,finger_dir=[-0.50,0.42,-0.75],palm_normal=[-0.35,-0.45,-0.82],curl=1.14,tip_tuck=0.036,tip_medial=0.042,distal_e=0.88),
 'P10_642_s95':dict(palm_y=0.642,palm_x=0.086,palm_z=0.210,finger_dir=[-0.48,0.38,-0.79],curl=1.16,tip_tuck=0.040,tip_medial=0.045,distal_e=0.87,scale=0.95),
 'P11_cup625':dict(palm_y=0.625,palm_x=0.086,palm_z=0.210,finger_dir=[-0.38,0.18,-0.91],palm_normal=[-0.30,0.55,-0.78],curl=1.08,tip_tuck=0.034,tip_medial=0.040,distal_e=0.88,thumb_lift=0.004),
 'P12_cup632':dict(palm_y=0.632,palm_x=0.088,palm_z=0.214,finger_dir=[-0.42,0.24,-0.87],palm_normal=[-0.32,0.50,-0.80],curl=1.10,tip_tuck=0.036,tip_medial=0.042,distal_e=0.88,thumb_lift=0.004),
 'P13_cup618':dict(palm_y=0.618,palm_x=0.084,palm_z=0.206,finger_dir=[-0.36,0.12,-0.93],palm_normal=[-0.28,0.60,-0.75],curl=1.06,tip_tuck=0.032,tip_medial=0.038,distal_e=0.89,thumb_lift=0.004),
 'P14_640_flat':dict(palm_y=0.640,palm_x=0.088,palm_z=0.212,finger_dir=[-0.44,0.22,-0.87],palm_normal=[-0.35,0.45,-0.82],curl=1.10,tip_tuck=0.038,tip_medial=0.044,distal_e=0.87,thumb_lift=0.004),
 'P15_632_medial80':dict(palm_y=0.632,palm_x=0.080,palm_z=0.212,finger_dir=[-0.36,0.22,-0.90],palm_normal=[-0.28,0.52,-0.80],curl=1.10,tip_tuck=0.036,tip_medial=0.046,distal_e=0.87,thumb_lift=0.004),
 'P16_628_curl118':dict(palm_y=0.628,palm_x=0.086,palm_z=0.210,finger_dir=[-0.40,0.20,-0.89],palm_normal=[-0.30,0.55,-0.78],curl=1.18,tip_tuck=0.040,tip_medial=0.044,distal_e=0.86,thumb_lift=0.004),
 'P17_mid648':dict(palm_y=0.648,palm_x=0.088,palm_z=0.214,finger_dir=[-0.52,0.38,-0.76],curl=1.12,tip_tuck=0.040,tip_medial=0.044,distal_e=0.87,thumb_curl=1.30,thumb_lift=0.002),
 'P18_cup_thumbfold':dict(palm_y=0.640,palm_x=0.088,palm_z=0.212,finger_dir=[-0.44,0.22,-0.87],palm_normal=[-0.35,0.45,-0.82],curl=1.10,tip_tuck=0.038,tip_medial=0.044,distal_e=0.87,thumb_curl=1.70,thumb_lift=-0.012,thumb_medial=0.020),
 'P19_644_normorig':dict(palm_y=0.644,palm_x=0.088,palm_z=0.212,finger_dir=[-0.46,0.26,-0.85],curl=1.12,tip_tuck=0.040,tip_medial=0.044,distal_e=0.87,thumb_curl=1.35,thumb_lift=0.0),
 'P20_652_mid':dict(palm_y=0.652,palm_x=0.090,palm_z=0.218,finger_dir=[-0.54,0.44,-0.71],curl=1.12,tip_tuck=0.038,tip_medial=0.042,distal_e=0.88,thumb_curl=1.30,thumb_lift=0.002),
 'P21_Olow':dict(palm_y=0.654,palm_z=0.216,curl=1.14,tip_tuck=0.040,tip_medial=0.044,distal_e=0.87,thumb_curl=1.35,thumb_lift=0.0,finger_dir=[-0.56,0.52,-0.64]),
 'P22_Olow2':dict(palm_y=0.650,palm_x=0.088,palm_z=0.212,curl=1.16,tip_tuck=0.042,tip_medial=0.046,distal_e=0.86,thumb_curl=1.45,thumb_lift=-0.004,thumb_medial=0.016,finger_dir=[-0.54,0.48,-0.69]),
 'P23_Oscale96':dict(palm_y=0.654,palm_z=0.218,curl=1.12,scale=0.96,tip_tuck=0.040,tip_medial=0.044,distal_e=0.87,thumb_curl=1.35,thumb_lift=0.0),
 'P24_Othumb':dict(thumb_curl=1.50,thumb_lift=-0.006,thumb_medial=0.018,curl=1.12,tip_tuck=0.036),
 'P25_Oback':dict(palm_y=0.656,palm_z=0.210,curl=1.14,tip_tuck=0.044,tip_medial=0.046,distal_e=0.85,thumb_curl=1.40,thumb_lift=-0.002,finger_dir=[-0.58,0.50,-0.64]),
 'P26_cupthumb':dict(palm_y=0.640,palm_x=0.088,palm_z=0.212,finger_dir=[-0.44,0.22,-0.87],palm_normal=[-0.35,0.45,-0.82],curl=1.10,tip_tuck=0.038,tip_medial=0.044,distal_e=0.87,thumb_curl=2.20,thumb_lift=-0.020,thumb_medial=0.030),
 'P27_cupthumb2':dict(palm_y=0.646,palm_x=0.090,palm_z=0.216,finger_dir=[-0.48,0.30,-0.82],palm_normal=[-0.40,0.30,-0.82],curl=1.12,tip_tuck=0.038,tip_medial=0.044,distal_e=0.87,thumb_curl=1.90,thumb_lift=-0.014,thumb_medial=0.024),
 'P28_midnorm':dict(palm_y=0.652,palm_x=0.089,palm_z=0.216,finger_dir=[-0.54,0.42,-0.72],palm_normal=[-0.48,0.08,-0.82],curl=1.14,tip_tuck=0.040,tip_medial=0.044,distal_e=0.87,thumb_curl=1.60,thumb_lift=-0.008,thumb_medial=0.020),
}
if __name__=='__main__':
    for label in (sys.argv[1:] or list(VARIANTS)):
        if label=='U_O': metrics('U_O(hands_pov_O)','hands_pov_O.npz'); continue
        if label=='Q_O': metrics('Q_O(altO)','hands_pov_altO.npz'); continue
        par=dict(BASE); par.update(VARIANTS[label])
        par['out']=f'/tmp/handsP_{label}.glb'; par['out_npz']=f'/tmp/handsP_{label}.npz'
        r=subprocess.run(['python3','build_hands_o.py',json.dumps(par)],capture_output=True,text=True)
        if r.returncode!=0: print(label,r.stdout[-400:],r.stderr[-400:]); continue
        metrics(label,par['out_npz'])
