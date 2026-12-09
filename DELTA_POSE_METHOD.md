# Método delta para postura base no Menu V2 (Hibana)

**Status:** método oficial para postura base no Menu V2, decidido 2026-12-09.
**Prova:** pose `ride` corrigida com o método (commit `123fa88`, 2026-12-09 16:53) e
**confirmada no PC do Lucas** (2026-12-09 16:56, com print) — a torção sumiu, a pose está coerente.

## 1. A causa raiz (por que a pose absoluta quebra)

O bake de forma do viewport (commit `e800a7d`) congelou a forma do **frame 2** na malha do GLB.
Medido (tentativa 3, 2026-12-09 16:49):

- Malha GLB = malha avaliada do `hibana_base.blend` no frame 2, **exatamente**:
  mediana **0,00 mm**, p90 0,00, máx. 0,00 (vs frame 1: mediana 24,13 mm).
- Posições de repouso do GLB = posições dos ossos no frame 2 do Blender (pior caso 0,04 mm).
- `inverseBindMatrices` autoconsistente (1e-7). O skinning e o bind estão certos.

Ou seja: **a forma de repouso da malha GLB difere da forma de repouso do `.blend`**
(a malha já está na forma do frame 2, mas o esqueleto tem o repouso original).

Aplicar a pose **absoluta** do Blender (medida contra o repouso do Blender) num GLB cuja
malha já está noutra forma = **dupla aplicação da deformação do frame 2**. O resultado é
a personagem retorcida — mesmo com os ossos certos (os globais do Godot batiam com o
Blender a 4 casas decimais, e os vértices deformados divergiam até 139 mm).

## 2. O método delta

Em vez da pose absoluta, aplique só o **delta** — a diferença entre a pose do render e o
repouso — por cima da pose `base` que já funciona no Godot (o repouso do GLB, que é a
forma do frame 2 e está correta).

```
delta_por_osso = local_da_pose_no_frame_base − local_do_repouso   (rotação, posição e escala)
pose_no_Godot  = repouso_do_GLB  +  delta_por_osso
```

Na prática:

1. **No Blender**, meça por osso (173 DEF + os 4 não-DEF do peito, quando tiverem peso):
   - o local no **frame base** da pose (ex.: `ride` = frame 231, o neutro do ciclo;
     o 241 é o extremo do thrust e NÃO serve como base);
   - o local no **repouso**;
   - o delta = pose − repouso (rotação, posição **e escala**).
2. **No `hibana_<pose>.gd`**, o `BASE_POSE` guarda o delta por osso, com `"scale"` por osso
   (19/177 ossos da `ride` têm escala fora de [0,95; 1,05]; máx. 1,33). A escala é o
   maior resíduo: mantê-la leva a mediana de 13,39 → **4,01 mm** e zera os >50 mm.
3. **No palco** (`ui/menu_v2/pose_stage.gd`, `_apply_base_pose`), aplique
   `set_bone_pose_rotation` + `set_bone_pose_position` + `set_bone_pose_scale` quando o
   osso tiver `"scale"`. A escala **sobrevive** ao `_drive_motion` (verificado: 60 frames,
   escala do `DEF-spine` idêntica). Retrocompatível: poses sem `"scale"` não mudam.
4. **Ajuste o `BASE_PHASE`** se o frame base não for a fase 0,5 do ciclo
   (ex.: `ride` frame 231 = fase 0,25; `BASE_PHASE` 0,5 → 0,25).

## 3. Verificação obrigatória (regra do dono, 2026-12-09 15:40)

**Verificação só-numérica NÃO basta.** O fluxo é:

1. Renderize a pose headless **pelo caminho real do palco** (carregando a pose via
   `PoseRegistry`, não por sonda que sobrescreve o `BASE_POSE`).
2. **Olhe a imagem** e compare com o render do Blender (frame base) e com o render
   anterior da mesma pose.
3. Só commite se a imagem melhorar visivelmente.

