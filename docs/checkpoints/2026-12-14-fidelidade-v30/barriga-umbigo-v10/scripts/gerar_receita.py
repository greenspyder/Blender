#!/usr/bin/env python3
"""02_receita v10: verificacao re-medida da v9 fechada + receita
unificado/pelve/circulo re-medivel. Nao empilha GLB vivo, nao renderiza."""
import hashlib, json
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
V9 = BASE.parent / "barriga-umbigo-v9-2026-12-14"
CLAUSE = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
          "pose/enquadramento do vídeo ou declarar sem equivalente direto; "
          "print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.")
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
receita_v9 = json.loads((V9 / "receita_unificacao.json").read_text())
ml = json.loads((V9 / "max_local.json").read_text())
probe = json.loads((V9 / "probe_godot.json").read_text())
build = json.loads((V9 / "metricas_build_v9.json").read_text())
manifesto_v9 = json.loads((V9 / "manifesto.json").read_text())

mat = {k: v["max_local"] for k, v in ml["pares"].items()
       if any(s in k for s in ("zMmask", "zMblend"))}
hide = {}
for var, poses in probe.items():
    hide[var] = {
        "poses": len(poses),
        "body_010_ocultos": sum(1 for e in poses.values()
                                for h in e.get("hidden", []) if h.startswith("body_010")),
        "dress_001_panties_001_ocultos": sum(
            1 for e in poses.values() for h in e.get("hidden", [])
            if h.startswith(("dress_001", "panties_001")))}
divergentes = []
for f in manifesto_v9["arquivos"]:
    p = Path(f["path"])
    if not p.exists() or sha(p) != f["sha256"]:
        divergentes.append({"path": f["path"], "sha256_manifesto": f["sha256"],
                            "sha256_disco": sha(p) if p.exists() else None})
zM = build["zM"]
verificacao = {
 "clausula": CLAUSE,
 "v9_fechamento": {
   "mecanismo": "finalizar.py (metricas+manifesto) + mark 06_relatorio + run; "
                "checkpoint.json/DONE nunca editados a mao",
   "plan_final": "concluida: DONE e todas as saidas conferem (6/6 skip hash)",
   "manifesto_v9_arquivos": len(manifesto_v9["arquivos"]),
   "manifesto_v9_divergentes_pos_mark": divergentes,
   "nota_divergencia": "unica divergencia esperada: checkpoint.json hasheado no "
     "manifesto ANTES do mark (8d07cd2e...); DONE carrega o hash pos-mark "
     "(58a70362...). Nao e corrupcao; manifesto v10 exclui checkpoint/eventos."},
 "zM_medidas_reconferidas": {
   "deficit_corda_y1.14_1.24_em_y1.22_mm": zM["convexidade_perfil"]["deficit_corda_1.14_1.24_em_y1.22_mm"],
   "pinca_vs_costela_y1.24_mm": zM["convexidade_perfil"]["pinca_vs_costela_y1.24_mm"],
   "minimo_local_y1.22_menos_y1.24_mm": zM["convexidade_perfil"]["minimo_local_y1.22_menos_y1.24_mm"],
   "disp_domo_H16_z_gt_105mm_mm": zM["disp_domo_H14_y_gt_1.24_z_gt_105mm_max_mm"],
   "disp_y_gt_1.28_mm": zM["disp_y_gt_1.28_max_mm"],
   "disp_y_menor_0.99_pelve_mm": zM["disp_y_menor_0.99_max_mm"],
   "gap_corpo_menos_patch_mm": zM["gap_corpo_menos_patch_mm"],
   "glb_zM_sha256": zM["sha256"], "glb_zMmask_sha256": build["zMmask"]["sha256"],
   "glb_zMblend_sha256": build["zMblend"]["sha256"]},
 "max_local": {"gate": ml["gate"], "max_geral": max(v["max_local"] for v in ml["pares"].values()),
               "materiais_max": max(mat.values()), "materiais_pares": len(mat)},
 "hide_probe": hide,
 "hide_normativo": "somente dress_001*+panties_001*; nunca body_010*; "
                   "DIAG body_010 oculto separado e rotulado (diag_zM), D2 pendente",
}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/verificacao_v9.json").write_text(
    json.dumps(verificacao, indent=1, ensure_ascii=False) + "\n")

