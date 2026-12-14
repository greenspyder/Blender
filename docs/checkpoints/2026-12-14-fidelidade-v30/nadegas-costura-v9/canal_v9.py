"""V9 costura nadegas topologia limpa domo/flap (subdiv red-green PN + shaping pos-subdiv + normais elipsoide) sobre v8. V7/v8 historico:  espinho topo ride identificado por ablacao
DIAG -- lineart screen-space de profundidade (Roberts cross,
realtime_lineart.gdshader, depth_threshold 0,01) desenhando a fenda
do split acima da cadeia (sem parede, ate y~116) + trincheira do
taper superior. nolineart: espinho some; no-Plane_001: fica;
blend0/nobody011: some. Correcao na GEOMETRIA (shader intocado,
lineart aceita): seam do split fecha fora da cadeia com ancora na
difusao (dark px caixa espinho 735->214), taper topo 0,023/base
0,107, campo topo fecha com rim, parede pontas 0,02+0,98tp^1,6
(topo ride 8,1->0,4mm), mush local domo/flap K12 alpha 0,92/1,0
teto 15/18mm + restore delta-mush parcial 0,30 fora das placas
(Mancewicz et al. 2014), tuck flap estreito/fundo + pinch 3mm,
normais domo/flap +10/+6, unfolding parede sw1000/6000iter.
max_local 6/6 <=0,5. Ver RELATORIO_V7.md."""

import json, math, os
import numpy as np
from scipy import sparse
def adj_norm(edges,n):
    A=sparse.csr_matrix((np.ones(len(edges)),(edges[:,0],edges[:,1])),shape=(n,n))
    d=np.asarray(A.sum(1)).ravel(); d[d==0]=1
    return sparse.diags(1/d)@A
