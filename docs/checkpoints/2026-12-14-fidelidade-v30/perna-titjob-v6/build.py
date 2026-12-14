#!/usr/bin/env python3
"""02_build comp: tabela de decisao mix+ext vs tor/quad F5/F10 a partir das
metricas pinadas das duas frentes + probes (peca/maos/peito). Sem Godot novo,
sem geometria nova. Copia renders usados p/ renders/ (hash no manifesto)."""
import hashlib, json, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent; SCR = BASE.parent
V5 = SCR/"perna-titjob-v5-2026-12-14"; AP = SCR/"perna-titjob-aplicacao-v5-2026-12-14"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
fontes = json.loads((BASE/"out/fontes.json").read_text())["fontes_sha256"]
assert fontes["v5/out/metricas.json"] == sha(V5/"out/metricas.json")
assert fontes["aplicacao-v5/out/metricas.json"] == sha(AP/"out/metricas.json")
m5 = json.loads((V5/"out/metricas.json").read_text())
ap = json.loads((AP/"out/metricas.json").read_text())

def probe(root, tag):
    d = json.loads((root/f"probe_{tag}.json").read_text())[tag]
    num = lambda s: [float(x) for x in re.findall(r"-?\d+\.\d+", s)]
    return {"hidden_n": len(d["hidden"]), "hidden": d["hidden"],
            "body_010_visivel": any(x.startswith("body_010") for x in d["visible_meshes"]),
            "chest": num(d["chest"]), "hand_l": num(d["hand_l"]), "hand_r": num(d["hand_r"]),
            "penis_pos": num(d["penis_pos"]), "bbox_lo": num(d["bbox_lo"])}

def rota(nome, fonte, var, tag, root, externos, extra=None):
    v = var
    r = {"rota": nome, "fonte": fonte, "tag_render": tag, "externos": externos,
         "pe_y_min_m": v["pe_y_min"], "pe_n_y_lt0": v["pe_n_y_lt0"],
         "calcanhar_y_min_m": v["calcanhar_y_min"], "dedos_y_min_m": v["dedos_y_min"],
         "perna_p99": v["perna"]["p99"], "perna_max": v["perna"]["max"],
         "virilha_p99": v["virilha"]["p99"], "virilha_max": v["virilha"]["max"],
         "largura_perna_m": v["largura_perna_m"], "pitch_pe_deg": v["pitch_pe_deg"],
         "juntas_L": v["juntas_L"], "disp_peito_vs_sem_mm": v.get("disp_peito_vs_sem_mm"),
         "probe": probe(root, tag)}
    if extra: r.update(extra)
    r["portoes"] = {"perna_p99_le165": r["perna_p99"] <= 1.65,
                    "virilha_max_lt3": r["virilha_max"] < 3,
                    "nenhuma_aresta_perna_gt6": r["perna_max"] <= 6,
                    "pe_sem_penetrar": r["pe_y_min_m"] >= 0 and r["pe_n_y_lt0"] == 0}
    return r