receita = {
 "clausula": CLAUSE,
 "frente": "barriga-umbigo-v10 fechamento+receita (scratch, sem integracao/commit/push; "
           "ROSE/Hibana 0.0.10, NAO 0.2; dose zD/zM/zE e D2 decisao do Lucas)",
 "base_fechada_v9": {
   "relatorio_sha256": "9c2993c28bbf7b5491eafdddcc3e7616abe8a3f6dfcc21a356cd859b4ba4f324",
   "folha_decisao_sha256": "7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
   "folha_zoom_sha256": "cb0dddb76dc069c157958e63e402cb549c23c17ecb85edabb34a4b742590a4a2",
   "folha_8poses_sha256": "e0b713a16b1a67e21599fdfa768c9496a801651d4b3c50a9d211372a1f5364b8",
   "receita_v9_sha256": "581e94e67f31504f326d39c4609565925e16978a1faf55418118f54c424472ba",
   "checkpoint_pos_fechamento_sha256": "58a7036238dfce2a4d7d3e344934272072d753f4ef971a8e25f01def1636c881",
   "manifesto_v9_sha256": "f58c09ff77ddb379121515bdcbddaba6a0b0ee3b5b43bc2d1cd4ee24d815d338"},
 "campo_e_patch_v9": receita_v9,
 "dose_trio_estado": {
   "zM": "intermediaria: deficit corda 1,3mm (zD 2,0 / zE 0,5), pinca vs costela "
         "+0,6mm (zD +1,6 / zE -2,2), sem cintura larga/hourglass, umbigo "
         "intermediario (px escuros base 641 entre 540/770; titjob 521 entre 441/634)",
   "decisao": "zD x zM x zE NAO decidida - Lucas; nenhuma dose presumida nesta receita"},
 "material": "OPAQUE candidato (BLEND eliminado: mesma geometria, max_local "
             "materiais <=0,0045 gate 0,30; escreve profundidade, sem ordenacao "
             "transparente vs peca/maos/casaco). MASK 0,35 e BLEND so controle.",
 "guardas_inviolaveis": [
   "peito H16 perfeito: disp domo z>105mm = 0,0mm e y>1,28 = 0,0mm; nao iterar; bico tL fora; vestido ok",
   "pelve y<0,99 disp 0,0mm; decal pelve intocado",
   "hide normativo somente dress_001*+panties_001*, nunca body_010*; DIAG rotulado",
   "prioridades do Lucas (perna/bracos/maos/rosto/circulo) nao sao tocadas por esta frente"],
 "unificado_re_medir": [
   "aplicar campo sobre base posada do unificado e RE-MEDIR (nao transplantar numeros zM): "
   "arco z_centro y1,10-1,24; minimo local y1,22-y1,24; deficit corda 1,14-1,24 em y1,22; "
   "pinca cintura vs costela y1,24; disp domo z>105mm; disp y<0,99; gap patch; "
   "max_local perfil normativo (limite D2 casaco); flips; px escuros umbigo base/titjob",
   "sulco do unificado sobrepoe o vale: conferir se convexidade sobrevive antes de ajustar dose",
   "material OPAQUE nao adiciona BLEND novo a ordenacao; conferir hide/ordenacao com decal pelve"],
 "pelve_re_medir": [
   "y<0,99 disp0 na base unificada; gap decal por pose; ordenacao opaco x decal; "
   "leitura externa vagina/anus no render sem roupa (forma existe modelada; canal interno e trabalho futuro)"],
 "circulo_preto": {
   "nesta_base": "ausente em uB/zM (folha decisao+zoom olhadas: so fenda vertical pequena, "
                 "sem mancha circular escura; sem textura/COLOR_0/AO/prim circular na barriga)",
   "objeto_real": "mancha da base cage+squeeze v26, frente propria do circulo; "
                  "ajustar patch/campo da barriga NAO corrige aquela mancha",
   "ao_unificar": "conferir se a mancha sobrevive na base unificada ANTES de qualquer "
                  "correcao; nao empilhar GLB vivo nem correcao presumida"},
 "decisoes_abertas": ["dose zD x zM x zE (Lucas)", "D2 casaco oculto (Lucas)",
                      "integracao/PC/S25 (Lucas/PC/S25 portao final)"],
}
(BASE / "receita_unificado_pelve_circulo.json").write_text(
    json.dumps(receita, indent=1, ensure_ascii=False) + "\n")
print("receita ok; materiais_max", max(mat.values()),
      "manifesto_v9_divergentes", len(divergentes))
