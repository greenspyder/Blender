#!/usr/bin/env python3
"""V24 a partir da v23 (dose0,30)/v23a(dose0,60) preservadas.
Residuo v23: bojo chapado/banding abaixo da v19 fechados, branco
conta 3,35/ponta 1,82 no meio do alvo; residuo: branco BOCA
0,41->0,52 (+0,11, filetes orais chapados na ROI da boca) e cum
streaks mais brancas (barriga 7,02->7,16, close changed 1,00%).
Causa: conta+filete chapados/unshaded sao COMPARTILHADOS entre
ponta/conta (onde o branco e alvo), raiz oral junto a boca e
filetes/contas do cum no tronco (onde o branco extra e residuo).
V24/v24a (geometria/doses/depth/cap/cum bake v12b EXATOS da v23;
reacao NAO por evento de fluido; gozar dentro vagina/boca estado
do loop com gravidade/poca/estrias inalterados) - DESACOPLAR:
- Filete ORAL: atenuacao longitudinal so na RAIZ (f pequeno, junto
  ao cap/boca): lum *= 1-ROOT_ATT*(1-smoothstep(0,04,ROOT_END,f));
  em f>=ROOT_END o filete e EXATO v23 (ponta/conta preservadas).
  Alfa/rosy/raio/taper/neckings/sway intactos (volume nao muda).
- Filete CUM (nao-oral, _oral_mode=false): lum *= 1-CUM_TUBE_ATT
  constante (banding escala junto, nao sobe).
- Conta CUM (nao-oral): albedo escalado por CUM_BEAD_SCALE sobre
  o 0,99 da v23; conta ORAL exata v23 (branco conta preservado).
- Cap/patch/pool/drip intocados.
Uso calib: edit_v24.py [ROOT_ATT ROOT_END CUM_TUBE_ATT CUM_BEAD_SCALE]
"""
import sys
from pathlib import Path
B = Path.home() / "workspace/scratch/fluido-v24-2026-12-14"
args = sys.argv[1:5] + ["0.140", "0.35", "0.060", "0.955"]  # default FINAL calib v24k1 (recuperacao pos-drain)
ROOT_ATT, ROOT_END, CUM_TUBE_ATT, CUM_BEAD_SCALE = (float(x) for x in args[:4])
assert 0.0 <= ROOT_ATT < 0.30 and 0.1 < ROOT_END < 0.9
assert 0.0 <= CUM_TUBE_ATT < 0.20 and 0.85 < CUM_BEAD_SCALE <= 1.0
s = (B / "fluid_renderer_v23_base.gd").read_text()
def rep(old, new, n=1):
    global s
    c = s.count(old)
    assert c == n, (c, old[:140])
    s = s.replace(old, new)

rep('return 0.30 if _mode in ["v14", "v15", "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23"] else (0.60 if _mode in ["v14a", "v15a", "v16a", "v17a", "v18a", "v19a", "v20a", "v21a", "v22a", "v23a"] else 0.0)',
    'return 0.30 if _mode in ["v14", "v15", "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23", "v24"] else (0.60 if _mode in ["v14a", "v15a", "v16a", "v17a", "v18a", "v19a", "v20a", "v21a", "v22a", "v23a", "v24a"] else 0.0)')
n = s.count('"v23a"]')
s = s.replace('"v23a"]', '"v23a", "v24", "v24a"]')
print("listas estendidas:", n)
rep('var _mode := "v23"', 'var _mode := "v24"')
rep('"v23": "v12b", "v23a": "v12b"}',
    '"v23": "v12b", "v23a": "v12b", "v24": "v12b", "v24a": "v12b"}')
rep('"v23":0.66,"v23a":0.63,', '"v23":0.66,"v23a":0.63,"v24":0.66,"v24a":0.63,')
rep('"v23":0.32,"v23a":0.29,', '"v23":0.32,"v23a":0.29,"v24":0.32,"v24a":0.29,')
rep('"v23":0.05,"v23a":0.04,', '"v23":0.05,"v23a":0.04,"v24":0.05,"v24a":0.04,')

# ---- cor do filete v24: formula v23 exata x atenuacao desacoplada
rep("""func _tube_color_v10(f: float, k: int, sides: int) -> Color:
\tif _mode in ["v23", "v23a", "v24", "v24a"]:""",
    f"""func _tube_color_v10(f: float, k: int, sides: int) -> Color:
\tif _mode in ["v24", "v24a"]:
\t\t# v24 filete: formula v23 EXATA (piso 0,875 hl 0,095
\t\t# pow0,9, long 0,94, alfa/rosy v23) x atenuacao
\t\t# desacoplada: ORAL so na raiz f<{ROOT_END} (branco boca
\t\t# recua, ponta/conta exatas v23); CUM constante
\t\t# {CUM_TUBE_ATT} (streaks do tronco recuam sem banding).
\t\tvar ang24 := TAU * float(k) / float(sides)
\t\tvar s24 := sin(ang24)
\t\tvar hl24 := pow(maxf(s24, 0.0), 0.9)
\t\tvar long24 := lerpf(1.0, 0.94, pow(f, 1.2))
\t\tvar att24 := (1.0 - {ROOT_ATT} * (1.0 - smoothstep(0.04, {ROOT_END}, f))) if _oral_mode else (1.0 - {CUM_TUBE_ATT})
\t\tvar lum24 := (0.875 + 0.020 * smoothstep(-1.0, 1.0, s24) + 0.095 * hl24) * long24 * att24
\t\tlum24 = clampf(lum24 + 0.0012 * sin(float(k) * 1.3 + f * 60.0), 0.34, 0.99)
\t\tvar edge24 := pow(1.0 - absf(s24), 2.0)
\t\tvar alpha24 := lerpf(0.99, 0.95, pow(f, 1.5)) * (1.0 - 0.10 * edge24)
\t\tvar rosy24 := 0.016 * edge24 * (0.7 + 0.6 * _dose14())
\t\treturn Color(minf(lum24 * (1.0 + rosy24), 0.99),
\t\t\tlum24 * (1.0 - 0.35 * rosy24),
\t\t\tlum24 * (1.0 - 0.60 * rosy24), alpha24)
\tif _mode in ["v23", "v23a"]:""")

# ---- conta v24: oral exata v23; cum albedo escalado (apos ramo v23)
rep("""\t\tm.cull_mode = BaseMaterial3D.CULL_BACK
\t\tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
\treturn m""",
    f"""\t\tm.cull_mode = BaseMaterial3D.CULL_BACK
\t\tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
\tif _mode in ["v24", "v24a"] and not _oral_mode:
\t\t# v24 conta do cum/tronco: albedo x{CUM_BEAD_SCALE} sobre
\t\t# o 0,99 da v23 (streaks recuam); conta oral intocada.
\t\tvar dose_b24 := _dose14()
\t\tm.albedo_color = Color(0.99 * {CUM_BEAD_SCALE}, (0.99 - 0.005 - 0.004 * dose_b24) * {CUM_BEAD_SCALE}, (0.99 - 0.003 - 0.006 * dose_b24) * {CUM_BEAD_SCALE}, 0.99)
\treturn m""")

(B / "fluid_renderer_v24.gd").write_text(s)
(B / "proj/ui/menu_v2/fluid_renderer.gd").write_text(s)
print("ok ROOT_ATT", ROOT_ATT, "ROOT_END", ROOT_END,
      "CUM_TUBE_ATT", CUM_TUBE_ATT, "CUM_BEAD_SCALE", CUM_BEAD_SCALE)
