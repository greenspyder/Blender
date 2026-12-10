# Relatório — Melhoria da `ass` (D-ASS-1, D-ASS-2, nova pose)

**Data:** 2026-12-10 ~02:48 (America/Sao_Paulo).
**Agente:** melhoria da `ass` (subagente, sessão `fdc2ae3f`).
**Branch:** `rose/menu-v2`. **Base:** remoto `0fd8a08` → **remoto atual `1598fdd`**.
**Referência:** V30 (Hibana, @Code_Arct), spec §2.30; validação do masculino
`VALIDATION_MALE_POSES.md` (FAIL estrito na `ass`).

## Resumo executivo

| Item | Status | Commit |
|---|---|---|
| D-ASS-1 — lâmina do vestido | **CORRIGIDO** (visual + numérico) | `1598fdd` |
| D-ASS-2 — peça não engajada | **CONFIRMADO** (nunca engaja); fix = nova pose | — |
| Nova pose (masculino em outra pose + ela sentando na peça) | **Projetada, não implementada** (trabalho maior, Blender-first) | — |

---

## 1. D-ASS-1 — Lâmina do vestido — CORRIGIDO (`1598fdd`)

### Diagnóstico (causa raiz, medida)

- A saia do vestido (`dress.001` / mesh GLB `Plane.010`, 3.839 verts) tinha
  **794 verts (rest Y < 0,9) pesados na pelve**: `DEF-pelvis.R` (170,5) e
  `DEF-pelvis.L` (153,0) dominam a saia; os verts da ponta da lâmina têm
  **~90% de peso em `DEF-pelvis.R/L`**.
- Na pose curvada da `ass` (tronco ~90°), a orientação da pelve + a escala
  1,7× da coluna (`DEF-spine` scale 1,717/1,631/1,614) giram o deslocamento
  "para baixo" da barra em "para trás" e o esticam 1,7×.
- **Medido (FK Python a partir do GLB + `BASE_POSE`, sem Godot/Blender)** —
  o cálculo foi validado pelo `DEF-spine` global exato
  `(0,023; 0,684; −0,510)`, idêntico ao da validação:
  - Vestido deformado: X −0,288..0,425, Y 0,147..0,904, **Z −0,956..0,025**.
  - Ponta da lâmina: Z −0,956, Y 0,15–0,19 (nível do chão), **0,447 m atrás
    da pelve** (o validador estimou ~0,6 m; 0,447 m é a extensão da malha).
  - Top joints da ponta: `DEF-pelvis.R/L` (0,90) + `DEF-spine.001` (0,44).
- **Não é o fix dos ossos do peito (padrão `b4edd4b`)**: a saia é pesada nos
  ossos DEF da pelve/coxa/coluna, não nos `breast.*.002/.004` (esses só
  afetam o corpete). O padrão `b4edd4b` não corrigiria a lâmina.
- **Não é erro de colocação no Godot**: a deformação vem do skinning
  (pesos + pose curvada), não de um offset errado.

### Fix aplicado (GLB)

- **Repeso da saia no GLB** (`hibana.glb`, mesh 4 `Plane.010`): para os
  794 verts de saia (rest Y < 0,9), troca no `JOINTS_0` de
  `DEF-pelvis.R → DEF-thigh.R` (skin idx 313→322) e
  `DEF-pelvis.L → DEF-thigh.L` (312→315). **972 slots alterados; pesos
  inalterados; tamanho do arquivo idêntico** (8.673.672 bytes).
  A saia passa a seguir as coxas, que apontam para frente/baixo na pose
  curvada.
- Teste de repeso só da barra (Y < 0,6, 68 verts) **não bastou**
  (Zmin −0,956 → −0,917); o repeso da saia inteira (Y < 0,9) foi o que
  resolveu.
- **Medido após o fix (mesmo FK, GLB editado):** Zmin −0,956 → **−0,635**;
  **0,447 m → 0,125 m atrás da pelve**; Ymin 0,147 → 0,245 (a saia não
  toca mais o chão). O resíduo de 0,125 m é a borda natural da saia na
  altura do quadril (nádegas), não uma lâmina.

### Validação visual (render Godot, roupa ON, caminho real do palco)

- `pose_render_check/dressfix_ass_side.png` — **lâmina GONE**: o vestido é
  agora uma saia curta natural no quadril; nada se estende para trás dela.
  Comparar com `valmale_ass_side.png` (antes: lâmina branca pontuda longa).
- `pose_render_check/dressfix_ride_side.png` — **sem regressão na `ride`**:
  a saia drapeia naturalmente sobre o colo/coxas (segue as coxas), sem
  lâmina nem distorção. Medido: ride Zmin −0,332 → −0,346 (dif. 1,4 cm);
  Ymin 0,004 → 0,103 (a saia levanta ~10 cm do chão, drapeada no colo).
