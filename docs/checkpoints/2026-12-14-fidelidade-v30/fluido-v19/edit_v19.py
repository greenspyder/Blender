#!/usr/bin/env python3
"""V19 a partir da v18 (dose0,30)/v18a(dose0,60) preservadas.
Defeito v18: conta com volume/highlight melhorou, mas ainda
palida/redonda vs filetes alongados do V30, sombra rosada clara,
warm subiu (conta 0->1,93/3,23; ponta 3,66->4,30/5,53).
V19/v19a (doses/depth/cap/cum bake v12b preservados):
- CONTA TEARDROP PENDENTE (gravidade): malha propria deforma a
  esfera unitaria - pescoço afunilado e estendido no polo -y
  (raiz, liga no filete), bojo arredondado no polo +y (ponta de
  baixo), alongamento assimetrico. Menos esferica, filete+conta
  leem um fio continuo com necking antes da gota.
- FILETE com necking gravitacional: mergulho de raio perto da
  ponta (f~0,86) antes da conta + cor menos palida (base/sombra
  mais fundas, pico de highlight preservado, rosy de borda menor).
- SOMBRA TRANSLUCIDA EQUILIBRADA: sombra inferior mais funda e
  neutra (rosy cortado ~metade), alfa de borda/pescoco menor
  (espessura optica ->0), backlight neutro-rosado equilibrado.
  Branco conta alvo 3-4% sem estourar (v18 3,92/3,83 perto do teto).
Uso calib: edit_v19.py [BASE HL SHADOW EDGE ALB NECK ELONG TUBE_BASE TUBE_HL]
"""
import sys
from pathlib import Path
B = Path.home() / "workspace/scratch/fluido-v19-2026-12-14"
args = sys.argv[1:10] + ["0.962", "0.11", "0.44", "0.046", "0.978",
                         "0.58", "0.46", "0.625", "0.19"]
BASE, HL, SHADOW, EDGE, ALB, NECK, ELONG, TUBE_BASE, TUBE_HL = (
    float(x) for x in args[:9])
s = (B / "fluid_renderer_v18_base.gd").read_text()
def rep(old, new, n=1):
    global s
    c = s.count(old)
    assert c == n, (c, old[:120])
    s = s.replace(old, new)

n = s.count('"v18a"]')
s = s.replace('"v18a"]', '"v18a", "v19", "v19a"]')
print("listas estendidas:", n)
rep('var _mode := "v18"', 'var _mode := "v19"')
rep('"v18": "v12b", "v18a": "v12b"}',
    '"v18": "v12b", "v18a": "v12b", "v19": "v12b", "v19a": "v12b"}')
rep('"v18":0.66,"v18a":0.63,', '"v18":0.66,"v18a":0.63,"v19":0.66,"v19a":0.63,')
rep('"v18":0.32,"v18a":0.29,', '"v18":0.32,"v18a":0.29,"v19":0.32,"v19a":0.29,')
rep('"v18":0.05,"v18a":0.04,', '"v18":0.05,"v18a":0.04,"v19":0.05,"v19a":0.04,')
# doses preservadas: v19=0,30 v19a=0,60
rep('return 0.30 if _mode in ["v14", "v15", "v16", "v17", "v18"] else (0.60 if _mode in ["v14a", "v15a", "v16a", "v17a", "v18a", "v19", "v19a"] else 0.0)',
    'return 0.30 if _mode in ["v14", "v15", "v16", "v17", "v18", "v19"] else (0.60 if _mode in ["v14a", "v15a", "v16a", "v17a", "v18a", "v19a"] else 0.0)')

# ---- cache malha conta v19
rep("var _bead_mesh_v18_cache: ArrayMesh = null",
    "var _bead_mesh_v18_cache: ArrayMesh = null\nvar _bead_mesh_v19_cache: ArrayMesh = null")
rep('bead.mesh = _bead_mesh_v18() if _mode in ["v18", "v18a", "v19", "v19a"] else sm',
    'bead.mesh = _bead_mesh_v19() if _mode in ["v19", "v19a"] else (_bead_mesh_v18() if _mode in ["v18", "v18a"] else sm)')

# ---- filete oral: necking gravitacional antes da conta (v19)
rep("""\t\t\t\tr *= 1.0 + (0.04 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a"] else (0.10 if _mode in ["v14", "v14a", "v15", "v15a"] else 0.18)) * sin(f * 11.0 + float(i) * 2.1) * 4.0 * f * (1.0 - f)
\t\t\t\tradii.append(maxf(r, 0.0016))""",
    """\t\t\t\tr *= 1.0 + (0.04 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a"] else (0.10 if _mode in ["v14", "v14a", "v15", "v15a"] else 0.18)) * sin(f * 11.0 + float(i) * 2.1) * 4.0 * f * (1.0 - f)
\t\t\t\tif _mode in ["v19", "v19a"]:
\t\t\t\t\t# necking de gravidade: fio afina (pinch-off) logo
\t\t\t\t\t# antes do bojo da conta, sem encurtar o filete
\t\t\t\t\tvar pinch := exp(-pow((f - 0.865) / 0.075, 2.0))
\t\t\t\t\tr *= 1.0 - 0.34 * pinch
\t\t\t\tradii.append(maxf(r, 0.0016))""")