Números de referência (frame 231, `ride`, CPU-skinning × malha deformada do Blender):

| | mediana | p90 | máx. | >20 mm | >50 mm |
|---|---|---|---|---|---|
| Absoluto (`a46bf39`) | 15,94 mm | 59,42 | 146,25 | 41,1% | 14,4% |
| Delta só rot+pos | 13,39 mm | 43,73 | 87,71 | 36,4% | 6,0% |
| Delta **com escala** (globais diretas) | **4,01 mm** | **8,79** | 45,37 | **0,6%** | **0,0%** |
| Delta com escala, **via locais** (o palco) | 12,36 mm | 36,11 | 47,13 | 32,8% | 0,0% |

## 4. Limites conhecidos

- **Shear dos locais:** os locais do delta têm cisalhamento (shear) que o `set_bone_pose_*`
  do Godot não representa (ele ortonormaliza). O erro residual concentra-se nas
  extremidades: dedos (~30–42 mm) e face (~50 mm), com divergência surgindo na cadeia da
  coluna em `DEF-spine.002` (shear ~0,098). O corpo principal fica em ~6–9 mm.
  Visualmente não quebra a pose — mas se o PC mostrar distorção residual nas mãos/rosto,
  o fix seria bakear o shear na malha (re-exportar o GLB com a forma corrigida) ou aceitar
  o resíduo como limitação.
- **Não-DEF:** em todas as 9 malhas, os únicos ossos não-DEF com peso são os 4 do peito
  (`breast.L/R .002/.004`) — já incluídos no `BASE_POSE` (tentativa 1, `b4edd4b`).
- **Ordem de aplicação:** `set_bone_pose_*` locais **independem da ordem** (provado pelo
  validador do Claude, auditado `AUDIT_POSE_VALIDATOR.md`). Não perca tempo com ordem.
- **Esqueleto duplicado / AnimationPlayer:** descartados para o Menu V2 (1 Skeleton3D,
  0 AnimationPlayer, confirmado na cena viva). O validador do Claude provou que esses dois
  pitfalls dão numérico 2/2 com imagem errada (9/100) — por isso a verificação visual é
  obrigatória.
- **FOV:** o palco usa 50° (vs 75° nos renders do OBJ) — explica 1,65× do tamanho aparente,
  não é defeito.

## 5. O que NÃO fazer (lições das tentativas 1 e 2)

- **Não aplique a pose absoluta do Blender** (`BASE_POSE` absoluto) — é a causa da torção.
- **Não meça a base no extremo do ciclo** (ex.: frame 241 da `ride` é o extremo do thrust;
  use o neutro, ex.: 231).
- **Não confie só em números de ossos** — os globais estavam certos (0/173 FAIL) com a
  personagem retorcida. Renderize e olhe a imagem.
- **Não invente contração do saco nem pulso** — não há no source; é trabalho novo, não
  replicação.

## 6. Aplicação nas demais poses

O mesmo método delta se aplica a `blow`, `amazon`, `ass`, `boner` e `cum` (cada uma com
seu frame base; o `blow` ainda precisa dos canais do corpo, não só da mandíbula —
15 ossos se movem localmente no foco). Um commit por pose, com verificação visual por pose.
Agente em andamento (2026-12-09 16:56): `55f393a4`.

## Referências

- Relatório completo do diagnóstico: `DIAG_POSE_RENDER.md` (seções "Tentativa 2" e "Tentativa 3").
- Commit da `ride`: `123fa88` — "Apply ride base pose as delta over rest pose with per-bone scale".
- Auditoria do validador de pose do Claude: `AUDIT_POSE_VALIDATOR.md` (commit local `690abf3`).
- Scripts da tentativa 3: `/tmp/delta_base.json` (177 ossos com escala), `/tmp/render_delta.gd`,
  `/tmp/compare_delta_deform.py` (arquivos temporários — regenerar a partir do método acima
  se forem perdidos).