OUT="/home/hatch/workspace/scratch/nadegas-costura-v9-2026-12-14/out"
def smooth(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
POSE_CFG={"ass":{"infl":0.015,"depth":0.022,"fold":(0.50,0.58,-0.64),"tuck":0.011,"ring":0.30},"ride":{"infl":0.008,"depth":0.018,"fold":(0.45,-0.35,-0.82),"tuck":0.004,"ring":0.60}}
LOOP_T=[0.08,0.15,0.24,0.36,0.50,0.65,0.79,0.90,0.96]
ANCHOR=float(os.environ.get("ANCHOR","0.008")); ITERS=int(os.environ.get("ITERS","420"))
FAIR=float(os.environ.get("FAIR","0.55")); FAIR_K=int(os.environ.get("FAIR_K","12"))

def vertex_normals(pos,tris):
    n=np.zeros_like(pos)
    a,b,c=pos[tris[:,0]],pos[tris[:,1]],pos[tris[:,2]]
    fn=np.cross(b-a,c-a)
    for k in range(3): np.add.at(n,tris[:,k],fn)
    ln=np.linalg.norm(n,axis=1,keepdims=True)
    return n/np.maximum(ln,1e-12)

def bez(rim_x,depth,t):
    # P0(rim_x,0) P1(.52rim_x,-.06d) P2(.16rim_x,-.52d) P3(0,-d)
    u=1-t
    px=u**3*rim_x+3*u*u*t*0.45*rim_x+3*u*t*t*0.14*rim_x
    pz=3*u*u*t*(-0.12*depth)+3*u*t*t*(-0.55*depth)+t**3*(-depth)
    return px,pz
def bez_arc(rim_x,depth,t):
    ts=np.linspace(0,t,33); px,pz=bez(rim_x,depth,ts)
    return float(np.sum(np.hypot(np.diff(px),np.diff(pz))))

all_stats={}
for pose in os.environ.get("POSES","ass,ride").split(","):
    cfg=POSE_CFG[pose]
    zc=np.load(f"{OUT}/cache_{pose}.npz")
    v,idx,c,lat,post,up=zc["v"],zc["idx"],zc["c"],zc["lat"],zc["post"],zc["up"]
    r=v-c; x,y,z=r@lat,r@up,r@post
    # ---- cadeia (identica v3 p/ comparabilidade)
    targets=np.arange(-0.055,0.0951,0.0075); chain=[]
    for yt in targets:
        cand=np.where((np.abs(x)<0.015)&(z>0.02)&(np.abs(y-yt)<0.012))[0]
        if len(cand)==0: continue
        zfit=np.percentile(z[cand],90)
        cand2=cand[np.abs(y[cand]-yt)<0.006]
        if len(cand2)==0: continue
        score=2.5*np.abs(x[cand2])+0.3*np.abs(z[cand2]-zfit)+np.abs(y[cand2]-yt)
        vi=int(cand2[np.argmin(score)])
        if chain and (vi==chain[-1] or abs(y[vi]-y[chain[-1]])<0.005): continue
        chain.append(vi)
    chain=np.array(chain); y0c,y1c=y[chain[0]],y[chain[-1]]
    taper=smooth(y0c-0.014,y0c+0.055,y[chain])*smooth(y1c+0.006,y1c-0.060,y[chain])  # v7 pontas 0,107 (gap 5,8mm d55, nao zero: aresta micro parede)
    print(pose,"chain",len(chain),"y_mm",(y[chain]*1000).round(0),"taper",taper.round(2))
    # ---- split topologico (identico v3)
    cen=np.stack([x[idx].mean(1),y[idx].mean(1),z[idx].mean(1)],1)
    region=(z>-0.02)&(y>-0.09)&(y<0.13)&(np.abs(x)<0.02)
    split_verts=sorted(set(chain.tolist())|set(np.where(region)[0].tolist()))
    split_set=set(split_verts)
    is_split=np.zeros(len(v),bool); is_split[split_verts]=True; incident=is_split[idx].any(1)
    butt=incident&(cen[:,2]>-0.02)&(np.abs(cen[:,1]-0.01)<0.13)&(np.abs(cen[:,0])<0.10)
    dup={vi:len(v)+k for k,vi in enumerate(split_verts)}
    nv=len(v)+len(split_verts); idx2=idx.copy()
    for t in np.where(butt)[0]:
        if cen[t,0]<0:
            for k in range(3):
                vi=idx[t,k]
                if vi in dup: idx2[t,k]=dup[vi]
    e=np.unique(np.sort(np.vstack([idx2[:,[0,1]],idx2[:,[1,2]],idx2[:,[2,0]]]),axis=1),axis=0)
    e2=np.vstack([e,e[:,::-1]])
    # ---- mascara PSD falloffs largos
    m=smooth(-0.03,0.05,z)*smooth(-0.14,-0.02,y)*smooth(0.17,0.05,y)*smooth(0.21,0.11,np.abs(x))
    taper_y=smooth(y0c-0.020,y0c+0.060,y)*smooth(y1c+0.006,y1c-0.060,y)  # v7 topo campo fecha com rim (fin = spike), base v6
    eo=np.unique(np.sort(np.vstack([idx[:,[0,1]],idx[:,[1,2]],idx[:,[2,0]]]),axis=1),axis=0)
    eo2=np.vstack([eo,eo[:,::-1]])
    Ao=adj_norm(eo2,len(v))
    for _ in range(16): m=m+0.4*(Ao@m-m)
    m=np.clip(m*1.1,0,1)
    # re-gate pos-difusao: nao vazar p/ anterior (z<0) nem longe da regiao
    m*=smooth(-0.005,0.045,z)*smooth(0.23,0.13,np.abs(x))*smooth(-0.16,-0.04,y)*smooth(0.19,0.07,y)
    m[y>0.22]=0; m[np.abs(x)>0.24]=0
    for D in [float(d)/1000 for d in os.environ.get("DS","40,55,70").split(",")]:
        HALF=D/2
        prof=np.exp(-((np.abs(x)-HALF)**2)/(2*0.075**2))
        side=np.sign(x); side[side==0]=1
        sway=np.where(side>0,1.015,0.985)
        dx=side*HALF*0.98*prof*m*sway*taper_y
        dome=np.exp(-((np.abs(x)-0.057)**2)/(2*0.043**2))*np.exp(-((y-0.008)**2)/(2*0.072**2))
        dx+=side*0.004*dome*m*taper_y
        dz=np.abs(dx)*math.tan(math.radians(4.0))+cfg["infl"]*dome*m*taper_y
        # flap pelve body_011: gaussiana central abaixo do canal, recolhe (tuck)
        # p/ tras das bandas e espalha lateral -- fairing entra depois
        flap=np.exp(-(x**2)/(2*0.050**2))*np.exp(-((y-(y0c-0.018))**2)/(2*0.072**2))*smooth(0.0,0.05,z)
        dz=dz-cfg["tuck"]*flap
        flap2=np.exp(-(x**2)/(2*0.028**2))*np.exp(-((y-(y0c-0.010))**2)/(2*0.038**2))*smooth(0.0,0.05,z)
        dz=dz-float(os.environ.get("TUCK2_ASS" if pose=="ass" else "TUCK2_RIDE","0.007" if pose=="ass" else "0.003"))*flap2
        dx=dx+side*0.003*flap-side*0.003*flap2  # v7 pinch: flap quadrado estreita
        dy=np.tanh((y+0.02)/0.070)*np.abs(dx)*0.30*m
        disp=np.outer(dx,lat)+np.outer(dy,up)+np.outer(dz,post)
        disp2=np.zeros((nv,3)); disp2[:len(v)]=disp
        m2=np.zeros(nv); m2[:len(v)]=m
        seam_map={}
        for vi,di in dup.items():
            dvec=disp[vi].copy(); lc=dvec@lat; rest=dvec-lc*lat
            # v7 seam: split acima/abaixo da cadeia fecha (senao fenda
            # sem parede ate y130 = espinho lineart acima do canal)
            seam=smooth(y0c-0.005,y0c+0.025,y[vi])*smooth(y1c+0.005,y1c-0.025,y[vi]); seam_map[vi]=seam
            disp2[vi]=rest+abs(lc)*seam*lat; disp2[di]=rest-abs(lc)*seam*lat; m2[di]=m[vi]
        # rim prescrito simetrico: vertice da cadeia pode estar fora do centro
        # (x ate 13mm); alvo rim_x = +-HALF*taper, disp compensa o offset base
        for k,ci in enumerate(chain):
            for rid,sgn in [(ci,1),(dup[ci],-1)]:
                dvec=disp2[rid]; disp2[rid]=dvec-(dvec@lat)*lat+(sgn*HALF*0.98*taper[k]-x[ci])*lat
        # anel-1 da cadeia herda disp do rim (plato: preserva arestas rim-vizinho)
        ring_anchor=np.zeros(nv)
        from collections import defaultdict
        nbr=defaultdict(list)
        for a_,b_ in e: nbr[a_].append(b_); nbr[b_].append(a_)
        chain_ids=set(chain.tolist())|set(dup[ci] for ci in chain)
        acc={}; cnt={}
        for ci in chain:
            for rid in [ci,dup[ci]]:
                for nb in nbr[rid]:
                    if nb in chain_ids: continue
                    base_nb=v[nb] if nb<len(v) else v[split_verts[nb-len(v)]]
                    base_rid=v[rid] if rid<len(v) else v[split_verts[rid-len(v)]]
                    ww=1.0/max(np.linalg.norm(base_nb-base_rid),0.002)
                    acc[nb]=acc.get(nb,0)+ww*disp2[rid]; cnt[nb]=cnt.get(nb,0)+ww
        RB=float(os.environ.get("RING_BLEND_RIDE" if pose=="ride" else "RING_BLEND_ASS","0.55" if pose=="ride" else "1.0"))
        for nb in acc:
            # v6: plato parcial -- herdar 100% do rim colapsa a aresta
            # anel1->anel2 no topo ride (2296-13802: 6,0->2,2mm);
            # misturar com o campo distribui o gradiente em 2 aneis.
            disp2[nb]=(1-RB)*disp2[nb]+RB*(acc[nb]/cnt[nb]); ring_anchor[nb]=cfg["ring"]
        # difusao grafo split, ancora fraca, rim ancorado forte
        disp0=disp2.copy()
        wgt=np.clip(m2*1.6,0,1)*float(os.environ.get("WGT","0.5"))
        anch=np.clip(m2*1.6,0,1)*ANCHOR
        anch=np.maximum(anch,ring_anchor)
        for ci in chain: anch[ci]=0.5; anch[dup[ci]]=0.5
        for vi,di in dup.items():  # seam fechado nao reabre na difusao
            anch[vi]=max(anch[vi],0.5*(1-seam_map[vi])); anch[di]=max(anch[di],0.5*(1-seam_map[vi]))
        A=adj_norm(e2,nv)
        for _ in range(ITERS):
            disp2=disp2+wgt[:,None]*(A@disp2-disp2)+anch[:,None]*(disp0-disp2)
        # dz>=0 (sem cratera) EXCETO tuck do flap (recolhimento deliberado)
        floor=np.zeros(nv); floor[:len(v)]=-cfg["tuck"]*flap-float(os.environ.get("TUCK2_ASS" if pose=="ass" else "TUCK2_RIDE","0.007" if pose=="ass" else "0.003"))*flap2
        for vi,di in dup.items(): floor[di]=-cfg["tuck"]*flap[vi]
        dzc=disp2@post; disp2=disp2-np.outer(np.minimum(dzc-floor,0),post)
        # suavizar disp ao longo da cadeia (simetrico)
        for _ in range(2):
            seq=np.stack([disp2[chain]@up,disp2[chain]@post],1)
            sm=seq.copy(); sm[1:-1]=(seq[:-2]+2*seq[1:-1]+seq[2:])/4
            for k,ci in enumerate(chain):
                disp2[ci]=lat*(HALF*0.98*taper[k]-x[ci])+up*sm[k,0]+post*sm[k,1]
                disp2[dup[ci]]=lat*(-HALF*0.98*taper[k]-x[ci])+up*sm[k,0]+post*sm[k,1]
        # ---- fairing tipo delta-mush parcial (Mancewicz 2014): suaviza a
        # posicao ABERTA no grafo split (domos/flap redondos, placas somem),
        # sem devolver todo o detalhe (alpha<1); rim re-prescrito depois.
        base_tmp=np.zeros((nv,3)); base_tmp[:len(v)]=v
        for vi,di in dup.items(): base_tmp[di]=v[vi]
        open_tmp=base_tmp+disp2
        # mascara fairing: domo+flap+canal, zero no rosto/longe
        xf=np.zeros(nv); yf=np.zeros(nv); zf=np.zeros(nv)
        xf[:len(v)],yf[:len(v)],zf[:len(v)]=x,y,z
        for vi,di in dup.items(): xf[di],yf[di],zf[di]=x[vi],y[vi],z[vi]
        dome_f=np.exp(-((np.abs(xf)-0.056)**2)/(2*0.052**2))*np.exp(-((yf-0.006)**2)/(2*0.080**2))
        flap_f=np.exp(-(xf**2)/(2*0.042**2))*np.exp(-((yf-(y0c-0.018))**2)/(2*0.055**2))
        fm=np.clip(np.maximum(dome_f*smooth(0.010,0.035,np.abs(xf)),flap_f*smooth(y0c+0.030,y0c-0.010,yf))*smooth(-0.01,0.05,zf),0,1)
        fm[yf>0.20]=0
        # adjacencia fairing filtrada: so arestas curtas na base (<30mm);
        # grafo cru tem arestas entre shells distantes (posicao voa)
        el=np.linalg.norm(base_tmp[e[:,0]]-base_tmp[e[:,1]],axis=1)
        ef=e[el<0.030]; ef2=np.vstack([ef,ef[:,::-1]])
        Af=adj_norm(ef2,nv)
        sm=open_tmp.copy()
        for kk in range(FAIR_K):  # Taubin lambda/mu: arredonda sem encolher
            lam=0.5 if kk%2==0 else -0.53
            sm=sm+lam*fm[:,None]*(Af@sm-sm)
        # v6 local: alpha/teto maiores SO nas mascaras domo/flap
        alpha=np.maximum(FAIR*fm,np.maximum(float(os.environ.get("FAIR_DOME","0.92"))*dome_f*smooth(0.010,0.035,np.abs(xf)),
                                             float(os.environ.get("FAIR_FLAP","1.0"))*flap_f*smooth(y0c+0.030,y0c-0.010,yf)))
        cap=np.maximum(0.009,np.maximum(0.015*dome_f,0.018*flap_f))
        # v7 delta-mush parcial (Mancewicz et al. 2014): detalhe do rest
        # (base - mush(base)) restaurado so onde NAO e placa (domo/flap
        # ficam mush puro, pois a placa e o detalhe indesejado); fracao
        # 0,30 evita encolhimento do mush sem reintroduzir faceta.
        sm_base=base_tmp.copy()
        for kk in range(FAIR_K):
            lam=0.5 if kk%2==0 else -0.53
            sm_base=sm_base+lam*fm[:,None]*(Af@sm_base-sm_base)
        detail=base_tmp-sm_base
        plate=np.clip(np.maximum(dome_f,flap_f),0,1)
        fdisp=alpha[:,None]*(sm-open_tmp)+float(os.environ.get("DM_RESTORE","0.30"))*(1-plate)[:,None]*fm[:,None]*detail
        fn=np.linalg.norm(fdisp,axis=1,keepdims=True)
        fdisp=fdisp*np.minimum(1.0,cap[:,None]/np.maximum(fn,1e-9))
        open_tmp=open_tmp+fdisp
        disp2=open_tmp-base_tmp
        # re-prescrever rim simetrico exato (fairing nao pode fechar o canal)
        # v6: simetria TOTAL do par rim (up/post = media). Antes so lat era
        # re-prescrito e o dup derivava (ride ponta: dup chain1 y-47,3/z67,4
        # vs orig y-40,6/z61,5) estirando a aresta ponta 27407-27408 e
        # gerando o sliver da parede; topo idem.
        for k,ci in enumerate(chain):
            up_m=0.5*((disp2[ci]@up)+(disp2[dup[ci]]@up))
            post_m=0.5*((disp2[ci]@post)+(disp2[dup[ci]]@post))
            for rid,sgn in [(ci,1),(dup[ci],-1)]:
                disp2[rid]=lat*(sgn*HALF*0.98*taper[k]-x[ci])+up*up_m+post*post_m

        # v6: projecao local de comprimento (ARAP-lite) SO nas arestas
        # piores da regiao (topo colapsa, ponta estira), sem campo global:
        # alvo = l0 com ratio teto PROJ_R; rim move so em up/post e em par
        # (simetria/gap intactos); teto de deslocamento total PROJ_CAP.
        if os.environ.get("PROJ","1")=="1":
            base_p=np.zeros((nv,3)); base_p[:len(v)]=v
            for vi,di in dup.items(): base_p[di]=v[vi]
            open_p=base_p+disp2; start_p=open_p.copy()
            ee_p=e[el<0.030]
            l0p=np.linalg.norm(base_p[ee_p[:,0]]-base_p[ee_p[:,1]],axis=1)
            reg=np.zeros(nv,bool); reg[:len(v)]=m>0.03
            for vi,di in dup.items(): reg[di]=m[vi]>0.03
            sel_p=reg[ee_p[:,0]]&reg[ee_p[:,1]]&(l0p>0.0015)
            ee_p,l0p=ee_p[sel_p],l0p[sel_p]
            rim_pair={}
            for ci in chain: rim_pair[ci]=dup[ci]; rim_pair[dup[ci]]=ci
            PR=float(os.environ.get("PROJ_R","0.35")); PCAP=float(os.environ.get("PROJ_CAP","0.004"))
            for _ in range(int(os.environ.get("PROJ_K","80"))):
                d=open_p[ee_p[:,1]]-open_p[ee_p[:,0]]
                ln=np.maximum(np.linalg.norm(d,axis=1),1e-9)
                tgt=np.clip(ln,l0p*(1-PR),l0p*(1+PR))
                corr=((ln-tgt)/ln)[:,None]*d*0.5
                mov=np.zeros_like(open_p); wsum=np.zeros(nv)
                np.add.at(mov,ee_p[:,0],corr); np.add.at(mov,ee_p[:,1],-corr)
                np.add.at(wsum,ee_p[:,0],1); np.add.at(wsum,ee_p[:,1],1)
                step=mov/np.maximum(wsum,1)[:,None]*0.7
                # rim: so up/post, mesmo passo nos dois lados do par
                for ci in chain:
                    pair_step=0.5*(step[ci]+step[dup[ci]])
                    pair_step=pair_step-(pair_step@lat)*lat
                    step[ci]=pair_step; step[dup[ci]]=pair_step
                open_p=open_p+step
                delta=open_p-start_p; dn=np.linalg.norm(delta,axis=1,keepdims=True)
                open_p=start_p+delta*np.minimum(1.0,PCAP/np.maximum(dn,1e-9))
                for k,ci in enumerate(chain):
                    for rid,sgn in [(ci,1),(dup[ci],-1)]:
                        dvec=open_p[rid]-base_p[rid]
                        open_p[rid]=base_p[rid]+dvec-(dvec@lat)*lat+(sgn*HALF*0.98*taper[k]-x[ci])*lat
            print(pose,"proj maxmove mm",round(float(np.linalg.norm(open_p-start_p,axis=1).max())*1000,2))
            disp2=open_p-base_p
        # ---- v8 corretivo silhueta domo/flap (dose DOSE; 0 = v7+unfold)
        # Domo: esferificacao elipsoidal -- empurra contorno p/ fora no
        # plano lat/up + post (inflate ao longo da normal, Foundry/Meshmixer
        # inflate) com peso maior no anel de contorno que no centro, p/
        # arredondar a SILHUETA (nao so highlight mush). Flap: pinch
        # lateral + lift/rotacao da borda inferior + tuck post, peso de
        # borda (boundary boost) p/ sumir o quadrado. Triangulozinhos:
        # seeds boundary laterais do flap puxados p/ dentro, difundidos.
        DOSE=float(os.environ.get("DOSE","1.0"))
        if DOSE!=0:
            base_c=np.zeros((nv,3)); base_c[:len(v)]=v
            for vi,di in dup.items(): base_c[di]=v[vi]
            open_c=base_c+disp2
            # normais abertas so de tris curtos (sem shells distantes)
            tl=np.stack([np.linalg.norm(base_c[idx2[:,0]]-base_c[idx2[:,1]],axis=1),
                         np.linalg.norm(base_c[idx2[:,1]]-base_c[idx2[:,2]],axis=1),
                         np.linalg.norm(base_c[idx2[:,2]]-base_c[idx2[:,0]],axis=1)],1)
            n_cur=vertex_normals(open_c,idx2[tl.max(1)<0.030])
            sgn=np.sign(xf); sgn[sgn==0]=1
            rx=(xf-sgn*0.058)/0.075; ry=(yf-0.010)/0.095
            rr=np.hypot(rx,ry)
            dome_m=smooth(1.18,0.50,rr)*smooth(0.014,0.032,np.abs(xf))*smooth(0.015,0.050,zf)*smooth(0.185,0.120,yf)*smooth(y0c+0.015,y0c+0.055,yf)  # nao empurrar flap
            ring_w=0.30+0.70*smooth(0.20,0.85,rr)
            rx_eff=np.where(rx*sgn<0,0.35*rx,rx)  # lado interno nao fecha banda
            dir_f=np.stack([rx_eff,ry,np.full(nv,0.85)],1)
            dir_f/=np.maximum(np.linalg.norm(dir_f,axis=1,keepdims=True),1e-9)
            dir_w=dir_f[:,0:1]*lat+dir_f[:,1:2]*up+dir_f[:,2:3]*post
            infl_n=np.maximum(n_cur@post,0)[:,None]*n_cur
            corr=DOSE*(float(os.environ.get("DOME_MM","8.0"))/1000.0)*(dome_m*ring_w)[:,None]*dir_w \
                 +DOSE*(float(os.environ.get("DOME_N_MM","5.0"))/1000.0)*dome_m[:,None]*infl_n
            # flap borda
            eo_b=np.sort(np.vstack([idx[:,[0,1]],idx[:,[1,2]],idx[:,[2,0]]]),axis=1)
            ub,cb=np.unique(eo_b,axis=0,return_counts=True)
            bmask=np.zeros(nv); bmask[np.unique(ub[cb==1])]=1.0
            for vi,di in dup.items(): bmask[di]=bmask[vi]
            flap_m=np.exp(-(xf**2)/(2*0.058**2))*smooth(y0c+0.042,y0c-0.008,yf)*smooth(0.015,0.050,zf)*smooth(0.010,0.028,np.abs(xf))  # longe da cadeia
            side_w=smooth(0.016,0.042,np.abs(xf))
            bot_w=smooth(y0c+0.010,y0c-0.022,yf)
            edge_w=np.maximum(side_w,bot_w)*(0.45+0.55*bmask)
            fdx=-sgn*DOSE*(float(os.environ.get("FLAP_PINCH_MM","12.0"))/1000.0)*flap_m*side_w
            fdy=DOSE*(float(os.environ.get("FLAP_LIFT_MM","12.0"))/1000.0)*flap_m*bot_w
            fdz=-DOSE*(float(os.environ.get("FLAP_TUCK_MM","15.0"))/1000.0)*flap_m*edge_w
            corr=corr+np.outer(fdx,lat)+np.outer(fdy,up)+np.outer(fdz,post)
            # triangulozinhos laterais: seeds boundary x 35-68mm perto flap
            seed=((bmask>0)&(np.abs(xf)>0.034)&(np.abs(xf)<0.070)&(yf>y0c-0.025)&(yf<y0c+0.045)&(zf>0.070)).astype(float)
            tri_w=seed.copy()
            for _ in range(8): tri_w=np.maximum(tri_w,0.72*(Af@tri_w))
            tri_w=np.clip(tri_w,0,1)*smooth(0.030,0.045,np.abs(xf))*np.exp(-(((np.abs(xf)-0.050)**2)+((yf-(y0c+0.015))**2))/(2*0.026**2))
            tdx=-sgn*DOSE*(float(os.environ.get("TRI_MM","10.0"))/1000.0)*tri_w
            corr=corr+np.outer(tdx,lat)+np.outer(-0.55*np.abs(tdx),post)+np.outer(-0.25*np.abs(tdx),up)
            corr[sorted(chain_ids)]=0  # rim/canal intocados (seam v7)
            cn=np.linalg.norm(corr,axis=1,keepdims=True)
            corr=corr*np.minimum(1.0,0.013/np.maximum(cn,1e-9))
            # suaviza campo corretivo no grafo curto: gradiente duro
            # estourava max_local (vertice 244 ass 0,577)
            for _ in range(int(os.environ.get("CORR_SMOOTH_K","6"))):
                corr=corr+0.5*(Af@corr-corr)
            corr=corr*float(os.environ.get("CORR_SCALE","1.30"))
            corr[sorted(chain_ids)]=0
            print(pose,"v8 corr max mm",round(float(cn.max())*1000,2),"dome_m>0.5",int((dome_m>0.5).sum()),"flap_m>0.5",int((flap_m>0.5).sum()),"tri seeds",int(seed.sum()))
            disp2=disp2+corr
            # proj2 leve: redistribui estiramento do corretivo (alvo 0,35)
            open_p=base_c+disp2; start_p=open_p.copy()
            ee_p=e[el<0.030]
            l0p=np.linalg.norm(base_c[ee_p[:,0]]-base_c[ee_p[:,1]],axis=1)
            reg=np.zeros(nv,bool); reg[:len(v)]=m>0.03
            for vi,di in dup.items(): reg[di]=m[vi]>0.03
            sel_p=reg[ee_p[:,0]]&reg[ee_p[:,1]]&(l0p>0.0015)
            ee_p,l0p=ee_p[sel_p],l0p[sel_p]
            for _ in range(80):
                d=open_p[ee_p[:,1]]-open_p[ee_p[:,0]]
                ln=np.maximum(np.linalg.norm(d,axis=1),1e-9)
                tgt=np.clip(ln,l0p*0.65,l0p*1.35)
                corrp=((ln-tgt)/ln)[:,None]*d*0.5
                mov=np.zeros_like(open_p); wsum=np.zeros(nv)
                np.add.at(mov,ee_p[:,0],corrp); np.add.at(mov,ee_p[:,1],-corrp)
                np.add.at(wsum,ee_p[:,0],1); np.add.at(wsum,ee_p[:,1],1)
                step=mov/np.maximum(wsum,1)[:,None]*0.7
                step[((flap_m>0.40)&(np.abs(xf)<0.060))|(tri_w>0.60)]=0  # proj2 nao desfaz tuck flap/tri
                for ci in chain:
                    pair_step=0.5*(step[ci]+step[dup[ci]])
                    pair_step=pair_step-(pair_step@lat)*lat
                    step[ci]=pair_step; step[dup[ci]]=pair_step
                open_p=open_p+step
                delta=open_p-start_p; dn=np.linalg.norm(delta,axis=1,keepdims=True)
                open_p=start_p+delta*np.minimum(1.0,float(os.environ.get("PROJ2_CAP","0.004"))/np.maximum(dn,1e-9))
                for k,ci in enumerate(chain):
                    for rid,sgn2 in [(ci,1),(dup[ci],-1)]:
                        dvec=open_p[rid]-base_c[rid]
                        open_p[rid]=base_c[rid]+dvec-(dvec@lat)*lat+(sgn2*HALF*0.98*taper[k]-x[ci])*lat
            print(pose,"v8 proj2 maxmove mm",round(float(np.linalg.norm(open_p-start_p,axis=1).max())*1000,2))
            disp2=open_p-base_c
        base2=np.zeros((nv,3)); base2[:len(v)]=v
        for vi,di in dup.items(): base2[di]=v[vi]
        open2=base2+disp2
        # ---- parede: 7 loops Bezier, subdiv longitudinal x3
        rows=[]  # (ci,cj,w)
        for ci in range(len(chain)-1):
            for w in [0.0,0.5]: rows.append((ci,ci+1,w))
        rows.append((len(chain)-1,len(chain)-1,0.0))
        def rim_id(side_s,ci):
            vi=int(chain[ci]); return vi if side_s>0 else dup[vi]
        def row_interp(side_s,ri,open_):
            ci,cj,w=rows[ri]; src=open2 if open_ else base2
            p=(1-w)*src[rim_id(side_s,ci)]+w*src[rim_id(side_s,cj)]
            tp=(1-w)*taper[ci]+w*taper[cj]
            return p,tp
        # direcao de dobra base CONSTANTE (unfolding): perpendicular aprox. a
        # tangente media do rim, p/ dentro e p/ cima; variar por linha cisalha
        # a faixa base (arc x dN) e colapsa arestas longitudinais
        fold=[(0.72,-0.694)]*len(rows)
        strip=[]; strip_id={}; nid=nv
        for side_s in [1,-1]:
            for t in LOOP_T:
                for ri in range(len(rows)): strip_id[(side_s,t,ri)]=nid; nid+=1
        for side_s in [1,-1]:
            for ri in range(len(rows)): strip_id[(side_s,1.0,ri)]=nid; nid+=1
        total=nid
        base3=np.zeros((total,3)); base3[:nv]=base2
        open3=np.zeros((total,3)); open3[:nv]=open2
        for side_s in [1,-1]:
            for t in LOOP_T:
                for ri in range(len(rows)):
                    sid=strip_id[(side_s,t,ri)]
                    rb,tp=row_interp(side_s,ri,False); ro,_=row_interp(side_s,ri,True)
                    depth=cfg["depth"]*(0.02+0.98*tp**1.6)
                    rim_x=(ro-c)@lat
                    # v8 ponta: 1o loop mais fundo onde taper baixo (fan
                    # micro ride d40 l1 0,27 x l0 0,53); centro intacto
                    tt=t+(1-tp)**2*float(os.environ.get("TIP_T","0.13"))*math.exp(-t/0.12)
                    px,pz=bez(rim_x,depth,tt)
                    open3[sid]=c+lat*px+up*((ro-c)@up)+post*(((ro-c)@post)+pz)
                    ro_o,_=row_interp(-side_s,ri,True)
                    rim_ref=(abs(rim_x)+abs((ro_o-c)@lat))/2
                    arc=bez_arc(rim_ref,depth,tt)
                    fl,fu,fp=cfg["fold"]; F=-side_s*fl*lat+fu*up+fp*post
                    base3[sid]=rb+arc*F
                    strip.append({"id":int(sid),"chain_vi":int(chain[rows[ri][0]]),"side":side_s,"loop":t,"row":ri})
        for side_s in [1,-1]:
          for ri in range(len(rows)):
            sid=strip_id[(side_s,1.0,ri)]
            rb,tp=row_interp(side_s,ri,False); ro,_=row_interp(side_s,ri,True)
            depth=cfg["depth"]*(0.02+0.98*tp**1.6)
            rim_x_abs=abs((ro-c)@lat)
            open3[sid]=c+up*((ro-c)@up)+post*(((ro-c)@post)-depth)
            arc=bez_arc(rim_x_abs,depth,1.0)
            fl,fu,fp=cfg["fold"]; F=-side_s*fl*lat+fu*up+fp*post
            base3[sid]=rb+arc*F
            strip.append({"id":int(sid),"chain_vi":int(chain[rows[ri][0]]),"side":side_s,"loop":1.0,"row":ri})
        strip.sort(key=lambda s:s["id"])
        strip_tris=[]; strip_side=[]
        for side_s in [1,-1]:
            t0=LOOP_T[0]
            for ci in range(len(chain)-1):
                r0,r1=rim_id(side_s,ci),rim_id(side_s,ci+1)
                ls=[strip_id[(side_s,t0,2*ci+k)] for k in range(3)]
                # fan rim segment -> sub-row media
                strip_tris+=[[r0,ls[0],ls[1]],[r0,ls[1],r1],[r1,ls[1],ls[2]]]
                strip_side+=[side_s]*3
            levels=[(side_s,t) for t in LOOP_T]+[(side_s,1.0)]
            for (sa,ta),(sb,tb) in zip(levels[:-1],levels[1:]):
                for ri in range(len(rows)-1):
                    a0=strip_id[(sa,ta,ri)]; a1=strip_id[(sa,ta,ri+1)]
                    b0=strip_id[(sb,tb,ri)]; b1=strip_id[(sb,tb,ri+1)]
                    def dratio(p,q):
                        l0=np.linalg.norm(base3[p]-base3[q]); l1=np.linalg.norm(open3[p]-open3[q])
                        return abs(l1-l0)/max(l0,1e-9)
                    if dratio(a1,b0)<=dratio(a0,b1): strip_tris+=[[a0,b0,a1],[a1,b0,b1]]
                    else: strip_tris+=[[a0,b0,b1],[a0,b1,a1]]
                    strip_side+=[side_s]*2
        strip_tris=np.array(strip_tris); strip_side=np.array(strip_side)
        # relaxacao do unfolding base (geometria ficticia dobrada): molas com
        # comprimento-alvo = aresta aberta; rim fixo, ancora fraca ao fold.
        # Mata o fan diagonal ride (l0 curto x l1 longo) sem tocar o aberto.
        se=np.unique(np.sort(np.vstack([strip_tris[:,[0,1]],strip_tris[:,[1,2]],strip_tris[:,[2,0]]]),axis=1),axis=0)
        tgt=np.linalg.norm(open3[se[:,0]]-open3[se[:,1]],axis=1)
        fold0=base3.copy()
        sw=np.clip(0.006/np.maximum(tgt,1e-6),1.0,float(os.environ.get("SW_CAP","4000")))  # v8: teto maior p/ margem ride d40 (micro-aresta base)
        deg=np.zeros(total); np.add.at(deg,se[:,0],sw); np.add.at(deg,se[:,1],sw)
        for _ in range(int(os.environ.get("UNFOLD_K","10000"))):
            d=base3[se[:,1]]-base3[se[:,0]]; ln=np.maximum(np.linalg.norm(d,axis=1),1e-9)
            corr=((ln-tgt)/ln)[:,None]*d*0.5*sw[:,None]
            mov=np.zeros_like(base3)
            np.add.at(mov,se[:,0],corr); np.add.at(mov,se[:,1],-corr)
            base3[nv:]+=mov[nv:]/np.maximum(deg[nv:],1)[:,None]*0.8
            base3[nv:]+=float(os.environ.get("UNFOLD_ANCH","0.00002"))*(fold0[nv:]-base3[nv:])
        for side_s in [1,-1]:
            sel=strip_side==side_s; tris=strip_tris[sel]
            a,b_,cc=open3[tris[:,0]],open3[tris[:,1]],open3[tris[:,2]]
            if np.mean(np.cross(b_-a,cc-a)@(-side_s*lat))<0: strip_tris[sel]=tris[:,[0,2,1]]
        idx3=np.vstack([idx2,strip_tris])
        # ---- v9 TOPOLOGIA LIMPA domo/flap (nao e dose de parametro):
        # subdivisao local conformante red-green 1->4/1->3/1->2 com
        # vertice no meio de cada aresta marcada (inclusive borda do
        # flap/triangulozinhos), posicao do midpoint por PN-triangle
        # (Vlachos et al. 2001: Bezier cubica ponto+normal, midpoint da
        # aresta curva p/ fora seguindo as normais) misturado ao linear;
        # Loop (1987) 1->4 e a referencia topologica, PN evita o
        # encolhimento do mask aproximante no domo convexo. Shaping
        # (clearance do casaco body_010 + pinch/lift/tuck do flap +
        # chanfro de borda) aplicado DEPOIS da subdivisao com boost nos
        # midpoints: a aresta reta antiga ganha vertice no meio e curva.
        # Rim/cadeia/parede intocados (seam v7 + margem ride d40 v8).
        def frame_xyz(P):
            rr=P-c; return np.stack([rr@lat,rr@up,rr@post],1)
        def short_normals(P,T):
            tl=np.stack([np.linalg.norm(P[T[:,0]]-P[T[:,1]],axis=1),
                         np.linalg.norm(P[T[:,1]]-P[T[:,2]],axis=1),
                         np.linalg.norm(P[T[:,2]]-P[T[:,0]],axis=1)],1)
            n=vertex_normals(P,T[tl.max(1)<0.045])
            bad=np.linalg.norm(n,axis=1)<1e-6
            if bad.any(): n[bad]=vertex_normals(P,T)[bad]
            return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
        def pn_mid(pa,pb,na,nb_):
            w01=np.sum((pb-pa)*na,axis=1,keepdims=True); w10=np.sum((pa-pb)*nb_,axis=1,keepdims=True)
            b210=(2*pa+pb-w01*na)/3.0; b120=(pa+2*pb-w10*nb_)/3.0
            return (pa+3*b210+3*b120+pb)/8.0
        # max_local pre-subdiv (comparavel v8) p/ provar margem mantida
        def ml_of(B,O,T,mask_e):
            ee=np.vstack([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]])
            l0=np.linalg.norm(B[ee[:,0]]-B[ee[:,1]],axis=1); l1=np.linalg.norm(O[ee[:,0]]-O[ee[:,1]],axis=1)
            ratio=np.abs(l1-l0)/np.maximum(l0,1e-9); sel=mask_e(ee)
            return [round(float(ratio[sel].max()),3),round(float(np.percentile(ratio[sel],95)),3),int(sel.sum())]
        maskv_pre=np.zeros(total,bool); maskv_pre[:len(v)]=m>0.05
        for vi,di in dup.items(): maskv_pre[di]=m[vi]>0.05
        maskv_pre[nv:]=True
        ml_pre=ml_of(base3,open3,idx3,lambda ee: maskv_pre[ee[:,0]]|maskv_pre[ee[:,1]])
        kind=np.zeros(total,dtype=int); kind[nv:]=1  # 0 outer/dup 1 parede 2 midpoint
        src_ids=list(range(len(v)))+[split_verts[k] for k in range(len(split_verts))]+[srec["chain_vi"] for srec in strip]
        attr_bary=[[s,s,0.0] for s in src_ids]
        boundary_mid=np.zeros(total,bool)
        mid_centroid=np.zeros((total,3))
        v9_sel_total=0; v9_mid_total=0
        PN_ALPHA=float(os.environ.get("PN_ALPHA","0.75"))
        for level in range(int(os.environ.get("SUBDIV_LEVELS","1"))):
            xyz_o=frame_xyz(open3); cen_o=np.stack([xyz_o[idx3].mean(1)[:,0],xyz_o[idx3].mean(1)[:,1],xyz_o[idx3].mean(1)[:,2]],1)
            el_b=np.linalg.norm(base3[idx3[:,[0,1,2]]]-base3[idx3[:,[1,2,0]]],axis=2)
            chain_set=set(chain.tolist())|set(dup[ci] for ci in chain)
            has_chain=np.array([any(int(t_) in chain_set for t_ in tri) for tri in idx3])
            sel=(cen_o[:,2]>0.02)&(np.abs(cen_o[:,0])<0.15)&(cen_o[:,1]>-0.17)&(cen_o[:,1]<0.19)&(el_b.max(1)<0.065)&(~has_chain)&(kind[idx3]!=1).all(1)
            v9_sel_total+=int(sel.sum())
            # arestas marcadas = arestas dos tris selecionados
            tri_edges=[[(int(t[0]),int(t[1])),(int(t[1]),int(t[2])),(int(t[2]),int(t[0]))] for t in idx3]
            marked=set()
            for ti in np.where(sel)[0]:
                for a_,b_ in tri_edges[ti]: marked.add((min(a_,b_),max(a_,b_)))
            # contagem de incidencia (borda = 1 tri)
            from collections import Counter
            inc=Counter()
            for t in idx3:
                for a_,b_ in [(int(t[0]),int(t[1])),(int(t[1]),int(t[2])),(int(t[2]),int(t[0]))]:
                    inc[(min(a_,b_),max(a_,b_))]+=1
            nb_b=short_normals(base3,idx3); nb_o=short_normals(open3,idx3)
            mid_id={}; new_base=[]; new_open=[]; new_bmid=[]; new_cent=[]
            # centroide adjacente p/ chanfro de borda (media dos tris incidentes selecionados)
            cent_acc={}
            for ti in np.where(sel)[0]:
                cen3=open3[idx3[ti]].mean(0)
                for a_,b_ in tri_edges[ti]:
                    e_=(min(a_,b_),max(a_,b_)); cent_acc.setdefault(e_,[]).append(cen3)
            for e_ in sorted(marked):
                a_,b_=e_; mid_id[e_]=total+len(new_base)
                lin_b=0.5*(base3[a_]+base3[b_]); lin_o=0.5*(open3[a_]+open3[b_])
                if inc[e_]==1:
                    # borda: midpoint linear (curva de borda, Hoppe/Loop
                    # crease rule); o chanfro vem no shaping pos-subdiv
                    new_base.append(lin_b); new_open.append(lin_o); new_bmid.append(True)
                else:
                    # PN com clamp + alpha por crease: normais divergentes
                    # (dobra/shell) -> linear; deslocamento PN limitado a
                    # 16% da aresta (sem clamp, midpoint colava no extremo
                    # na base e estourava max_local 1,80)
                    def pn_clamped(Pa,Pb,Na,Nb,lin):
                        pn=pn_mid(Pa[None,:],Pb[None,:],Na[None,:],Nb[None,:])[0]
                        d=pn-lin; el=np.linalg.norm(Pb-Pa)
                        dn=np.linalg.norm(d)
                        if dn>0.16*el: d=d*(0.16*el/max(dn,1e-9))
                        al=PN_ALPHA*float(smooth(0.20,0.85,float(Na@Nb)))
                        return lin+al*d
                    new_base.append(pn_clamped(base3[a_],base3[b_],nb_b[a_],nb_b[b_],lin_b))
                    new_open.append(pn_clamped(open3[a_],open3[b_],nb_o[a_],nb_o[b_],lin_o))
                    new_bmid.append(False)
                new_cent.append(np.mean(cent_acc[e_],axis=0) if e_ in cent_acc else lin_o)
                src_ids.append(src_ids[a_]); attr_bary.append([src_ids[a_],src_ids[b_],0.5])
            v9_mid_total+=len(new_base)
            base3=np.vstack([base3,np.array(new_base)]); open3=np.vstack([open3,np.array(new_open)])
            kind=np.concatenate([kind,np.full(len(new_base),2,dtype=int)])
            boundary_mid=np.concatenate([boundary_mid,np.array(new_bmid,bool)])
            mid_centroid=np.vstack([mid_centroid,np.array(new_cent)])
            def mid(a_,b_): return mid_id[(min(a_,b_),max(a_,b_))]
            new_tris=[]
            for ti,t in enumerate(idx3):
                a_,b_,c_=int(t[0]),int(t[1]),int(t[2])
                mk=[(min(a_,b_),max(a_,b_)) in marked,(min(b_,c_),max(b_,c_)) in marked,(min(c_,a_),max(c_,a_)) in marked]
                if not any(mk):
                    new_tris.append([a_,b_,c_]); continue
                if all(mk):
                    mab,mbc,mca=mid(a_,b_),mid(b_,c_),mid(c_,a_)
                    new_tris+=[[a_,mab,mca],[mab,b_,mbc],[mca,mbc,c_],[mab,mbc,mca]]; continue
                # rotaciona p/ padrao canonico
                verts=[a_,b_,c_]
                if mk.count(True)==1:
                    # aresta marcada = (v0,v1)
                    r=mk.index(True); v0,v1,v2=verts[r],verts[(r+1)%3],verts[(r+2)%3]
                    mm=mid(v0,v1); new_tris+=[[v0,mm,v2],[mm,v1,v2]]
                else:
                    # arestas marcadas (v0,v1),(v1,v2): v1 = canto
                    r=[i for i in range(3) if not mk[i]][0]  # aresta nao marcada (v2,v0) apos rotacao
                    v0,v1,v2=verts[(r+1)%3],verts[(r+2)%3],verts[r]
                    # confere: (v0,v1) e (v1,v2) marcadas, (v2,v0) livre
                    m01,m12=mid(v0,v1),mid(v1,v2)
                    new_tris+=[[m01,v1,m12],[v0,m01,m12],[v0,m12,v2]]
            idx3=np.array(new_tris)
            total=len(base3)
            print(pose,"v9 subdiv level",level,"sel tris",int(sel.sum()),"midpoints",len(new_base),
                  "boundary mids",int(np.sum(new_bmid)),"tris total",len(idx3),"verts",total)
        # ---- shaping pos-subdivisao (clearance casaco + flap + chanfro)
        xyz_o=frame_xyz(open3); xo,yo,zo=xyz_o[:,0],xyz_o[:,1],xyz_o[:,2]
        sgn_o=np.sign(xo); sgn_o[sgn_o==0]=1
        rx=(np.abs(xo)-0.062)/0.072; ry=(yo-0.005)/0.095; rr=np.hypot(rx,ry)
        dome_w=smooth(1.15,0.45,rr)*smooth(0.012,0.030,np.abs(xo))*smooth(0.02,0.06,zo)
        band=0.35+0.65*smooth(0.05,-0.02,yo)  # faixa onde o casaco corta o domo
        flap_w=np.exp(-(xo/0.055)**2)*smooth(0.03,-0.01,yo)*smooth(-0.18,-0.11,yo)*smooth(0.02,0.06,zo)
        flap_edge=np.maximum(smooth(0.02,0.05,np.abs(xo)),smooth(-0.04,-0.09,yo))
        sh_x=sgn_o*(float(os.environ.get("DOME_LAT_MM","3.5"))/1000.0)*dome_w*band \
             -sgn_o*(float(os.environ.get("FLAP_PINCH2_MM","7.0"))/1000.0)*flap_w*smooth(0.015,0.045,np.abs(xo))
        sh_y=(float(os.environ.get("DOME_LIFT_MM","3.0"))/1000.0)*dome_w*smooth(0.0,-0.05,yo) \
             +(float(os.environ.get("FLAP_LIFT2_MM","6.0"))/1000.0)*flap_w*smooth(-0.03,-0.09,yo)
        sh_z=(float(os.environ.get("DOME_PUSH_MM","9.0"))/1000.0)*dome_w*band \
             -(float(os.environ.get("FLAP_TUCK2_MM","8.0"))/1000.0)*flap_w*flap_edge
        shaping=np.outer(sh_x,lat)+np.outer(sh_y,up)+np.outer(sh_z,post)
        shaping=shaping*smooth(0.016,0.038,np.abs(xo))[:,None]  # longe da cadeia/seam
        # chanfro de borda: midpoint de borda puxado p/ dentro (centroide
        # do tri adjacente) + tuck: quadrado/triangulozinho viram curva
        cham=float(os.environ.get("CHAMFER_MM","4.0"))/1000.0
        bsel=boundary_mid&(np.maximum(dome_w,flap_w)>0.05)
        if bsel.any():
            dir_c=mid_centroid[bsel]-open3[bsel]
            dir_c/=np.maximum(np.linalg.norm(dir_c,axis=1,keepdims=True),1e-9)
            w_c=np.maximum(dome_w[bsel],flap_w[bsel])
            shaping[bsel]+=dir_c*(cham*w_c)[:,None]-np.outer(cham*0.7*w_c,post)
        # suaviza campo no grafo curto, depois boost nos midpoints
        ee_s=np.unique(np.sort(np.vstack([idx3[:,[0,1]],idx3[:,[1,2]],idx3[:,[2,0]]]),axis=1),axis=0)
        el_s=np.linalg.norm(base3[ee_s[:,0]]-base3[ee_s[:,1]],axis=1)
        ee_s=ee_s[el_s<0.045]; A_s=adj_norm(np.vstack([ee_s,ee_s[:,::-1]]),total)
        for _ in range(int(os.environ.get('SHAPE_SMOOTH_K','8'))): shaping=shaping+0.5*(A_s@shaping-shaping)
        boost=np.where(kind==2,1.15,np.where(kind==0,1.0,0.0))  # diferencial pequeno: boost forte esticava aresta mid-old
        shaping=shaping*boost[:,None]
        shaping[sorted(chain_ids)]=0
        sn=np.linalg.norm(shaping,axis=1,keepdims=True)
        shaping=shaping*np.minimum(1.0,0.014/np.maximum(sn,1e-9))
        open3=open3+shaping
        # proj-lite subdiv: redistribui estiramento residual (alvo ratio
        # 0,42) movendo midpoints; rim/parede fixos, teto 3mm
        start_s=open3.copy()
        ee_p=ee_s[(kind[ee_s[:,0]]!=1)&(kind[ee_s[:,1]]!=1)]
        l0_p=np.linalg.norm(base3[ee_p[:,0]]-base3[ee_p[:,1]],axis=1)
        keep=l0_p>0.0003; ee_p,l0_p=ee_p[keep],l0_p[keep]  # micro-arestas subdiv entram no proj (eram o max)
        wmov=np.where(kind==2,1.0,np.where(kind==0,0.35,0.0)); wmov[sorted(chain_ids)]=0
        for _ in range(int(os.environ.get('PROJ9_K','800'))):
            d=open3[ee_p[:,1]]-open3[ee_p[:,0]]; ln=np.maximum(np.linalg.norm(d,axis=1),1e-9)
            PR9=float(os.environ.get('PROJ9_R','0.36')); tgt=np.clip(ln,l0_p*(1-PR9),l0_p*(1+PR9))
            corr=((ln-tgt)/ln)[:,None]*d*0.5
            wa=wmov[ee_p[:,0]]; wb=wmov[ee_p[:,1]]; ws=np.maximum(wa+wb,1e-9)
            mov=np.zeros_like(open3); wsum=np.zeros(total)
            np.add.at(mov,ee_p[:,0],corr*(2*wa/ws)[:,None]); np.add.at(mov,ee_p[:,1],-corr*(2*wb/ws)[:,None])
            np.add.at(wsum,ee_p[:,0],1); np.add.at(wsum,ee_p[:,1],1)
            open3=open3+mov/np.maximum(wsum,1)[:,None]*0.9*wmov[:,None]
            delta_s=open3-start_s; dn_s=np.linalg.norm(delta_s,axis=1,keepdims=True)
            open3=start_s+delta_s*np.minimum(1.0,float(os.environ.get('PROJ9_CAP_MM','5.0'))/1000.0/np.maximum(dn_s,1e-9))
        print(pose,"v9 proj-subdiv maxmove mm",round(float(np.linalg.norm(open3-start_s,axis=1).max())*1000,2))
        print(pose,"v9 shaping max mm",round(float(np.linalg.norm(shaping,axis=1).max())*1000,2),
              "boundary chamfer mids",int(bsel.sum()),"ml_pre",ml_pre)
        v9_info={"subdiv_levels":int(os.environ.get("SUBDIV_LEVELS","1")),"sel_tris":int(v9_sel_total),
                 "midpoints":int(v9_mid_total),"boundary_midpoints":int(boundary_mid.sum()),
                 "chamfer_mids":int(bsel.sum()),"tris_total":int(len(idx3)),
                 "shaping_max_mm":round(float(np.linalg.norm(shaping,axis=1).max())*1000,2),
                 "max_local_pre_subdiv":ml_pre}
        nb=vertex_normals(base3,idx3); no=vertex_normals(open3,idx3)
        # suavizacao leve normais abertas na regiao
        e3=np.unique(np.sort(np.vstack([idx3[:,[0,1]],idx3[:,[1,2]],idx3[:,[2,0]]]),axis=1),axis=0)
        e32=np.vstack([e3,e3[:,::-1]])
        maskv=np.zeros(total,bool); maskv[:len(v)]=m>0.05
        for vi,di in dup.items(): maskv[di]=m[vi]>0.05
        maskv[nv:]=True
        A3=adj_norm(e32,total)
        for _ in range(2):
            avg=A3@no
            no[maskv]=no[maskv]+0.35*(avg[maskv]-no[maskv])
            no/=np.maximum(np.linalg.norm(no,axis=1,keepdims=True),1e-12)
        for _ in range(10):
            avg=A3@no
            no[nv:]=no[nv:]+0.5*(avg[nv:]-no[nv:])
            no/=np.maximum(np.linalg.norm(no,axis=1,keepdims=True),1e-12)
        # v6: normais dos domos suavizadas local (placa->highlight redondo)
        dome_mask=np.zeros(total,bool); dome_mask[:nv]=(dome_f>0.25)
        for _ in range(int(os.environ.get("NORM_DOME_K","10"))):
            avg=A3@no
            no[dome_mask]=no[dome_mask]+0.5*(avg[dome_mask]-no[dome_mask])
            no/=np.maximum(np.linalg.norm(no,axis=1,keepdims=True),1e-12)
        flap_mask=np.zeros(total,bool); flap_mask[:nv]=(flap_f>0.25)
        for _ in range(6):
            avg=A3@no
            no[flap_mask]=no[flap_mask]+0.5*(avg[flap_mask]-no[flap_mask])
            no/=np.maximum(np.linalg.norm(no,axis=1,keepdims=True),1e-12)
        # v9 normais suaves autoradas: domo -> normal analitica do
        # elipsoide (highlight redondo mesmo onde o casaco corta);
        # flap -> plano inclinado suave (some faceta do quadrado)
        xyz_o2=frame_xyz(open3); xo2,yo2,zo2=xyz_o2[:,0],xyz_o2[:,1],xyz_o2[:,2]
        core=(dome_w>0.7)
        zc=float(np.median(zo2[core])-0.085) if core.any() else 0.09
        grad=np.stack([np.sign(xo2)*(np.abs(xo2)-0.062)/0.072**2,(yo2-0.005)/0.095**2,(zo2-zc)/0.090**2],1)
        grad/=np.maximum(np.linalg.norm(grad,axis=1,keepdims=True),1e-9)
        n_ell=grad[:,0:1]*lat+grad[:,1:2]*up+grad[:,2:3]*post
        bw=float(os.environ.get("NORM_ELL","0.45"))*dome_w*np.maximum(no@post,0)
        no=no*(1-bw[:,None])+n_ell*bw[:,None]
        n_flap=(0.85*post+0.35*up); n_flap/=np.linalg.norm(n_flap)
        bw2=float(os.environ.get("NORM_FLAP","0.30"))*flap_w
        no=no*(1-bw2[:,None])+n_flap[None,:]*bw2[:,None]
        no/=np.maximum(np.linalg.norm(no,axis=1,keepdims=True),1e-12)
        print(pose,"v9 normais elipsoide zc mm",round(zc*1000,1),"bw max",round(float(bw.max()),2))
        nd=no-nb
        quiet=np.zeros(total,bool); quiet[:len(v)]=(m<0.001); nd[quiet]=0
        def region_stats(mask_e):
            ee=np.vstack([idx3[:,[0,1]],idx3[:,[1,2]],idx3[:,[2,0]]])
            l0=np.linalg.norm(base3[ee[:,0]]-base3[ee[:,1]],axis=1)
            l1=np.linalg.norm(open3[ee[:,0]]-open3[ee[:,1]],axis=1)
            ratio=np.abs(l1-l0)/np.maximum(l0,1e-9); sel=mask_e(ee)
            return [round(float(ratio[sel].max()),3),round(float(np.percentile(ratio[sel],95)),3),int(sel.sum())]
        ml_all=region_stats(lambda ee: maskv[ee[:,0]]|maskv[ee[:,1]])
        ml_outer=region_stats(lambda ee: ((kind[ee]!=1).all(1))&(maskv[ee[:,0]]|maskv[ee[:,1]]))
        ml_wall=region_stats(lambda ee: (kind[ee]==1).any(1))
        central=taper>0.9
        rim_x={s:np.array([(open2[rim_id(s,ci)]-c)@lat for ci in range(len(chain))]) for s in [1,-1]}
        gap=np.abs(rim_x[1]-rim_x[-1])
        dxo=disp2[:len(v)]@lat
        band=(np.abs(x)>0.008)&(np.abs(x)<0.05)&(z>0.05)&(np.abs(y-0.01)<0.06)
        def boundary(tris):
            ee=np.sort(np.vstack([tris[:,[0,1]],tris[:,[1,2]],tris[:,[2,0]]]),axis=1)
            u,cnt=np.unique(ee,axis=0,return_counts=True); return int((cnt==1).sum())
        face=np.abs(disp2[:len(v)][y>0.25]).max() if (y>0.25).any() else 0
        xo=(open2[:len(v)]-c)@lat; yo=(open2[:len(v)]-c)@up; zo=(open2[:len(v)]-c)@post
        dome_sel=(np.abs(xo)>0.03)&(np.abs(xo)<0.075)&(np.abs(yo-0.01)<0.05)
        stats={"pose":pose,"D_mm":int(D*1000),"chain_n":int(len(chain)),
          "split_verts":len(split_verts),"strip_tris":int(len(strip_tris)),"verts_total":int(total),
          "max_local_all":ml_all,"max_local_outer":ml_outer,"max_local_wall":ml_wall,
          "fenda_rim_mm":[round(float(np.abs(rim_x[1][central]).min())*1000,1),round(float(np.abs(rim_x[-1][central]).min())*1000,1)],
          "gap_central_mm":[round(float(gap[central].min())*1000,1),round(float(gap[central].max())*1000,1)],
          "gap_pontas_mm":[round(float(gap[0])*1000,1),round(float(gap[-1])*1000,1)],
          "canal_banda_mm":round(float(np.abs(dxo[band]).mean())*2000,1),
          "dome_zmax_mm":round(float(zo[dome_sel].max())*1000,1),
          "rim_z_central_mm":round(float(np.median([(open2[rim_id(1,ci)]-c)@post for ci in range(len(chain)) if central[ci]]))*1000,1),
          "boundary_old":boundary(idx),"boundary_v9":boundary(idx3),
          "min_dz_mm":round(float((disp2@post).min())*1000,3),
          "max_dx_mm":round(float(np.abs(dxo).max())*1000,1),
          "face_delta_max_mm":round(float(face)*1000,4),
          "wall_depth_mm":cfg["depth"]*1000,"infl_mm":cfg["infl"]*1000,
          "taper_pontas":[round(float(taper[0]),3),round(float(taper[-1]),3)],
          "slit_topo_mm":round(float((y[chain[-1]]-y[chain[max(0,len(chain)-1-int(np.argmax(gap[::-1]>=0.016)))]])*1000),1),
          "parede_topo_mm":round(cfg["depth"]*(0.02+0.98*float(taper[-1])**1.6)*1000,2)}
        stats.update(v9_info)
        ee=np.unique(np.sort(np.vstack([idx3[:,[0,1]],idx3[:,[1,2]],idx3[:,[2,0]]]),axis=1),axis=0)
        l0=np.linalg.norm(base3[ee[:,0]]-base3[ee[:,1]],axis=1); l1=np.linalg.norm(open3[ee[:,0]]-open3[ee[:,1]],axis=1)
        ratio=np.abs(l1-l0)/np.maximum(l0,1e-9); sel=maskv[ee[:,0]]|maskv[ee[:,1]]
        rr=open3-c; xyz=np.stack([rr@lat,rr@up,rr@post],1)*1000
        for j in np.argsort(-np.where(sel,ratio,0))[:16]:
            a,b=ee[j]; print(f"  worst ratio{ratio[j]:.3f} l0={l0[j]*1000:.2f} l1={l1[j]*1000:.2f} a{a} xyz{xyz[a].round(0)} b{b} xyz{xyz[b].round(0)} wall={a>=nv or b>=nv}")
        print(json.dumps(stats))
        all_stats[f"{pose}_d{int(D*1000)}"]=stats
        strip_spec=[{"chain_vi":srec["chain_vi"],"side":srec["side"],"loop":srec["loop"],"row":srec["row"],
          "base_offset":(base3[srec["id"]]-v[srec["chain_vi"]]).round(6).tolist()} for srec in strip]
        spec={"pose":pose,"D_mm":int(D*1000),
          "frame":{"c":c.tolist(),"lat":lat.tolist(),"post":post.tolist(),"up":up.tolist()},
          "delta":(open3-base3).round(6).tolist(),"normal_delta":nd.round(6).tolist(),
          "split_verts":split_verts,"butt_tris":np.where(butt)[0].tolist(),
          "butt_sign":[1 if cen[t,0]>=0 else -1 for t in np.where(butt)[0]],
          "chain":chain.tolist(),"strip_verts":strip_spec,
          "strip_tris":strip_tris.tolist(),"stats":stats,
          "src_ids":[int(t) for t in src_ids],"attr_bary":attr_bary,
          "base_offsets":(base3-v[np.array(src_ids)]).round(6).tolist(),
          "tris_v9":idx3.tolist(),"v9_info":v9_info}
        if os.environ.get("WRITE")=="1":
            json.dump(spec,open(f"{OUT}/spec_{pose}_d{int(D*1000)}.json","w"))
json.dump(all_stats,open(f"{OUT}/stats_v9.json","w"),indent=1)
print("OK")
