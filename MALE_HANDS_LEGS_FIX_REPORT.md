# Fix das mãos e pernas do masculino — relatório final

**Commit:** `79aa67cd525e96bbd7fdcf70af446bdfc49c01e5`
**Push:** `43ed801..79aa67c` → `origin rose/menu-v2` (remoto agora `79aa67c`)
**Data:** 2026-12-10 ~03:22 (America/Sao_Paulo)
**Base:** `43ed801` (rig fix da `ride`; o remoto avançou `be832c2` → `16a5f53` →
`9a1a4a4` → `43ed801` durante o trabalho — o commit foi refeito sobre a ponta
atual em cada avanço).
**Escopo:** só os 6 arquivos `DynamicInteraction/game/poses/hibana_{ride,ass,blow,boner,cum,amazon}.gd`,
só o `MALE_BASE_POSE` (resto do arquivo byte-idêntico, verificado). A cabeça
NÃO foi restaurada (a remoção continua no `pose_stage.gd`, escala 0,001 no
`DEF-spine.006`, linhas 409–414).

## O defeito (Lucas, 2026-12-09 23:41)

As mãos e pernas do masculino estavam erradas em algumas poses (o Lucas via
no PC). Re-escopo do Lucas (23:46): pernas não precisam ficar perfeitas;
**mãos e braços precisam ficar OK** (funcionais, sem estar errados/deformados,
bons o suficiente para a interação — as mãos dele vão tocar/agarrar ela).

## Causa raiz 1 — o `SCALE = 1.0205` estava errado para o masculino

O `MALE_BASE_POSE` foi derivado com `SCALE = 1.0205`, copiado do pipeline da
Hibana (onde o Godot mede ~2,05% maior que o Blender). Para o masculino, o
rest do GLB é **igual** ao bake do Blender frame 2:

| | GLB rest vs bake frame 2 (pior osso) |
|---|---|
| `SCALE = 1.0` | **0,00 mm em todos os ossos** (esqueleto inteiro) |
| `SCALE = 1.0205` | **35,34 mm** (`DEF-forehead.L.001`; cabeça 32,81; ombro 29,27; mão 23,73; coxa 19,98; canela 12,32; pé 2,25) |

O erro não é só uma expansão de 2%: como `inv(Mbake) @ G_rest` deixa de ser
identidade quando o Mbake é escalado, a pose ganha uma distorção dependente
da pose — pior nos antebraços. Medido no palco real (cópia limpa) vs Blender:

| pose | antebraço L | antebraço R | braço | coxa | canela |
|---|---|---|---|---|---|
| ride | **−26,1 mm** | −19,0 | ≤8 | −11–15 | ~1 |
| ass | −20,3 | −21,1 | ≤8 | −11–15 | ~1 |
| blow | −26,1 | −19,0 | ≤8 | −11–15 | ~1 |
| boner | −14,8 | −14,7 | ≤8 | −11–15 | ~1 |
| cum | −15,6 | — | ≤8 | −11–15 | ~1 |
| amazon | −17,5 | — | ≤8 | −11–15 | ~1 |

Ou seja: **os antebraços curtos em 15–26 mm eram o defeito que o Lucas via
nos braços/mãos**. As pernas estavam menos erradas (coxa 11–15 mm, canela ~1 mm).

O palco reproduz o delta fielmente: simular com a composição `R @ diag(s)`
reproduz os comprimentos do palco com **0,0 mm** de diferença (a ordem
alternativa `diag(s) @ R` erra até +453 mm). Não há problema de ordem de
composição — o único erro era o alvo do delta (SCALE).

**Checagem do rig:** o `MALE_BASE_POSE` **não** veio do rig errado. O dump do
masculino (`dump_male_pose.py`) seleciona o `rig.006`/`sam` por nome — o
problema do `kat.001`/`rig.002` (que afetou o `shin_r` da `ride`) não se
aplica ao masculino. O erro era só o SCALE.

**Fix 1:** `compute_delta_male_s1.py` / `verify_delta_male_s1.py` (SCALE=1.0).
Só os `pos` mudam vs o delta antigo (`rot`/`scale` bit-idênticos). Maior
mudança de `pos` por pose: ride 32,9 mm, ass 43,6 mm, blow 35,8 mm, boner
33,7 mm, cum 42,1 mm, amazon 38,7 mm.