rotas = {
 "F5_mix_ext_acompanha": rota("F5 mix raiz+7,86 tor-8, peca/maos sobem dy","v5 contato",
   m5["F5_cauda0.0_mix"],"M_f5mix_extsobe",V5,"acompanham +7,86mm",
   {"dy_raiz_mm":7.86,"diamante":m5["F5_cauda0.0_mix"]["diamante"]}),
 "F5_tor": rota("F5 tornozelo -12,64deg (aplicacao-v5)","aplicacao-v5",ap["F5_tor"],
   "E_f5tor",AP,"fixos (peito disp 0)",{"deg_tornozelo":ap["F5_tor"]["deg_tornozelo"]}),
 "F5_quad": rota("F5 quadril -6,79deg (aplicacao-v5, metrica; sem render proprio)","aplicacao-v5",
   ap["F5_quad"],"E_f5quadtor",AP,"fixos (peito disp 0)",{"deg_quadril":ap["F5_quad"]["deg_quadril"],
   "nota_render":"render da linha quad F5 = quadtor (tag E_f5quadtor); quad puro so metrica"}),
 "F5_quadtor": rota("F5 quadril -3,40 + tornozelo -6,45deg (aplicacao-v5)","aplicacao-v5",
   ap["F5_quadtor"],"E_f5quadtor",AP,"fixos (peito disp 0)",
   {"deg_quadril":ap["F5_quadtor"]["deg_quadril"],"deg_tornozelo":ap["F5_quadtor"]["deg_tornozelo"]}),
 "F10_mix_ext_acompanha": rota("F10 mix raiz+30,13 tor-8, peca/maos sobem dy","v5 contato",
   m5["F10_cauda0.0_mix"],"M_f10mix_extsobe",V5,"acompanham +30,13mm",
   {"dy_raiz_mm":30.13,"diamante":m5["F10_cauda0.0_mix"]["diamante"]}),
 "F10_tor": {"rota":"F10 tornozelo puro","atinge_alvo":False,
   "nota":"curva tornozelo F10 nao atinge pe_y_min alvo (aplicacao-v5 F10_tor atinge_alvo=false); via inexistente em F10"},
 "F10_quad": rota("F10 quadril -11,04deg (aplicacao-v5)","aplicacao-v5",ap["F10_quad"],
   "E_f10quad",AP,"fixos (peito disp 0)",{"deg_quadril":ap["F10_quad"]["deg_quadril"]}),
 "F10_quad75tor": rota("F10 quadril -8,28 + tornozelo -7,34deg (aplicacao-v5)","aplicacao-v5",
   ap["F10_quad75tor"],"E_f10quad75tor",AP,"fixos (peito disp 0)",
   {"deg_quadril":ap["F10_quad75tor"]["deg_quadril"],"deg_tornozelo":ap["F10_quad75tor"]["deg_tornozelo"]}),
}
# caudas: pe/portoes por rota compensada (dose cauda de Lucas)
caudas = {}
for nome, src, pref in [("F5_mix",m5,"F5_cauda{}_mix"),("F10_mix",m5,"F10_cauda{}_mix")]:
    caudas[nome] = {c: {"pe_y_min":src[pref.format(c)]["pe_y_min"],
                        "perna_p99":src[pref.format(c)]["perna"]["p99"],
                        "virilha_max":src[pref.format(c)]["virilha"]["max"]} for c in ("0.0","0.5","1.0")}
for nome in ("F5_tor","F5_quad","F5_quadtor","F10_quad","F10_quad75tor"):
    caudas[nome] = {}
    for suf,c in [("","0"),("_cauda0.5","0.5"),("_cauda1","1")]:
        v = ap[nome+suf]
        caudas[nome][c] = {"pe_y_min":v["pe_y_min"],"perna_p99":v["perna"]["p99"],
                           "virilha_max":v["virilha"]["max"]}

out = {"nota":"comp de metricas pinadas; cauda0 render; stack0 rotula1 legfix0 canela1; doses Lucas nao presumidas",
 "coordenacao":"aplicacao-v5 viva ao pinar, nao duplicada/re-renderizada; nadegas/pelve vivas nao empilhadas; sem Godot novo",
 "alvo_pe_y_min_m":0.0046, "glb_p5_sha256":"6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba",
 "rotas":rotas, "caudas":caudas,
 "diamante":"invariante a via/dose/cauda (v5 contato): F5 vao085-095=0,042 F10=0,032m, 16 tris cruzam linha media; receita pelve, nao compensacao",
 "externos":"mix exige peca/maos acompanhando dy (probe chest/hand/penis sobem dy exato); tor/quad externos fixos com peito disp 0"}
(BASE/"out").mkdir(exist_ok=True); (BASE/"renders").mkdir(exist_ok=True)
(BASE/"out/metricas.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
receita = {"decisao_lucas":["dose P3long5 x P3long10","cauda 0/0,5/1","via: mix+externos acompanhando x tornozelo/quadril",
  "stack/rotula/legfix/comp"],
 "se_mix":"integrar dict mix + ext_dy (peca/maos sobem dy) juntos; F5 dy=7,86mm F10 dy=30,13mm",
 "se_tor_quad":"integrar dict tor/quad/quadtor/quad75tor da aplicacao-v5; externos fixos; F10 sem via tornozelo puro",
 "diamante":"frente pelve (geometria/desenho externo autorado centro), fora desta decisao"}
(BASE/"out/receita_decisao.json").write_text(json.dumps(receita,indent=1,ensure_ascii=False)+"\n")
for root,tag in [(V5,"M_f5mix_extsobe"),(V5,"M_f10mix_extsobe"),(AP,"E_f5tor"),
                 (AP,"E_f5quadtor"),(AP,"E_f10quad"),(AP,"E_f10quad75tor")]:
    for view in ("front","profile","groin","gripclose","f080close","quarter"):
        shutil.copyfile(root/"renders"/f"{tag}_{view}.png", BASE/"renders"/f"{tag}_{view}.png")
shutil.copyfile(V5/"v30_f080.png", BASE/"v30_f080.png")
print("rotas:", len(rotas), "renders copiados: 36")
