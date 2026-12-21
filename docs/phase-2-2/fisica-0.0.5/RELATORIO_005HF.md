# 0.0.5hf — buracos head.002, bico +105,8mm na bochecha, testa/olhos e cabelo Mint limpo

Base: `5fae796d` (0.0.5he, `hibana.glb` md5 `06cf71a7`). Branch `rose/menu-v2`,
worktree `/workspaces/rose-menu-v2`. Sem prova no S25; 0.1/0.0.5 seguem abertos.
Chaves nunca expostas em chat/repo/prompt.

Ambiente:
- `git ls-remote origin refs/heads/rose/menu-v2` avancou de `13d58d81` -> `bab152c5` -> `5fae796d`;
  worktree atualizada por fast-forward para `5fae796d`.
- Blender 4.2.15 em `/tmp/blender-4.2.15-linux-x64/blender` com Xvfb `:99` + addon MCP `:9876`
  (provado via `get_scene_info`: Cube/Light/Camera).
- Godot MCP provado (`get_godot_version` `4.7.2.stable.official.ed1daf0bf`, `list_projects`, `get_debug_output`).
- `/home/hatch/.../hibana.base.glb` e `patch_posed.json` nao existem neste container. Script reproduzivel:
  `docs/phase-2-2/malha-limpa/malha34/fix_face_source_005hf.py` sobre `0.0.5he` (`06cf71a7`) +
  `cabelo_mint_cc0.glb` + `eye_prims.npz` + `/home/codespace/blow-scratch/r19/hibana_original.glb` (`b7d89778`).

## Diagnostico fonte (provado por geometria)

1. **Triangulos escuros = 4 buracos abertos em `skin.face.003`** (vertices mesclados a 0,1 mm):
   - 2 buracos de olho (`n=76`): `x[±0.022,±0.075] y[1.649,1.696] z[0.129,0.149]` (47 mm de altura;
     o olho ficava em `y[1.637,1.658]`, deixando 38 mm abertos contornados pelo lineart).
   - 2 buracos de sobrancelha (`n=16`): `x[±0.017,±0.055] y[1.692,1.713] z[0.148,0.162]`.
   - `rosto.olho.claude.fill` (`RX=0.012 RY=0.014`) nao cobria os buracos e criava oval palido;
     `rosto.palpebra` gerava calombo redondo sobre a palpebra.
2. **Bico de +105,8 mm na bochecha/maxilar** (`0.0.5he` vs `hibana_original.glb`, 10.777 verts):
   - `cheek_mid`: `orig_z_med=0.1243` -> `he_z_med=0.2016` (`dz_med=+81.3mm`, `dz_max=+105.8mm`, `z=0.2343`).
   - `lips_ctr`: `orig_z_med=0.1443` -> `he_z_med=0.1847` (`dz_med=+39.8mm`, cobrindo `skin.lips` `z[0.143,0.160]`).
   - `jaw_low`: `orig_z_med=0.1019` -> `he_z_med=0.1532` (`dz_med=+48.2mm`, pontas quadradas).
3. **Mancha roxa na testa**: `SCALP_PAINT` escurecia descendo ate `y=1.662`.
4. **Cabelo Mint rasgado**: stagger/out/curl/splay/seg/part extremos criavam lascas flutuantes.

## Correcoes aplicadas (`fix_face_source_005hf.py`)

- Fechamento topologico dos 4 buracos de `skin.face.003` (aneis concentricos, winding `+Z`, normais
  e `JOINTS_0`/`WEIGHTS_0` interpolados da borda: `10777->11117` verts, `19664->20520` tris).
