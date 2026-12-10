# Fix do ritmo do `blow` — D-N1 (1,00 → 1,33 Hz) + boca por engajamento — RELATÓRIO FINAL

**Agente:** ritmo do `blow` (D-N1, P1) — relançamento do `c7bfa7b0` (bloqueado, só
medição/desenho). **Tema:** Fidelidade V30.
**Data:** 2026-12-10 ~10:30–14:30 (-03).
**Commit:** **`6ecaed0`** — "Retune blow rhythm to 1.33 Hz and drive mouth by
engagement", em `rose/menu-v2`, sobre `ae412ab` (rebaseado 2×: `4a489f0` e
`ae412ab` avançaram durante a verificação; o push final foi fast-forward).
Só `DynamicInteraction/game/poses/hibana_blow.gd` (+135/−48). Nada do `ride`
tocado (delta PC-confirmado intacto).

**Ponto de partida:** `BLOW_RHYTHM_FIX_REPORT.md` (`c7bfa7b0`) — executei o desenho
dele, com duas correções de rota (ver §6): a frequência viva era 1,00 Hz (não
0,343 Hz) e a boca precisava do drive por engajamento (V-VAL-10), não só do
retime.

## 1. O que foi medido no HEAD (antes do fix)

Sonda própria (`scratch/blow-rhythm/blow_rhythm_probe.gd`, modos `freq`/`mouth`/
`wide` — matemática pura a 120 Hz + palco com gap labial medido nos vértices,
mesmo método do validador do ciclo 2):

| Canal | Antes (HEAD `2fd5d1d`) | Alvo V30 |
|---|---|---|
| Cabeça viva (`sample()` / `DEF-spine.006`) | **1,0000 Hz** (período 1,0 s) | 1,33 Hz |
| Boca viva (`loop_fraction`) | **1,0000 Hz** | 1,33 Hz |
| Vaivém/mandíbula (`stroke_phase`, `jaw_fraction`, `thrust_mm`) | **0,3429 Hz** (70 frames) — mas **morto no palco** (o `blow` tem `sample()`, e `_drive_motion` retorna antes do ramo por frame; a peça é estática) | 1,33 Hz |
| Acoplamento boca↔peça (V-VAL-10) | **invertido**: gap 4,2 mm (f630) → 89,9 mm (f642) enquanto ponta→lábios 62,3 → 190,2 mm — a boca abria quando a cabeça se **afastava** da peça | boca abre com a peça introduzida |
| Parada da cabeça | **não existia**: `sample()` loopava para sempre (`congelado após t=3,0 s: false`) | cabeça para ~1,5 s antes do fluido |

Correção ao relatório anterior: o D-N1 vivo era 1,00 → 1,33 Hz (25% lento),
não 0,343 → 1,33 Hz — 0,343 Hz era só dos canais mortos. O fix retimou os dois.

## 2. O que foi feito (só `hibana_blow.gd`)

- **Retiming 1,33 Hz:** `STROKE_HALF/PERIOD_FRAMES` 35/70 → 9/18; loop do corpo
  e da boca 24 → 18 frames (`LOOP_PERIOD_FRAMES`); tabela `BODY_TABLE` com warp
  uniforme 4/3 em `sample()` (o ciclo de 24 frames da tabela é percorrido em 18
  frames de jogo; no wrap os índices 0/12 são idênticos — sem salto). Os 70/24
  frames do source ficam documentados como fato da fonte; o desvio é deliberado
  pelo alvo V30.
- **Boca por engajamento (V-VAL-10, coração do fix):** novo
  `engagement_fraction()` = 1 − `loop_fraction()` — 1 quando a cabeça está mais
  próxima da peça (ponta→lábios mínimo medido, 62,3 mm em f630), 0 quando mais
  longe (190,2 mm em f642). `lip_fraction()` segue o engajamento (mandíbula +
  lábios + queixo); `lip_gap_mm()` e `mouth_gape()` passam a usá-la.
- **Sucção na retirada (V24):** na metade de retirada do ciclo o lábio segura
  `SUCTION_HOLD = 0,35` da abertura no meio da retirada (lábio 0,85 com
  engajamento 0,5, contra 0,5 sem a sucção). Contínua nos dois lados do meio do
  loop e no wrap. O afundamento da bochecha em si é Blender-first (não há ossos
  de bochecha no `BODY_TABLE`) — fora do meu escopo.
