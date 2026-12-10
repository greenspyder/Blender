# Blow re-pose (D-N2, P1) — relatório

**Agente:** postura do `blow` (D-N2, P1) — reposição, sessão `da2c3371`.
**Data:** 2026-12-10. **Tema:** Fidelidade V30.
**Base remota no início:** `fd09626`; **remoto atual (verificado 2026-12-10 ~20:00): `42da3f8`**
("Shorten amazon piece on the DEF chain to 150.4 mm (V-VAL-15 visual)").
**Status: re-pose Blender CONCLUÍDO e VERIFICADO (round-trip == live).**
**Transferência .gd: tabelas absolutas BASE_POSE + PENIS_BASE_POSE geradas e validadas
(resíduo de translação 0,0 mm); MALE_BASE_POSE (delta) + BODY_TABLE + montagem
do .gd + validação Godot + commit = passo seguinte (inputs prontos, procedimento
documentado abaixo).**

> Regra do Lucas (2026-12-10 16:47): validar sempre com prints — renders no
> Godot mesmo; o Blender serve como referência/comparação. Este relatório traz
> as medições Blender (a prova Godot do .gd novo é o passo seguinte).

## 1. O defeito (D-N2) e a causa raiz

O `blow` renderizava **deitado/horizontal** (corpo estendido, flutuando) vs o
oral ereto/ajoelhado do V30 ato 3. Causa raiz (provada por medição): a
`BASE_POSE` vigente foi derivada do **rig errado**. O `hibana_blow.blend` tem
três rigs; as malhas (`head.002`, `body.011`) são dirigidas por **`rig.002` /
`kat.001`**, mas o dump que gerou a `BASE_POSE` selecionou `rig.001` /
`kat.002` (hold estático após f577). `BASE_POSE` (de `rig.001`) e `BODY_TABLE`
(de `rig.002`) vinham de **rigs diferentes**. Além disso o staging do próprio
`.blend` é incoerente (tronco dela 63–78° da vertical, joelho L abaixo do
chão, ele deitado curvado, ela de frente para +X e ele para −X). O re-pose é
um **re-staging**, não um ajuste.

## 2. O re-pose (Blender-first, `rig.002`/`kat.001`)

Alvo (V30 ato 3, frames `f_045`/`f_050`/`f_055`): ela ajoelhada ereta
(seiza, apoio nos próprios joelhos — D1), tronco ~45° à frente, cabeça
inclinada para trás, boca ao redor de uma haste **vertical**; mãos dela
sobre as próprias coxas (não na peça); ele em pé à frente, pelve 0,82 m,
tronco vertical; peça estática, base na pelve dele, eixo vertical inclinado
7,8° para ela; ponta 50 mm dentro dos lábios no engajamento, 10 mm fora na
retirada; balanço 60 mm ao longo do eixo (escala 0,335 do balanço original
de 179 mm).

Arquivo de trabalho: `scratch/blow-repose/hibana_blow_reposed.blend`
(37.654.984 bytes, salvo 2026-12-10 20:04 — rig-only, 3 rigs + ações).
Arquivo-base: `hibana_blow_rigonly.blend` (37.697.068 bytes).

### 2.1 Números — antes → depois (round-trip, f630 engajado)

| medida | antes (base `f93589d`, palco) | depois (re-pose, round-trip f630) |
|---|---|---|
| postura dela | deitada, tronco 63–78° | ajoelhada ereta, tronco 45°, pelve 0,10 m |
| pelve (DEF-spine) vs alvo | — | **0,0 mm** |
| mãos (DEF-hand.L/R) vs alvo (coxas) | — | **0,2 / 0,0 mm** |
| pés (DEF-foot.L/R) | — | 28,3 / 0,3 mm |
| boca ↔ eixo da peça (lateral) | 76–90 mm (BV-01: ponta 63,7 mm dos lábios, na queixo) | **4,2 mm** |
| ponta além dos lábios (engajado) | +57,4 mm mín. nunca entra (ponta no queixo) | **+43,9 mm** (alvo ~50 mm) |
| ponta além dos lábios (retirada, f642) | 193 mm (boca fecha no vazio) | +30,4 mm (alvo −10 mm — ver §5) |
| lateral na retirada (f642) | — | 39,3 mm (alvo ≲10 mm — ver §5) |
| masculino (DEF-spine etc.) | deitado, pelve 0,06 m | em pé, pelve 0,82 m, erro máx. **0,6 mm** |
| peça (Bone base / cauda) | haste 0,092 m (colapsada, v6) | base **0,0 mm**, cauda **3,1 mm**, haste 0,198 m |

