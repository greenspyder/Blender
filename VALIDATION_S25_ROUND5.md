# Validação S25 — Rodada 5 (ajustes finos: chair)

- **Base:** `3c13c9e` (rodada 4) → **HEAD:** `b5d108b` (1 commit)
- **Branch:** `rose/buburosto-phase-2-2-refinement`, sem push.
- **ZIP:** `ROSE_1_4_10_Phase_2_2_Candidate_b5d108b.zip`
  - 49.848.369 bytes, 277 arquivos
  - SHA-256 `19854f067ba60cd352920cda4fbc79902e3922271904e049db5f9f67cefc6746`
- **Escopo (decisão do dono, 2026-12-07 20:00):** só a posição `chair` + double check.
  A rodada 5 foi aberta com "outras poses" junto; o dono corrigiu o escopo
  ("eu só pedi pra mudar uma posicao e fazer um double check"). O coordenador
  da rodada travou (11 min, 0 commits, só a sonda `r5_probe_chair.gd`) e foi
  fechado; o ajuste foi feito direto por Muse.

## Veredito

**Escopo da rodada 5 verificado. O ajuste da chair funciona e não quebrou
nada que já não estivesse quebrado.** Item 8 (clipping da peça) continua
aberto — é trabalho de malha na fase toon/reshape, fora desta rodada.

## 1. Chair — sentar mais para trás no assento (V2)

**Defeito medido (sonda `r5_probe_chair`, baseline `3c13c9e`):** na `chair` a
pelve assentava 0,069 m à frente do centro do assento (z local −0,0687,
fração −0,45 da meia-profundidade; só 0,084 m da borda anterior).

**Tentativa que NÃO funcionou:** recuar a referência da pelve
(`preview.travel.z −0,047·leg`). O corpo recuou 0,025 m no mundo, mas o
assento é reposicionado sob o meio dos glúteos quando o quadril se afasta
dele, então o assento seguiu o corpo e a posição relativa não mudou
(fração −0,451 → −0,444). Revertida.

**Ajuste aplicado (`gameplay.gd`, `place_pose_support`):** o assento nasce
0,03 m à frente do meio dos glúteos — só na `chair`, não na `chair_lean`
(depreciada, não se toca).

**Medido (sonda, antes → depois):**

| Medida | Antes | Depois |
|---|---|---|
| Pelve, z local no assento | −0,0687 m | −0,0302 m |
| Pelve, fração da meia-profundidade | −0,451 | −0,198 |
| Pelve → borda anterior | 0,0836 m | 0,1221 m |
| Pelve → borda posterior | 0,2210 m | 0,1825 m |
| Glúteos, z local no assento | +0,0916 m | +0,1317 m |
| Tronco (up) | 0,9975 | 0,9957 |
| Contato | vaginal | vaginal |
| Satisfação (240 ticks) | 8,2 | 8,4 |
| Zona lat / prof | 0,038 / 0,012 | 0,038 / 0,012 |
| Coxas apoiadas no assento | sim / sim | sim / sim |
| SCRIPT ERROR | 0 | 0 |

A pelve recuou **0,039 m** no assento, e está 0,039 m mais longe da borda
da frente. Guardrails intactos.

## 2. Double check

- **`adult_position`:** 3 falhas, as mesmas pré-existentes (nenhuma da
  cadeira): "o peito respira no oral", "o tip fica abaixo dos olhos",
  "a base fica baixa no quadro, presa no quadril".
- **`buburosto_postural_fidelity`:** 6 falhas com a mudança; **5 na
  baseline limpa (`3c13c9e`)**, medida para comparar. As 6 são da família
  "rear/prone apoia depois de transição", pré-existente e variável entre
  corridas (a composição reshuffla: 3 em comum, 2 só na baseline, 3 só com
  a mudança). "Rear apoia depois de chair" está nas DUAS — é pré-existente,
  não causada pelo ajuste. A pose `chair` em si passa em todas as
  transições (dy 0,002–0,017 para entrar; assento sempre visível).
  Logs em `s25-feedback/round5/verify/`.
- **Regressão completa do lote:** continua pendente (regra do dono: uma
  vez por lote, antes do próximo ZIP de lote). Não rodada nesta rodada, a
  pedido de rapidez do dono.

## 3. Verificação do ZIP

- Extração OK; `project.godot` na raiz; sem tests/tools/tutorial/
  authoring/.godot/.py; só `LEIA_PRIMEIRO.md` + `assets/hands/CREDITS.md`.
- Import exit 0, 0 "error"; BUBUROSTO repete `queda_labio_mm -15.8` e
  `verts_boca 435`.
- Cena principal 180 quadros exit 0, 0 `SCRIPT ERROR`.

## 4. O que testar no S25 (roteiro curto)

1. **Chair:** ela está sentada mais para trás no assento? (Comparar com o
   ZIP `3c13c9e`: a pelve estava perto da borda da frente; agora está mais
   centralizada.) O resto da pose é igual — tronco ereto, peça horizontal.
2. O resto do checklist da rodada 4 continua valendo (chest_close vertical
   e encaixada sem mãos; palmas para o corpo ao agarrar; agarrar por lado;
   rear sem corte automático de câmera; Soltar/Apresentar/Adulto ausentes;
   chair_lean depreciada). O grip oral continua adiado.

## 5. Itens abertos

- **Item 8 — clipping da peça (28–31 mm):** aberto. A malha não tem
  abertura modelada; o fix é trabalho de malha na fase toon/reshape.
- **Postural BUBUROSTO (6):** família "rear/prone apoia depois de
  transição", pré-existente e variável. Não é regressão da rodada 5.
- **`adult_position` (3) e `adult_gameplay` (1):** pré-existentes, não
  re-medidos em profundidade.
- **Regressão completa do lote:** pendente antes do próximo ZIP de lote.