- **Parada da cabeça (V30 ato 3):** `HEAD_STOP_FRAME = 684` — 3 ciclos completos,
  depois a cabeça segura a posição engajada com a boca aberta ao redor da peça;
  o fluido começa em f722, **38 frames = 1,58 s depois** (≈ os ~1,5 s do V30; no
  source a ação termina em f693, 1,21 s antes). A parada vale para sempre até o
  usuário agir (o botão "Animação" do palco controla). Conflito de comentários
  registrado no código: o comentário antigo de `sample()` dizia que a blow "não
  para sozinha" — o V30, o palco e esta tarefa dizem o contrário.
- **Balanço axial invertido (31 mm):** corrigido pelo acoplamento — a boca agora
  tem pico exatamente no engajamento máximo (cabeça mais próxima). A tabela em
  si (o gesto) não foi editada: é dado do Blender, do agente de postura (D-N2).
- **Não tocado:** fluido (canal separado, `811ee61`/`ab2ebc9`), `ORAL_FEED_MAX`/
  slider da peça, bloqueio de entrada desalinhada (teste de alinhamento vive no
  palco, não neste arquivo), `BASE_POSE`/postura (D-N2), canal da garganta/
  abertura deformável (clipping/anatomia, Blender-first).

## 3. Números depois do fix (medidos, 3× — `2fd5d1d`, `4a489f0`, `ae412ab`)

| Item | Antes | Depois | Veredito |
|---|---|---|---|
| Frequência do lábio | 1,0000 Hz | **1,3333 Hz** (período 0,7500 s) | ✅ alvo exato |
| Frequência da cabeça | 1,0000 Hz | **1,333 Hz** (picos a 0,75 s; a média 1,3688 Hz inclui o intervalo truncado pelo início da parada em t=2,25 s — não é o período do ciclo) | ✅ alvo |
| Vaivém/mandíbula (`stroke_phase`) | 0,3429 Hz | **1,333 Hz** (f635→0, f644→0,5 introduzido, f653→0) | ✅ (canal de referência) |
| Gap labial no engajamento máx. (t=0, ponta→lábios 63,7 mm) | 4,2 mm (boca fechada com a peça perto) | **79,0 mm** | ✅ V-VAL-10 invertido |
| Gap labial no engajamento mín. (t=0,375, ponta→lábios 184,1 mm) | 89,9 mm (boca aberta com a peça longe) | **4,6 mm** | ✅ |
| Sucção na retirada (t=0,1875, meio da retirada) | — (boca fechando junto) | **gap 69,8 mm** com a cabeça já a 88,7 mm da peça; na aproximação, no mesmo engajamento (t=0,5625), gap **44,8 mm** — a boca fica 25 mm mais aberta na retirada que na aproximação | ✅ V24 (assimetria medida) |
| Parada da cabeça | nunca parava | **para em f684 (t=2,25 s)**; gap/head/jaw constantes de t=2,25 a t=6,0; fluido em f722 (t=3,83 s) → **gap de 1,58 s** | ✅ ~1,5 s do V30 |
| Pose segurada = pose engajada | — | `held_wide` **byte-idêntico** a `engaged_wide` (mesmo sha256) | ✅ sem salto na parada |
| Fluido | — | fio branco fino visível em `fluid_side` (t=4,5); evento f722–775 intocado | ✅ sem regressão |

## 4. Renders (olhados antes do commit)

`scratch/blow-rhythm/renders/` (prefixos `after_fix_*` e `final_*`; os `final_*`
são do HEAD empurrado, byte-idênticos aos `after_fix_*`):

- `*_engaged_wide.png` (t=0): peça na cara dela, boca aberta ao redor (79 mm
  medido) — a peça cobre a boca neste ângulo, a abertura é provada pela
  medição de vértices, não pelo pixel.
- `*_withdrawn_wide.png` (t=0,375): cabeça recuada, boca fechada (4,6 mm),
  peça afastada — o contraste engajado/retirado é o fix visível.
- `*_held_wide.png` (t=3,0): idêntico ao engajado — cabeça parada, boca
  segurada aberta.
- `*_fluid_side.png` (t=4,5): mesma pose segurada + fio de fluido fino.
- `*_engaged/withdrawn_side.png`: perfil — cabeça junto/afastada da peça.

**Observado e NÃO resolvido (fora do escopo, para D-N2/clipping):** a peça
continua a 63,7 mm dos lábios no engajamento máximo (não entra na boca — o
desvio lateral 76–90 mm persiste); a glande encosta/pressiona o queixo no
engajado (o clipping de 66 mm pré-existente). O meu fix muda QUANDO a boca
abre, não ONDE a peça está. Rosto barbado do masculino no canto superior
(V-VAL-14) e mãos em garra (V-VAL-13) visíveis nos wides — pré-existentes.

