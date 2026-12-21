# 0.0.5hl — blow_grossa: peso facial nariz/blush, OutlineBoca removido, selo boca_fonte, blush alinhado

Base: `19b4d68c` (`origin/rose/menu-v2`, 0.0.5hk). Checkpoint local inicial do diff anterior: `fdeac44e`. Branch `rose/menu-v2`, worktree `/workspaces/rose-menu-v2` (`/workspaces/Blender` intocado). Sem prova no S25; 0.1/0.0.5 abertos. Chaves nunca expostas.

## Ambiente
- Blender 4.2.15 LTS (`/tmp/blender-4.2.15-linux-x64/blender`) + Xvfb `:99` + addon `blender_mcp` `2.9` protocolo `22`.
- Godot `4.7.2.stable.official.ed1daf0bf` (`/usr/bin/godot`) + Godot AI MCP.
- Base `0.0.5he` extraida de `5fae796d:DynamicInteraction/game/assets/hibana.glb` (`md5 06cf71a7c024849f7238320aed6e82ad`) + `hibana_original.glb` (`r19`) + `cabelo_mint_cc0.glb` + `eye_prims.npz`.
- `bake_rosto_glb.py` mantem `FACE_FIX` como etapa final (`FACE_FIX=0` desliga e gera `0.0.5he`; linhas 1441–1458).

## Commits pequenos aplicados
1. **`fdeac44e`** — Checkpoint WIP do diff pendente da sessao anterior (`hibana.glb` 24431356 bytes `986dbb49`, `hibana_blow_grossa.gd`, `pose_stage.gd`, `pose_stage_core.gd`, `fix_face_source_005hf.py`).
2. **`7604bd97`** — `fix_face_source_005hf.py` + `hibana.glb` (`fff4503d`, 21851104 bytes, `bad_accessors=0`):
   - `front_pts` em `skin_z_at()` estendido de `y > 1.60` para `y > 1.54` (163 verts de `rosto.blush` estavam abaixo de `1.60`, ate `1.5663`).
   - Pesos `JOINTS_0`/`WEIGHTS_0` de `skin.face.003` transferidos para `rosto.face_nose`, `rosto.face_nose_tip` e `rosto.blush` (antes rigidos em `HEAD_JOINT=7`), offsets `NOSE_TIP_ZOFF=0.0014`, `NOSE_ZOFF=0.0010`, `BLUSH_ZOFF=0.0008`.
   - Franja Mint limpa: `MINT_FRINGE_SEP=0.0`, `MINT_FRINGE_ZSEP=0.0`, `MINT_FRINGE_TRIM=0.002`, `MINT_LOCK_SEP=0.008`, `MINT_LOCK_ZSEP=0.010`, `MINT_STAGGER=0.045`, `MINT_BANG_Z=0.019`.
   - Rebake limpo sobre `0.0.5he` (`06cf71a7`) eliminou dupla passada (`24431356 -> 21851104` bytes).
3. **`511b3549`** — `pose_stage_core.gd`: `OutlineBoca` e `OutlineLabioInferior` legados (flutuavam ~30 mm a frente do queixo em `base_34` e sobre o choker em `base_front`, sonda `/tmp/probe_b34_iso.gd`) ocultados quando `boca_fonte` existe.
4. **`f3822aaa`** — `pose_stage.gd` (variantes B/C/D; D mantida):
   - Sonda `/tmp/probe_frontal_clip2.gd`: `skin.face.003` usava `goal_r ~60 mm` enquanto `boca.fonte` lia so `rads[0] ~38 mm`. Ambos agora usam `max(median, p75)` dos 16 bins (`boca_seal_cap`); `r_skin_hole = min(seal_r, boca_seal_cap + 0.0015)`, `up_lim=+0.028`, fade suave `up_fade`/`d_fade`.
   - `boca.fonte` `li==0` = `r_seal+0.0145`, `al=-0.005`, `dy` suave acima de `0.029`.
5. **`17672993`** — `fix_face_source_005hf.py` + `hibana.glb`: `BLUSH_X_SCALE=0.80` (alinha com `JAW_X_SCALE=0.85`). Reprodutibilidade deterministica provada: duas execucoes geram `md5 6e6e228bcd610b8204ac46ae4be06150` (`21851104` bytes, `bad_accessors=0`).