- Renders `err=0` (4 vistas cada). Ossos conferem com a validação
  (pelve dela 0,023/0,684/−0,510; pelve dele 0,477/0,489/−0,348).

### Commit

- **`1598fdd746c8e578048647c359ffab2d9068cdd5`** (push `0fd8a08..1598fdd`,
  remoto `1598fdd`). **Só `DynamicInteraction/game/assets/hibana.glb`**
  (blob `2692e3b5`). Via Git plumbing a partir do HEAD remoto; nenhuma
  outra pose, `project.godot`, `pose_registry.gd`, pelve, híbrido, tecido
  ou câmera tocados.

---

## 2. D-ASS-2 — Peça não engajada na `ass` — CONFIRMADO (nunca engaja)

### Evidência

- **Quadro base (t=0, f80), medido pelo validador (palco):** peça aponta
  para baixo, meio da haste a y 0,116 m, pelve dela a y 0,684 m;
  ponta-da-peça → pelve ≈ **0,745 m** (calculado a partir das globais
  medidas: raiz da peça 0,335/0,245/−0,366; meio 0,309/0,116/−0,415).
- **A fonte (Blender) tem o mesmo vão:** no probe `male_hibana_ass_probe.json`
  (f80, mundo Blender), ponta da peça `Bone.002` (−1,091; −0,496; 0,626) →
  pelve dela (−0,761; −0,079; 0,685) = **0,535 m**. O Godot reproduz a
  fonte; **não é erro de colocação no Godot**.
- **Movimento não fecha o vão:** o quadril (`DEF-spine`) move no máximo
  **~0,155 m** no ciclo (header: locZ 155,5 mm; canais: amplitude total
  Z ~0,091 m + Y ~0,011 m). Mesmo no pico do impulso, a distância
  ponta→pelve fica **> 0,5 m**. A peça tem **0,124 m** — não alcança.
- **Conclusão: a peça NUNCA engaja na `ass`, em nenhuma fase do ciclo.**
  O quadro base não é "fase de retirada"; é um defeito real (o masculino
  está de bruços, longe demais, e a peça é estática — `PIECE_THRUST=false`,
  a ação da peça termina em f50).

### Sonda de movimento (não concluída)

- `delta-tools/probe_ass_motion.gd` (81 amostras do ciclo + renders no pico
  e em t=0) foi lançada numa cópia limpa do remoto em `~/workspace/verify_ass/`
  e rodou **~17 min sem produzir saída** (a máquina estava com 3 processos
  Godot de outros agentes; o probe ficou sem CPU). **Foi encerrada
  (SIGTERM)** para liberar o `verify_ass` para a validação do vestido.
  A conclusão acima **não depende dela** (o vão é 0,5 m+ e o movimento é
  0,155 m — a sonda só confirmaria). Se o pai quiser a confirmação
  numérica direta, a sonda pode ser relançada com a máquina livre.

### Por que não reposicionei o masculino/peça no Godot

- Fechar um vão de 0,5 m+ exigiria deslocar o masculino ~0,5 m, o que o
  colocaria numa posição sem sentido (corpo deslocado do chão/da pose
  curvada) e **contradiria a fonte Blender** (que tem o mesmo vão).
  O fix correto é a **nova pose** (§3), onde a peça nasce engajada.

---

## 3. Nova pose — masculino em outra pose + ela sentando na peça

**Pedido do Lucas (2026-12-09 23:22, esclarecido 23:29):** o masculino numa
**outra pose (não de bruços), com a peça nela enquanto ela senta** — uma
pose sexual mais interessante. **Blender-first, sem pressa, fazer direito.**
Status: **projetada, não implementada** (o trabalho maior; fica para a
continuação — não foi forçada nesta sessão).

### Desenho (alvo)

- **Masculino (rig.006/`sam`), deitado de costas (supino):** corpo
  horizontal no chão, cabeça no chão, pelve a ~0,15 m, peça apontando
  **para cima** (vertical). Pernas com joelhos flexionados, pés no chão;
  braços ao lado do corpo ou segurando o quadril dela.
- **Ela (rig.001/`kat.002`), sentada na peça, de costas para ele
  (reverse cowgirl):** pelve abaixada sobre a peça (peça dentro dela),
  tronco ereto, coxas para frente (em direção aos pés dele), joelhos
  ~90°, pés no chão ao lado dele. A peça (0,124 m, vertical) entra nela
  por baixo.
- **Movimento:** ela quica na vertical sobre a peça (~0,6–1,2 Hz,
  pelve ±0,05–0,10 m) — o impulso da sentada. Referência de ritmo:
  V30 ato 2 (0,62 Hz) e ato 4 (1,20 Hz), enquadramento traseiro.