**Armadilha de render registrada:** o `Vector3.FORWARD` do osso da cabeça
aponta para trás dela (a face é +Z no modelo) — os dois primeiros passes de
close mostraram a nuca/cabelo. O close certo usa `basis * Vector3.BACK` a
0,8 m com up de mundo. O modo `mouth` do validador do ciclo 2 tem o mesmo
defeito no shot frontal.

## 5. O que falta

- [ ] **D-N2 (postura/blow re-pose):** trazer a peça para dentro da boca
  (desvio lateral 76–90 mm → ≲10 mm). Sem isso, a boca abre "ao redor" de uma
  peça que está a 63,7 mm — o acoplamento está certo, a geometria não.
- [ ] **Clipping/anatomia:** canal da garganta + abertura deformável; limite de
  introdução + engasgo (56 mm / 146 mm sobre a ponta da malha); bloqueio de
  entrada desalinhada (teste de alinhamento no palco). `ORAL_FEED_MAX` (95 mm)
  continua empurrando a ponta 23 mm no volume fechado da cabeça — não piorado,
  não corrigido.
- [ ] **Julgamento do Lucas no S25/PC:** em especial a parada de 1,58 s (o V30
  diz ~1,5 s; o source diz 1,21 s — escolhi o V30), o `SUCTION_HOLD = 0,35`
  (valor de desenho, nenhum vídeo dá a abertura em mm na retirada) e o ritmo
  percebido a 1,33 Hz.
- [ ] **Desaceleração antes da parada:** o V30 mostra os períodos alongando
  (0,67 → 0,75 → 0,92 → 1,0 s) antes de parar; o meu fix para de repente após
  3 ciclos uniformes. É um refinamento futuro, fora do pedido.
- [ ] **Validação no aparelho:** nada disto foi visto no S25 — headless não é
  aprovação.

## 6. O que eu aprendi

- **O número do relatório anterior estava errado no canal vivo.** O `c7bfa7b0`
  mediu 0,343 Hz lendo as constantes do vaivém — mas esses canais são mortos
  no palco (o `blow` tem `sample()` e o palco retorna antes do ramo por
  frame). O ritmo que o Lucas vê é o da tabela + `loop_fraction()`: 1,00 Hz.
  Re-medir no HEAD, no palco, antes de afirmar o número de partida — foi o
  que a tarefa pedia e o que salvou o fix de mirar o alvo errado (0,343 → 1,33
  seria 3,88×; o certo era 1,00 → 1,33, 4/3).
- **A inversão não estava no gesto, estava no acoplamento.** A tabela da cabeça
  e a boca estavam dessincronizadas por construção (24 vs 70 frames). A
  correção não é reescrever o gesto — é trocar o sinal do drive pelo
  engajamento medido (ponta→lábios 62,3 → 190,2 mm). O `engagement = 1 − loop`
  parece trivial, mas é a diferença entre "a boca abre quando a peça entra" e
  "a boca abre quando a peça sai".
- **`git fetch <branch>` não atualiza o remote-tracking.** O primeiro rebase
  tentou reaplicar commits antigos (e conflitou em `pose_stage.gd`) porque
  `origin/rose/menu-v2` estava velho — o fetch só alimenta o `FETCH_HEAD`.
  Rebasear pelo hash do commit (`git rebase 4a489f0`) resolve; e o rebase
  precisa da identidade por env var, senão ele aplica no índice e para
  ("all conflicts fixed: run git rebase --continue" + staged changes → commitar
  e depois `--continue`).
- **O branch anda enquanto se verifica.** O remoto avançou 3× durante este
  trabalho (`2fd5d1d` → `4a489f0` → `4af074f` → `ae412ab`); dois pushes foram
  rejeitados. Verificar rápido e empurrar logo após o rebase — a janela entre
  "verificado" e "empurrado" é o risco.
- **Render close no quadro da cabeça mente.** A 0,45 m no quadro do osso, a
  câmera cai dentro do cabelo comprido (D-N5); e `FORWARD` é a nuca. Close de
  boca: 0,8 m no lado `BACK`, up de mundo — e a prova da abertura continua
  sendo a medição de vértices, porque a peça cobre a boca no ângulo frontal.
- **A parada da cabeça era "não implementada", não "decidida".** O comentário
  de `sample()` ("a blow não para sozinha") contradiz o comentário do palco
  ("a blow para o movimento sozinha depois de um tempo") e o V30. Quando dois
  comentários se contradizem, o vídeo e a tarefa mandam — e o conflito fica
  registrado no código, não escondido.