- `BEAK_FIX=0.85`, `FACE_Z_OFFSET=0.005`, `JAW_X_SCALE=0.86`, `SOFT_CHEEK_Z=0.004` (`cheek_z_max` `0.2343->0.1761`).
- Limpeza de `COLOR_0` na testa/tempras (`FOREHEAD_COLOR_Y=1.730 W=0.025 X=0.100`), preservando orelha/escalpo.
- Removidos `fill` e `palpebra`; `socket/eye/lash/brow` reconformados em `skin_z(x,y)` com iris suave
  (`EYE_Y=1.658 SX=1.44 SY=1.22 BROW_DY=0.011 SY=0.14`).
- `rosto.cabelo.mint` reconstruido limpo de `cabelo_mint_cc0.glb` (`SX=1.01 Y=1.820 SY=0.614
  BANG_Z=0.019 FRINGE_TRIM=0.012 STAGGER=0.045 STRIPE_AMP=0.10 RING_AMP=0.30`).
- Intocados: `mouth`, `skin.lips`, `boca.fonte`, `teeth.002`, `tongue`, `canal.garganta`, corpo, rig e fisica.

## Variantes (Godot 4.7.2 real, mesma camera/luz/ciclo, sem UI)

Folhas: `docs/phase-2-2/fisica-0.0.5/proof_005hf/sheet_005hf_blow.jpg` e `sheet_005hf_base.jpg`.
- **A/B/C**: buracos fechados + testa/olhos/cabelo limpos; eliminam triangulos, mancha, fill, calombo e lascas;
  expuseram o bico antigo de +105,8 mm no perfil.
- **D/E** (`BEAK_FIX=1.0`): perfil limpo, mas dente vazava de leve na linha superior.
- **F** (`BEAK_FIX=0.85 JAW_X_SCALE=0.86 SOFT_CHEEK_Z=0.004`): perfil/frente/blow limpos sem dente vazando;
  restava sombra no canto da tempora (`|x|>0.086`).
- **G (final defaults)**: `F` + `FOREHEAD_COLOR_X=0.100 BROW_DY=0.011 MINT_SX=1.01 BANG_Z=0.019 STRIPE_AMP=0.10`.
  Tempora limpa e cabelo traseiro liso.

Rebake defaults = `md5 6852a3e8` (`21823360` bytes, `bad_accessors=0`). Blender 4.2.15 importa
14 objetos sem erro (`head.002` 26010 verts, `hair.front.004` 11992 verts, `boca.fonte` 361 verts,
`COLOR_0` OK, export round-trip OK).

## Medidas (0.0.5he vs G, `measure_exact.gd`) e testes

- `blow_grossa t=1.40`: base `125.9/lat 0.0/bend 14.3` vs G `125.9/lat 0.0/bend 14.3`
- `blow_grossa t=0.95`: base `20.9/lat 0.0/bend 1.2` vs G `20.9/lat 0.0/bend 1.2`
- `ride t=0.00`: base `92.7/lat 9.3` vs G `92.7/lat 9.3`; `t=2.50`: `93.4/7.5` vs `93.4/7.6`
- `amazon t=0.00`: base `68.6/lat 99.4` vs G `68.6/lat 99.4`; `t=2.50`: `68.5/99.4` vs `68.5/99.4`
- PASS (`FAILURES 0`, 0 `SCRIPT ERROR`): `contact_physics_test`, `blow_grossa_xray_test`,
  `internal_anatomy_test` (`ride 115mm/lat 7mm`, `blow 97mm/lat 2mm`), `male_body_toggle_test`
  (`amazon 69 vs 5 mm`, `99 vs 134 mm`), `pose_registry_contract_test`, `blow_opening_contact_test`
  (`OPENING_FINAL closed=0.0 opened=17.9`).

## Residuais honestos

- `boca.fonte` ainda larga no `base_front` (`MOUTH_SX=1.40` de `0.0.5he`, nao tocada p/ preservar o selo).
- Franja reta pesada acima das sobrancelhas; orelha visivel no perfil entre mecha e cabelo traseiro.
- Lingua rosa pequena na retirada; amazon rosto/corpo masculino pendentes.
- Sem prova no S25; 0.1/0.0.5 abertos.