Resíduos que ficam (vivos, reproduzem no round-trip): pescoço
(DEF-spine.006) 167,5 mm — trocado pelos lábios (peso 0,3 no GN, §2.2);
canela L (DEF-shin.L) 169,8 mm — joelho L fora do alvo (pé L a 28,3 mm);
mandíbula 102,9 mm; nariz 58,5 mm. Nenhum deles impede o engajamento
(lábios 13,7/8,9 mm).

### 2.2 Método (solvers v1–v9, Gauss–Newton amortecido, Jacobiano numérico)

- **v7 (o solver principal):** masculino PRIMEIRO → tronco dela por
  colocação direta em forma fechada (L0 medido 0,6832 m, inclinação 45°,
  iteração até <5 mm; a rotação usa a conjugação pelo quaternion de rest
  do osso — a tentativa v4 falhou por usar o quaternion do objeto) →
  cabeça/lábios GN → membros GN → polimento ponderado → peça → balanço
  0,335 → reescrita das fcurves → round-trip. Pelve 0,0002 mm, mãos 0,0 mm.
  **O processo v7 morreu (OOM) após o solve da peça, antes de salvar** —
  recuperado pelo `recover7.py` (re-solve do masculino + aplica os controles
  salvos em `solved_live.json`).
- **v8/v8b (o achado CHILD_OF, §3):** fix do round-trip das mãos/peça.
- **v9 (polimento do engajamento):** GN cabeça/lábios com peso do pescoço
  0,3 (lábios 37,7 → 13,7/8,9 mm) + cauda da peça com root rot + Bone rot
  (limite 0,4 rad; cauda 32,7 → 3,1 mm; base 18,0 mm — a rotação da raiz
  deslocou a base).

## 3. Achado: CHILD_OF quebra o round-trip (e o dump)

**Diagnóstico provado** (`diag_childof.py`, `test_childof_settle.py`):
`hand_ik.L` CHILD_OF → `rig.006` `hips` (inf. 1,0); `hand_ik.R` → `rig.006`
`shin_tweak.R`; peça `root` CHILD_OF → `rig.006` `hips`. Os `inverse`
dessas constraints foram autorados para a pose ORIGINAL do masculino
(deitado). No arquivo salvo / avaliado por fcurve, o CHILD_OF **é aplicado
mas coloca a mão/peça no lugar errado**: mão L 947,1 mm do alvo (mão R
501,6 mm; peça Bone 926,9 mm) — aproximadamente o deslocamento da pelve
dele (0,926 m). Com `influence=0` a mão cai a 40 mm do alvo. Repetir
`view_layer.update()` NÃO resolve (não é depsgraph defasado). A sessão
live (direct-set) estava exata (0,0 mm) porque o GN resolveu os locs
**com** o CHILD_OF ligado naquele estado.

**Fix (v8/v8b):** keyframar a `influence` do CHILD_OF para **0 em f630–693**
(só a janela re-posada; fora dela a animação original mantém o parenting)
e re-resolver mãos e peça **sem** o CHILD_OF (alvos em espaço-mundo).
Round-trip passa a reproduzir o live (mãos 0,2/0,0 mm; peça base 0,0 mm).
**Consequência para o dump:** o dump para o `.gd` TEM que ser feito no
arquivo com o CHILD_OF desligado na janela (ou os ossos CHILD_OF-driven
saem ~0,93 m errados). O jogo nunca tem CHILD_OF (locais absolutos), então
o fix só torna o authoring/dump determinístico.

## 4. Achado bônus (coordenador): a referência certa no quadro bind-v3

Relatório `MALE_BODY_FIX_REPORT2.md` §9 (agente do corpo do masculino,
`e2f9ff1`): ponta→cabeça 56,1 mm (t=0) / 31,8 mm (t=0,375); ponta→queixo
**128,6 mm constante**; o global do queixo (`DEF-jaw`) fica **congelado**
em (0,459, 0,462, −0,504) enquanto a cabeça se move; o centroide labial
por skinning congela em (−0,189, 0,744, 0,164); a base do osso da cabeça
cisalha. **Revisão do meu alvo:** em Blender os lábios SÃO a referência
certa (seguem a cabeça no rig). No palco bind-v3, medir engajamento
**só por ossos (`_bone_world`)**, nunca por skinning; e validar se os
ossos dos lábios acompanham o balanço — se não acompanharem, é defeito
do palco/bind (rosto destacado), não da pose. A cabeça (que se move)
NÃO é a referência da boca.

