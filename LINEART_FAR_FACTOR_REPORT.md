# Lineart — teste do `far_factor` para o resíduo de mecha frontal (D1)

## Veredito
**NENHUM valor de `far_factor` remove o resíduo. Nenhum commit, nenhum push.**
O `far_factor` 3,0 (sugerido) e 4,0 (o máximo do `hint_range`) não removem os
traços em `ride`/`boner`/`cum` de frente. Os dedos e a ponta do nariz **não**
afinam em 3,0 nem em 4,0 (o risco temido não se materializou) — mas como o
resíduo não some, não há fix para empurrar. A alternativa é o aceite do Lucas
no PC (se os traços leem como cabelo, nada muda).

## O que foi testado
- **Valores:** `far_factor` 2,0 (baseline, o atual) → 3,0 → 4,0 (máximo do
  `hint_range(1.5, 4.0, 0.5)`). 2,5 não foi testado: é mais fraco que 3,0, e
  se 3,0 não remove, 2,5 também não removeria.
- **Base:** cópia limpa do remoto `b76b533` (`~/workspace/verify_lineart_ff/`,
  `git archive` + texturas `hibana_emit_*`, import Godot 4.7.2 exit 0).
  O shader no remoto é byte-idêntico ao de `bbd781a` (md5 `c73b0ecc`); os
  commits posteriores (`5aa2a29`, `68dde6b`, `bb032b4`, `aecd239`, `776185a`)
  tocam `pose_stage.gd`/`.tscn` e poses, não o shader — os renders valem.
- **Renders:** `render_rtlineart_check.gd` (caminho real do palco, Xvfb,
  960×720, frente/sideL/sideR/motion), poses `ride`/`boner`/`cum`/`base`/`blow`,
  em cada valor de `far_factor` — 20 renders por valor, todos `err=0`
  (prefixos `ff20_*`, `ff30_*`, `ff40_*`).
- **Leitura:** crops 3× (NEAREST) da região do rosto (`ride`/`boner`/`cum`
  frente) e do rosto + mãos (`base` frente), lidos um a um; contagem de
  pixels escuros (lum < 60) nos crops; comparação `compare_la.py`.
- **Diagnóstico vermelho:** `line_color` em vermelho no `far_factor` 3,0
  (`red30_ride/cum_front.png`) — prova quais traços são lineart (ficam
  vermelhos) e quais são geometria (ficam como estão).

## Resultados

### 1. O resíduo NÃO some em 3,0 nem em 4,0
Os traços finos pretos perto da boca/queixo e no cabelo continuam
claramente visíveis em `ride`, `boner` e `cum` de frente, nos três valores.
Redução de pixels escuros nos crops do rosto (vs 2,0):

| Pose/rosto | ff=3,0 | ff=4,0 |
|---|---|---|
| ride | −0,4% (−873 px) | −0,7% (−1.467 px) |
| boner | −0,1% (−297 px) | −0,1% (−180 px) |
| cum | −0,3% (−630 px) | −0,3% (−540 px) |

Mudança total na imagem (`compare_la.py`, ff20→ff30): 0,01–0,66% por
visão; ff20→ff40: 0,02–0,71%. O resíduo é só 4–6 traços finos — a
mudança é pequena em pixels, mas **visualmente os traços continuam lá**.

### 2. Dedos e ponta do nariz NÃO afinam (o risco não se materializou)
- `base` frente, rosto e mãos, 3×: idênticos em 2,0 / 3,0 / 4,0 a olho.
  Os dedos continuam com contorno individual; o nariz continua sutil
  (como no 2,0); o contorno externo do cabelo e as silhuetas intactos.
- Pixels escuros: `base` rosto 0,0% (3,0 e 4,0); mão L −0,2% (3,0) /
  −0,5% (4,0); mão R −0,3% (3,0) / −0,5% (4,0). Perda mínima, sem
  efeito visual.

### 3. Diagnóstico vermelho (ff=3,0): o resíduo É lineart — mas de mecha larga
- As linhas finas **brancas** no cabelo são geometria do cabelo (não são
  lineart — ficam brancas no teste vermelho).
- As linhas finas **pretas** perto da boca/queixo e no cabelo são lineart
  (ficam **vermelhas** no teste) — o resíduo D1 é lineart de verdade,
  não sombra nem geometria escura.
- **Causa:** as mechas do resíduo são **largas (> 6 px)**, como o agente
  do lineart já tinha medido. O teste de persistência classifica uma
  feição como "fina" só se os far samples (±`line_width_px × far_factor`)
  caírem fora dela. Com mecha > 6 px, os far samples a ±4,5 px (3,0) e
  até ±6,0 px (4,0) continuam **dentro** da mecha → persistência ≈ 1 →
  a borda é mantida, por desenho. O `far_factor` não consegue remover
  mecha larga: subir mais (além do máximo 4,0) comeria contornos reais
  (dedos ~8–12 px, nariz ~10–15 px) antes de remover as mechas.

### 4. Laterais sem regressão
sideL/sideR mudam 0,01–0,13% entre 2,0 e 4,0 — o resíduo é só de frente,
e os lados continuam limpos em todos os valores.

## Conclusão
- **Não há valor de `far_factor` que remova o D1 sem prejuízo.** 3,0 e 4,0
  (o máximo) não removem; subir além de 4,0 iria na direção errada
  (comer dedos/nariz antes das mechas).
- **Nenhum commit, nenhum push.** Não há fix para empurrar — empurrar
  3,0 ou 4,0 seria uma mudança sem efeito no defeito.
- **Alternativa:** o Lucas julga no PC se os traços leem como cabelo.
  Eles seguem a direção do cabelo e leem como mechas individuais (não
  como rabisco caótico), e o rosto continua legível — foi por isso que o
  validador chamou o D1 de "menor". Se ele aceitar como cabelo, o D1
  fecha sem mudança.
- **Se ele quiser os traços fora:** o fix **não** é `far_factor`. Seria
  outro mecanismo (ex.: máscara na região do cabelo, teste sensível à
  largura da mecha, ou só arestas marcadas como o Line Art do Blender) —
  trabalho maior, não um ajuste de uniforme. Não tentei nenhum desses
  aqui (fora do escopo: testar o `far_factor`).

## Evidência
- Renders: `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/ff20_*`,
  `ff30_*`, `ff40_*` (20 por valor, 5 poses × 4 visões), `red30_ride/cum_*`.
- Crops 3×: `ff20/ff30/ff40_{ride,boner,cum}_face.png`,
  `ff20/ff30/ff40_base_{face,handL,handR}.png`.
- Cópia limpa: `~/workspace/verify_lineart_ff/` (de `b76b533`; o shader
  nela foi editado para os testes — a cópia não é o jogo).
- O `ERROR: ERR_CANT_OPEN` em cada invocação headless é pré-existente
  (audit §2.2), não é do lineart.