# ---- conta oral v19: bojo um pouco mais estreito (volume vai p/
# alongamento), comprimento mantido 1,24 (malha ja alonga)
rep('var br: float = radii_main[i] * (0.85 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a", "v19", "v19a"] else',
    'var br: float = radii_main[i] * (0.80 if _mode in ["v19", "v19a"] else (0.85 if _mode in ["v16", "v16a", "v17", "v17a", "v18", "v18a"] else')
# fecha o parenteses extra do br oral: linha termina com 0.86)))))))
rep('(1.02 if _mode in ["v9", "v9a", "v9b"] else 0.86)))))',
    '(1.02 if _mode in ["v9", "v9a", "v9b"] else 0.86))))))')

# ---- contas cum (v3 leak): malha alongada compensa len_factor
rep("_orient_bead(bead, pts[idx], tang, br, 2.1 if b == 2 else 1.7)",
    "_orient_bead(bead, pts[idx], tang, br, (1.55 if b == 2 else 1.30) if _mode in [\"v19\", \"v19a\"] else (2.1 if b == 2 else 1.7))")

# ---- cor do filete v19: menos palida, rosy menor (warm cai)
rep("""func _tube_color_v10(f: float, k: int, sides: int) -> Color:
\tif _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a"]:""",
    f"""func _tube_color_v10(f: float, k: int, sides: int) -> Color:
\tif _mode in ["v19", "v19a"]:
\t\t# v19 filete menos palido: base/sombra mais fundas, pico
\t\t# de highlight preservado (branco ponta nao estoura),
\t\t# borda rosada cortada (warm da v18 recua), dither igual.
\t\tvar ang19 := TAU * float(k) / float(sides)
\t\tvar s19 := sin(ang19)
\t\tvar hl19 := pow(maxf(s19, 0.0), 1.650)
\t\tvar long19 := lerpf(1.0, 0.88, pow(f, 1.2))
\t\tvar lum19 := ({TUBE_BASE} + 0.155 * smoothstep(-1.0, 1.0, s19) + {TUBE_HL} * hl19) * long19
\t\tlum19 = clampf(lum19 + 0.003 * sin(float(k) * 78.233 + f * 311.7), 0.32, 0.985)
\t\tvar edge19 := pow(1.0 - absf(s19), 2.0)
\t\tvar alpha19 := lerpf(0.97, 0.82, pow(f, 1.5)) * (1.0 - 0.260 * edge19)
\t\tvar rosy19 := 0.034 * edge19 * (0.7 + 0.6 * _dose14())
\t\treturn Color(minf(lum19 * (1.0 + rosy19), 0.99),
\t\t\tlum19 * (1.0 - 0.35 * rosy19),
\t\t\tlum19 * (1.0 - 0.60 * rosy19), alpha19)
\tif _mode in ["v17", "v17a", "v18", "v18a", "v19", "v19a"]:""")