## Causa raiz 2 — os braços estavam finos/distorcidos (shear descartado)

Mesmo com os joints exatos, os renders do masculino sozinho mostravam os
braços longos e **finos**, com as mãos espalmadas. Medido: o local do delta
tem **shear ~0,25** nos braços (upper_arm 0,25–0,31; forearm 0,27–0,29; mão
0,23–0,25), e a decomposição por coluna-norma gerava escalas anisotrópicas
(ex.: upper_arm `[0,973; 1,243; 0,822]` — 18% mais fino num eixo). O Godot
descarta o shear (só `rot` + `scale` diagonal), então a malha do braço
desviava ~9 mm da deformação do Blender (0,25 × raio ~35 mm). Os dedos têm
erro absoluto ~1 mm (raio pequeno) e ficaram fora deste fix.

**Fix 2:** `fix_male_arms.py` — re-derivação gulosa da cadeia do braço
(`DEF-upper_arm` → `.001` → `DEF-forearm` → `.001` → `DEF-hand`, ×2 lados),
mesmo método da `fix_arms_pose.py` da Hibana (validado). Para cada osso,
o local requerido é decomposto nos modos B (polar+uniforme), E (polar+
coluna-norma) ou D (mínimos quadrados alternado), ficando com o menor erro
de deformação (rotação + log-ratio dos valores singulares de
`D = G @ inv(G_rest)`). A origem (pos) é sempre a do local requerido — os
joints ficam exatos. Resultado: a maioria dos upper_arms ficou em modo B
(escala uniforme ~0,97–1,00, sem o afinamento 0,822); `rot_err` ≤1,48°,
`log-ratio` 0,02–0,51.

## Verificação (palco real, cópia limpa)

**Segmentos (mm) — antes (SCALE errado) vs depois (s1 + braços), alvo Blender:**

| pose | upper_arm L/R | forearm L/R | thigh L/R | shin L/R |
|---|---|---|---|---|
| ride | 330,3 / 340,7 | 288,6 / 292,3 | 406,6 / 488,9 | 441,0 / 444,8 |
| ass | 252,2 / 254,3 | 225,1 / 225,3 | 420,8 / 423,3 | 410,2 / 410,3 |
| blow | 330,2 / 340,6 | 288,5 / 292,3 | 406,5 / 488,7 | 441,0 / 444,7 |
| boner | 291,0 / 291,2 | 263,1 / 263,2 | 456,7 / 447,9 | 411,5 / 410,9 |
| cum | 274,4 / 265,7 | 261,6 / 261,2 | 610,3 / 598,7 | 330,9 / 329,2 |
| amazon | 292,7 / 269,6 | 263,2 / 261,4 | 539,9 / 511,0 | 322,1 / 320,5 |

**Depois do fix, os 8 segmentos das 6 poses batem com o Blender com erro
máximo de 0,04–0,05 mm** (medido no palco real, antes e depois do fix dos
braços — o fix dos braços preservou os joints). Os membros do masculino são
esticados no Blender (Rigify stretch): ex. coxa da `cum` 610,3 mm vs rest
397,9 mm; braço da `ride` 330,3 mm vs rest 264,8 mm — o delta reproduz isso
via escala anisotrópica por osso, e o fix dos braços mantém o comprimento
com espessura natural.

**Visual (renders olhados):**
- `pose_render_check/malealone_{ride,blow,amazon}_{side,front}.png` — masculino
  sozinho (Hibana e peça escondidas), antes e depois do fix dos braços. Os
  braços continuam longos (é a pose esticada do Blender), mas com espessura
  natural (sem o afinamento 0,822); as mãos estão no lugar, com os dedos
  visíveis. Sem deformação nova introduzida.
- `pose_render_check/malefix_{ride,ass}_{posecam,side,front,rear}.png` e
  `malefix_cum_{posecam,side}.png` — com a Hibana. A `ride` frente pré-fix
  (`valmale_ride_front.png`) e pós-fix são idênticas no enquadramento — o
  braço fino que aparecia ali já existia antes (é a pose do Blender, mãos no
  chão) e não foi causado por este fix.
- Sem regressão na Hibana nem na peça (só o `MALE_BASE_POSE` mudou; o resto
  dos arquivos é byte-idêntico ao remoto).