## 5. O que falta / limitações honestas

1. **Retirada (f642):** lateral 39,3 mm e ponta +30,4 mm (alvo −10 mm).
   O balanço 0,335 move a boca só ~14 mm ao longo do eixo (o balanço
   original move a boca de lado, +34 mm em Y, não ao longo da haste).
   O quadro engajado (o que decide BV-01) está correto; a retirada é
   um refinamento (re-dirigir o balanço para o eixo da peça).
2. **Pescoço 167,5 mm / canela L 169,8 mm** (§2.1) — resíduos do GN.
3. **Cabeça dele (BV-06):** `193a3d6` esconde a malha `head_009` no palco
   (agente de cabeça) — não é meu item.
4. **BV-03/04/05** (olhos/cabeça, fluido, língua): agente
   `blow-visual-fix2` — coordenar o hunks (a inclinação da cabeça se
   sobrepõe: meu re-pose a define para boca-na-haste; BV-03 pode refinar).
5. **BV-07 FECHADO** pelo `e2f9ff1` (uniforme escuro + pele morena).
6. **Transferência .gd** (§6) — passo seguinte.
7. **Transferência do `.blend` completo:** `transfer_actions.py` morreu
   por OOM (0 bytes de log) ao carregar o `.blend` de 275 MB sob carga
   (~1,2 GB livres). O arquivo re-posado rig-only está salvo e verificado;
   a transferência para o `.blend` completo precisa de uma janela com
   mais memória livre (ou rodar sozinho na célula).

## 6. Transferência .gd — estado e procedimento