# ---- malha conta v19 teardrop + vertex color equilibrada
rep("func _bead_mat_v10() -> StandardMaterial3D:",
    f"""func _bead_mesh_v19() -> ArrayMesh:
\t# Conta TEARDROP PENDENTE (v19): esfera unitaria deformada -
\t# pescoco afunilado/estendido no polo -y (raiz no filete),
\t# bojo redondo no polo +y (ponta de baixo, gravidade),
\t# alongamento assimetrico. Vertex color: highlight localizado
\t# mais focado, sombra inferior mais funda e NEUTRA (rosy da
\t# v18 cortado), alfa menor na borda/pescoco (translucidez).
\tif _bead_mesh_v19_cache != null:
\t\treturn _bead_mesh_v19_cache
\tvar segs := 72
\tvar rings := 56
\tvar hl_dir := Vector3(-0.34, -0.52, -0.78).normalized()
\tvar dose_v := _dose14()
\tvar st := SurfaceTool.new()
\tst.begin(Mesh.PRIMITIVE_TRIANGLES)
\tvar grid: Array = []
\tfor ri in rings + 1:
\t\tvar phi := PI * float(ri) / float(rings)
\t\tvar row: Array = []
\t\tfor si in segs + 1:
\t\t\tvar th := TAU * float(si) / float(segs)
\t\t\tvar nv := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
\t\t\tvar neck := 1.0 - smoothstep(-0.92, -0.05, nv.y)
\t\t\tvar bulge := smoothstep(0.0, 0.72, nv.y) * (1.0 - smoothstep(0.72, 1.0, nv.y))
\t\t\tvar xz := (1.0 - {NECK} * pow(neck, 1.35)) * (1.0 + 0.07 * bulge)
\t\t\tvar yy := nv.y * 1.16 + 0.20 * smoothstep(0.15, 1.0, nv.y) - {ELONG} * pow(neck, 1.6)
\t\t\tvar pos := Vector3(nv.x * xz, yy, nv.z * xz)
\t\t\tvar nrm := Vector3(nv.x, nv.y * 0.82 - 0.18 * neck, nv.z).normalized()
\t\t\tvar hl := pow(maxf(nv.dot(hl_dir), 0.0), 2.6)
\t\t\tvar inf := smoothstep(-0.15, 1.0, nv.y)
\t\t\tvar edge := pow(absf(nv.x), 2.5) * (0.35 + 0.65 * smoothstep(-0.2, 0.8, nv.y))
\t\t\tvar lum := {BASE} + {HL} * hl - {SHADOW} * inf - 0.08 * pow(maxf(nv.z, 0.0), 2.0)
\t\t\tlum = clampf(lum + 0.009 * sin(nv.x * 127.1 + nv.y * 311.7 + nv.z * 74.7), 0.28, 0.995)
\t\t\tvar rosy := (1.0 - 0.7 * hl) * ({EDGE} * edge * (0.7 + 0.6 * dose_v) + 0.18 * {EDGE} * inf * (0.7 + 0.6 * dose_v))
\t\t\tvar col := Color(minf(lum * (1.0 + rosy), 0.995),
\t\t\t\tlum * (1.0 - 0.45 * rosy), lum * (1.0 - 0.75 * rosy),
\t\t\t\t1.0 - 0.22 * edge - 0.20 * neck)
\t\t\trow.append([pos, nrm, col])
\t\tgrid.append(row)
\tfor ri in rings:
\t\tfor si in segs:
\t\t\tvar a: Array = grid[ri][si]; var b: Array = grid[ri][si + 1]
\t\t\tvar c: Array = grid[ri + 1][si]; var d: Array = grid[ri + 1][si + 1]
\t\t\tfor v in [a, b, c, b, d, c]:
\t\t\t\tst.set_normal(v[1])
\t\t\t\tst.set_color(v[2])
\t\t\t\tst.add_vertex(v[0])
\t_bead_mesh_v19_cache = st.commit()
\treturn _bead_mesh_v19_cache

func _bead_mat_v10() -> StandardMaterial3D:""")

# ---- material conta v19 (apos ramo v18)
rep("""\tif _mode in ["v18", "v18a", "v19", "v19a"]:
\t\t# v18 volume da conta: vertex color carrega highlight/""",
    """\tif _mode in ["v18", "v18a", "v19", "v19a"]:
\t\t# v18 volume da conta: vertex color carrega highlight/""")
rep("""\t\tm.rim = 0.06
\t\tm.rim_tint = 0.55
\treturn m""",
    f"""\t\tm.rim = 0.06
\t\tm.rim_tint = 0.55
\tif _mode in ["v19", "v19a"]:
\t\t# v19: sombra translucida equilibrada - backlight neutro
\t\t# (menos rosa que v18), specular/clearcoat focados iguais,
\t\t# albedo {ALB} (branco conta alvo 3-4 sem estourar).
\t\tvar dose_b19 := _dose14()
\t\tm.albedo_color = Color({ALB}, {ALB} - 0.006 - 0.005 * dose_b19, {ALB} - 0.004 - 0.008 * dose_b19, 0.92)
\t\tm.backlight = Color(0.085 + 0.022 * dose_b19, 0.072 + 0.016 * dose_b19, 0.076 + 0.013 * dose_b19, 1.0)
\t\tm.roughness = 0.43
\t\tm.metallic_specular = 0.30
\t\tm.clearcoat = 0.18
\t\tm.clearcoat_roughness = 0.32
\t\tm.rim = 0.06
\t\tm.rim_tint = 0.40
\treturn m""")

(B / "fluid_renderer_v19.gd").write_text(s)
(B / "proj/ui/menu_v2/fluid_renderer.gd").write_text(s)
print("ok BASE", BASE, "HL", HL, "SHADOW", SHADOW, "EDGE", EDGE,
      "ALB", ALB, "NECK", NECK, "ELONG", ELONG,
      "TUBE_BASE", TUBE_BASE, "TUBE_HL", TUBE_HL)