**Limite do visual:** não foi possível renderizar no Blender aqui
(`libEGL.so.1` ausente — o render Workbench/EEVEE não abre neste ambiente),
então a comparação direta braço-a-braço com o render do Blender não foi
feita. A prova é numérica (joints 0,05 mm + deformação com `log-ratio`
medido) e visual no palco (sem deformação aparente).

## Preservado / não tocado

- **Lift da pelve da `amazon` (`be832c2`) preservado:** os 3 `pos` do fix
  (DEF-pelvis.L/R + DEF-spine) foram re-aplicados como delta sobre o `pos`
  s1, dentro do bloco `MALE_BASE_POSE` — a pelve continua levantada +200 mm
  e a peça conectada (base → pelve dele 77,9 mm). O fix dos braços usa a
  origem do palco (que inclui o lift) e só corrige a deformação.
- **`PENIS_MODEL` intocado** (o agente da `amazon` é dono da peça).
- **Cabeça NÃO restaurada** (remoção por runtime no `pose_stage.gd`,
  escala 0,001 — verificada presente no `43ed801`, linhas 409–414). O
  `DEF-spine.006` dos arquivos tem escala ~1,0 (é o runtime que esconde).
- **Boner:** o código de crescimento da peça (`PIECE_GROWTH_KEYS`,
  `16a5f53`) preservado (o commit foi refeito sobre o `9a1a4a4`/`43ed801`).
- **Ride:** a `BASE_POSE` da Hibana re-derivada do rig certo (`43ed801`)
  preservada (só o `MALE_BASE_POSE` mudou neste commit).
- Não tocado: `project.godot`, `pose_registry.gd`, pelve, híbrido, tecido,
  câmera, `PENIS_MODEL`. Suíte de testes não rodada (fora do escopo).

## O que falta / follow-ups

1. **Validação visual no PC/S25 pelo Lucas** — o julgamento final das
   mãos/braços é dele (o critério estrito é similaridade com os renders).
2. **`PENIS_MODEL` pode precisar de re-medição** contra a pelve corrigida
   do masculino — os valores foram calculados com a análise antiga
   (SCALE=1.0205). O agente da `amazon` é dono da peça; sinalizar a ele.
3. **Pés com shear alto** (0,35 na `ride`/`blow`, 0,88–1,08 na `amazon`/`cum`)
   — não corrigido (pernas só precisavam não estar visivelmente erradas;
   os pés parecem normais nos renders). Se o Lucas achar os pés errados, o
   mesmo método guloso se aplica aos pés.
4. **Centralização do masculino:** o `T` ainda usa a raiz do `rig.002`
   (consistente com a `BASE_POSE` da Hibana, também do `rig.002`). Agora que
   a `ride` da Hibana foi re-derivada do `rig.001`/`kat.002` (`43ed801`), o
   alinhamento masculino↔Hibana na `ride` deve ser rechecado pelo agente do
   rig (o fix aqui não muda a posição relativa — só corrige os membros).
5. **Dedos:** não re-derivados (erro absoluto ~1 mm). Se a auditoria achar
   as mãos deformadas de perto, estender o método guloso aos
   `DEF-f_*.{L,R}` / `DEF-thumb.*` / `DEF-palm.*`.

## Arquivos / ferramentas

- Ferramentas: `~/workspace/rose-1.4.10/phase-2-2/delta-tools/`
  `compute_delta_male_s1.py`, `verify_delta_male_s1.py`,
  `delta_male_<pose>_s1.json`, `fix_male_arms.py`, `male_arms_<pose>.json`,
  `apply_male_s1.py`, `probe_male_limbs.gd`, `render_male_alone.gd`,
  `render_male_pose_check.gd`.
- Renders: `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/`
  `malealone_*`, `malefix_*`, `valmale_*`.
- Cópias limpas (não commitar): `~/workspace/verify_male/` (b76b533, com o
  fix aplicado — usada para probe/renders), `~/workspace/verify_male_fix2/`,
  `~/workspace/verify_male_fix3/`, `~/workspace/verify_male_fix4/` (43ed801 +
  fix — a que foi commitada), `~/workspace/verify_male_fix/` (0fd8a08,
  importada, não usada).