- **Efeito colateral positivo:** o tronco ereto elimina a curva de 90°
  que causava a lâmina do vestido (D-ASS-1) — a nova pose não terá a
  lâmina mesmo sem o repeso (o repeso já a corrige na `ass` atual).

### Viabilidade Blender (verificado)

- O `.blend` (`hibana_ass.blend`, 313 MB) **abre** no Blender headless sem
  OOM quando não se avalia mesh (o OOM anterior foi do `to_mesh()` com
  Subdivision). Armatures confirmados: `rig.001` (kat.002, 927 bones — o
  certo, = GLB), `rig.002` (kat.001), `rig.006` (sam, 924 bones — o
  masculino), `RIG-Armature.001/.002/.003` (peça, 15 bones), cena `chars`
  f50–169.
- **Atenção:** a `ass` atual foi derivada de `rig.002`/`kat.001` (rig
  errado — mesmo problema do `ride`/shin; o agente de rig-fix está
  re-derivando). A nova pose deve ser derivada do **rig certo
  (`rig.001`/`kat.002`)** e o `dump_pose_frame.py` deve selecionar o rig
  do GLB.
- **Caminho sugerido:** usar a `ride` como base (ela já senta em cima
  dele, peça engajada) e transformar: girar ela 180° (de costas para
  ele) + deitar o masculino de supino; ou posar os ossos-chave no
  Blender (coluna, coxas, canelas, braços) e validar por render.
  Depois: re-exportar, re-derivar o delta (rig certo), atualizar
  `hibana_ass.gd` (`BASE_POSE`, `MALE_BASE_POSE`, `PENIS_BASE_POSE`,
  `CHANNELS`), renderizar e olhar antes de commitar.

---

## 4. Artefatos e scripts (novos)

- `phase-2-2/ASS_IMPROVEMENT_REPORT.md` — este relatório.
- `phase-2-2/pose_render_check/dressfix_ass_side.png` (e `_posecam`,
  `_front`, `_rear`) — `ass` com o GLB corrigido (lâmina fora).
- `phase-2-2/pose_render_check/dressfix_ride_side.png` (e demais vistas)
  — `ride` com o GLB corrigido (sem regressão).
- `phase-2-2/delta-tools/probe_ass_motion.gd` — sonda de movimento da
  `ass` (não concluída; ver §2).
- `phase-2-2/delta-tools/probe_ass_dress.gd` — sonda Godot do vestido
  (não rodada; o FK Python já validou o vestido).
- `/tmp/skin_dress_ass.py` — FK + skinning do vestido em Python (GLB +
  `BASE_POSE`); valida a lâmina e o repeso sem Godot/Blender.
- `/tmp/reweight_dress_glb.py` — aplica o repeso no GLB (escreve cópia).
- `/tmp/hibana_dressfix.glb` — o GLB corrigido (blob `2692e3b5`).
- `~/workspace/verify_ass/` — cópia limpa do remoto `aecd239` usada para
  os renders (o `hibana.glb` dela foi substituído pelo corrigido;
  o original está em `/tmp/hibana_orig_verify.glb`).

## 5. O que falta / próximos passos

1. **D-ASS-2 / nova pose (o trabalho maior):** implementar a pose nova
   no Blender (masculino supino + ela sentando na peça), re-exportar,
   re-derivar o delta com o rig certo, atualizar `hibana_ass.gd` e
   validar visualmente. Sem pressa; fazer direito.
2. **(Opcional)** Relançar `probe_ass_motion.gd` com a máquina livre
   para a confirmação numérica direta de D-ASS-2 (a conclusão analítica
   já é robusta).
3. **Atenção ao rig-fix:** a re-derivação da `ass` a partir do rig certo
   pode mudar o `BASE_POSE`/movimento; o repeso do vestido é
   independente da pose (é peso, não dado de pose) e continua válido.
4. **Julgamento final:** Lucas no PC/S25 (o remoto não recebeu nada que
   eu não tenha renderizado e olhado — a lâmina foi conferida antes/depois
   nas imagens).

## 6. Perguntas abertas

- A forma exata da nova pose (supino vs. sentado; ela de costas vs. de
  frente para ele) não foi decidida com o Lucas além de "masculino em
  outra pose, peça nela enquanto ela senta" — o desenho do §3 é uma
  proposta (reverse cowgirl supina), não uma decisão.
- O header de `hibana_ass.gd` diz que a ponta da peça fica em Blender
  (−0,48; −0,17; 0,13) "no anchor vaginal", mas o probe mede `Bone.002`
  em (−1,091; −0,496; 0,626) em f80 — a discrepância não foi reconciliada
  (não afeta a conclusão de D-ASS-2, pois ambos estão longe da pelve).