## Folhas de prova (Godot 4.7.2 real Vulkan/Xvfb `:99`, sem UI, mesma camera/luz/ciclo)
- Principal (Ref cima / Base `fdeac44e` meio / Atual `0.0.5hl` baixo, zoom >= metade da largura): `docs/phase-2-2/fisica-0.0.5/proof_005hl/sheet_005hl.jpg` (`2048x1620`, `475101` bytes).
- Angulos extras (`base_front`, `base_perfil`, `blow_funda140_zoom`, `blow_perfil`): `docs/phase-2-2/fisica-0.0.5/proof_005hl/sheet_005hl_angles.jpg` (`2048x1080`, `248654` bytes).
- `blow_perfil` em `base` (`-right`) era obstruido pelo braco; em `atual` (`+right`) mostra bochecha cheia desobstruida.
- Refs: `docs/phase-2-2/reference_frames/blow_novas/folha_d9988248.jpg` e `folha_5edcd3fc.jpg`.

## Variantes
- **HL-A** (`7604bd97`): cortina rosa de blush, nariz flutuante e arcos rosas no choker eliminados.
- **HL-B** (`up_lim=0.039`): `OutlineBoca` removido; fresta superior em `blow_frontal` cresceu (rejeitado).
- **HL-C** (`up_lim=0.032`, `li==0 rr=r_seal+0.0225`): fresta superior fechada em funda45/140, borda vermelha externa em `blow_frontal`.
- **HL-D final** (`f3822aaa`+`17672993`): `up_lim=0.028`, `li==0 rr=r_seal+0.0145`, `BLUSH_X_SCALE=0.80` -> funda45/140 limpos, retirada com ponta da lingua sem dentes/sorriso, zero brilho vermelho fora da mandibula, `base_front`/`base_34`/`base_perfil` limpos.

## Medidas canonicas (`17672993`, `/tmp/measure_canonical.gd`)
- `blow_grossa t=1.40`: `depth=150.9mm contact=no_limite lat=0.0mm bend=10.4deg visual_tip_past_lip=166.1mm` (meta `150.9 / no_limite / lat 0 / dobra 10.4`).
- `blow_grossa t=0.95`: `depth=45.9mm contact=contato lat=0.0mm bend=1.1deg visual_tip_past_lip=62.4mm` (meta `45.9`).
- `ride t=0.00`: `92.5mm lat=9.4mm`; `t=2.50`: `115.0mm no_limite lat=7.4mm`.
- `amazon t=0.00`: `68.6mm lat=99.4mm`; `t=2.50`: `68.6mm lat=99.4mm` (sonda estatica sem avanco de `_process`; ref `67.6/62.3`).
- `LIVE_STEP blow_grossa`: `t=0.45 depth=128.0mm bend=15.7deg`; `t=0.95 depth=20.9mm bend=0.7deg`; `t=1.40 depth=125.9mm bend=10.4deg`.

## Testes SceneTree e Blender (`17672993`, 0 `SCRIPT ERROR`)
- `contact_physics_test`: `PASS`, `FAILURES 0`
- `blow_grossa_xray_test`: `PASS`, `FAILURES 0`
- `internal_anatomy_test`: `RESULT PASS` (`ride 115mm lat 7mm`, `blow 97mm lat 0mm`)
- `male_body_toggle_test`: `RESULT PASS`
- `pose_registry_contract_test`: `PASS pose_registry_contract`
- `blow_opening_contact_test`: `PASS`, `OPENING_FINAL closed=0.0 opened=17.5`, `FAILURES 0 []`
- Blender 4.2.15 LTS import: `BLENDER_IMPORT_OK 14 meshes=10` (sem erros).

## Defeitos residuais honestos (diferenca reconhecivel ref x jogo — dono decide folha/S25)
1. **`blow_frontal`**: rasgo vertical marrom-escuro na bochecha direita (esquerda da tela) e borda superior serrilhada na abertura oral de `skin.face.003` (`boca.fonte` aparece dentro do rasgo, sonda `/tmp/probe_bf_iso.gd`).
2. **Franja (`rosto.cabelo.mint`)**: dois recortes verticais de `cabelo_mint_cc0.glb` expoem testa em `blow_retirada_zoom`.
3. **Olhos/expressao vs ref**: iris mais clara apos rebake limpo de `0.0.5he` (sem dupla passada); olhos abertos vs semicerrados/lacrimejados com sobrancelhas inclinadas e blush intenso das refs.
4. **Micro-detalhe**: ponto preto ~2 px sob labio inferior em `blow_funda45/140_zoom` e vãos no choker sob o queixo.
5. **Android/S25**: NAO validado no aparelho (PC headless + Vulkan Xvfb `:99` apenas).

## Custo
- Sessao anterior (Cline): `$14,05` (teto R$30 estourado com ciencia do dono).
- Esta sessao: USD nao exposto ao agente; 2 rebakes, 4 renders de diagnostico/prova, 2 rodadas completas da suite.