**Remoto atual: `42da3f8`.** Atenção: `c1e3c85` ("Seat penis into mouth in
blow and shrink head travel to relative stroke", agente blow-engagement)
já trata BV-01/02/08 **no `.gd`** (só `hibana_blow.gd`, 57 inserções):
- `PENIS_BASE_POSE["root"]["pos"]` deslocada pelo delta medido no palco
  (211,0 mm; fator de rest 0,4158) → glande 40 mm dentro dos lábios no
  engajamento máximo; 36,2 mm dentro na retirada.
- `HEAD_TRAVEL_SCALE := 0.2` em `sample()`: a cadeia da coluna do
  `BODY_TABLE` é escalada por 0,2 em torno do valor engatado (índice 0) →
  vaivém ~24 mm (o relativo do V30 ato 3).
**Reconciliação (DECISÃO a confirmar com o coordenador):** meu re-pose
coloca a peça e a boca no lugar certo **na `BASE_POSE`/`BODY_TABLE` novas**,
então o delta da peça do `c1e3c85` é naturalmente substituído (eu reescrevo
o `PENIS_BASE_POSE` inteiro a partir do dump novo — NÃO somar o delta de
novo) e o `HEAD_TRAVEL_SCALE` 0,2 **não pode ficar**: meu `BODY_TABLE` já
traz o balanço reduzido (0,335); 0,2 em cima dele daria ~2,8 mm axial
(cabeça quase parada). Proposta: `HEAD_TRAVEL_SCALE := 1.0` no meu commit,
com comentário (o balanço relativo agora é autorado na tabela). É um hunk
do agente de engajamento — sinalizado aqui para o coordenador confirmar.

**O que já está pronto (inputs):**
- `blow_new_f660_her.json` (224 KB), `blow_new_f660_male.json`,
  `blow_new_f660_piece.json`, `blow_new_cycle_her.json` (7,4 MB,
  f630–694 passo 2), `blow_new_rest.json` (parent map + rest).
  Dump de `dump_blow_new.py` (rig.002 explícito — nunca o seletor stock,
  que pega `rig.001`).
- `blow_new_base_abs.json` (228 ossos) e `blow_new_penis_abs.json`
  (15 ossos), gerados pelo meu `gen_abs_blow.py` (código próprio, a partir
  do formato documentado — NÃO rodei o script bindabs; li o algoritmo
  como texto). Método: Blender→Godot `C @ m @ Cinv`, translação ×1,0205;
  rest por caminhada no parent map do Blender; centragem em −root;
  local contra o global COMPOSTO do pai (absorve o shear); decomposição
  por norma-de-coluna + SVD ortonormalizado.
- **Validação das tabelas absolutas** (`check_abs_residual.py`):
  **resíduo de translação 0,0 mm (mediana e p90) em BASE e PENIS**;
  erro de rotação 0–4,1° (DEF-breast.L 4,1°, DEF-Bone.002 2,4° — shear
  intrínseco). NOTA: o "resíduo máx. 302,4 mm" do relatório inicial era
  artefato da métrica max-abs da matriz 4×4 (dominada pela escala, ex.
  DEF-breast.L escala 2,09/2,27/1,79) — a posição está exata. Não usar
  max-abs de matriz como métrica de posição.
- **Falta:** `MALE_BASE_POSE` (delta sobre o rest do `male.glb` — o
  masculino mudou: deitado → em pé) + `BODY_TABLE` (offsets de f660:
  rotação por transferência direta, posição por conjugação D) + montagem
  do `.gd` sobre o `42da3f8` + sonda Godot própria (nunca rodar as sondas
  bv2; medir por ossos `_bone_world`) + renders frente/lado/3-4 + commit.
  O `BODY_TABLE` atual do `.gd` é o formato híbrido (33 entradas,
  `rot` Euler YXZ + `pos` offsets de f660); a entrada 15 (f660) é zero.

## 7. Arquivos (todos em `phase-2-2/scratch/blow-repose/`)

- `hibana_blow_reposed.blend` (37.654.984 B, 2026-12-10 20:04) — **o re-pose**.
- `hibana_blow_rigonly.blend` (37.697.068 B) — base de trabalho (rig-only).
- `solve_repose7.py`, `recover7.py`, `fix8.py`, `fix8b.py`, `fix9.py` —
  solvers v7–v9 (v7 morreu por OOM antes de salvar; recuperado).
- `solved_live.json` (her, v7), `solved_live_male.json`,
  `solved_live_hands.json`, `solved_live_piece.json`,
  `solved_live_head.json` — valores resolvidos (live).
- `dump_blow_new.py`, `blow_new_f660_{her,male,piece}.json`,
  `blow_new_cycle_her.json`, `blow_new_rest.json` — dumps p/ o `.gd`.
- `gen_abs_blow.py`, `blow_new_base_abs.json`, `blow_new_penis_abs.json`,
  `check_abs_residual.py` — tabelas absolutas + validação.
- `probe_piece_chain.py`, `test_childof_settle.py`, `diag_childof.py`,
  `compare_live.py`, `diff_files.py`, `probe_fcpaths.py`, `test_direct.py`
  — diagnósticos (CHILD_OF provado).
- Logs: `solve7.log` (0 B — morto por OOM), `recover7.log`, `fix8.log`,
  `fix8b.log`, `fix9.log`, `dump_blow_new.log`, `transfer_actions.log`
  (0 B — morto por OOM).
- `V6_DIAGNOSIS_V7_PLAN.md` — diagnóstico v6 + plano v7.

## 8. O que aprendi

- **O seletor de rig do dump é a causa do D-N2**: `rig.001` (927 ossos)
  ganha do `rig.002` (924) por contagem, mas as malhas são de `rig.002`.
  Sempre fixar o rig pelo nome.
- **CHILD_OF com `inverse` autorado para outra pose não sobrevive a um
  re-pose do alvo**: no arquivo salvo ele aplica — errado (~0,93 m). Para
  re-posar, desligar o CHILD_OF na janela e resolver em espaço-mundo.
  E: **fcurves só avaliam no `frame_set`** — keyframar `influence` e
  medir sem `frame_set` dá o valor da propriedade, não da curva (foi o
  erro do fix8; o fix8b corrigiu com `frame_set` primeiro).
- **A cadeia da peça é rígida e curva** (COPY_ROTATION): só base + cauda
  definem a haste; os pontos intermediários não cabem no eixo reto.
  Resolver só a cauda (Bone rot) após a base.
- **Resíduo de matriz 4×4 não é erro de posição**: com escala ~2, o
  max-abs é dominado pela escala. Medir translação (posição) e rotação
  separadamente.
- **O balanço original move a boca de lado** (+34 mm em Y), não ao longo
  da haste — por isso a retirada fica 39 mm lateral. O balanço precisa
  ser re-dirigido para o eixo da peça (follow-up).
- **A referência de engajamento no bind-v3 é o osso do lábio**
  (`_bone_world`), nunca o skinning (congela) nem a cabeça (se move) —
  e o queixo (`DEF-jaw`) congela no palco (defeito do palco/bind).
- **Render e olhar antes de commitar; e validar com prints do Godot**
  (Lucas 16:47) — o Blender é referência, a prova é o palco.
