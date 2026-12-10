# Análise de estados — respiração, toque, reações, progressão/clímax, interação

**Data:** 2026-12-04 · **Baseline:** `5802b16a` · **Personagem prioritária:** BUBUROSTO
**Natureza:** análise APENAS. Nada foi implementado, nenhuma branch criada, nenhum
commit feito, nenhum arquivo do repositório tocado.

## Changelog

- **2026-12-04 — Varredura em fps nativo (detalhes sexuais).** Quatro frentes
  de medição quadro a quadro nos trechos de clímax/fluido e de contato
  rítmico dos 9 vídeos. Adendos por vídeo abaixo e no consolidado: **V3 —
  4 pulsos de jato** (74,80–75,75; 76,67–77,08; 79,03–79,97; 80,80–81,30 s);
  **reação da peça: não observável em nenhum vídeo**; frequências medidas
  (V1-R1 ~1,3 Hz; V2 ~1,0 Hz; V4 ~1,5 Hz; V5 ~1,0 Hz; V6-A ~0,7 Hz, B ~3,0 Hz,
  C ~1,6 Hz, D ~2,78 Hz (G21 resolvida, 2026-12-05), E sem vaivém); pausa pré-clímax medida (V7 ~1,8 s; V9 ~4 s; V8
  ~5 s; **V1 não tem pausa**); V6-D corrigido (fluido ~358,6 s; retirada
  total da peça 360,8–364,0 s); V5 com fase limpa longa e retorno abrupto
  pela peça (~87,6 s). Lacunas resolvidas: V6-A (contato raso), V6-E
  (dedos com unhas vermelhas), V2 (frequência), V3 (pulsos); resolvidas em
  2026-12-05: G7 (marca abdominal — anel estático), G12 (dois regimes de
  transição), G15 (V8 sem travamento; V7 travado em lag zero), G16 (ritmo
  do quadril por trecho; pausa de V8 sem periodicidade), G18 (onset E2
  ~440,2 s), G21 (B ~3,0 / C ~1,6 / D ~2,78 Hz), G22 (onset V5-T2 ~18,7 s),
  G23 (degrau único −11,8% da ponta de V3, sem pulsação), G24 (deformação
  ~11–13%); parcialmente: clímax feminino, V6-A5 ([NÃO OBSERVÁVEL] a 360p).
  Novos critérios: R4-S8 (peça sem reação no clímax), R4-S9 (frequências por
  regime), R5-C6 (ciclo da peça com quadril quase parado em `prone`).

## O que este documento é — e o que acrescenta

Complemento de `video-analysis.md` (postura, transição, contato, arquitetura) e
do roadmap (`docs/roadmap/ROSE_1_4_10_VIDEO_REFERENCE_ROADMAP.md`). A análise
existente documenta o que os corpos **fazem**; este documento documenta **como
mudam de estado ao longo do tempo** — respiração, toque, reações, progressão e
clímax, interação entre as personagens — e os aspectos artísticos e detalhistas
que a primeira análise não sistematizou. Onde este documento corrige a análise
existente, a correção está marcada como tal e listada na seção consolidada
(§10.5); onde confirma, não repete.

## Método e limites (ler antes de usar os tempos)

- **Fonte primária:** os 9 vídeos originais em
  `~/workspace/user/media_library/video/`, com quadros extraídos por `ffmpeg`
  em densidade maior que as pranchas de 12 quadros existentes
  (`phase-2-2/video-refs/v1-sheet.jpg … v9-sheet.jpg`).
- **Amostragem por grupo:** V1–V3 — 1 fps dos três vídeos na íntegra (137 +
  29 + 94 quadros), faixas a 5 fps nos trechos de ritmo e a 10 fps no corte
  de V1, detecção de cortes por variação de cena, quadros individuais em
  resolução original nos momentos de transição. V4–V6 — 1 fps dos três
  (27 + 100 + 457 quadros), pranchas lidas na íntegra, quadros individuais
  em resolução plena nos momentos-chave; segmentação de V6 corrigida por
  detecção de cortes (variação de cor média entre quadros de 1 fps + leitura
  direta). V7–V9 — 170 quadros a 1 fps, pranchas 6×6 por trecho, 20 quadros
  individuais nos momentos-chave; flash preto de V9 medido por luminância
  média a 10 fps (s 8–11).
- **Tempos:** aproximados, com incerteza de ±1 s (amostragem de 1 fps), salvo
  onde indicado (cortes detectados por cena, flash medido a 10 fps).
- **Áudio:** todos os vídeos exceto V4 têm trilha AAC estéreo (128 kb/s,
  duração integral), confirmada por `ffprobe`. **Nada foi ouvido.**
  Vocalizações, falas, gemidos e música estão registrados como "não avaliável
  por quadros" em todo o documento. A análise de áudio é trabalho separado —
  detecção de onsets vocais alinhados às linhas do tempo visuais deste
  documento — e é a maior lacuna restante (§10.6).
- **O que NÃO foi medido:** nenhum ângulo, altura, frequência ou amplitude
  abaixo foi medido por fotogrametria ou por tracking por quadro. Frequências
  citadas (~1,5 Hz em V1-R, ~0,5 Hz em V3-O3) são estimativas visuais por
  contagem de picos em faixas amostradas, com a incerteza registrada. Onde um
  critério verificável é proposto, ele vem com a incerteza e o método de
  medição no projeto. **Não tratar nenhuma estimativa desta análise como
  especificação fechada.**
- **Convenção de linguagem:** (a) **fatos observáveis** = o que os quadros
  mostram; (b) **interpretações prováveis** = leitura plausível do que os
  quadros sugerem; (c) **hipóteses técnicas** = propostas de implementação a
  validar; (d) **confirmações necessárias** = o que falta decidir ou medir.
- **Poses ROSE citadas:** `chair`, `surface` (depreciada na R1), `prone`,
  `chest_close`, `low_front`, `stand_lean`, `rear` — conforme o diagnóstico
  da Fase 2.2 (`DIAGNOSIS_2_2.md`). "Oral" é zona de interação, não pose.
- **Tom:** descrição técnica e clínica (estados, transições, canais). Sem
  detalhamento erótico além do necessário para especificar comportamento
  observável.

---

## V1 — Duas personagens, em pé curvada + abraço frontal + close pós-clímax

**Arquivo:** `49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4`
· **Duração:** 136,9 s · **Resolução:** 546×720 @ 60 fps · **Estilo:** pixel-art,
paleta roxa noturna; cenário beco urbano (cartaz "CAT", ar-condicionado, grafite
"I love" no segundo bloco). **Autoria visível:** @Hothot841 / シュナイダー
(Fanbox/Pixiv/X, tela final).

### Linha do tempo de estados

| Trecho | Tempo | Estado |
|---|---|---|
| F1 | 0–9,2 s | Frontal três-quartos. A curvada, mãos entrelaçadas entre os joelhos; B atrás/à esquerda, segurando pano branco junto à boca. |
| T1 | 9,2 s | **Corte** frontal → traseira (detector). |
| R1 | 9,2–31,2 s | Traseira. Peça visível em pulsos rítmicos por baixo/entre as nádegas; quadril oscila. |
| T2 | 31,2 s | **Corte** traseira → frontal. |
| F2 | 31,2–45,6 s | Frontal três-quartos, mesma pose. Rubor de A mais intenso que em F1; olhos mais fechados. Pico de diferença entre quadros a 40,6 s sem mudança de enquadramento visível (ver § A CONFIRMAR). |
| T3 | 45,6 s | **Corte** frontal → traseira. |
| R2 | 45,6–54,3 s | Traseira, mesmo loop de R1. |
| T4 | 54,3 s | **Corte** traseira → frontal. |
| F3 | 54,3–~58 s | Frontal, breve. |
| T5 | ~58–60 s | **Fade para preto** (~58,5 s imagem escurecida; 59 s preto) e fade-in para novo bloco. |
| E1 | 60–107,6 s | **Abraço frontal.** B à frente de A, rosto enterrado no peito de A, mãos no quadril/abdômen de A. A mais ereta que em F1–F3, braços ao lado do corpo. Pico de diferença entre quadros a 94,0 s sem mudança de enquadramento visível. |
| T6 | 107,6–109 s | **Fade para preto** (107,6–108,6 s preto) e fade-in (108,7–109 s). |
| C1 | 109–125,4 s | **Close pós-clímax.** Rosto e tronco de A com fluido branco já presente no primeiro quadro visível; peça atravessada sobre o rosto (oral) — **pixelizada**; mão de A em "V" junto ao rosto; língua para fora; olho visível **semicerrado** (não fechado). Perna/pé de B à direita do quadro; mão de B no canto superior direito. |
| Créditos | ~125,4–134,5 s | Tela de agradecimento sobre imagem desfocada; 135–136,9 s preto. |

### (1) Respiração

- **[FATO]** Em F1–F3 o peito/tronco de A desloca-se verticalmente em ritmo visível
  nas pranchas de 1 fps, mas esse deslocamento está **sobreposto à oscilação do
  quadril** e não é separável dela por inspeção visual: não há quadro em que o
  tronco suba sem o quadril oscilar. Em R1/R2 o peito não é visível; o único
  movimento respiratório inferível é a oscilação vertical do quadril/nádegas.
- **[FATO]** Em E1 o movimento dominante lento é a expansão do abdômen/peito de A
  entre quadros de 1 fps (ex.: volume do tronco maior a 65 s que a 64 s, menor
  novamente a 66 s), sobreposto a micro-deslocamentos laterais da cabeça de B.
  As costas de B também se deslocam verticalmente de forma lenta e regular.
- **[INTERPRETAÇÃO]** A respiração é desenhada como **movimento de tronco inteiro**,
  não como expansão localizada do tórax: peito, abdômen e ombros movem-se juntos.
  Não há inspiração/expiração marcada por pausa ou por mudança de ritmo.
- **[A CONFIRMAR]** Frequência e amplitude respiratórias em cada bloco, e se a
  respiração acelera com a progressão (F1 → F2 → E1). **Como medir:** série por
  quadro (60 fps) da coordenada vertical de um marcador no esterno/mamilo nos
  blocos frontais, com FFT para separar a componente lenta (respiração) da
  componente rápida (oscilação do quadril); comparar F1 vs. F2 vs. E1.

### (2) Toque

- **[FATO] Mãos de A, blocos F/R:** mãos **entrelaçadas, juntas, penduradas entre
  os joelhos**, encostadas na face interna das coxas/joelhos, durante todo
  F1–F3 e (tanto quanto visível) R1–R2. Os dedos não se abrem nem mudam de
  posição entre os cortes; a única variação é o balanço do conjunto com a
  oscilação do quadril. Correção à análise existente, que descreveu as mãos
  como "apoiadas nas coxas": nos quadros lidos elas estão **juntas entre as
  pernas**, não uma em cada coxa — o contato é mão↔mão + mãos↔face interna das
  coxas, e não é possível distinguir apoio com transferência de peso de mero
  repouso.
- **[FATO] Peça, blocos R:** a peça aparece e desaparece em pulsos: visível em
  quadros alternados da faixa de 5 fps (10–20 s), com o padrão
  visível–oculta–visível repetindo-se a cada ~3 quadros de 0,2 s, i.e. ciclo
  de **~0,6 s (~1,5 Hz, estimativa visual, ±0,3 Hz)**. Quando visível, emerge
  por baixo/entre as nádegas em eixo vertical; quando oculta, está dentro do
  corpo/contato. **[INTERPRETAÇÃO]** O contato traseiro é **intermitente por
  ciclo**: cada pulso tem perda aparente de contato visual seguida de retorno
  — mas "perda" aqui é oclusão pelo corpo, não afastamento no espaço; a peça
  não é vista se afastando do corpo entre os pulsos.
- **[FATO] Pano de B, blocos F/R:** B segura um **pano/lenço branco junto à
  própria boca** com as duas mãos durante todo 0–58 s, sem soltar em nenhum
  quadro; os olhos de B estão fechados ou semicerrados e o pano não toca A.
  **[A CONFIRMAR]** Função do pano (limpar a boca? cobrir a boca? objeto de
  cena?) — não determinável pelos quadros; nenhuma hipótese é preferível.
- **[FATO] Abraço E1:** as duas mãos de B ficam **no quadril/abdômen de A** por
  todo 60–107,6 s, dedos espalmados, sem soltura. A mão direita de B (lado do
  observador: esquerda) desliza lentamente do quadril para o baixo-abdômen ao
  longo do bloco; a esquerda permanece no quadril. O rosto de B fica enterrado
  entre os seios/no peito de A, com micro-movimentos laterais (a cabeça de B
  inclina-se para um lado e para o outro entre quadros de 1 fps). A não toca B
  com as mãos: os braços de A pendem ao lado do corpo, mãos abertas e relaxadas.
- **[FATO] Close C1:** a peça está **atravessada sobre o rosto de A** (oral) com
  contato contínuo boca↔peça em todos os quadros de 109–125 s; a mão direita de
  A faz o gesto "V" (indicador e médio estendidos) junto à face, sem tocar a
  peça; a mão esquerda não é visível. Fluido branco cobre rosto, cabelo e peito
  de A desde o primeiro quadro do bloco (ver §4).
- **[HIPÓTESE]** O toque em V1 tem três regimes distintos a implementar como
  estados, não como um único "contato": (i) contato traseiro pulsado com
  oclusão cíclica; (ii) contato frontal contínuo e quase estático (mãos no
  quadril + rosto no peito); (iii) contato oral contínuo com a mão livre em
  gesto independente. A transição (i)→(ii) é escondida por fade; (ii)→(iii)
  também.

### (3) Reações

- **[FATO] A, F1 → F2 → F3:** progressão facial legível quadro a quadro.
  F1 (0–9 s): olhos semicerrados olhando para a câmera, boca pequena em "o",
  rubor leve nas bochechas. F2 (31–45 s): olhos mais fechados (pálpebras
  ~3/4 fechadas), boca entreaberta maior, rubor mais extenso e saturado,
  sobrancelhas levemente levantadas. F3 (54–58 s): mesmo patamar de F2.
  **[INTERPRETAÇÃO]** A expressão de A é o **indicador de estado principal** da
  primeira metade: a pose não muda, o rosto muda.
- **[FATO] B, F1–F3:** olhos fechados ou quase, boca coberta pelo pano, rubor
  leve. Nenhuma variação facial legível entre F1 e F3. B não olha para a câmera
  nem para A (rosto voltado para baixo).
- **[FATO] A, E1:** olhos fechados na maior parte do bloco, cabeça inclinada
  para trás, boca entreaberta; em alguns quadros (ex.: ~84 s, ~90 s) a boca
  abre-se mais e a cabeça inclina-se mais para trás, retornando em seguida.
  Não há sobrancelha franzida nem tensão visível no pescoço: o relaxamento
  é o estado dominante.
- **[FATO] A, C1:** olhos fechados, língua estendida para fora, boca aberta ao
  redor da peça, rubor intenso, gesto "V" mantido sem variação por ~17 s.
  O quadro é quase estático: entre 109 e 125 s só mudam o brilho (fade-in) e
  o comprimento aparente de um filete de fluido que desce do queixo para o
  peito.
- **[INTERPRETAÇÃO]** O gesto "V" e a língua para fora são **poses de reação
  mantidas**, não respostas transitórias a um estímulo pontual: não há estímulo
  visível que os dispare dentro do bloco C1 (o estímulo — a ejaculação — está
  fora de quadro, no fade). Ver §4.
- **[A CONFIRMAR]** Se há vocalização associada às aberturas de boca de A em E1
  (~84 s, ~90 s) e em C1 — **não avaliável por quadros** (trilha de áudio
  existe, não foi ouvida).

### (4) Progressão e clímax

- **[FATO]** A progressão é marcada por **trocas de bloco**, não por aceleração
  dentro de um bloco: o ritmo do loop traseiro (R1 vs. R2) não muda de forma
  legível entre 9 e 54 s; o que progride é (a) a expressão de A (F1→F2),
  (b) a troca de contato traseiro → abraço frontal (fade T5), (c) o fade para
  o close pós-clímax (T6). Dentro de cada bloco, o movimento é estacionário.
- **[FATO] Clímax — o que é mostrado e o que não é:** nenhum jato de ejaculação
  é visível em nenhum quadro de V1. A sequência é: E1 termina em fade para
  preto (107,6–108,6 s) → fade-in (108,7–109 s) → C1 já mostra A com **fluido
  branco no rosto, no cabelo e no peito**, peça na boca, gesto "V". A faixa de
  10 fps em 107,5–110,5 s confirma: o fluido já está presente no primeiro
  quadro visível após o preto (108,7 s). **[INTERPRETAÇÃO]** O clímax (de B,
  por ejaculação sobre o rosto de A) é **elidido**: o vídeo corta o momento e
  mostra apenas o estado posterior, mantido por ~17 s. Não há espasmo corporal,
  contração ou mudança postural de A marcando o clímax — A não tem clímax
  próprio visível e separável; o estado C1 é o "depois" de B.
- **[FATO] Depois do clímax:** C1 é estático e sem recuperação postural: A não
  se levanta, não limpa o fluido, não muda de pose; o fluido permanece e um
  filete desce lentamente do queixo. O vídeo termina em créditos sobre a
  imagem desfocada — não há plano de A voltando a ficar em pé ou de B se
  afastando.
- **[HIPÓTESE]** Para a ROSE, o equivalente jogável do clímax de V1 não é um
  "pico de movimento", e sim uma **transição de estado por fade/corte para um
  estado posterior persistente** (fluido presente como estado do corpo/roupa,
  pose mantida, sem retorno automático). Se a ROSE mostrar o jato, isso é uma
  decisão de produto que **vai além** do que V1 demonstra.
- **[FATO, resolvido 2026-12-05, G7]** A marca circular pálida no abdômen de
  A visível a partir de ~93 s em E1 (anel claro sobre o baixo-abdômen, junto
  à mão de B) é um desenho estático (anel), não fluido: contorno rosa-pálido
  em oval (~53×47 px, centro ~(255,425)), bbox 51–55 × 52–54 px e área
  1097–1211 px estáveis (±5%) em 95/96/100/102/104/106 s, sem movimento,
  crescimento ou escorrimento até o fade a 107,6 s. [NÃO OBSERVÁVEL] se o
  contorno é espiral ou anel simples (a resolução pixel-art não resolve a
  estrutura interna); [HIPÓTESE] é o umbigo estilizado em anel (nenhum outro
  umbigo visível no abdômen em 90–107 s).
  ~95 s antes de usar como referência.

### (5) Interação entre as duas personagens

- **[FATO]** Quem conduz cada momento: em F/R, **ninguém conduz visivelmente** —
  A mantém a pose, B observa de trás segurando o pano; não há contato entre
  elas (B não toca A; a peça age por trás, sem agente visível). Em E1, **B
  conduz**: B aproxima-se, abraça, enterra o rosto, segura o quadril; A recebe
  passivamente (braços ao lado, sem tocar B, sem se afastar). Em C1, **B está
  fora de quadro** salvo perna/pé à direita; A mantém o gesto sozinha.
- **[FATO] Sincronia/assincronia:** não há sincronia de movimento entre A e B em
  nenhum bloco — os corpos não se movem em fase: em F/R, A oscila e B está
  parada; em E1, B move a cabeça lateralmente enquanto A está quase imóvel; em
  C1, só A está enquadrada. A única sincronia é **expressiva**: o rubor e o
  fechar dos olhos de A acompanham a proximidade de B em E1.
- **[INTERPRETAÇÃO]** A dinâmica é de **assimetria estável**: A é o corpo
  exposto e reativo; B é o agente que se aproxima, toca e depois sai de quadro.
  A troca de papéis não ocorre. Para a ROSE (personagem única + peça), o papel
  de B equivale à peça + câmera: a peça deve ser o agente que se aproxima e
  mantém contato, e a personagem reage sem iniciar contato com as mãos —
  exatamente o comportamento de A em F/R e E1.
- **[A CONFIRMAR]** Se B é a mesma personagem que opera a peça em R1/R2 (B está
  atrás de A em F1, mas não é visível em R1/R2): os quadros traseiros não
  mostram B; a autoria do contato traseiro é inferência, não fato.

### Detalhes artísticos (V1)

- Pixel-art com contorno duro e poucos tons; a escuridão roxa do beco faz o
  corpo claro de A "saltar" — o rubor (rosa saturado) é o principal marcador
  cromático de intensidade, crescendo de F1 a C1.
- O pano branco de B é o único objeto branco "ativo" da primeira metade; some
  após o fade T5 sem explicação — é também um marcador de bloco.
- O gesto "V" de C1 e a língua para fora são os únicos gestos simbólicos do
  vídeo (comunicação com o espectador, não com B).

### Adendo 2026-12-04 — medição em fps nativo (V1)

- **[FATO] R1 ≠ R2 (correção):** R1 (12–22 s) tem retirada parcial visível
  (haste exposta ~50–70 px, base sempre engajada) a **~1,3 Hz** (FFT, 13
  picos/10 s — refina ~1,5 ± 0,3 Hz); R2 (46–54 s) é **inserção profunda
  mantida, quase estática** (só uma pontinha branca na borda inferior; energia
  de movimento ~5× menor; sem ciclo mensurável). A diferença é de
  **profundidade**, não de ritmo. Deformação das nádegas em R1 é sutil e
  cíclica (fenda abre/fecha alguns px; borda inferior sobe/desce ~5–10 px).
- **[FATO] Não há pausa pré-clímax:** E1 (100–108 s) é contínuo e estacionário
  até o fade (~107,6 s), sem afrouxamento, afastamento, desaceleração ou
  mudança de pegada — a transição para o clímax é puramente editorial.
- **[FATO] C1 (109–125,4 s):** a única evolução é o filete de fluido que
  desce do queixo ao peito e **cresce** (~70 px em ~15 s, ~5 px/s); todo o
  resto é estático. A peça sobre o rosto é **pixelizada** e estática por
  ~16 s, sem pulsação detectável; o olho visível está **semicerrado** (não
  fechado), com cílios visíveis, olhando para baixo. C1 termina em 125,4 s.
  A marca abdominal é, em 95–107 s, uma marca estática em **anel** — [FATO,
  confirmado 2026-12-05]: contorno rosa-pálido em oval (~53×47 px), bbox
  51–55 × 52–54 px e área 1097–1211 px estáveis (±5%), sem movimento,
  crescimento ou escorrimento até o fade a 107,6 s — **desenho deliberado,
  não fluido**. [NÃO OBSERVÁVEL] se o contorno é espiral ou anel simples;
  [HIPÓTESE] umbigo estilizado em anel.
- **[NÃO OBSERVÁVEL]** a natureza da faixa escura em arco na base da peça em
  R1 e a fase quadril↔peça em R1 (método: correlação cruzada a 60 fps).

---

## V2 — Inclinada sobre cadeira, tomada única, loop estacionário

**Arquivo:** `77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4`
· **Duração:** 28,8 s · **Resolução:** 868×720 @ 30 fps · **Estilo:** desenho
pintado com contorno branco grosso, paleta escura e quente; marca d'água
`@BranuZZZ` / `Bramus` no canto inferior direito durante todo o vídeo.
Cenário interior escuro, pouco legível.

### Correção à análise existente (ler primeiro)

- **[FATO, verificado em quadros individuais em resolução original a 2 s e 8 s]**
  A análise existente descreveu "pernas estendidas para trás com joelhos
  levemente flexionados; pés fora do enquadramento" e "mãos segurando o topo
  do encosto". Os quadros em resolução original mostram outra configuração:
  a personagem está **sentada/ajoelhada sobre o assento da cadeira, de frente
  para o encosto** — quadril e coxas sobre o assento, joelhos **bastante
  flexionados** (coxas dobradas sob o quadril, meias pretas longas), tronco
  inclinado para a frente **sobre o encosto**, os dois antebraços apoiados
  sobre o topo do encosto, uma mão com os dedos curvados agarrando a borda
  superior e a outra pousada aberta sobre o topo. As formas pálidas e
  alongadas na borda esquerda do quadro — lidas antes como pernas dela — são
  as **pernas do parceiro em POV**; a peça entra por trás, pela esquerda, e é
  visível no quadrante superior esquerdo, inclinada para baixo, com filete de
  fluido. As pernas dela abaixo do joelho **não são visíveis** (sob o assento/
  fora de quadro) — continuam sem confirmação, mas a hipótese "estendidas para
  trás" é **refutada**: as coxas estão dobradas, não estendidas.
- Consequência: a variante de `chair` aqui não é "inclinada sobre o encosto com
  pernas estendidas", e sim **ajoelhada/sentada de frente para o encosto, tronco
  debruçado sobre ele, quadril elevado sobre o assento**. O apoio principal é
  assento (quadril/coxas) + encosto (tronco/braços), não encosto sozinho.

### Linha do tempo de estados

| Trecho | Tempo | Estado |
|---|---|---|
| U1 | 0–28,8 s | **Um único estado contínuo.** Detector de cortes (limiar 0,35): **zero cortes**. Uma tomada, câmera fixa, vista traseira de três-quartos. Nenhuma entrada, saída, troca de câmera ou segundo personagem enquadrado. |

Não há segmentação temporal em V2: todo o conteúdo abaixo descreve variações
**dentro** desse único estado.

### (1) Respiração

- **[FATO]** O peito está pressionado contra o encosto e não é visível; não há
  expansão torácica observável. Os únicos movimentos respiratórios plausíveis
  são (a) a subida/descida lenta dos ombros e da parte superior das costas,
  (b) o balanço sutil do tronco sobre o encosto. Ambos são de amplitude muito
  pequena e indistinguíveis, na amostragem de 1–5 fps, da oscilação imposta
  pelo contato traseiro.
- **[INTERPRETAÇÃO]** A respiração, se desenhada, está **amortecida pelo apoio**:
  com o tronco debruçado no encosto, o tórax não pode expandir livremente, e o
  vídeo transfere o movimento visível para quadril/nádegas e ombros.
- **[A CONFIRMAR]** Frequência respiratória e se ela existe como camada separada
  do ciclo de contato. **Como medir:** série por quadro (30 fps) da coordenada
  vertical do ombro visível e da borda superior das costas; comparar o espectro
  com o da deformação das nádegas (ver §2) — se houver pico de baixa frequência
  distinto do ciclo de contato, é respiração.

### (2) Toque

- **[FATO] Mãos ↔ encosto:** contato **contínuo e sem soltura** por 28,8 s. Uma
  mão agarra a borda superior do encosto (dedos curvados sobre a borda,
  visíveis a 2 s e 8 s); o outro antebraço repousa sobre o topo, mão aberta.
  Não há deslizamento, reposicionamento ou troca de mão. **[INTERPRETAÇÃO]**
  É um apoio de peso com pegada (não repouso visual): os dedos curvados e a
  tensão do antebraço indicam sustentação — mas a força não é mensurável nos
  quadros.
- **[FATO] Peça ↔ corpo:** a peça (POV, vinda de trás/esquerda) mantém contato
  com a região traseira durante todo o vídeo; nos quadros individuais a peça é
  visível no quadrante superior esquerdo com um filete de fluido pendente.
  As nádegas **deformam-se ritmicamente**: achatam-se/alargam-se e retornam,
  em fase com o movimento das pernas do parceiro na borda esquerda (avanço/
  recuo). **[INTERPRETAÇÃO]** O contato é **contínuo com deformação cíclica**,
  não pulsado com perda: ao contrário de V1-R, a peça não some por oclusão —
  a perda de contato não ocorre; o que varia é a **pressão**, lida pela
  deformação das nádegas e pelo deslocamento do quadril.
- **[FATO]** Não há toque da personagem em si mesma nem toque de mão no
  quadril/peça. As mãos nunca deixam o encosto.
- **[A CONFIRMAR]** Frequência do ciclo de deformação (contagem visual na faixa
  de 5 fps, 0–10 s, não foi conclusiva: a deformação é sutil e a amostragem
  alisa os picos; estimativa fraca de ~1 ciclo a cada 1–2 s, **não usar como
  número**). **Como medir:** tracking da largura/altura aparente das nádegas
  por quadro a 30 fps, ou diferença entre quadros (frame-differencing) na
  região do quadril, com pico de espectro.

### (3) Reações

- **[FATO]** A expressão é **estável durante os 28,8 s**, com micro-variação:
  olhos verdes semicerrados, olhando por cima do ombro em direção à câmera;
  sobrancelhas levemente inclinadas para baixo (tensão); boca pequena
  entreaberta ("o" pequeno), sem língua visível; cabeça virada de lado,
  apoiada na direção do encosto. Entre 2 s e 8 s: olhos um pouco mais
  estreitos, boca um pouco mais aberta; a 13–15 s a boca abre-se ligeiramente
  mais; a 22–24 s os olhos voltam a abrir-se um pouco. Não há fechamento total
  dos olhos, sorriso, franzir forte ou virada de cabeça em nenhum quadro.
- **[FATO]** Brilho/suor: gotículas e brilho na pele das nádegas e coxas,
  presentes desde o primeiro quadro e sem aumento legível ao longo do vídeo.
  Rubor facial não é distinguível (iluminação escura, rosto de perfil).
- **[INTERPRETAÇÃO]** V2 é o **estado de reação constante**: a personagem não
  progride, não tem arco expressivo — a "reação" é um patamar fixo de esforço/
  tensão contida. O valor de referência aqui é a **estabilidade**, não a
  variação: olhos semicerrados + boca em "o" + cabeça virada mantidos por
  29 s sem deriva.
- **[A CONFIRMAR]** Vocalização (a boca em "o" sugere som, mas é **não avaliável
  por quadros**).

### (4) Progressão e clímax

- **[FATO]** **Não há progressão nem clímax observável.** Nenhum parâmetro
  visível (ritmo, amplitude, expressão, fluido, enquadramento) muda de patamar
  entre 0 e 28,8 s. O filete de fluido na peça está presente desde o início.
  Não há jato de ejaculação, espasmo, mudança de pose ou fade. O vídeo começa
  e termina no mesmo estado — é um loop, não uma cena com arco.
- **[INTERPRETAÇÃO]** V2 funciona como **referência de regime estacionário**:
  o que ele especifica para a ROSE é como um contato traseiro contínuo se
  mantém sem derivar (quadril sem deslocamento líquido, mãos sem soltar,
  expressão sem colapsar) — e o que ele **não** especifica é qualquer transição
  de intensidade.
- **[HIPÓTESE]** Se a ROSE usar V2 como teste de estabilidade, o critério é
  "28 s sem deriva líquida do quadril e sem perda de pegada", não "chegar ao
  clímax".

### (5) Interação entre as duas personagens

- **[FATO]** O parceiro existe apenas como **pernas na borda esquerda + peça no
  quadrante superior esquerdo**; rosto, tronco e mãos dele não são visíveis.
  As pernas dele avançam/recuam em fase com a deformação das nádegas dela.
- **[INTERPRETAÇÃO]** O movimento é **conduzido pelo parceiro**: o corpo dela é
  reativo e contido (braços travados no encosto, tronco apoiado); a iniciativa
  rítmica vem das pernas/peça dele. Ela não empurra o quadril para trás de
  forma ativa e legível — o quadril desloca-se por deformação/impulso, não por
  extensão voluntária. (Leitura com incerteza: a 1–5 fps não se distingue
  impulso externo de movimento ativo de pequena amplitude.)
- **[FATO]** Não há contato visual mútuo pleno: ela olha por cima do ombro na
  direção da câmera/POV, mas o parceiro não tem rosto visível — o "olhar" é
  dirigido ao observador, não a um interlocutor enquadrado.
- **[A CONFIRMAR]** Se as pernas da borda esquerda são do parceiro ou parte do
  cenário/móvel — a forma (pele, articulação de joelho) indica pernas, mas a
  oclusão impede certeza total; verificar em quadro individual a 0 s e 15 s.

### Detalhes artísticos (V2)

- Contorno branco grosso ao redor da personagem (estilo "adesivo") separa o
  corpo do fundo escuro; o brilho nas nádegas/coxas é o único marcador de
  umidade, constante.
- A marca d'água do autor é permanente; não há texto, corações ou efeitos de
  velocidade — V2 não usa marcadores gráficos de intensidade (ao contrário de
  V3). A intensidade é comunicada só pelo corpo.
- O enquadramento corta o parceiro e os pés dela: a oclusão é parte da
  composição, não acidente — o vídeo mostra só o necessário para o loop.

### Adendo 2026-12-04 — medição em fps nativo (V2)

- **[FATO] Frequência resolvida: ~1,0 Hz** (FFT 1,043 Hz, 0–28,8 s a 30 fps;
  idêntica no ROI do quadril e no ROI das pernas do parceiro; a contagem de
  picos dá 2,09 Hz, que é o 2º harmônico). Estável do início ao fim, sem
  aceleração. Contato contínuo, sem retirada; a deformação das nádegas é
  cíclica e a compressão máxima coincide com o avanço das pernas do parceiro
  — **o quadril dela é movido pelo impulso dele** (deformação por pressão),
  não por extensão ativa.
- **[FATO] Marcador de fase:** brilho especular branco forte na parte
  superior da nádega, que realça na compressão máxima (a nádega é comprimida
  contra a perna do parceiro — achatada na zona de contato, arredondada
  acima). Filete fino de fluido pendente da ponta da peça desde os primeiros
  quadros, sem evolução. Mãos dela travadas no encosto o vídeo inteiro, sem
  deslizamento. **[NÃO OBSERVÁVEL]** intumescimento/lubrificação genital
  dela (região oclusa pelo ângulo traseiro).

---

## V3 — Ruiva, POV frontal, oral + contato com o tronco, com clímax visível

**Arquivo:** `c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4`
· **Duração:** 93,6 s · **Resolução:** 720×720 @ 30 fps · **Estilo:** cartoon
plano e saturado (rosa/laranja), laço azul grande, sardas, logotipo "34" com
pêssego no canto inferior direito durante todo o vídeo. **Autoria visível:**
PeachyPop34 (Patreon). Cenário quarto rosa, porta ao fundo.
**Correção/precisão à análise existente:** a análise existente descreveu a
apresentação do tronco como gesto sobreposto e a oral como atividade única.
Os quadros mostram **dois modos de contato que se alternam** — oral e contato
da peça entre os seios (com as mãos pressionando os seios) — e os "closes do
tronco" são **cortes duros** (detector: 18,0 s e 61,1 s), não apenas gestos.

### Linha do tempo de estados

| Trecho | Tempo | Estado |
|---|---|---|
| W | 0–~3,5 s | Cartão de aviso (fundo preto, "WARNING", logotipo de scooter). |
| T0 | ~3,5–4 s | Fade-in; quarto vazio, peça em POV. |
| O1 | 4–7 s | Entrada da personagem; oral ativa, plano médio. **Corte a 7,0 s.** |
| O1b | 7–8,5 s | Oral, plano mais fechado. **Corte a 8,5 s.** |
| O2 | 8,5–18 s | Oral em close, cabeça em movimento rítmico, olhos variando. **Corte a 18,0 s.** |
| B1 | 18–~20 s | **Close do tronco:** cabeça fora do quadro (só a boca no topo a 18,5 s); peça entre os seios; pontas dos dedos pressionando os seios. Saída por zoom-out ~19–20 s (sem corte detectado). |
| M1 | ~20–25,1 s | Plano médio; rosto de volta, olhos na câmera, corações rosa flutuando junto ao rosto a ~21–22 s. **Corte a 25,1 s.** |
| M2 | 25,1–~33 s | Plano mais aberto; ela olha para a câmera e para os lados, boca abrindo/fechando (movimento de lábios, ~30–31 s língua visível); coração flutuante a ~28–29 s. |
| B2 | ~33–36 s | Boca em "o"; ponta da peça reaparece entre os seios. |
| O3 | 36–61,1 s | Oral retomada; olhos fechando ciclicamente com o vaivém (~2 s); a 48–50 s semicerrados (não confirmado "quase sempre fechados"); filetes de saliva da boca para o peito a partir de ~37 s. **Corte a 61,1 s.** |
| B3 | 61,1–~63 s | **Close do tronco** (corte): boca no topo do quadro, peça entre os seios com filete de fluido, dedos nas laterais dos seios. |
| P1 | ~63–71 s | **Pausa:** plano médio afastado, oral interrompida, respiração visível, olhos semicerrados, boca pequena entreaberta, mãos fora de quadro. |
| O4 | ~71–75 s | Reaproximação: cabeça desce em direção à peça, olhos bem abertos, boca aberta. |
| K | ~75–79 s | **Clímax:** jatos de ejaculação (início entre 74,5 e 75,5 s) em arcos sobre rosto/cabelo/laço/seios; olhos apertados e depois bem abertos; boca aberta. |
| O5 | 79–82,9 s | Oral retomada com fluido no rosto; peça na boca; linhas de velocidade irradiando a 79 s; gota/filete branco pendente da boca. **Corte a 82,9 s.** |
| M3 | 82,9–~88,5 s | Plano médio afastado, pós-clímax: fluido permanece no rosto/cabelo/seios, olhos semicerrados, leve sorriso, sem limpeza. |
| Fim | 89–92,5 s | Cartão "JOIN ME ON PATREON"; 93–93,6 s preto. |

### (1) Respiração

- **[FATO]** Durante a oral (O1–O3), o peito desloca-se verticalmente **em fase
  com o movimento da cabeça** (a cabeça desce → o tronco acompanha para baixo;
  a cabeça sobe → o tronco sobe); não há componente respiratória separável
  visualmente. Em P1 (63–71 s), com a oral interrompida, a respiração torna-se
  o **movimento dominante**: expansão lenta e regular do peito/abdômen entre
  quadros de 1 fps (ex.: volume do tronco maior a 66 s que a 64 s), sem
  movimento de cabeça associado.
- **[INTERPRETAÇÃO]** A respiração só é legível quando o contato pausa — o vídeo
  a usa como **estado de repouso entre esforços**, não como camada contínua.
  O ritmo em P1 é lento e regular (ordem de 1 ciclo a cada ~3–4 s por inspeção
  das pranchas, estimativa fraca).
- **[A CONFIRMAR]** Frequência respiratória em P1 vs. frequência do movimento da
  cabeça em O3, e se a respiração acelera antes do clímax (O4). **Como medir:**
  série por quadro (30 fps) da coordenada vertical do esterno nos trechos P1
  e O4; série da coordenada vertical da cabeça em O3; comparar espectros.

### (2) Toque

- **[FATO] Modo oral (O1, O2, O3, O4, O5):** contato boca↔peça contínuo dentro
  de cada trecho, com a cabeça movendo-se **ao longo do eixo da peça**
  (aproximação/afastamento). A profundidade varia por ciclo: a cabeça desce
  até a peça desaparecer parcialmente entre os seios/atrás da boca e sobe até
  a ponta reaparecer. **[INTERPRETAÇÃO]** O contato oral é **mantido com
  profundidade variável**, não intermitente: a boca não solta a peça entre os
  ciclos; o que varia é o quanto a peça está inserida.
- **[FATO] Modo contato com o tronco (B1, B2, B3):** a peça fica **entre os
  seios**, e as **mãos dela pressionam os seios juntos** ao redor da peça —
  pontas dos dedos visíveis nas laterais dos seios (61,5 s e 74,5 s em
  resolução original; também a 18,5 s). A ponta da peça é visível entre os
  seios, com filete de fluido (61,5 s). As mãos **não** tocam a peça
  diretamente neste modo; o contato é peça↔seios, mediado pela pressão das
  mãos.
- **[FATO] Mãos:** visíveis junto à peça nos quadros iniciais (~4–5 s, junto à
  base da peça); depois **fora de quadro** durante a maior parte da oral
  (O2–O3); reaparecem como pressão dos seios em B1/B3. Nunca há pegada
  mão↔peça ao estilo de V7 — a mão aqui é **mão↔próprio corpo** (pressionar
  os seios), não mão↔peça.
- **[FATO] Perda e retorno de contato:** a boca perde contato com a peça nas
  transições O2→B1 (a cabeça sai do quadro para cima, a peça passa aos seios),
  B1→M1 (a peça some do quadro quando ela se afasta), O3→B3→P1 (a cabeça
  afasta-se e a oral cessa por ~8 s), P1→O4 (retorno gradual, cabeça descendo).
  Em cada retorno, o primeiro contato é **lento e visível** (cabeça descendo
  em direção à peça, boca aberta antes do contato), não um encaixe súbito.
  **[HIPÓTESE]** O retorno lento do contato é um estado próprio ("aproximação")
  com duração da ordem de 1–2 s, distinto do ciclo rítmico — na ROSE, a
  reaproximação da cabeça à peça após uma pausa não deve ser instantânea.
- **[A CONFIRMAR]** Ritmo do movimento da cabeça em O3: contagem visual na faixa
  de 5 fps (40–50 s) indica ciclo de **~2 s (~0,5 Hz, ±0,15 Hz)** — cabeça
  embaixo (boca na peça) → em cima → embaixo. **Como medir:** série por quadro
  da coordenada vertical da cabeça (30 fps) em O3 e em O1, com contagem de
  picos; verificar se O1 é mais rápida que O3 (progressão) ou igual.

### (3) Reações

- **[FATO] Olhos (o canal de estado mais legível de V3):**
  - O1 (4–8 s): olhos bem abertos, olhando para a câmera.
  - O2 (8,5–18 s): olhos semicerrados, olhar alternando câmera/para baixo;
    a 13 s olhos fechados por um instante.
  - M1–M2 (20–33 s): olhos bem abertos, olhar direto na câmera e para os
    lados; sobrancelhas levantadas.
  - O3 (36–61 s): fechamento cíclico com o vaivém (~2 s) — semicerrados a
    36–40 s; a 48–50 s semicerrados (o "quase sempre fechados a 48–60 s" não
    se confirma); reaberturas breves (ex.: ~51 s, ~57 s).
  - P1 (63–71 s): semicerrados, olhar na câmera, pálpebras pesadas.
  - O4–K (71–79 s): bem abertos (71–74 s) → apertados no jato (75–76 s) →
    bem abertos olhando para cima (79–82 s).
  - M3 (83–88 s): semicerrados, olhar na câmera.
  **[INTERPRETAÇÃO]** O grau de abertura dos olhos é **inversamente
  correlacionado com a profundidade/intensidade do contato**: cabeça embaixo
  (contato profundo) → olhos fechados; cabeça afastada (pausa, olhar) → olhos
  abertos. É um canal de estado quase contínuo, não binário.
- **[FATO] Boca:** durante a oral, lábios ao redor da peça; entre os ciclos,
  boca em "o" pequeno (33–35 s) ou lábios entreabertos com língua visível
  (30–31 s, movimento de lábios que sugere fala — **fala não avaliável por
  quadros**). Em P1, boca pequena entreaberta, sem língua. No clímax (75–78 s),
  boca bem aberta; em O5 (79–85 s), boca novamente ao redor da peça com
  filete branco pendente do lábio inferior.
- **[FATO] Saliva:** filetes brancos finos da boca para o peito/seios a partir
  de ~37 s, aumentando até ~50 s; gotas no queixo e no peito. Distinção
  observável: os filetes de saliva descem **da boca para baixo** (gravidade);
  os jatos do clímax (75 s) sobem **de baixo do quadro em arco sobre a face**
  (ver §4). São dois fluidos com origem e direção diferentes.
- **[FATO] Marcadores gráficos de estado (arte):** corações rosa flutuando junto
  ao rosto a ~21–22 s e ~28–29 s (só nos trechos de olhar para a câmera, nunca
  durante a oral profunda); gotas de suor desenhadas na testa a partir de ~50 s
  e bem visíveis a 74,5 s; linhas de velocidade irradiando do rosto a 79 s
  (quadro individual em resolução original); rubor nas bochechas constante,
  sem progressão legível (a saturação rosa é alta desde o início).
  **[INTERPRETAÇÃO]** Corações = estado de **engajamento/olhar** (recompensa
  visual do contato visual); suor = estado de **esforço acumulado** (aparece
  tarde); linhas de velocidade = **pico de intensidade** (só no pós-jato).
  São três marcadores distintos, não um único "nível de excitação".
- **[A CONFIRMAR]** Se há fala em M2 (30–31 s, movimento de lábios) — **não
  avaliável por quadros** (trilha de áudio existe, não foi ouvida).

### (4) Progressão e clímax

- **[FATO] Progressão:** três marcadores progridem juntos ao longo de 4–75 s:
  (a) olhos fecham progressivamente (O1 abertos → O3 fechados); (b) saliva
  aparece (~37 s) e acumula; (c) suor aparece (~50 s). O ritmo do movimento
  da cabeça **não** acelera de forma legível (O1 vs. O3 parecem semelhantes
  na amostragem de 1 fps; a contagem de 5 fps em O3 dá ~0,5 Hz). A progressão
  é, portanto, **expressiva e de fluidos**, não de velocidade.
- **[FATO] Transição para o clímax:** O4 (~71–75 s) é o trecho de
  reaproximação após a pausa P1: olhos bem abertos, boca aberta, cabeça
  descendo, mãos pressionando os seios (74,5 s). Não há aceleração súbita nem
  mudança de ritmo antes do jato — a transição é a **reaproximação em si**,
  após 8 s de pausa.
- **[FATO] Clímax — ejaculação observável:** início **entre 74,5 e 75,5 s**
  (a 74,5 s não há fluido; a 75,5 s, em resolução original, um jato branco
  espesso já cruza o quadro em arco, da parte inferior (posição da peça) sobre
  o rosto, o laço e o cabelo). De 75 a ~78 s, **vários filetes** arqueiam sobre
  a face, o laço azul, o cabelo e os seios; o fluido acumula-se nessas
  superfícies (gotas e fios brancos visíveis a 76–78 s). A 79 s, close com
  linhas de velocidade irradiando, olhos bem abertos olhando para cima, peça
  na boca com gota pendente. **[INTERPRETAÇÃO]** A ejaculação é desenhada como
  **arcos balísticos** (trajetória curva, origem abaixo do quadro, alcance até
  o topo da cabeça/laço) seguidos de **acúmulo persistente** — não como
  borrifo difuso nem como camada instantânea.
- **[FATO] Durante e depois:** imediatamente após os jatos (79–85 s) ela
  **retoma a oral** com o fluido ainda no rosto — não há interrupção, limpeza
  ou recuo. De 83 a 88 s, plano médio: fluido permanece no rosto, cabelo,
  laço e seios; olhos semicerrados; leve sorriso; respiração lenta. Não há
  plano de recuperação postural (ela não se levanta nem se afasta; o vídeo
  corta para o cartão do Patreon a 89 s).
- **[HIPÓTESE]** Para a ROSE, o clímax de V3 decompõe-se em três sub-estados
  implementáveis: (i) **jato** — 4 pulsos com origem na peça e alcance
  até rosto/cabelo (74,80–81,30 s; ~2,8 s de jato em 6,5 s de evento —
  medido a 30 fps em 2026-12-04); (ii) **acúmulo** — fluido como estado
  persistente em rosto/cabelo/tronco (não some entre quadros); (iii)
  **retomada** — o contato oral recomeça sem limpar o fluido. O erro a evitar
  é tratar a ejaculação como evento instantâneo que some no quadro seguinte.
- **[A CONFIRMAR]** Duração exata dos jatos (entre 75,5 e ~78 s por amostragem
  de 1 fps; o fim do jato vs. início do acúmulo não é nítido) e se há mais de
  um pulso de jato. **Como medir:** extrair 75–79 s a 30 fps e contar os
  arcos/filetes por quadro.

### (5) Interação entre as duas personagens

- **[FATO]** Só há uma personagem visível + POV. O "parceiro" é a peça em
  primeira pessoa e, implicitamente, o observador: ela **olha para a câmera**
  nos trechos M1–M2, P1 e M3, e **desvia o olhar/fecha os olhos** durante a
  oral profunda. A interação é, portanto, **personagem ↔ observador**, mediada
  pelo olhar — não há segundo corpo com quem sincronizar.
- **[FATO] Quem conduz:** ela conduz o ritmo (a cabeça dela produz o movimento;
  a peça/POV é estática em posição). O POV não empurra, não recua, não muda de
  altura — toda a variação de profundidade vem dela. **[INTERPRETAÇÃO]** É o
  inverso de V2 (onde o parceiro conduz) e de V1-R (onde o ritmo é do quadril
  dela, mas a peça é o agente traseiro): em V3 a personagem é o **atuador** e o
  POV é o **referencial fixo**.
- **[FATO] Sincronia:** não há outro corpo para sincronizar; a sincronia interna
  é cabeça↔olhos↔mãos: cabeça embaixo → olhos fechados → mãos fora de quadro;
  cabeça em cima → olhos abertos na câmera → mãos pressionando os seios. Essa
  coordenação é mantida em todos os trechos.
- **[HIPÓTESE]** Para a ROSE, V3 especifica o modo **personagem-atuadora**: o
  alvo da cabeça move-se ao longo do eixo fixo da peça, o olhar alterna
  câmera/baixo conforme a profundidade, e as mãos têm estado próprio
  (pressionar os seios) que só existe no modo de contato com o tronco.

### Detalhes artísticos (V3)

- Os corações, o suor e as linhas de velocidade são **símbolos gráficos de
  estado**, não física: aparecem e somem por trecho, nunca por quadro isolado.
  Replicar "corações" na ROSE seria um elemento de UI/efeito, não de rig.
- O laço azul e o cabelo volumoso funcionam como **superfícies de acúmulo do
  fluido** no clímax — o fluido é legível porque contrasta com o azul/laranja.
- Os closes do tronco (18 s e 61,1 s, cortes duros) são a mesma função dos
  cortes de câmera de V1: mudar o enquadramento sem mudar a pose — mas aqui o
  close muda também o **modo de contato** (oral → tronco), ao contrário de V1,
  onde o corte não muda o contato.

### Adendo 2026-12-04 — medição em fps nativo (V3)

- **[FATO] Clímax: 4 pulsos, medidos quadro a quadro a 30 fps** — P1
  74,80–75,75 s (~0,95 s); P2 76,67–77,08 s (~0,4 s); P3 79,03–79,97 s
  (~0,94 s); P4 80,80–81,30 s (~0,5 s). Intervalos sem jato: ~0,9 s,
  ~1,95 s e ~0,8 s. Tempo total de jato ≈ 2,8 s; evento 74,80–81,30 s =
  **6,5 s**. P1 e P3 os mais fortes. Origem única: ponta da peça, no decote
  entre os seios. Arcos secundários a partir de ~75,2 s; em P3–P4 há 2–3
  filetes simultâneos. A grade de cor do fundo muda para rosa/magenta
  **durante** o jato (a partir de 75,0 s).
- **[FATO] Reação da peça:** só a ponta é visível e **não muda de forma
  detectável** (tamanho, posição ou rigidez) antes, durante e entre os
  jatos. **[NÃO OBSERVÁVEL]** pulsar/latejar/contrair da peça como um todo
  (corpo fora de quadro; pulsação da ponta abaixo de ~5–10% não é resolúvel).
- **[FATO] O5 corrigido:** a oral é retomada **entre P3 e P4** (80,0–80,8 s,
  boca na ponta, olhos bem abertos para cima), não só depois dos jatos. O
  acúmulo **não escorre nem desvanece** entre 79 e 85,4 s; filete fino pende
  do lábio inferior/queixo até os seios a partir de ~79,0 s; **sem limpeza**.
  Reação dela: cabeça recua em P1, desce lentamente em 77–79 s; **nenhum
  espasmo, contração ou tremor corporal**.
- **[FATO] Saliva em O3:** fio branco fino e vertical pendente do lábio
  inferior sobre a peça + gotículas no peito/seios; ausente em O2, presente
  a partir de ~37 s, acúmulo progressivo sem limpeza. **[CORREÇÃO]** As
  **pontas dos dedos pressionando os seios estão visíveis também em O3**
  (43,8 s) e no **clímax K** (74,8 s) — não só no modo B; a compressão é
  contínua, não pulsada.

---

## Conclusões transversais (só o que é novo face a `video-analysis.md`)

1. **Nenhum dos três vídeos tem respiração mensurável por inspeção visual.**
   Em todos, a respiração está sobreposta ao ciclo de contato (V1, V2) ou só é
   legível nas pausas (V3, P1). A separação respiração vs. contato exige série
   por quadro em fps nativo + análise espectral — está proposta por vídeo acima.
2. **O toque tem regimes distintos por vídeo e por trecho:** pulsado com oclusão
   cíclica (V1-R, ~1,5 Hz); contínuo com deformação por pressão (V2); mantido
   com profundidade variável (V3 oral) alternando com contato mediado pelas
   mãos (V3 tronco). "Contato" não é um estado único.
3. **A perda de contato acontece de três formas diferentes:** oclusão cíclica
   sem afastamento (V1-R); nunca (V2); afastamento real com reaproximação
   lenta de 1–2 s (V3, transições entre modos). Cada uma exige um comportamento
   diferente da peça na ROSE.
4. **O clímax é elidido em V1 e mostrado em V3:** V1 corta o momento e mostra
   só o estado posterior persistente (~17 s, estático); V3 mostra jatos em
   arco (~3–4 s) + acúmulo persistente + retomada imediata do contato sem
   limpeza. V2 não tem clímax. Nenhum vídeo mostra espasmo corporal ou
   recuperação postural após o clímax.
5. **A interação é assimétrica em V1, conduzida pelo parceiro em V2 e conduzida
   pela personagem em V3.** Não há um único modelo de "quem move": cada vídeo
   especifica um modo de condução diferente, e a ROSE precisa decidir por pose
   qual modo adota.
6. **Correção de fato:** a pose de V2 não é "inclinada sobre o encosto, pernas
   estendidas para trás" — é ajoelhada/sentada de frente para o encosto, joelhos
   bem flexionados sobre o assento, tronco debruçado, antebraços no topo do
   encosto. As "pernas estendidas" são as do parceiro em POV.
7. **Novidade de fato:** V3 alterna dois modos de contato (oral e peça entre os
   seios com as mãos pressionando), com cortes duros marcando os closes do
   tronco (18,0 s e 61,1 s) — a análise existente tratou o tronco como gesto
   sobreposto e a oral como atividade única.
8. **Marcadores gráficos de estado** (rubor crescente em V1; corações/suor/
   linhas de velocidade em V3; brilho constante em V2) são camadas de
   apresentação separáveis do rig corporal — na ROSE, correspondem a canais de
   expressão/efeito, não a juntas.

## O que continua sem confirmação possível pelos vídeos

| # | Questão | Por que os vídeos não resolvem | Como resolver no projeto |
|---|---|---|---|
| 1 | Frequências e amplitudes de respiração e de ciclo de contato (todos) | Amostragem de 1–5 fps alisa os ciclos; respiração sobreposta ao contato | Tracking por quadro em fps nativo (marcadores: esterno, cabeça, pelve, largura das nádegas) + FFT; ver propostas por vídeo. **Parcialmente resolvido (2026-12-04):** frequências de contato medidas — V1-R1 ~1,3 Hz (FFT), V2 ~1,0 Hz (FFT 1,043 Hz), V3 cabeça ~0,5 Hz; respiração segue sem ciclo isolável |
| 2 | Qualquer conteúdo de áudio (vocalizações, falas em V3 ~30 s, música) | Áudio existe (AAC 128 kb/s) e não foi ouvido | Ouvir a trilha / transcrever; anotar eventos sonoros por segundo |
| 3 | Função do pano branco de B (V1) | Nenhum quadro mostra o pano tocando algo além da boca de B | Não resolvível por vídeo; decidir por convenção ou descartar como detalhe de cena |
| 4 | Causa da marca circular pálida no abdômen de A (V1, ~93 s) | Resolução/compressão insuficientes a 1 fps | Quadro individual em resolução original a ~95 s. **Resolvido (2026-12-05, G7):** anel oval estático — contorno rosa-pálido (~53×47 px, centro ~(255,425)), bbox 51–55 × 52–54 px, área 1097–1211 px (±5%), centroide (253±3, 425±3) px, em 95/96/100/102/104/106 s; não se move, não cresce, não escorre — desenho deliberado, não fluido. [NÃO OBSERVÁVEL] espiral vs. anel simples; [HIPÓTESE] umbigo estilizado em anel |
| 5 | Picos de diferença entre quadros em V1 (40,6 s e 94,0 s) | Sem mudança de enquadramento visível na amostragem | Verificar faixa de 60 fps ao redor dos instantes (flash? micro-movimento?) |
| 6 | Duração exata e número de pulsos dos jatos (V3, 75–79 s) | **Resolvido (2026-12-04): 4 pulsos** (74,80–75,75; 76,67–77,08; 79,03–79,97; 80,80–81,30 s), ~2,8 s de jato em 6,5 s de evento, contados quadro a quadro a 30 fps | — |
| 7 | Frequência do ciclo de deformação (V2) | **Resolvido (2026-12-04): ~1,0 Hz** (FFT 1,043 Hz, 0–28,8 s a 30 fps) | — |
| 8 | Autoria do contato traseiro em V1-R (B opera a peça?) | B não é visível nos quadros traseiros | Não resolvível por vídeo; decisão de produto (na ROSE, a peça é o agente) |
| 9 | Pés/pernas abaixo do joelho (V2) e postura inferior (V3) | Fora de quadro em todos os quadros | Não resolvível por vídeo; decidir por convenção de produto |
| 10 | Se V1-F2/F3 e V1-E1 têm aceleração de ritmo face a F1/R1 | Ritmo legível só por contagem de picos, feita só em R1 (10–20 s) | Contar picos de visibilidade da peça em R2 e em E1 (movimento da cabeça de B) nas mesmas janelas. **Parcialmente resolvido (2026-12-04):** R2 não tem ciclo mensurável (inserção profunda mantida, quase estática); E1 não tem pausa nem mudança de ritmo até o fade |

## Fontes e reprodutibilidade

- Vídeos originais em `~/workspace/user/media_library/video/` (hashes e durações
  conferidos em `video-analysis.md`).
- Quadros de trabalho em `/tmp/vstate/` (descartável, fora do workspace):
  1 fps por vídeo (`v1/`, `v2/`, `v3/`), pranchas rotuladas
  (`v1-sheet1…6`, `v2-sheet1`, `v3-sheet1…4`), faixas de 5 fps
  (`hi/v1r*`, `hi/v2*`, `hi/v3*`), corte de V1 a 10 fps (`hi/v1cut*`),
  quadros individuais em resolução original (`key/`).
- Detecção de cortes: V1 (limiar 0,4): 9,2 / 31,2 / 40,6 / 45,6 / 54,3 / 94,0 s;
  V3 (limiar 0,35): 7,0 / 8,5 / 18,0 / 25,1 / 61,1 / 82,9 s;
  V2 (limiar 0,35): nenhum corte.
- Áudio verificado por `ffprobe` (AAC estéreo 128 kb/s, duração integral, nos
  três vídeos); conteúdo **não ouvido, não avaliado**.

## V4 — Prone na cama (27,4 s · 800×590 @ 20 fps · SEM áudio)

**Arquivo:** `9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4`

### Linha do tempo de estados

| Estado | Tempo aprox. | Fato observável |
|---|---|---|
| E0 — pré-contato | 0–~1 s | Prone já estabelecida; peça fora de contato (visível à direita do quadro, aproximando-se); mãos do parceiro ainda não visíveis; rosto: olhos abertos, boca quase fechada, rubor leve |
| E1 — contato contínuo | ~1–~23 s | Peça em contato traseiro com oscilação de entrada/saída parcial (nunca retirada por completo); mãos do parceiro segurando o quadril o tempo todo; rosto progride (ver § Reações) |
| E2 — retirada | 22,95–23,00 s | Peça totalmente fora do corpo, ereta, separada por vão visível; **fluido branco na ponta NÃO confirmável** (pixelização — o fluido visível está no sulco dela); mãos saem junto com a peça (~23,4–23,8 s); rosto: olhos bem fechados, boca aberta, língua visível |
| E3 — pós-contato | ~24–27,4 s | Peça e mãos do parceiro **fora do quadro**; filete de fluido branco escorrendo entre as nádegas até o lençol; corpo permanece em prone, sem mudança de pose; rosto mantém olhos fechados/semicerrados e boca aberta; vídeo termina assim, sem recuperação postural |

Não há entrada na pose nem saída dela no vídeo: começa e termina em prone.

### Respiração

- **Fato:** tórax apoiado na cama e fora do campo de observação útil
  (o enquadramento lateral-traseiro mostra costas, quadril e rosto).
  A 1 fps não há expansão torácica visível; o tronco parece estático
  entre quadros consecutivos, e a única oscilação corporal visível é a
  do quadril (vertical, pequena, acoplada ao ciclo da peça).
- **Proxies observáveis:** a boca abre progressivamente ao longo de E1
  (fechada → entreaberta → aberta com língua em E2/E3) e o rubor das
  bochechas intensifica-se — ambos acompanham a progressão, não um ciclo
  respiratório.
- **Interpretação provável:** a respiração, se animada, está abaixo do
  limiar de detecção desta amostragem; o vídeo não a usa como sinal de
  estado.
- **Confirmação necessária / como medir no projeto:** na sonda, série
  do pitch/volume do tórax da BUBUROSTO em prone a ≥10 fps durante o
  loop, comparando repouso vs. intensidade máxima; decidir se a ROSE
  precisa de respiração visível em prone ou se boca/rubor bastam como
  canal de estado (o vídeo sugere que bastam).

### Toque

- **Mãos do parceiro (fato novo — não documentado na análise
  existente):** duas mãos de pele mais escura que a da personagem
  seguram o quadril/nádegas dela de forma contínua de ~1 s a ~24 s
  (quadros f002–f024). Dedos espalmados sobre as nádegas/quadril,
  polegares para dentro; posição praticamente fixa, com microajustes
  que acompanham a oscilação do quadril. Não há aperto visível
  progressivo, nem soltura, nem reposicionamento: é uma **pegada de
  fixação** — as mãos viajam com o quadril, não ficam fixas no mundo.
  Somem do quadro junto com a peça em E3 (o parceiro se afasta).
- **Peça:** entra por trás em eixo aproximadamente horizontal. Em E1 a
  oscilação é de **entrada/saída parcial**: o comprimento visível fora
  do corpo varia entre quadros, mas a peça nunca sai por completo até
  E2. Não há perda de contato no meio de E1 nem reaproximação — o
  contato é contínuo por ~22 s.
- **Mãos dela:** braço esquerdo flexionado, punho fechado segurando o
  lençol junto à cabeça; braço direito estendido para a frente, mão
  espalmada no lençol. Ambas **não se movem** durante todo o vídeo:
  são apoio/ancoragem, não toque ativo.
- **Pernas/pés:** coxas em ângulo acentuado do quadril até os joelhos na cama; canelas estendidas para trás sobre a cama a partir dos joelhos, pés fora do enquadramento parcial; sem movimento observável.
- **Limite de observação:** a peça é **pixelizada (mosaico de censura)**.
  A profundidade exata de inserção e o ponto exato de contato não são
  resolvíveis; só o comprimento visível fora do corpo e a posição do
  quadril.
- **Hipótese técnica:** o par "mãos que fixam o quadril + peça que
  oscila" é um requisito de contato duplo: (i) pegada contínua que
  acompanha a pelve (mesmo padrão de "ponto de contato que acompanha"
  já registrado para V9); (ii) peça com ciclo parcial sem perda de
  contato. Na ROSE, isso implica que a saída completa da peça é um
  **evento de estado** (E1→E2), não um instante do ciclo.
- **Confirmação necessária:** se a pegada do parceiro exerce força
  (estabiliza o quadril) ou é só visual — decide se o quadril em prone
  precisa de um segundo ponto de apoio além dos joelhos e do peito. Não decidível
  pelos quadros.

### Reações

Progressão facial ao longo de E1 (fato, lida quadro a quadro):

| Fase | Olhos | Boca | Rubor |
|---|---|---|---|
| ~0–5 s | abertos, olhando para a câmera | fechada / levemente entreaberta | leve, só nas bochechas |
| ~6–15 s | semicerrados | entreaberta, depois aberta | moderado, espalha-se |
| ~16–23 s | semicerrados a bem fechados | aberta, língua visível em alguns quadros | forte |
| E2–E3 | bem fechados / apertados | aberta, língua para fora | forte, mantido |

- **Gatilhos:** cada mudança acompanha a continuidade do contato, não
  um evento discreto — não há um quadro de "estímulo súbito" com
  reação súbita. A reação é uma **rampa**, não um salto.
- **Corpo:** nenhuma reação corporal além da face e da oscilação do
  quadril: braços, pernas e tronco não mudam de posição em nenhum
  momento. A cabeça permanece virada de lado, olhando para a câmera,
  durante todo o vídeo.
- **Interpretação provável:** o canal de reação da cena é quase
  exclusivamente facial (olhos/boca/rubor); o corpo é mantido pela pose.

### Progressão e clímax

- **Progressão:** rampa única e contínua — sem patamares, sem
  interrupção, sem segundo ciclo. Intensidade lida apenas pela face
  (olhos/boca/rubor) e pela amplitude aparente da oscilação do quadril.
- **Marcador de transição para o clímax (fato):** em ~21–22 s aparecem
  os primeiros filetes brancos de fluido junto ao ponto de contato;
  em ~23 s a peça é retirada por completo (E2) com fluido visível na
  ponta; em ~24–27 s o fluido escorre entre as nádegas (E3).
- **Durante:** não há espasmo, contração ou mudança postural visível
  da personagem no momento da retirada — o corpo permanece em prone,
  a face atinge o máximo de olhos fechados/boca aberta em E2.
- **Depois:** E3 é estático — só o fluido escorre; não há relaxamento
  postural, suspiro visível ou saída da pose. O vídeo corta aos 27,4 s
  ainda em E3.
- **Áudio:** não avaliável — V4 não tem trilha de áudio. Qualquer
  vocalização é desconhecida.

### Interação entre as personagens

- **Quem conduz:** o POV (parceiro) conduz tudo — ele entra, segura o
  quadril, oscila a peça, retira-se. A personagem **não inicia nenhuma
  ação**: não toca o parceiro, não se move em direção a ele, não muda
  de pose. A única "resposta" dela é facial e passiva.
- **Sincronia:** a oscilação do quadril dela acompanha o ciclo da peça
  (o quadril é movido pelo contato, não por ação própria — as mãos do
  parceiro fixando o quadril reforçam essa leitura). Não há
  assincronia observável: não há momento em que ela se mova contra o
  ciclo do parceiro.
- **Contato mútuo:** assimétrico — parceiro toca ela (mãos + peça);
  ela não toca o parceiro em nenhum quadro (as mãos dela estão no
  lençol).
- **Hipótese técnica:** em prone, o modelo de interação da ROSE pode
  ser "parceiro ativo / personagem receptiva com reação facial", sem
  necessidade de IK de resposta das mãos dela — mas a pegada do
  parceiro no quadril precisa existir como contato visível, ou o
  quadril parecerá mover-se sozinho.

### Adendo 2026-12-04 — medição em fps nativo (V4)

- **[FATO] Tempos cravados a 20 fps:** fluido branco já presente a **20,50 s**
  (início real anterior, não medido); **flash branco ~20,0–20,4 s**
  (luminância +17%, ~0,35 s, pulso editorial); retirada completa entre
  **22,95 e 23,00 s** (≤0,05 s, sem quadros intermediários); peça retirada
  visível até ~23,75 s, fora do quadro entre 23,80 e 23,95 s, **junto com as
  mãos** (que saem ~23,4–23,8 s, não em E3); filete toca o lençol entre
  **23,75 e 24,00 s** e forma poça; poça estabiliza ~24,5 s; estático de
  25,0 a 27,1 s; fade ~27,15 s.
- **[FATO] Frequência ~1,5 Hz** (FFT 1,50–1,55 Hz, três séries a 20 fps), sem
  aceleração. **O quadril é quase estático verticalmente** (desvio-padrão do
  centroide y ~0,79 px em 236 px): a oscilação é carregada quase
  integralmente pela peça — implicação direta para a R2 (em `prone`, o ciclo
  é da peça, com o quadril quase parado). As mãos **indentam levemente a
  pele** e viajam com o quadril; são o segundo ponto de fixação da pelve.
- **[NÃO OBSERVÁVEL — correção]** "Fluido branco na ponta" da peça retirada
  **não é confirmável** (pixelização); o fluido visível está no sulco dela.
  Também não observáveis: profundidade de inserção, ponto exato de contato,
  origem do filete (mesmo fluido vs. fluido interno expelido), mancha oval
  cinzenta transitória na nádega esquerda a ~23,6–23,8 s.

---

## V5 — De óculos, curvada em quatro apoios, POV traseiro (100,3 s · 2200×2200 @ 30 fps · com áudio AAC, não ouvido)

**Arquivo:** `e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4`

### Linha do tempo de estados

O vídeo alterna dois regimes por **corte** (não por transição corporal):
o loop traseiro (contato) e o insert frontal da régua (sem contato).
As transições largo→close no loop traseiro são feitas por **wipe
diagonal** (o quadro é dividido em dois enquadramentos), não por corte.

| Estado | Tempo aprox. | Fato observável |
|---|---|---|
| R0 — insert da régua (1ª vez) | 0–~3 s | Plano frontal: ela de frente para a câmera, segurando uma régua vertical junto à peça do POV (que está ereta, fora de contato); outra mão junto à ponta da peça; olhos bem abertos, boca em "o", rubor leve |
| T1 — loop traseiro, contato seco | ~3–~18 s | POV traseiro; curvada, cabeça virada por cima do ombro olhando para a câmera; quadril oscila (avanço/recuo); peça em contato; face: olhos abertos → semicerrados, boca pequena aberta, rubor crescente; sem fluido visível |
| T2 — loop traseiro, fluido presente | ~18–~28 s | Mesma pose; filetes brancos de fluido aparecem sobre as nádegas e escorrem; câmera faz push-in para close do quadril (~23–28 s, via wipe diagonal); face: boca mais aberta, língua visível em alguns quadros |
| R1 — insert da régua (2ª vez) | ~29–~31 s | Plano frontal idêntico a R0, régua agora inclinada/diagonal na mão dela; coraçõezinhos rosa flutuando junto à cabeça; boca em "o" |
| T3 — loop traseiro, intensidade alta | ~31–~55 s | Retorno ao POV traseiro, enquadramento largo; fluido presente nas nádegas; face: olhos cada vez mais semicerrados, boca aberta, língua para fora com frequência; corações rosa aparecem junto à cabeça (~33 s em diante) |
| T4 — close do quadril, fluido pesado | ~55–~64 s | Push-in/wipe diagonal para close do quadril; fluido abundante escorrendo pelas nádegas e pela peça; face no topo do quadro: olhos fechados/apertados, boca aberta |
| R2 — insert da régua (3ª vez) | ~64–~67 s | Plano frontal; régua vertical; **gotas de suor** visíveis junto ao rosto/cabelo pela primeira vez; olhos semicerrados, boca pequena aberta; tórax visível (seios) |
| T5 — loop traseiro, exaustão | ~68–~78 s | POV traseiro largo; fluido agora **reduzido/ausente** nas nádegas; suor visível no rosto; face: olhos semicerrados, boca aberta, língua para fora; pequenas nuvens brancas ("sopro"/suspiro) junto à cabeça (~70 s em diante); fundo ainda de laboratório |
| T6 — loop traseiro, grade rosa + fluido de volta | ~78–~100 s | **O fundo muda gradualmente para rosa/magenta** (grade de cor, sem corte) a partir de ~78 s; nádegas **limpas em 84,0–87,6 s**; fluido branco volta **abrupto em ~87,6–88,0 s, começando pela peça** e só depois nas nádegas (88,2 s+); close via wipe diagonal (~85–100 s); face: olhos bem fechados/semicerrados, boca bem aberta, língua para fora, suor, rubor forte; **o vídeo termina em contato** (último quadro: close, peça engajada, fluido presente) — sem retirada, sem recuperação |

Correção à análise existente: o insert da régua ocorre **três vezes**
(0–3 s, 29–31 s, 64–67 s) e a primeira ocorre **no início** do vídeo,
não no meio; e o vídeo **não** tem plano de recuperação — termina em
contato, não em repouso.

### Respiração

- **Fato:** o tórax só é visível nos inserts da régua (R0/R1/R2, ~8 s
  no total). A 1 fps não há ciclo respiratório resolvível nem no tórax
  nem nas costas: no loop traseiro, o movimento das costas é
  dominado pela oscilação do quadril e não se separa dela.
- **Proxies observáveis (progressão ao longo do vídeo):**
  1. **boca:** "o" pequeno → aberta → aberta com língua para fora
     (a partir de ~31 s, frequente em T3–T6);
  2. **rubor:** leve → moderado → forte (bochechas e nariz);
  3. **suor:** ausente até ~63 s → gotas visíveis no rosto/cabelo de
     ~64 s até o fim;
  4. **corações rosa flutuantes:** ausentes até ~31 s → presentes de
     ~33 s em diante, junto à cabeça;
  5. **nuvens brancas de "sopro":** só em T5–T6 (~70 s em diante),
     junto à cabeça — marcador gráfico de respiração ofegante/exaustão.
- **Interpretação provável:** a cena usa uma **escada de marcadores
  gráficos** (rubor → língua → corações → suor → sopro) em vez de
  respiração corporal visível; cada marcador entra numa faixa de tempo
  distinta e não sai mais. É um sistema de estados por acúmulo, não
  por ciclo.
- **Hipótese técnica:** para a ROSE, o equivalente implementável é um
  canal expressão↔intensidade com **estágios cumulativos**
  (rubor → boca/língua → suor → sopro) acoplados à intensidade
  acumulada do contato, e não à fase instantânea do ciclo. O "sopro"
  pode ser implementado como partícula/efeito, não como animação
  torácica.
- **Confirmação necessária:** se o suor e o sopro são estados da
  personagem (canal de expressão) ou efeitos de cena — decide se
  entram no rig da BUBUROSTO ou como overlay. Áudio (respiração
  audível) não avaliável: a trilha AAC existe, mas não foi ouvida.

### Toque

- **Peça (POV):** em contato contínuo durante todo o loop traseiro
  (T1–T6, ~97 s de contato com interrupções só pelos inserts). A
  oscilação é de avanço/recuo do quadril em relação ao POV: o
  comprimento visível da peça varia, mas ela nunca sai por completo
  até o fim do vídeo (não há retirada). Não há perda de contato no
  meio do loop nem reaproximação — o contato é contínuo por trechos
  de ~15–35 s entre inserts.
- **Perda de contato (fato):** o contato só é interrompido pelos
  **cortes para o insert da régua** (R0/R1/R2): nesses ~3 s a peça
  está fora do corpo, ereta, sendo medida. A volta ao contato é por
  corte (não se vê a reaproximação). Ou seja: a perda/retomada de
  contato é **edição**, não física — o corpo não reage à perda
  (a face no insert é de surpresa/curiosidade, não de interrupção).
- **Mãos dela:** no loop traseiro, **invisíveis** (dobradas à frente do
  tronco, fora de quadro — não é possível determinar se apoiam o peso;
  a análise existente já registra isso). Nos inserts, a mão direita
  segura a régua (pegada firme, régua vertical e depois inclinada) e
  a mão esquerda toca a ponta da peça. A régua é o único objeto que
  ela manipula ativamente no vídeo inteiro.
- **Mãos do POV:** nenhuma mão do POV é visível em nenhum quadro — o
  parceiro é só a câmera e a peça.
- **Fluido como estado de superfície:** o fluido branco aparece em
  ~18 s, cobre as nádegas em T2/T4, **some quase por completo em T5**
  (~68–87,6 s) e **volta em T6** (~87,6 s em diante, abrupta, pela peça).
  Não é monotônico:
  há um ciclo de aparecimento → desaparecimento → reaparecimento,
  sincronizado com os push-ins de câmera (o close mostra mais fluido
  porque o enquadramento fecha no quadril). **Interpretação provável:**
  o fluido é um overlay de estado ligado ao loop de animação (cada
  "volta" do loop o redesenha), não um acúmulo físico contínuo.
- **Hipótese técnica:** na ROSE, fluido como estado de superfície deve
  ter **aparecimento, persistência e limpeza** como transições
  explícitas (não basta "ligar" o fluido no clímax): o vídeo mostra
  que ele pode sumir entre ciclos sem que o contato pare.
- **Confirmação necessária:** a frequência/amplitude da oscilação do
  quadril ao longo de T1→T6 (aumenta? estabiliza?) — não extraível a
  1 fps; medir por análise quadro a quadro da posição da pelve
  (o vídeo é 2200×2200 @ 30 fps, tem resolução para isso).

### Reações

Progressão facial (fato, lida quadro a quadro):

| Fase | Olhos | Boca | Marcadores |
|---|---|---|---|
| R0 (~0–3 s) | bem abertos, olhando a câmera | "o" pequeno | rubor leve |
| T1 (~3–18 s) | abertos → semicerrados | pequena aberta | rubor crescente |
| T2–T3 (~18–55 s) | semicerrados | aberta, língua fora às vezes | corações rosa (~33 s+) |
| T4–R2 (~55–67 s) | fechados/apertados | aberta | suor (a partir de ~64 s) |
| T5–T6 (~68–100 s) | semicerrados, olhar cansado | aberta, língua fora frequente | suor + nuvens de sopro; grade rosa do fundo (~78 s+) |

- **Cabeça:** virada por cima do ombro durante **todo** o loop
  traseiro, olhando para a câmera — o olhar não acompanha a oscilação
  do quadril (desacoplamento cabeça↔tronco já registrado na análise
  existente). Nos inserts, a cabeça está de frente, sem torção.
- **Gatilhos:** não há estímulo discreto que dispare uma reação
  discreta; todas as reações são rampas cumulativas ligadas ao tempo
  de contato. A única "reação súbita" é a de **surpresa** no insert
  R0 (olhos bem abertos, boca em "o" ao ver a peça com a régua) —
  e ela se repete igual em R1 e R2, ou seja, é um **gag fixo**, não
  uma reação ao estado.
- **Interpretação provável:** a personagem tem dois regimes faciais
  distintos e estáveis — "olhar por cima do ombro" (loop) e "surpresa
  com a régua" (insert) — e dentro do loop a face progride por
  estágios cumulativos. Não há expressão de dor, desconforto ou
  recusa em nenhum quadro.

### Progressão e clímax

- **Progressão:** rampa longa (~100 s) em estágios marcados por
  **entrada de marcadores** (fluido ~18 s → corações ~33 s → suor
  ~64 s → sopro ~70 s → grade rosa ~78 s). Cada marcador é um
  degrau de intensidade que não regride (exceto o fluido, que some
  em T5 e volta em T6).
- **Clímax (ejaculação do POV):** **não há um único evento
  delimitável.** O fluido aparece pela primeira vez em ~18 s e
  persiste/recorre por todo o resto do vídeo, sem um jato, uma
  retirada ou uma mudança corporal que marque "o" momento. Não há
  quadro de ejaculação em jato nem de retirada pós-clímax.
  **Interpretação provável:** o vídeo é um loop de intensidade
  crescente sem clímax narrativo — o fluido é um estado do loop, não
  um evento. (Contrastar com V4, onde há retirada + escorrimento
  delimitados, e com V6-E, onde há jato facial delimitado.)
- **Depois:** não há "depois" — o vídeo termina em T6, em contato,
  no auge dos marcadores (suor + sopro + grade rosa + fluido).
- **Áudio:** não avaliável por quadros (trilha AAC presente, não ouvida).
  Se há mudança vocal no clímax, é desconhecida.

### Interação entre as personagens

- **Quem conduz:** o POV conduz o ritmo (a peça oscila; a câmera faz
  os push-ins). A personagem **conduz o olhar**: ela escolhe manter a
  cabeça virada para a câmera durante todo o loop — é a única ação
  contínua dela. Nos inserts, ela conduz a ação (mede a peça com a
  régua, toca a ponta dela).
- **Sincronia:** o quadril dela oscila em fase com a peça (avanço/
  recuo acoplados); a cabeça fica **fora de fase por desenho** (fixa
  na câmera enquanto o corpo oscila). Não há assincronia acidental:
  nenhum quadro mostra a cabeça "atrasada" ou o olhar perdido.
- **Contato mútuo:** assimétrico no loop (só a peça toca ela); mútuo
  nos inserts (ela segura a régua junto à peça e toca a ponta dela
  com a mão). O insert é o único momento do vídeo em que ela toca o
  parceiro.
- **Papel da câmera:** o POV é o parceiro; os push-ins e wipes
  diagonais são **ações do parceiro** (aproximar-se), não da
  personagem. Na ROSE, isso corresponde a: a câmera de `rear` pode
  ter estados de aproximação (largo → close) acoplados à intensidade,
  sem que a pose mude.
- **Hipótese técnica:** `rear` com cabeça virada exige três canais
  independentes: (i) oscilação do quadril (contato); (ii) cabeça/olhar
  fixo na câmera (desacoplado); (iii) expressão em estágios
  cumulativos. Se qualquer um dos três for acoplado aos outros dois,
  a cena quebra (é o que a análise existente já aponta para o yaw
  cervical — aqui acrescenta-se o desacoplamento da expressão).

### Adendo 2026-12-04 — medição em fps nativo (V5)

- **[FATO] Ciclo completo do fluido:** seco (≤18,6 s) → aparece **~18,7 s**
  (2026-12-05, 10 fps — corrige o (15–18 s] da leitura a 1 fps) →
  fino e crescente (18–28 s) → pesado e estável (55–64 s) → **limpo
  (70–87,6 s)** → retorno abrupto pela peça (87,6–88,0 s) → pesado (88,2 s
  até o fim). A fase limpa dura ~17 s ou mais, com o contato continuando
  normalmente; suor e sopro persistem durante a limpeza (a limpeza atinge
  **só o fluido**). **Nunca há jato em V5.** O retorno em 87,6 s é súbito
  (de zero a correntes espessas em ≤0,4 s) — **[HIPÓTESE]** overlay de
  estado com três níveis (ausente/fino/pesado) e transições discretas.
- **[FATO, correção 2026-12-05, G16]** Ritmo do quadril **por trecho, não
  constante**: T1 repetição ~1,03 s, impulsos ~0,60 s; T2 quadril parado;
  T3 repetição ~1,37 s, impulsos ~0,63 s; T4-close período 0,50 s; T5/T6
  deriva lenta sem ciclo — **não há ~1,0 Hz constante do quadril**. A
  **língua NÃO pulsa a ~1,0 Hz em T1**: está continuamente para fora
  (fração rosa mediana 0,047, 3–18 s; sem pico de FFT a 1,05 Hz). A
  progressão é de comprimento da língua (T3: 0,06–0,086) e de duty de boca
  aberta, não de pulso; o "duty cycle facial ~20% → ~60% → ~90%" não se
  confirma para a língua em T1 (~100% dos quadros amostrados com a língua
  visível) — re-medir o duty por trecho com o critério "língua estendida
  além dos lábios". Acoplamento quadril↔peça **total e em fase** (quadril
  para trás = profundo = ponta oculta); cabeça fora de fase por desenho.
  **Nenhuma saliva visível em V5**; a "lubrificação" visível é o próprio
  fluido branco.
- **[FATO, G24 2026-12-05]** deformação das nádegas: largura aparente varia
  ~12,8% em 35–45 s; indentação local ≤ ~7% da largura local; divisão entre
  perspectiva e espalhamento lateral [NÃO OBSERVÁVEL] numa única vista 2D.
  Início exato do fluido em T2: **~18,7 s** (G22, 2026-12-05). **[NÃO
  OBSERVÁVEL]** filetes no cabelo/face em 55–64 s — fluido ou suor/brilho
  (quadro individual em resolução original ~57–58 s).

---

## V6 — Compilação (457,5 s · 360×360 @ 50 fps · com áudio AAC, não ouvido)

**Arquivo:** `69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4`

### Segmentação corrigida (detecção por variação de cor + leitura direta)

| Seg. | Tempo | Conteúdo (corrigido) |
|---|---|---|
| A | ~0–~155 s | Professora loira ("Miss Bigbun"): intro com diálogo → surpresa → apresentação do tronco + oral em POV frontal |
| — | ~156–~157 s | Quadros pretos (corte) |
| B | ~158–~231 s | **Mesma professora, reclinada com as pernas elevadas** (sobre a mesa), vista frontal/lateral, com legendas em inglês; termina em tela dividida |
| — | ~231–~232 s | Corte |
| C | ~232–~336 s | Mesma professora, curvada de costas com saia (sala de aula), virando o rosto, sorrindo e acenando |
| — | ~336–~337 s | Corte |
| D | ~337–~392 s | Mesma professora, **supina de pernas para cima** (praia), vista frontal por entre as pernas |
| — | ~393–~395 s | Preto + cartela "the next day.." |
| E | ~396–~447 s | Personagem de cabelo escuro, óculos, oral em POV frontal, **duas peças** (uma clara do POV, uma escura segurada por ela) |
| — | ~448–~455 s | Cartela final "PATREON / PeachyPop34" |
| — | ~456–457 s | Preto + logotipo "CapCut" (fim) |

**Correções à análise existente:** (1) A termina em ~155 s, não ~150 s,
e contém uma **intro narrativa com diálogo** (~0–19 s) que a análise
anterior não registrava; (2) **B foi reclassificado**: não são "planos
traseiros aproximados do quadril" — B é uma cena reclinada de pernas
elevadas, vista frontal/lateral, com legendas; (3) D começa em ~337 s
(não ~330 s) e E em ~396 s (não ~390 s), com cartela de passagem de
tempo ("the next day..") entre elas; (4) E termina com cartela de
Patreon e logotipo CapCut — o vídeo é uma compilação editada, não uma
sequência contínua.

### A — Professora loira, frontal POV (~0–155 s)

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável |
|---|---|---|
| A0 — intro / diálogo | ~0–~13 s | Sala de aula; cartela "After Class with Miss Bigbun"; ela em pé junto ao quadro-negro, suéter vermelho, mão na cintura, expressão contrariada; legenda "Are you doodling in class again?!"; quadro escuro de transição em ~4 s |
| A1 — surpresa | ~14–~19 s | Corte (quadro preto em ~14 s) para close do rosto: olhos bem abertos, rubor, gotas de suor; balões de fala "!!!?" / "IS THAT.." — ela vê a peça do POV |
| A2 — aproximação / flerte | ~20–~30 s | Close do rosto: um olho piscando/fechado, sorriso leve, rubor; ainda vestida; sem peça visível no quadro |
| A3 — apresentação do tronco + oral | ~31–~65 s | POV frontal: tronco apresentado, peça entre os seios; mãos dela segurando as laterais do tronco; cabeça se aproxima/afasta; olhos semicerrados, boca aberta; corte para close extremo do tronco em ~66 s |
| A4 — loop frontal | ~66–~148 s | Alternância de planos: close do tronco com a peça entre os seios ↔ close do rosto (olhos semicerrados, boca aberta, língua para fora às vezes, suor); mãos seguem nas laterais do tronco; rubor forte |
| A5 — fluido / fim de A | ~149–~155 s | **[CORREÇÃO 2026-12-05, 10 fps]** nenhum depósito de fluido aparece em 145,0–155,2 s: as marcas brancas no cabelo são sparkles estáticos (presentes desde ≤145,0 s, inalterados); nenhum jato em voo. O "fluido depositado" da leitura a 1 fps não se confirma — **[NÃO OBSERVÁVEL]** a 360p. Peça entre os seios; olhos semicerrados, boca entreaberta; fade para preto começa em ~154,8 s, quadros pretos em 155,4–155,6 s, B começa em ~155,7 s |

**Respiração:** tórax visível em A3–A5, mas a 1 fps não há ciclo
respiratório resolvível: o movimento do tronco é dominado pela
aproximação/afastamento da cabeça e pela apresentação do tronco.
Proxies: boca (fechada → aberta → língua para fora), rubor (leve →
forte) e suor (presente de A1 em diante, em rajadas). O peito
apresentado **não** pulsa visivelmente com a respiração — é um gesto
de pose mantido, não um movimento respiratório.

**Toque:** a peça (POV) alterna entre dois pontos — **entre os seios**
e **na altura da boca** — sem que se consiga resolver, a 1 fps, se há
contato boca↔peça sustentado ou só aproximação: os quadros mostram a
peça junto à boca/chin, nunca claramente dentro da boca. As mãos dela
seguram as laterais do tronco durante todo A3–A5 (pegada de
apresentação: dedos espalmados, sem soltura, acompanhando o tronco
quando ele se inclina). Não há perda de contato seguida de
reaproximação: o contato tronco↔peça é contínuo de ~31 s a ~155 s;
o que muda é o **plano** (close do tronco ↔ close do rosto), por corte.
**Confirmação necessária:** a trajetória exata boca↔peça em A3–A4 —
exigir amostragem de 5–10 fps nos trechos ~35–60 s, pois a 1 fps não
se distingue "peça na boca" de "peça junto à boca".

**Reações:** progressão em estágios nítidos, cada um com um gatilho
de cena: contrariedade (A0, diálogo) → surpresa (A1, visão da peça) →
flerte (A2, sorriso/piscadela) → envolvimento (A3–A4, olhos
semicerrados, boca aberta) → saturação (A5, olhos
semicerrados). É o único segmento de V6 com **arco emocional
completo** (ela muda de atitude em relação ao POV). Os olhos são o
marcador principal: bem abertos (A1) → piscando (A2) → semicerrados
(A3–A5). O rubor cresce monotonicamente de A1 a A5.

**Clímax:** **[CORREÇÃO 2026-12-05, 10 fps]** Nenhum fluido é visível em A5
em 145,0–155,2 s: não há jato em curso, nem retirada, nem depósito — as
marcas brancas são sparkles/brilho estáticos do desenho. O "fluido
depositado" da leitura a 1 fps **não se confirma**; A5 é **[NÃO
OBSERVÁVEL]** a 360p. O segmento termina em fade para preto (~154,8 s).
**Interpretação provável:** ejaculação do POV sobre ela, marcando o
fim do segmento A — mas o instante do jato não está nos quadros de
1 fps (pode estar entre amostras). Depois: nada — corte direto para B.

**Interação:** em A0–A2 **ela** conduz (repreende, reage, flerta — o
POV é passivo, só olha). Em A3–A5 o POV conduz (a peça é o agente) e
ela responde com o tronco e a face. A inversão de condução no meio do
segmento (de "ela repreende" para "ela se apresenta") é o arco de A.
**Hipótese técnica:** `low_front` + `chest_close` precisam de um
estado pré-contato de **atitude** (contrariedade → surpresa → flerte)
se a ROSE quiser reproduzir este arco; sem ele, a cena começa já no
contato, como V3.

### B — Reclinada de pernas elevadas, com legendas (~158–231 s)

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável |
|---|---|---|
| B0 — entrada | ~158–~162 s | Corte do preto; ela reclinada (sobre a mesa da sala), pernas elevadas e afastadas, vista frontal/lateral; legenda em inglês na parte inferior ("That thing might bring your grades up…"); rosto sorrindo para a câmera |
| B1 — loop reclinado | ~163–~205 s | Alternância de planos médios (ela reclinada, pernas para cima, peça entrando pela lateral) e closes extremos do contato; mãos dela apoiadas nas próprias coxas/quadril; face: olhos semicerrados, boca aberta, sorriso frequente |
| B2 — fluido | ~206–~223 s | Filetes brancos de fluido sobre o ventre/pernas e junto ao contato; a peça segue engajada; face: olhos bem fechados, boca aberta |
| B3 — tela dividida | ~224–~231 s | Quadro dividido verticalmente: à esquerda close do contato/peça, à direita o rosto dela sorrindo (olhos semicerrados, rubor); os dois planos simultâneos; corte para C em ~232 s |

**Respiração:** tórax visível nos planos médios, mas sem ciclo
resolvível a 1 fps; o movimento visível é o das pernas (que sobem/
descem levemente com o ciclo) e do ventre. Proxies: sorriso
(presente em B0–B1, some em B2), olhos (semicerrados → bem fechados
em B2), boca (aberta em B1–B2). Não há suor visível em B.

**Toque:** a peça entra pela lateral/baixo, em eixo aproximadamente
horizontal, com ciclo de entrada/saída parcial contínuo em B1–B2
(nunca retirada por completo até o fim do segmento). As mãos dela
repousam nas próprias coxas/quadril — **apoio, não manipulação**: não
seguram a peça nem o parceiro; acompanham a perna quando ela se move.
As pernas: uma estendida para cima, a outra flexionada com o pé
próximo ao quadril, variando entre planos — a configuração exata das
pernas muda por corte (não é uma transição corporal contínua).
**Interpretação provável:** B é a mesma pose de D (supina/reclinada
de pernas elevadas) filmada em outro cenário e com outra gramática
(legendas + tela dividida), não uma pose distinta.

**Reações:** o sorriso é o marcador de B: ela sorri para a câmera em
B0–B1 (inclusive durante o contato) e só perde o sorriso em B2, quando
os olhos se fecham. Não há rubor crescente marcado nem suor — B é o
segmento de V6 com a face **mais estável**. O olhar é dirigido à
câmera em todos os planos médios.

**Clímax:** fluido em B2 (~206–223 s), sem jato visível nem retirada;
a tela dividida (B3) funciona como **plano de reação simultâneo** ao
contato — o rosto e o contato são mostrados ao mesmo tempo, em vez
de alternados por corte. Depois: corte para C, sem recuperação.

**Interação:** ela conduz o olhar e o sorriso; o POV conduz o contato.
As legendas em inglês indicam diálogo contínuo (não avaliável por
quadros — texto legível só em parte: "That thing might bring your
grades up…" em ~158–162 s; o restante das legendas não foi lido
nesta amostragem). **Confirmação necessária:** transcrição das
legendas de B (ler quadros a 5–10 fps em ~158–230 s) — o texto pode
conter a condução narrativa do segmento.

### C — Curvada de costas, saia, rosto virado e aceno (~232–336 s)

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável |
|---|---|---|
| C0 — entrada e aceno | ~232–~277 s | Sala de aula; ela curvada de costas, suéter vermelho, saia levantada; a câmera alterna por corte entre close traseiro do quadril (peça atrás) e plano de três-quartos em que ela vira o rosto por cima do ombro, **sorri e acena com uma das mãos** (palma aberta para a câmera); olhos abertos, rubor moderado |
| C1 — primeiro fluido | ~278–~290 s | Filetes brancos de fluido sobre a saia/nádegas e um filete em arco junto à mão levantada/rosto; ela **mantém o sorriso e o aceno** durante o fluido; olhos abertos → semicerrados |
| C2 — loop limpo | ~291–~324 s | Fluido some (quadros limpos); retorno à alternância close traseiro ↔ rosto virado sorrindo/acenando; peça segue engajada; face estável |
| C3 — segundo fluido | ~325–~336 s | Fluido branco reaparece sobre nádegas/saia; olhos fechados/semicerrados, boca aberta; corte para D em ~337 s |

**Respiração:** costas visíveis no plano traseiro; sem ciclo
resolvível a 1 fps — o movimento é a oscilação do quadril. Proxies:
sorriso (constante em C0–C2), olhos (abertos → semicerrados em C1/C3),
rubor (moderado, estável). Não há suor nem marcadores gráficos em C.

**Toque:** peça traseira em contato contínuo durante todo o segmento
(ciclo de oscilação do quadril; nunca retirada). A mão que acena é o
único toque/gesto ativo dela: uma das mãos se levanta repetidamente
em aceno para a câmera enquanto a outra permanece fora de quadro
(provavelmente apoiada). O aceno **não** acompanha o ciclo da peça —
é um gesto social repetido, independente do contato. O fluido em C1
e C3 aparece e some entre ciclos (mesmo padrão de overlay de V5/T5):
em C2 o corpo está limpo sem que o contato tenha parado.
**Hipótese técnica:** o aceno é um gesto de mão com estado próprio
(saudar) sobreposto ao loop de contato — na ROSE, equivale a um gesto
da mão livre independente do ciclo, como o dedo levantado de V9.

**Reações:** a mais estável de V6: sorriso + aceno + olhar por cima
do ombro durante ~100 s, com apenas o fechamento dos olhos em C1/C3.
**Fato notável:** durante o fluido (C1) ela **não interrompe** o
sorriso nem o aceno — a reação ao clímax é a continuidade, não uma
mudança. **Interpretação provável:** C é um loop de "apresentação
consentida" em que a face é um estado fixo (sorriso), não uma rampa.

**Clímax:** dois eventos de fluido (C1 ~278–290 s; C3 ~325–336 s),
ambos sem jato visível nem retirada, ambos seguidos de retorno ao
loop (C2 limpo entre eles). **Interpretação provável:** o loop de C
contém **dois clímax** do POV (ou um clímax e sua repetição no loop),
com limpeza do fluido entre eles — o mesmo padrão de V5 (fluido some
em T5 e volta em T6).

**Interação:** ela conduz o contato social (sorriso + aceno para a
câmera); o POV conduz o contato físico. É o segmento com maior
simetria de iniciativa: ela "cumprimenta" o observador enquanto o
contato acontece. O olhar por cima do ombro é o mesmo gesto de V5,
aqui com sorriso em vez de ofego.

### D — Supina de pernas para cima, praia (~337–392 s)

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável |
|---|---|---|
| D0 — entrada | ~337–~350 s | Corte para a praia (fundo claro, céu); ela supina, pernas elevadas na vertical e afastadas, pés no ar nos cantos superiores do quadro; rosto visível **entre as pernas, invertido** em relação à câmera, olhando para ela; peça do POV central, vertical, entre as pernas |
| D1 — loop supino | ~351–~363 s | Peça em ciclo de entrada/saída parcial (comprimento visível varia); pernas mantidas elevadas e afastadas, sem apoio visível; face: sorriso, olhos semicerrados, boca aberta, rubor |
| D2 — fluido | ~364–~370 s | Jatos/filetes brancos de fluido em arco a partir do contato, sobre ventre/coxas; pequeno coração branco junto à cabeça num quadro; face: olhos bem fechados, boca aberta |
| D3 — loop limpo | ~371–~388 s | Fluido some; retorno ao loop (peça engajada, pernas elevadas, rosto sorrindo entre as pernas) |
| D4 — fluido de novo | ~389–~392 s | Filetes brancos reaparecem junto ao contato; corte para preto em ~393 s |

**Respiração:** tórax oculto atrás da peça/pernas; rosto é o único
canal visível. Proxies: boca (aberta, sorriso) e olhos (semicerrados
→ bem fechados em D2). Não há suor visível. A 1 fps não há movimento
respiratório resolvível.

**Toque:** peça vertical (eixo do POV para baixo), ciclo parcial
contínuo em D1–D4, nunca retirada por completo. Pernas elevadas sem
nenhum apoio visível: **as mãos dela não aparecem no enquadramento**
— não é possível confirmar se seguram as pernas/tornozelos ou se
estão fora de quadro; registrar como não observável (a análise
existente já registra "sustentadas por esforço muscular" como
inferência, não fato). Os pés, nos cantos superiores, flexionam/
apontam levemente entre quadros — o único movimento das pernas além
da oscilação acoplada ao ciclo.
**Hipótese técnica:** D é o caso de teste mais exigente para a pose
supina nova: pernas elevadas sem apoio visível + peça vertical +
rosto invertido entre as pernas. Se a ROSE implementar D, o olhar
invertido (cabeça supina olhando para a câmera por entre as pernas)
é um requisito de câmera, não de pose.

**Reações:** sorriso quase contínuo; o fechamento dos olhos marca D2
e D4. O coração branco junto à cabeça em D2 é o único marcador
gráfico do segmento.

**Clímax:** dois eventos de fluido (D2 **~358,6–364,7 s** — corrigido em
2026-12-04, não ~364–370 s; D4 ~389–392 s),
com limpeza entre eles (D3) — mesmo padrão de C (dois eventos, loop
limpo no meio). O fluido de D2 escorre da região genital sobre as coxas
internas com a peça fora de quadro em 360,8–364,0 s (ver adendo em §V6).
**Interpretação provável:** D é um loop com clímax recorrente, não
uma cena com arco único — o segundo evento (D4) é o loop recomeçando,
cortado pelo fim do segmento.

**Interação:** ela conduz o olhar (rosto entre as pernas, olhando a
câmera); o POV conduz o contato. Não há toque das mãos dela em
ninguém — as mãos não são visíveis. Assimetria total no toque,
simetria no olhar.

### E — Cabelo escuro, oral em POV, duas peças (~396–447 s)

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável |
|---|---|---|
| E0 — entrada | ~396–~405 s | Corte (após cartela "the next day.."); nova personagem: cabelo escuro, óculos, top azul escuro; POV frontal; **duas peças em quadro**: uma clara (do POV, central, na boca) e uma escura (segurada pela mão direita dela, à lateral); face: sobrancelhas franzidas, olhos semicerrados, concentração |
| E1 — loop oral duplo | ~406–~442 s | A peça clara move-se junto à boca (aproximação/afastamento, língua para fora em muitos quadros, lambendo); a mão esquerda dela segura a peça clara pela base em alguns quadros; a mão direita segura a peça escura continuamente (dedos com unhas vermelhas, pegada firme); formas rosadas nas bordas superiores do quadro, compatíveis com dedos/mãos do POV segurando a cabeça dela (identidade não resolvível — ver abaixo); face: sobrancelhas franzidas, olhos semicerrados/desviados, boca ocupada, rubor |
| E2 — fluido facial | **~440–~447 s** | Fluido branco sobre o rosto, os óculos e o cabelo; **onset ~440,2 s ±0,1 s** (primeiro filete fino em arco no ar sobre o cabelo; filetes finos em voo em 440,2–440,9 s; depósito denso estabelecido em ~441,0 s); olhos bem fechados, boca aberta, língua para fora; **as duas mãos seguem segurando as duas peças**; coraçõezinhos rosa junto à cabeça; corte para a cartela de Patreon em ~448 s |

**Respiração:** tórax visível (top azul, decote) em E1–E2, sem ciclo
resolvível a 1 fps. Proxies: sobrancelhas franzidas (esforço/
concentração — único segmento de V6 com essa expressão), língua para
fora (frequente, lambendo a peça clara), olhos semicerrados.
Não há suor visível.

**Toque — o mais complexo de V6 (fato):**
- **Mão esquerda dela → peça clara:** pegada na base, acompanha o
  movimento da cabeça (a mão viaja com a peça/cabeça, não fica fixa).
  Em alguns quadros a mão solta e volta — a única soltura/retomada
  de pegada observável em V4–V6.
- **Mão direita dela → peça escura:** pegada contínua durante todo
  E1–E2, sem soltura. A peça escura é segurada, não engajada: não
  há ciclo de movimento visível nela — ela é **objeto segurado**,
  não agente de contato.
- **Peça clara → boca:** ciclo de aproximação/afastamento da cabeça
  ao longo do eixo da peça (a cabeça move-se, como em V3/V7/V9).
- **Formas rosadas nas bordas superiores:** em muitos quadros de E1
  há formas rosadas arredondadas nos cantos superiores, junto ao
  cabelo dela, compatíveis com pontas de dedos/mãos do POV segurando
  a cabeça — mas a resolução (360×360) não permite distinguir dedos
  de pontas de peças. **Registrado como incerto**, não como fato.
- **Hipótese técnica:** E é o único segmento com **três pontos de
  contato simultâneos da personagem** (boca↔peça clara,
  mão esquerda↔peça clara, mão direita↔peça escura) + um possível
  quarto (mãos do POV↔cabeça). Fora do escopo de peça única da ROSE
  (a análise existente já registra isso); se um dia entrar no escopo,
  o requisito é a coordenação mão–boca com duas pegadas independentes.

**Reações:** esforço/concentração (sobrancelhas franzidas) é o estado
base de E1 — diferente do prazer relaxado de B/C/D e do ofego de V5.
A língua para fora é funcional (lamber), não só expressão. Em E2 a
expressão vira olhos fechados + boca aberta + língua para fora,
com corações rosa — a única entrada de marcadores gráficos do segmento.

**Clímax:** fluido facial em E2 (**~440–447 s; onset ~440,2 s ±0,1 s**,
filetes finos em voo, depósito denso em ~441,0 s) — o evento de
ejaculação mais delimitado de V6: fluido depositado sobre rosto/
óculos/cabelo, com a personagem de olhos fechados e as mãos ainda
segurando as peças. Depois: cartela de Patreon (~448–455 s), sem
recuperação corporal.

**Interação:** ela conduz com as mãos (segura as duas peças, controla
a peça clara junto à boca); o POV conduz a peça clara e (se
confirmado) segura a cabeça dela. É o segmento de V6 com maior
iniciativa dela no toque — inverso de V4 (iniciativa zero). A
sincronia é mão–boca: a mão esquerda acompanha a cabeça; quando a
  cabeça recua, a mão recua junto (coordenação já registrada para V7).

### Adendo 2026-12-04 — medição em fps nativo (V6)

- **[FATO] Frequências por segmento (contagem de picos a 5 fps, janela de
  10 s):** A **~0,7 Hz ±0,15** (o mais lento); B **~2,0–2,5 Hz**; C **~2 Hz
  ±0,5**; D **~2,1 Hz ±0,3** (a mais sólida — 9 picos em 3,8 s); E **sem
  vaivém** (blocos de lambida ~4 s / pausas ~1,4 s). **V6 tem dois regimes
  de velocidade** (lento A/E, rápido B/C/D) — a ROSE não pode usar uma única
  frequência de referência. **[CORREÇÃO 2026-12-05, 50 fps, G21]** B
  **~3,0 Hz**, C **~1,6 Hz**, D **~2,78 Hz** — B e D estavam aliased a 5 fps
  (3,0 Hz → aparente 2,0 Hz; 2,78 Hz → aparente 2,22 Hz); C não estava
  aliased (1,6 Hz < Nyquist 2,5 Hz), só impreciso.
- **[FATO] A — contato oral raso (resolve o [NÃO OBSERVÁVEL]):** ponta nos
  lábios, não inserção; olhos abertos em cima / fechados embaixo. Fluido em
  A5 **não se confirma como filetes** a 360p (só speckles/brilho); fade
  ~154,8 s.
- **[FATO] B:** fluido em B3 é só resíduo; escurecimento ~229,8 s;
  **acoplamento ausente** (corpo estático, só a peça se move); **face
  desacoplada do ciclo rápido** (rampa ~5 s vs. ciclo ~0,5 s).
- **[FATO] C:** filamento fino em arco do contato até junto da mão levantada
  (278,0–283 s); limpeza completa em **~288–290 s**; o "aceno" é uma **mão
  levantada sustentada**, não movimento repetido.
- **[FATO] D — correção importante:** o evento de fluido começa em **~358,6 s
  (não ~364 s)**, dura **~6,1 s**, com a peça **fora de quadro de 360,8 a
  364,0 s** durante o escorrimento e flashes em ~357,6 s e ~364,4 s
  (gramática **flash → fluido → flash → retomada**). **Olhos acoplados à
  fase:** fechados na fase longa/profunda, abertos na curta/retirada.
- **[FATO] E — resolvido:** as "formas rosadas" são **dedos com unhas
  vermelhas segurando a cabeça/cabelo** (autoria POV segue hipótese);
  coordenação mão esquerda + língua + peça clara no balanço lento (~0,5 Hz).
- **[FATO] Nenhum jato em voo foi capturado em nenhuma janela de V6** — todos
  os eventos são resíduo/acúmulo/escorrimento já depositados, exceto D
  (escorrimento filmado em curso).

---

## Correções à análise existente (`video-analysis.md`)

| Item | Na análise existente | Correção desta análise (com evidência) |
|---|---|---|
| V5 — insert da régua | "Quadro 4 (topo, à direita): corte para um plano frontal" — um insert, no meio | O insert ocorre **três vezes** (0–3 s, 29–31 s, 64–67 s); a primeira é **no início** do vídeo. Verificado a 1 fps |
| V5 — fim | "Quadros finais: close traseiro do quadril… sem plano de recuperação" | Confirmado e precisado: o vídeo **termina em contato** (close, peça engajada, fluido presente, ~100 s); não há retirada |
| V6 — limite A/B | A ~0–150 s; B ~150–240 s | A vai até **~155 s** (fluido em ~149–155 s, pretos em ~156–157 s); B é **~158–231 s** |
| V6 — conteúdo de B | "Planos traseiros aproximados do quadril (curvada)" | **Reclassificado:** B é a professora **reclinada de pernas elevadas**, vista frontal/lateral, com legendas em inglês, terminando em tela dividida (~224–231 s). Não há plano traseiro do quadril em B |
| V6 — limites C/D/E | C ~240–330 s; D ~330–390 s; E ~390–458 s | C **~232–336 s**; D **~337–392 s**; E **~396–447 s**, com cartela "the next day.." em ~393–395 s, cartela Patreon ~448–455 s e logotipo CapCut ~456–457 s |
| V6 — A | "Frontal POV, apresentação do tronco + oral" | Acrescentar: **intro narrativa com diálogo** (~0–19 s: "After Class with Miss Bigbun", "Are you doodling in class again?!", surpresa "!!!? / IS THAT..") antes do contato |
| V6 — E | "Duas peças em quadro; uma mão segura uma das peças" | Precisado: **as duas mãos** seguram peças (esquerda → peça clara, com solturas; direita → peça escura, contínua); possíveis mãos do POV na cabeça dela — **incerto** (resolução insuficiente) |

## Conclusões transversais (o que V4–V6 mostram e a análise existente não sistematizava)

1. **O fluido é um estado com ciclo próprio, não um evento único.**
   Em V5 ele aparece (~18 s), some (~68–78 s) e volta (~84 s); em V6-C
   e V6-D há dois eventos por segmento com limpeza no meio. Só V4 tem
   o padrão "evento único → retirada → escorrimento". Hipótese técnica:
   implementar fluido com transições explícitas
   aparecer → persistir → limpar → reaparecer, ligadas ao loop e não
   só ao clímax.
2. **A face progride por estágios cumulativos, não por ciclo.** V5 é o
   caso mais claro (rubor → língua → corações → suor → sopro → grade
   rosa), mas V4 (olhos/boca/rubor) e V6-A (atitudes) seguem a mesma
   lógica. A respiração corporal visível não é o canal usado por
   nenhum dos três vídeos — os marcadores são faciais e gráficos.
3. **A perda de contato é edição, não física.** Em V4 o contato é
   contínuo até a retirada final; em V5 só os cortes para o insert
   interrompem o contato; em V6 não há perda de contato dentro de
   nenhum segmento — só cortes entre segmentos. Nenhum vídeo mostra a
   personagem reagindo à perda de contato (não há "reaproximação"
   como evento). O que a ROSE precisa especificar não é a reação à
   perda, e sim a **retirada como evento de estado** (V4-E2) e o
   **retorno por corte** (V5-R→T).
4. **Quem conduz varia por vídeo e por segmento.** V4: só o POV conduz.
   V5: o POV conduz o contato, ela conduz o olhar; nos inserts, ela
   conduz a ação. V6-A: ela conduz no início (repreende/flerta) e o
   POV depois. V6-E: ela conduz com as mãos. Não há um modelo único
   de iniciativa — a especificação por pose precisa dizer, por pose,
   quem conduz o quê.
5. **A gramática de câmera é parte do estado.** Wipes diagonais (V5),
   tela dividida (V6-B), cartelas de diálogo e de passagem de tempo
   (V6-A/E), grade de cor rosa (V5-T6), closes por push-in (V5/V6):
   todos marcam transições de estado sem que o corpo mude de pose.
   Na ROSE, isso corresponde a estados de câmera acoplados à
   intensidade — o corpo fica, o enquadramento muda (a mesma conclusão
   da análise existente para V1, aqui estendida a V4–V6).
6. **Gestos da mão livre têm estado próprio.** Aceno (V6-C), régua
   (V5), segurar o tronco (V6-A), segurar a peça escura (V6-E), punho
   no lençol (V4): em nenhum caso o gesto da mão segue o ciclo do
   contato — cada um tem sua própria lógica (social, medição,
   apresentação, apoio). Na ROSE, a mão livre não pode ser só "IK
   seguindo o corpo".

## O que continua sem confirmação possível pelos vídeos

1. **Áudio (V5, V6):** trilhas AAC existem nos dois vídeos, mas não
   foram ouvidas. Ritmo respiratório audível, vocalizações, gemidos e
   qualquer sincronia som↔movimento são **desconhecidos**. V4 não tem
   áudio (fato confirmado). Para confirmar: ouvir as trilhas com
   anotação temporal (ou extrair espectrograma/forma de onda e alinhar
   eventos vocais aos tempos desta análise).
2. **Frequência e amplitude da oscilação:** a 1 fps não se mede a
   frequência do ciclo (quadril/cabeça) em nenhum vídeo, nem se a
   amplitude cresce com a intensidade. Para confirmar: análise quadro
   a quadro (V5 tem 2200×2200 @ 30 fps — resolução suficiente para
   rastrear a pelve; V4 @ 20 fps e V6 @ 50 fps, 360×360, também
   permitem rastreamento grosseiro). **Parcialmente resolvido
   (2026-12-04):** V4 ~1,5 Hz (FFT); V5 ~1,0 Hz constante, sem
   aceleração; V6-A ~0,7 Hz, B ~2,0–2,5 Hz, C ~2 Hz, D ~2,1 Hz, E sem
   vaivém (blocos de lambida). **[CORREÇÃO 2026-12-05, G21]** V6-B ~3,0 Hz,
   C ~1,6 Hz, D ~2,78 Hz (50 fps). **[CORREÇÃO 2026-12-05, G16]** V5: ritmo
   do quadril por trecho (T1 ~1,03 s, T2 parado, T3 ~1,37 s, T4-close 0,50 s,
   T5/T6 deriva lenta) — não há ~1,0 Hz constante do quadril. A amplitude
   crescer com a intensidade segue sem medida.
3. **Respiração corporal:** nenhum ciclo respiratório foi observável.
   Para confirmar se existe: amostragem de 5–10 fps com rastreamento
   do tórax nos trechos em que ele é visível (V5-R2, V6-A3/A4, V6-B1,
   V6-E1). Hipótese de trabalho: não existe como sinal — os vídeos
   usam face + marcadores gráficos.
4. **Contato boca↔peça em V6-A:** **Resolvido (2026-12-04):** a 5 fps, o
   contato é **raso — ponta nos lábios**, não inserção; a boca não engole
   a ponta.
5. **Apoios não visíveis:** braços/mãos de V5 no loop traseiro
   (dobrados à frente — apoio ou não?); pernas/pés de V4 (tocam o
   chão?); mãos de V6-D (seguram as pernas?); segunda mão de V6-E
   fora dos momentos de pegada. Não confirmáveis por estes vídeos —
   decisão de produto/convenção, não medição.
6. **Mãos do POV na cabeça em V6-E:** **Resolvido quanto à natureza
   (2026-12-04):** a 5 fps em close, as formas rosadas são **dedos com
   unhas vermelhas segurando a cabeça/cabelo**; a autoria (mãos do POV)
   segue [HIPÓTESE].
7. **Legendas de V6-B:** só o início ("That thing might bring your
   grades up…", ~158–162 s) foi lido. Para confirmar a condução
   narrativa de B: transcrever as legendas a 5–10 fps em ~158–230 s.
8. **Clímax feminino:** **Parcialmente resolvido (2026-12-04):** a fps
   nativo, nenhum espasmo, contração ou tremor corporal é visível nos
   trechos de fluido de V4 (20,5–27,1 s), V5 (18–28 s, 55–64 s, 84–90 s)
   e V6-C/D/E — só a face reage. Nenhum vídeo mostra clímax feminino
   distinto; todos os eventos de "clímax" são ejaculação do POV.
   Registrar como inexistente nestes vídeos, salvo micro-movimento
   <1–2 px.
9. **Instante exato do jato em V6-A (A5) e V6-C/D:** **Parcialmente
   resolvido (2026-12-04):** D corrigido — o evento começa **~358,6 s**
   (não ~364 s), dura ~6,1 s, com retirada total da peça 360,8–364,0 s;
   C1 limpa em ~288–290 s; nenhum jato em voo foi capturado em nenhuma
   janela de V6. Segue aberto: onset do jato em A5 (~149 s) e em E2
   (~443 s). Para confirmar: amostragem densa (A: 145–150 s; E: 440–443 s,
   a 10 fps).

## Como medir no projeto (propostas, não medições)

| Pergunta | Método proposto |
|---|---|
| Respiração em prone/`rear`/supina | Série de pitch/volume do tórax da BUBUROSTO na sonda a ≥10 fps, repouso vs. intensidade máxima; decidir se o canal é torácico ou facial/gráfico |
| Estágios de expressão | Canal expressão↔intensidade com estágios cumulativos (rubor → boca/língua → suor → sopro), validados por captura no S25 quadro a quadro |
| Fluido como estado | Transições explícitas aparecer/persistir/limpar/reaparecer; validar que a limpeza entre ciclos não exige parada do contato |
| Retirada como evento | E1→E2 de V4 como caso de teste: retirada completa é transição de estado (peça + mãos do parceiro somem juntas), não instante do ciclo |
| Frequência/amplitude do ciclo | Rastreamento da pelve/cabeça por quadro nos vídeos (V5, 30 fps) para obter frequência de referência; comparar com a frequência do loop da ROSE |
| Mão livre com estado próprio | Especificar por pose o gesto da mão livre (aceno, régua, apoio, pegada) como estado independente do ciclo de contato |

---


## V7 — Cabelo roxo escuro, oral em POV, mão segurando

**Arquivo:** `23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4`
· **Duração:** 66,9 s · **Resolução:** 720×720 @ 30 fps · **Áudio:** AAC
estéreo 44,1 kHz — presente, **não avaliável por quadros** · **Autoria
visível:** PeachyPop34 (logo de pêssego "34" no canto superior esquerdo em
todos os quadros; marca d'água "Patreon.com/PeachyPop34" no canto inferior
direito).

### Linha do tempo de estados (tempos aproximados, ±1 s)

| Trecho | Estado |
|---|---|
| s 0 | Abertura sob a mesa: teclado e mouse visíveis no topo do quadro; rosto espiando por baixo da mesa; peça vertical ao centro; boca em "o" pequeno; olhos de lado para a câmera. |
| s 1–12 | Loop facial sem a mão: cabeça oscila ao longo do eixo da peça; boca abre/fecha em torno da ponta ("o" ↔ lábios fechados); olhos abertos ↔ semicerrados; olhar alterna câmera ↔ de lado. |
| s 6–7 | Aproximação profunda: só o topo da cabeça é visível (quadro s 6). |
| s 13 | **Entrada da mão:** a mão direita passa a segurar a haste da peça abaixo da boca (unhas roxas, dedos enrolados). A partir daqui a pegada é contínua até o fim. |
| s 24–26 | Close do tronco nº 1 (3 s): seio preenche o quadro; ponta da peça no topo; mão segurando a haste; lábios visíveis na borda superior. Corte de câmera, pose inalterada. |
| s 27–35 | Rosto novamente, mão visível; cabeça inclinada de lado; olhos de lado. |
| s 36 | Close do tronco nº 2 (1 s). |
| s 37–41 | Fase de olhos fechados: olhos totalmente fechados/semicerrados, cabeça inclinada, boca em torno da peça, rubor forte. |
| s 42–43 | Close do tronco nº 3 (2 s), mão na haste. |
| s 44–47 | Close do rosto: olhos bem abertos para a câmera, boca em "o", mão segurando. |
| s 48–53 | Cabeça inclinada longe para o lado (quase perfil), olhos semicerrados, boca em torno da peça. |
| s 54 | **Batida pré-clímax:** boca FORA da peça, cabeça inclinada, olhos apertados e fechados, lábios fechados em linha reta, gotícula de saliva no canto da boca; peça fora do quadro. Contato boca↔peça interrompido neste segundo amostrado. |
| s 55 | **Início do fluido:** estrias brancas no cabelo/testa, no rosto e no peito; fio ligando a boca à ponta da peça; boca em "o" em torno da ponta; olhos bem abertos para a câmera; mão continua segurando. |
| s 55–66 | Pós-fluido: fluido permanece visível no cabelo/rosto/peito (sem aumento visível após s 56–57); boca em "o"; olhos abertos/de lado; mão segurando; pequena oscilação da cabeça continua. Sem plano de recuperação; o vídeo termina em s 66 com o fluido ainda visível. |

### (1) Respiração

- **Fato observável:** em nenhum trecho há um ciclo respiratório separável
  do movimento principal. Nos três closes do tronco (s 24–26, s 36, s 42–43)
  o peito aparece praticamente estático entre quadros consecutivos de 1 s:
  a posição e o tamanho do seio no quadro não mudam de forma legível. Nos
  planos de rosto, ombros e parte superior do tronco sobem e descem junto
  com a oscilação da cabeça — o movimento do tronco está acoplado ao ciclo
  de aproximação/afastamento da cabeça, sem fase própria visível.
- **Interpretação provável:** a respiração, se existe como camada animada,
  está subordinada à oscilação da cabeça (mesma frequência, mesma fase) ou
  tem amplitude abaixo do que 1 fps resolve. Não há "inspiração profunda"
  ou "respiração ofegante" distinguível como estado próprio em nenhum
  trecho — inclusive no pós-fluido (s 55–66), onde não se observa aumento
  de amplitude do tronco.
- **Confirmação necessária / como medir:** extrair os trechos de close do
  tronco a 30 fps e rastrear a coordenada vertical do ápice do seio e da
  linha dos ombros quadro a quadro; testar (i) se há oscilação periódica
  independente da oscilação da cabeça e (ii) se a amplitude cresce em
  direção ao clímax (s 37–54). Se não houver ciclo próprio, registrar como
  decisão: a respiração visível da ROSE teria de ser um canal próprio,
  porque a referência não isola um.

### (2) Toque

- **Contatos presentes (fato):** três — (i) boca↔peça (eixo); (ii)
  mão↔peça (pegada); (iii) tronco↔câmera (apresentação nos closes).
- **Mão↔peça:** ausente em s 0–12 (quadro de s 12 lido individualmente: sem
  mão visível; peça diagonal sobre o rosto). Entra em s 13 (quadro lido:
  mão direita segurando a haste logo abaixo da boca, dedos enrolados, unhas
  roxas, polegar não visível) e **não solta mais**: está presente em todos
  os quadros amostrados de s 13 a s 66, incluindo os closes do tronco e os
  quadros de fluido. O ponto de pegada na haste parece fixo ao longo dos
  quadros amostrados (sem deslizamento visível): a mão acompanha a
  oscilação vertical da cabeça, mantendo a mesma posição relativa à peça.
  Não há deformação visível da peça sob os dedos (estilização do desenho).
- **Boca↔peça:** contato intermitente por desenho do ciclo
  (aproximação/afastamento), com **uma interrupção marcada em s 54**
  (batida pré-clímax, ver acima): a boca sai da peça por pelo menos um
  segundo amostrado e volta em s 55 já com o fluido. Fora isso, a boca
  retorna à ponta a cada ciclo; não há trecho longo sem contato boca↔peça
  antes de s 54.
- **Perda e retorno de contato (fato):** a única perda total observada é a
  de s 54, e o retorno é imediato (s 55) e coincide com o fluido. Não há
  perda da pegada da mão em nenhum momento após s 13.
- **Segunda mão:** nunca visível em nenhum quadro (fora de quadro ou
  apoiada — não observável).
- **Hipótese técnica:** a mão funciona como **referência estável** (ela fixa
  a peça enquanto a cabeça se move) e como **marcador de continuidade**:
  quando a boca sai (s 54), a mão segurando é o único contato que permanece
  e sinaliza que a interação não terminou. Na ROSE, isso sugere que a
  pegada da mão deve ser um estado com persistência própria, independente
  do ciclo boca↔peça — se a mão soltar junto com a boca, o quadro de s 54
  não é reproduzível.

### (3) Reações

- **Estados de expressão observáveis (fato):**
  - (a) **Olhos bem abertos + boca em "o"**, olhar para a câmera: s 1–5,
    s 13–23, s 44–47, s 55–66. É o estado dominante e também o estado do
    clímax/pós-clímax.
  - (b) **Olhos semicerrados/de lado + lábios fechados**, cabeça inclinada:
    s 6–11, s 27–35, s 48–53. O olhar desvia da câmera; a boca fecha em
    torno da peça sem o "o" aberto.
  - (c) **Olhos fechados + cabeça inclinada**, boca em torno da peça:
    janelas medidas a 30 fps (2026-12-05): 14,9–15,3 / 24,7–26,0 / 30,0–31,3 /
    34,2–36,1 / 40,5–43,0 / 50,2–52,7 / 59,3–60,7 s — o trecho 37–41 s da
    leitura a 1 fps é a janela mais longa (40,5–43,0 s), não a única.
    Transições (c)→(a) e (d)→(a) em **1 quadro** (snap).
  - (d) **Olhos apertados e fechados + boca fora da peça**, lábios em linha
    reta: s 54 (um segundo amostrado). Único estado com a boca
    voluntariamente fora da peça e os lábios fechados.
- **Rubor:** presente desde s 0 nas bochechas; **observa-se aprofundamento
  progressivo** ao longo da cena (mais intenso e extenso de s 37 em diante,
  máximo em s 55–66). Qualitativo — não medido por cor.
- **Saliva:** gotícula visível no canto da boca em s 12 e em s 54. Não há
  fios de saliva persistentes como em V9 (ver V9).
- **Olhar:** alterna câmera ↔ de lado em (a) e (b); ausente em (c) e (d).
  Não há um momento em que o olhar se fixe na peça.
- **Interpretação provável:** as trocas de expressão não seguem um arco
  único crescente — (a) e (b) se alternam durante toda a cena; (c) e (d)
  são estados terminais que antecedem o fluido (s 37–41 e s 54). A leitura
  mais parcimoniosa é que (a)/(b) são fases do ciclo de oscilação e (c)/(d)
  são marcadores de aproximação do clímax, não reações a estímulos
  distintos e identificáveis.
- **Confirmação necessária:** a alternância (a)↔(b) está em fase com a
  oscilação da cabeça (ex.: olhos abertos no afastamento, fechados na
  aproximação)? A 1 fps isso é aliasing — exige rastreamento da posição da
  cabeça e do estado dos olhos a 30 fps.

### (4) Progressão e clímax

- **Progressão (fato):** a intensidade não cresce por mudança de pose ou de
  velocidade visível a 1 fps — cresce por **acúmulo de marcadores**: entrada
  da mão (s 13), closes do tronco (s 24–26, s 36, s 42–43), fase de olhos
  fechados (s 37–41), cabeça inclinada para o lado (s 48–53), batida de
  boca fora da peça com olhos fechados (s 54). Não há aceleração mensurável
  da oscilação da cabeça nos quadros amostrados.
- **Transição para o clímax (fato):** a marca é a **sequência s 54 → s 55**:
  boca fora da peça + olhos fechados + lábios fechados, seguida de retorno
  da boca à peça com fluido já visível no cabelo/rosto/peito. O fluido
  aparece entre s 54 e s 55 (quadros individuais lidos: s 54 sem fluido,
  s 55 com fluido).
- **Durante (fato):** em s 55–57 o fluido está nas estrias do cabelo/testa,
  no rosto e no peito, com um fio ligando a boca à ponta da peça; a boca
  está em "o" em torno da ponta; os olhos estão bem abertos para a câmera;
  a mão continua segurando a haste. A quantidade visível de fluido não
  aumenta de forma legível após s 56–57 — um único evento, com resíduo
  persistente.
- **Depois (fato):** s 55–66 mantém o mesmo estado (boca em "o", olhos
  abertos/de lado, mão segurando, fluido visível, pequena oscilação da
  cabeça). **Não há relaxamento, afastamento, nem retorno a neutro** — o
  vídeo termina dentro do estado pós-fluido.
- **Áudio:** não avaliável por quadros (a trilha existe; nada sobre
  vocalização pode ser afirmado).

### (5) Interação entre as duas personagens

- **POV/peça (fato):** a peça permanece praticamente fixa no centro do
  quadro durante toda a cena; a câmera é fixa. A única variação de ângulo
  da peça (diagonal em s 6–11) acompanha a inclinação da cabeça dela — ou
  seja, **ela move a peça indiretamente com a cabeça**, o POV não a move.
  O POV não inicia nenhum movimento visível: não há avanço/recuo da peça,
  nem entrada/saída de mão do POV.
- **Quem conduz (interpretação provável):** ela conduz todos os momentos —
  oscilação da cabeça, entrada da mão (s 13), closes de tronco (que são
  cortes de câmera, não ações dela), fases de expressão e a batida de s 54.
  O POV é um ponto de vista estático com a peça como referência fixa.
- **Sincronia (fato):** mão e boca movem-se em coordenação: a mão entra
  quando a oscilação já está estabelecida (s 13) e depois acompanha cada
  ciclo sem soltar; a boca e a mão nunca se movem em oposição (a mão não
  puxa a peça para longe da boca nem a empurra para dentro). Não há
  assincronia observável — nem momento em que a mão e a boca discordem.
- **Segunda personagem como presença:** além da peça, o POV só se manifesta
  pelo tecido marrom com rebites que emoldura a base do quadro em toda a
  cena (vestimenta do POV, interpretação) e pela camisa branca visível na
  base do quadro de s 0. Nenhum outro membro do POV aparece.

### Detalhes artísticos / de encenação (novo)

- **[CORREÇÃO] Cenário:** a análise existente diz "fundo escuro, sem cenário
  legível". O quadro de **s 0 mostra teclado e mouse sobre uma mesa** no
  topo do quadro, com o rosto dela espiando por baixo da mesa — a cena se
  passa **embaixo de uma mesa**. A mesa some do enquadramento a partir de
  s 1 (a câmera fecha no rosto); nenhum outro elemento de cenário aparece
  depois.
- **Enquadramento:** POV frontal fixo, com três cortes para close do tronco
  (s 24–26, s 36, s 42–43) que não alteram pose nem fase — são o mesmo
  recurso de "apresentação do tronco" de V3, aqui como corte e não como
  gesto.
- **Marcas de personagem:** cabelo roxo escuro preso em coque, mechas
  vermelhas, olhos verdes, top roxo, unhas roxas, pequena pinta na bochecha
  esquerda (visível nos closes). O rubor é o principal indicador de estado
  contínuo; os olhos e a boca, os indicadores discretos.

### O que continua sem confirmação possível pelos quadros (V7)

1. Frequência e amplitude da oscilação da cabeça; se há aceleração antes do
   clímax — exige rastreamento da cabeça a 30 fps. **Adendo 2026-12-04:** a
   frequência do balanço da cabeça no loop 50–53 s segue sem ciclo completo
   resolvido na janela; a pegada da mão durante a batida (53,2–55,0 s) é
   [NÃO OBSERVÁVEL] (mão fora de quadro).
2. Fase entre expressão (a)/(b) e posição da cabeça — idem.
3. Qualquer afirmação sobre som/vocalização — exige análise da trilha de
   áudio (não feita; a trilha existe).
4. Posição e papel da segunda mão — nunca visível.
5. Se o rubor é animado por intensidade ou é um estado fixo com variação de
   enquadramento — exige medição de cor por região ao longo do tempo.

### Adendo 2026-12-04 — medição em fps nativo (V7)

- **[FATO] Batida pré-clímax: ~1,8 s (53,2–55,0 s)**, não ~1 s: último quadro
  com os lábios fechados sobre a haste 53,13 s; primeiro quadro sem a haste
  sob os lábios 53,20 s; retorno em 55,03–55,07 s. Durante a batida **um
  olho está aberto, olhando de lado para a câmera, e o outro fechado**
  (assimetria tipo piscadela); lábios fechados em linha reta, cabeça
  inclinada e **praticamente estática**. A mão **não é visível em nenhum
  quadro da batida** — **[NÃO OBSERVÁVEL]** se a pegada se mantém. A
  gotícula de saliva no canto da boca (s 54, a 1 fps) **não é confirmável**
  a 30 fps.
- **[FATO] Fluido:** primeiro quadro **55,07 s** (último limpo 55,03 s) —
  simultâneo ao retorno da boca à ponta. Fios brancos finos **aéreos** (1–3
  px) arqueando da ponta para cima/esquerda entre 55,07 e 55,20 s,
  persistindo até ~56,7 s. **Pulsos discretos não contáveis**; **não há
  jatos em arco balístico espesso como em V3**. Quantidade não cresce após
  ~55,8 s; nenhum escorrimento por gravidade.
- **[FATO] Reação da peça: nenhuma observável** — glande e haste constantes
  em 7+ quadros em resolução plena (55,07–56,70 s). A mão desliza ao longo
  da haste em ciclos lentos, período **~1,8 s (±0,2 s)**, sem sincronia com
  o fluido. **Gapes de boca escancarada** em ~56,3 s e ~60,9–61,2 s
  (~0,3–0,4 s cada) sem jato novo; pequenas separações boca↔ponta (ex.:
  56,70 s) unidas pelo fio branco. Último quadro (66,83 s): boca em "o"
  pequeno **logo acima da ponta, sem tocá-la**.

---

## V8 — Cabelo roxo, live no celular, curvada traseira com espelho

**Arquivo:** `25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4`
· **Duração:** 52,5 s · **Resolução:** 732×720 @ 24 fps · **Áudio:** AAC
estéreo 48 kHz — presente, **não avaliável por quadros** · **Cenário:**
quarto, cama com lençol branco, espelho/painel à direita; texto de interface
sobreposto ("LIVE P.M 5:00" no celular; "REFRESH A.M 3:00 For 1Q35" nos
quadros traseiros).

### Linha do tempo de estados (tempos aproximados, ±1 s)

| Trecho | Estado |
|---|---|
| s 0–6 | Moldura do celular: mão segura um celular; na tela, a personagem (saia xadrez verde/vermelha, jaqueta preta com dourado, babado branco) aponta para a câmera, sorrindo, boca aberta; texto "LIVE P.M 5:00". A mão do celular é estática. |
| s 7 | **Corte duro** para a vista traseira + espelho; o texto muda para "REFRESH A.M 3:00 For 1Q35" (permanece até o fim). |
| s 7–8 | Traseira: quadril grande em quadro, peça ainda não visível; no espelho, rosto de frente, boca aberta. |
| s 9–14 | Peça visível entre as coxas (haste descendo até a base do quadro); quadril próximo da câmera; no espelho, boca bem aberta, olhos semicerrados. |
| s 15–17 | Peça oculta; quadril mais afastado (mais costas/torso visível, nádegas menores no quadro); no espelho, olhos fechados, boca fechada em leve sorriso. |
| s 18 | **Batida da mão:** uma mão aparece por ~1 s amostrado, **só no espelho** — levantada ao lado do rosto refletido, palma para o espectador, dedos espalmados. Não toca o quadril. Some em s 19. |
| s 19 | Mão ausente; no espelho, boca em "o". |
| s 20 | **Blur de impulso:** a nádega direita fortemente borrada e deslocada em direção à câmera — impulso rápido do quadril para a câmera; no espelho, boca em "o", olhos fechados. |
| s 21–23 | Quadril de volta à posição de repouso; no espelho, boca aberta, olhos semicerrados. |
| s 24–27 | Peça visível novamente; no espelho, boca bem aberta. |
| s 28–29 | Peça oculta (s 28) / visível (s 29) — alternância rápida. |
| s 30–33 | Peça visível; no espelho, olhos fechados, boca em "o". |
| s 34–35 | Peça oculta. |
| s 36–40 | Peça oculta; quadril mantido; no espelho, boca em "o", olhos semicerrados. |
| s 41 | **Início do fluido:** pequena quantidade de fluido branco visível na borda inferior do quadro, entre as coxas/sobre a cama; peça ausente; no espelho, olhos abertos, boca fechada, leve sorriso. |
| s 42 | **Jato:** fluido branco escorrendo entre as coxas sobre a cama; peça ausente; quadril próximo da câmera; no espelho, olhos abertos para a câmera, boca em "o" pequeno. |
| s 43–50 | Pós-fluido: o escorrimento cessa (ausente já em s 43); quadril permanece elevado/próximo; no espelho, boca bem aberta e olhos bem abertos, sustentados por ~8 s. |
| s 51–52 | Fade para preto (quadro de s 51 escurecido; s 52 preto). Sem plano de recuperação. |

### (1) Respiração

- **Fato observável:** o peito é visível apenas no espelho, pequeno no
  quadro (canto superior direito). Não há ciclo respiratório separável a
  1 fps: o tamanho e a posição do tronco refletido não variam de forma
  legível entre os quadros amostrados. O movimento dominante do corpo é a
  oscilação do quadril (aproximação/afastamento da câmera), e o tronco
  refletido acompanha essa oscilação sem fase própria.
- **Interpretação provável:** como em V7, a respiração não existe como
  camada visível independente neste vídeo — o espelho é pequeno demais e o
  quadril domina o movimento. Qualquer "respiração" da ROSE em `rear` teria
  de ser canal próprio.
- **Confirmação necessária / como medir:** rastrear a altura do tronco
  refletido no espelho a 24 fps (região do espelho isolada) e testar
  correlação com a largura do quadril no quadro (proxy da distância
  quadril↔câmera). Se o tronco refletido oscilar em fase com o quadril,
  não há respiração independente.

### (2) Toque

- **Peça↔corpo (fato):** a visibilidade da peça **alterna em fase com a
  distância do quadril**: visível em s 9–14, s 24–27, s 30–33 (quadril
  próximo da câmera, haste visível descendo entre as coxas até a base do
  quadro); oculta em s 15–17, s 34–35, s 36–40 (quadril mais afastado, mais
  torso visível). Quadros individuais lidos: s 9 (peça visível, quadril
  grande) e s 15 (peça oculta, quadril menor, mais costas visíveis).
- **Mecanismo (não resolvível a 1 fps):** não dá para distinguir se a peça
  se retira, se fica oculta atrás das nádegas quando o quadril recua, ou se
  a haste sai do enquadramento por baixo. O que é observável é a
  alternância, não a causa. **Como medir:** classificar visibilidade da
  peça quadro a quadro a 24 fps junto com a largura do quadril em px; se a
  visibilidade for função determinística da largura do quadril, é oclusão
  por geometria (o quadril cobre a peça quando recua); se houver
  visibilidade independente da largura, é retirada real.
- **Mão (fato):** **[CORREÇÃO]** a análise existente descreve a mão do
  quadro 5 da sheet como "uma mão toca o quadril/nádega". O quadro de
  **s 18 lido em resolução integral mostra outra coisa**: a mão está
  levantada ao lado do rosto **no espelho**, palma para o espectador,
  dedos espalmados, sobrepondo a borda direita do espelho — **não toca o
  quadril nem as nádegas**. Ela aparece em um único segundo amostrado
  (ausente em s 17 e em s 19, quadros individuais lidos), ou seja, um gesto
  breve de < 2 s. A pele tem o mesmo tom da personagem e a mão se alinha
  ao ombro refletido — **interpretação provável: é a própria mão dela,
  vista no espelho** (a mão real estaria fora do quadro, à direita). Não é
  demonstrável: pode ser a mão de outra pessoa diante do espelho. O que
  fica corrigido é a localização (espelho, junto ao rosto) e a ausência de
  contato com o quadril.
- **Quadril↔cama (fato):** coxas/pernas com meias escuras longas apoiam-se
  na cama (lençol branco visível na base do quadro em toda a cena
  traseira); os joelhos não são distinguíveis. Nenhuma perda de contato
  quadril↔cama é observável — o corpo não se levanta da cama em nenhum
  quadro.
- **Pressão/direção (interpretação):** não há deformação visível do corpo
  sob a mão (o gesto é breve e só existe no reflexo); a direção do contato
  peça↔corpo é o eixo horizontal traseiro já documentado na análise
  existente. Nada aqui permite estimar força.

### (3) Reações

- **O espelho como único canal de rosto (fato):** o rosto real nunca é visto
  diretamente na cena traseira; tudo o que se sabe da expressão vem do
  reflexo no canto superior direito (rosto + tronco de frente, com o mesmo
  figurino da tela do celular: jaqueta preta com dourado, babado branco).
  O reflexo acompanha a cena sem atraso visível a 1 fps — boca e olhos
  mudam nos mesmos segundos em que o quadril muda de fase.
- **Estados de expressão no espelho (fato):**
  - (a) **Boca bem aberta, olhos semicerrados:** 7,2–14,96 s, s 24–27 — coincide
    com os trechos de peça visível.
  - (b) **Olhos fechados, boca fechada (leve sorriso):** 15,08–18,96 s — coincide
    com peça oculta / quadril afastado.
  - (c) **Boca em "o", olhos fechados:** 19,00–33,96 s (medido a 24 fps,
    2026-12-05 — inclui o blur de impulso; às 30–33,9 s a boca está em "o",
    não "pequena").
  - (d) **Olhos fechados, boca pequena:** 34,00–~41,29 s (medido a 24 fps,
    2026-12-05).
  - (e) **Olhos abertos, boca fechada, leve sorriso:** 41,42–43,12 s (início do
    fluido).
  - (f) **Boca em "o" pequeno, olhos abertos para a câmera:** **[NÃO EXISTE]**
    — transição direta de (e) para (g) entre os quadros 43,125 s (fechada) e
    43,167 s (aberta), 1 quadro a 24 fps (2026-12-05).
  - (g) **Boca bem aberta, olhos bem abertos:** 43,17–~51,2 s, sustentado —
    o estado pós-clímax mais longo dos três vídeos.
- **Correlação expressão↔fase do quadril (interpretação provável, com
  ressalva):** (a) acompanha peça visível/quadril próximo; (b) acompanha
  peça oculta/quadril afastado. **[FATO, 2026-12-05, G15]** Sem travamento:
  a boca segura cada estado por 4–15 s enquanto o quadril oscila a ~1 Hz;
  as 5 transições caem em fases mistas do quadril (perto, longe,
  patamar-perto, longe): nenhuma fase preferencial.
- **Rubor:** presente nas bochechas do reflexo em toda a cena; não é
  mensurável se aprofunda (o reflexo é pequeno e a iluminação do espelho é
  estável).
- **A personagem no celular (s 0–6) como reação (fato):** na tela, ela
  aponta para a câmera, sorri, boca aberta — um estado de saudação/
  convocação, distinto de todos os estados do espelho. É o único momento
  dos três vídeos em que a personagem se dirige ao espectador com gesto
  (apontar) antes da cena.

### (4) Progressão e clímax

- **Progressão (fato):** a cena traseira é um loop de oscilação do quadril
  com alternância peça visível/oculta (s 7–40), pontuado por dois eventos
  singulares: a batida da mão no espelho (s 18) e o blur de impulso
  (s 20). O blur é o único indicador de pico de velocidade da cena — a
  nádega direita borrada indica que o impulso para a câmera foi mais
  rápido que o resto do ciclo.
- **Transição para o clímax (fato):** o trecho s 36–40 é uma **pausa de
  peça oculta** (5 s amostrados sem peça visível, quadril mantido) antes
  do fluido — o equivalente, neste vídeo, da batida de boca fora da peça
  de V7 (s 54) e do recuo de V9 (s 30–33): um intervalo sem contato
  visível imediatamente antes do fluido.
- **Durante (fato):** fluido primeiro visível na borda inferior em s 41
  (quadro individual lido: pequena quantidade na base do quadro), jato
  pleno escorrendo entre as coxas em s 42 (quadro individual lido), peça
  ausente nos dois quadros, quadril próximo da câmera e elevado. O fluido
  escorre para baixo, sobre a cama — não há projeção para a câmera.
- **Depois (fato):** em s 43 o escorrimento já cessou; o quadril permanece
  elevado/próximo (sem colapso, sem afastamento); o reflexo muda para o
  estado (g) — boca e olhos bem abertos — e o sustenta até s 50. Fade
  para preto em s 51–52. **Não há retorno a neutro nem saída da pose.**
- **Áudio:** não avaliável por quadros (a trilha existe; nada sobre
  vocalização pode ser afirmado).

### (5) Interação entre as duas personagens

- **Quem conduz (fato + interpretação):** ela conduz o movimento do quadril
  (a oscilação é dela; a peça/POV não se move no quadro — a peça só
  aparece e some conforme o quadril se aproxima e se afasta). O POV é
  estático atrás dela, como em V7. A batida da mão (s 18) é dela — gesto
  próprio, visível só no espelho.
- **O espelho como segunda "personagem" (interpretação):** funcionalmente,
  o espelho é o canal de resposta: é por ele que o espectador vê o rosto
  reagir ao que o corpo faz de costas. Não há segunda personagem corporal
  em cena — o "outro" é o POV/peça (estático) e o espelho (reflexo). A
  sincronia observável é entre **quadril (corpo real) e rosto (reflexo)**:
  os dois mudam de estado nos mesmos segundos amostrados, sem atraso
  visível.
- **Assincronia (fato):** há uma assincronia de enquadramento, não de corpo:
  o rosto no espelho reage (boca aberta/fechada) enquanto o corpo de
  costas executa o mesmo ciclo — o espectador vê a reação e a ação
  simultaneamente, em dois planos. É o mesmo problema que V5 resolve com
  a cabeça virada; aqui a solução é o espelho (já registrado na análise
  existente como requisito de face-cam).
- **A moldura da live (fato):** a personagem da tela do celular (s 0–6)
  interage com o espectador (aponta, sorri) e depois a cena corta para a
  traseira sem ela se dirigir mais à câmera — a "live" é moldura, e o
  texto muda de "LIVE P.M 5:00" para "REFRESH A.M 3:00 For 1Q35" no corte
  (s 7). Ou seja, a interface diegética muda de estado junto com o corte.

### Detalhes artísticos / de encenação (novo)

- **Texto de interface como marcador de estado:** "LIVE P.M 5:00" (celular)
  → "REFRESH A.M 3:00 For 1Q35" (traseira). A troca de texto coincide com
  o corte s 6→s 7 — é um marcador editorial de mudança de registro
  (ao vivo → replay/atualização), não um elemento do mundo.
- **Continuidade de figurino:** a roupa da tela do celular (saia xadrez
  verde/vermelha, jaqueta preta com detalhes dourados, babado branco) é a
  mesma do reflexo no espelho (jaqueta preta com dourado, babado branco no
  pescoço); de costas, vê-se a jaqueta preta com laço dourado nas costas e
  tecido xadrez à esquerda do quadro (saia amontoada ou cortina — não
  distinguível).
- **Cenário:** garrafa rosa à esquerda (visível de s 9 em diante, sobre a
  cama/chão); lençol branco; painel/espelho à direita. Iluminação
  rosa-escura estável.
- **[CORREÇÃO] Mão do quadro 5 da sheet:** ver (2) — não toca o quadril;
  é um gesto breve no espelho, junto ao rosto.

### O que continua sem confirmação possível pelos quadros (V8)

1. Mecanismo da alternância peça visível/oculta (oclusão × retirada) — exige
   classificação quadro a quadro a 24 fps com largura do quadril em px.
   **Parcialmente resolvido (2026-12-04):** peça nunca visível em 36–52 s;
   forma rosada em 42,75–42,96 s é tecido da fenda; pausa tem oscilação
   lenta residual. O mecanismo fora da janela 36–52 s segue aberto.
2. Se a mão de s 18 é a dela (reflexo) ou de outra pessoa — o quadro não
   resolve; a posição favorece reflexo próprio, sem prova.
3. Fase exata entre expressão no espelho e posição do quadril — exige
   medição a 24 fps. **Adendo 2026-12-04:** estado (f) não confirmado como
   estado sustentado; (g) inicia ~43,1 s.
4. Período e amplitude da oscilação do quadril; velocidade de pico no blur
   de s 20 — exige série a 24 fps (o blur indica pico, não o quantifica).
   **Adendo 2026-12-05 (G16):** não há oscilação periódica na pausa —
   patamar perto (36,92–38,79 s) + recuo para a base às 39,00 s, excursões
   breves de 0,08–0,33 s, FFT sem pico. A estimativa de "período ~2 s" era
   amostragem esparsa.
5. Qualquer afirmação sobre som/vocalização — exige análise da trilha.
6. Apoios (joelhos/mãos na cama) — continuam não visíveis, como registrado
   na análise existente.

### Adendo 2026-12-04 — medição em fps nativo (V8)

- **[FATO] Pausa 36–41,7 s (~5 s):** a peça não é visível em **nenhum** quadro
  de 36,0 a 40,0 s — e **nunca é visível em nenhum quadro de 36 a 52 s**.
  **[CORREÇÃO 2026-12-05, série por quadro a 24 fps]** Não há oscilação
  periódica na pausa: a largura aparente das nádegas é patamar em ~0,93
  (36,92–38,79 s) e recua para a base ~0,86 às 39,00 s, com excursões breves
  de 0,08–0,33 s (FFT: sem pico; a estimativa de "período ~2 s" era
  amostragem esparsa). Não há ciclo lento na pausa.
- **[FATO] Fluido:** primeira gota **41,7–41,8 s**; filete espesso contínuo
  41,9–42,5 s (auge ~42,0–42,2 s) → afinamento 42,6–42,9 s → última gota
  ~43,08 s → ausente a partir de 43,13 s. Duração do fluxo **~1,3 s
  (41,75–43,08 s)**. **Um único filete contínuo, sem pulsos, sem jatos
  aéreos, sem arco**; poça/estrias no lençol a partir de ~42,0 s. A forma
  rosada no centro da fenda em 42,75–42,96 s é **tecido da fenda, não a
  ponta da peça**.
- **[FATO] Espelho — correção:** durante todo o fluxo a boca está **fechada
  com leve sorriso** (estado (e)); os olhos abrem-se **antes** do fluido
  (~41,3 s). O estado **(f) não é confirmado** como estado sustentado —
  transição direta (e)→(g) entre 43,00 e 43,13 s. Estado (g) — boca bem
  aberta, olhos bem abertos — primeiro quadro confirmado **43,13 s**,
  sustentado até ~50 s. Quadril com leve recuo lento (~5% entre 43,17 e
  44,29 s); fade 51–52 s.

---

## V9 — Cabelo verde, pixel-art, oral de perfil, mão na cabeça

**Arquivo:** `c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4`
· **Duração:** 49,7 s · **Resolução:** 720×720 @ 25 fps · **Áudio:** AAC
estéreo 48 kHz — presente, **não avaliável por quadros** · **Cenário:**
fundo escuro com nuvens cinzentas; parceiro visível só como massa escura à
esquerda + mão escura sobre a cabeça dela. Renderização em pixel-art
(pixels visíveis, paleta limitada).

### Linha do tempo de estados (tempos aproximados, ±1 s)

| Trecho | Estado |
|---|---|
| s 0–8 | Perfil, **dedo levantado**: mão direita erguida, indicador estendido para cima junto ao peito; cabeça inclinada para trás (queixo elevado, pescoço estendido); boca na peça; fios de saliva da boca à peça/desde s 0; mão escura do parceiro sobre o topo da cabeça; olhos semicerrados olhando para cima. |
| s 9,4–9,7 | **Flash preto:** fade para preto (~0,4 s totalmente preto; medido a 10 fps — ver Método). Não é corte: a mesma pose recomeça. |
| s 10–29 | Perfil, **dedo abaixado**: mão baixada, braço ao lado do corpo, mão junto ao quadril; resto idêntico (cabeça inclinada para trás, boca na peça, saliva, mão do parceiro na cabeça, olhos semicerrados). A cabeça varia a profundidade ao longo do eixo da peça. |
| s 18–23 | Cabeça recuada em alguns quadros amostrados; fios de saliva alongados entre boca e peça. |
| s 28–29 | Cabeça recuada, boca aberta afastada da peça, saliva pingando do queixo. |
| s 30–33 | **Batida pré-clímax:** cabeça recuada, boca aberta e fora da peça, saliva pingando — contato boca↔peça interrompido por ~4 s amostrados, com os fios de saliva mantendo a ligação visual. |
| s 34 | **Início do fluido (perfil):** fluido branco cobre a ponta da peça e respinga ao redor da boca; fios pingando; cabeça ainda em perfil, olhos semicerrados; mão do parceiro continua na cabeça. |
| s 35–37 | Perfil com fluido: fluido ao redor da boca/peça, fios escorrendo; posição da cabeça estável. |
| s 38 | **Dissolve perfil→frontal** (quadro de s 38 em dupla exposição: fantasma do perfil sobre o rosto frontal); corações rosas aparecem ao redor da cabeça. |
| s 39–46 | Close frontal: rosto de frente, olhos semicerrados olhando para baixo/para a câmera, boca aberta em torno da ponta da peça (peça agora vertical ao centro), fluido por todo o rosto e peito, corações persistentes, rubor forte. Quantidade de fluido estável (sem aumento visível após s 39 — evento único, resíduo persistente). |
| s 47–48 | Fade para escuro (quadro de s 47 roxo-escuro; s 48 escuro). |
| s 49 | **Reinício do loop:** quadro em perfil idêntico à abertura (dedo levantado, boca na peça) — o último segundo do arquivo é o primeiro quadro do ciclo seguinte. |

### (1) Respiração

- **Fato observável:** em perfil, o peito move-se junto com a oscilação da
  cabeça (aproximação/afastamento ao longo do eixo da peça); não há ciclo
  respiratório independente separável a 1 fps. O perfil é o melhor ângulo
  do conjunto para ver o peito, e mesmo assim a expansão/contração do
  tórax não se distingue do balanço da cabeça.
- **Interpretação provável:** como em V7 e V8, não há respiração como camada
  própria neste vídeo. O movimento do tronco é o balanço acoplado à cabeça.
- **Confirmação necessária / como medir:** rastrear a 25 fps a coordenada
  vertical do ápice do seio em perfil e a coordenada horizontal da cabeça;
  testar se o peito tem componente periódica fora de fase com a cabeça. Se
  não houver, a respiração da ROSE em `low_front` oral precisa ser canal
  próprio (a referência não fornece uma).

### (2) Toque

- **Mão do parceiro na cabeça (fato):** contato **contínuo de s 0 a s 37**:
  mão escura sobre o topo da cabeça, dedos espalmados sobre o cabelo,
  visível em todos os quadros de perfil amostrados. A mão acompanha o
  movimento da cabeça (viaja com ela — nunca fica fixa no mundo enquanto a
  cabeça oscila). Não há mudança visível de pressão ou de posição dos
  dedos; a mão não empurra — repousa. Após o corte frontal (s 39+), a mão
  não é visível no enquadramento (fora de quadro — **não** é possível
  afirmar que soltou).
- **Boca↔peça (fato):** contato contínuo em s 0–29, com variação de
  profundidade (a cabeça avança e recua ao longo do eixo horizontal da
  peça). **Interrupção em s 30–33** (batida pré-clímax): boca aberta e
  afastada da peça por ~4 s amostrados; o contato visual é mantido pelos
  **fios de saliva** que ligam a boca à peça durante o afastamento.
  Retorno em s 34, já com fluido.
- **Saliva como estado de contato (fato):** fios finos de saliva ligando
  boca↔peça/queixo estão presentes **desde s 0** e persistem durante toda
  a cena; alongam-se quando a cabeça recua (s 18–23, s 28–33) e encurtam
  quando ela avança. É o único dos três vídeos com um marcador de fluido
  contínuo antes do clímax.
- **Mão livre dela — gesto do dedo (fato):** indicador direito levantado em
  s 0–~s 8; abaixado a partir de s 10 (quadros individuais lidos: s 10 e
  s 11 com a mão ao lado do corpo; s 8 com o dedo levantado, pela prancha).
  **A transição cai dentro do flash preto de s 9,4–9,7** — o movimento de
  abaixar não é observável; o flash o esconde. É a única troca de estado
  da mão livre na cena: gesto (dedo levantado) → repouso (braço ao lado).
- **Hipótese técnica:** a saliva desenhada como fio persistente funciona
  como **sinal de continuidade de contato durante separações breves** — o
  equivalente, na ROSE, a manter um indício visual de contato (fio,
  deformação, marca) quando a boca se afasta da peça por um instante, em
  vez de um corte seco de contato. E a mão na cabeça é o caso mais limpo
  do padrão "ponto de contato que acompanha o segmento" (já registrado na
  análise existente): o alvo da mão é a cabeça, não um ponto no mundo.

### (3) Reações

- **Expressão em perfil (fato):** olhos **semicerrados durante todo o
  perfil** (s 0–37) — nunca bem abertos em perfil; olhar dirigido para
  cima/esquerda. Boca: fechada em torno da peça ↔ aberta quando a cabeça
  recua. Rubor presente nas bochechas desde s 0.
- **Cabelo como indicador secundário (fato):** o cabelo verde longo balança
  levemente com o movimento da cabeça; a mecha única no topo (ahoge)
  acompanha a inclinação. Movimento secundário, não estado próprio.
- **Frontal pós-clímax (fato):** olhos semicerrados olhando para baixo/para
  a câmera, boca aberta em torno da ponta da peça, rubor forte, **corações
  rosas flutuando ao redor da cabeça** (primeira aparição no dissolve de
  s 38; persistem até s 46). Os corações são um marcador gráfico de estado
  — não um estado corporal — e só existem no trecho frontal.
- **Interpretação provável:** o dedo levantado (s 0–8) é um gesto de
  comunicação da personagem (não parte da pose), e seu fim marca a
  primeira troca de estado da cena — antes mesmo de qualquer mudança no
  contato boca↔peça. A partir de s 10, a personagem não tem mais gestos
  próprios: só o ciclo da cabeça, a saliva e a expressão.
- **Confirmação necessária:** o dedo levantado tem duração fixa (~8 s) ou
  varia? Um único vídeo não permite generalizar — registrar como gesto
  com início e fim definidos, não como pose.

### (4) Progressão e clímax

- **Progressão (fato):** três marcadores em sequência — fim do gesto do dedo
  (s ~9, escondido pelo flash), recuos da cabeça com saliva alongada
  (s 18–23, s 28–29), batida de boca fora da peça (s 30–33). Não há mudança
  de pose, de velocidade mensurável, nem de enquadramento antes de s 38.
- **Transição para o clímax (fato):** a batida de s 30–33 (boca aberta, fora
  da peça, saliva pingando) é a marca — idêntica em função à de V7 (s 54).
  O fluido aparece em s 34 (quadro individual lido: fluido branco cobrindo
  a ponta da peça e respingando ao redor da boca, fios pingando).
- **Durante (fato):** s 34–37 em perfil (fluido ao redor da boca/peça,
  cabeça estável, olhos semicerrados, mão do parceiro na cabeça); s 38
  dissolve; s 39–46 em frontal (fluido por todo o rosto e peito, boca
  aberta em torno da ponta, corações). **Um único evento de fluido** — a
  quantidade não aumenta após s 39; o que muda é o enquadramento.
- **Depois (fato):** não há relaxamento, afastamento nem retorno a neutro:
  o frontal mantém a boca na peça até s 46; fade em s 47–48; **o vídeo
  reinicia o loop em s 49** (quadro de perfil igual à abertura). O estado
  pós-clímax é o próprio fim do arquivo.
- **Áudio:** não avaliável por quadros (a trilha existe; nada sobre
  vocalização pode ser afirmado).

### (5) Interação entre as duas personagens

- **Parceiro (fato):** o parceiro é só uma massa escura à esquerda e uma mão
  sobre a cabeça dela. A mão **nunca empurra visivelmente** — repousa e
  acompanha. Não há outro gesto do parceiro em nenhum quadro.
- **Quem conduz (interpretação provável):** ela conduz o ritmo (oscilação da
  cabeça, recuos, batida pré-clímax, gesto do dedo); o parceiro conduz a
  **estabilidade** (a mão na cabeça é o único contato contínuo que não
  depende do ciclo dela — é o referencial fixo da cena). É uma divisão
  assimétrica: ela move, ele ancora.
- **Sincronia (fato):** a mão na cabeça move-se com a cabeça sem atraso
  visível a 1 fps — não há quadro em que a mão esteja deslocada da cabeça.
  A saliva alonga/encurta em fase com o recuo/avanço da cabeça. Não há
  assincronia observável entre os dois corpos.
- **O corte frontal como ato editorial (fato):** o dissolve de s 38 e os
  corações são decisões de câmera/edição, não ações de nenhuma personagem:
  o corpo não muda de pose no corte (a boca continua na peça; só o ângulo
  muda). É o mesmo padrão "câmera ≠ pose" da análise existente, aqui com
  dissolve em vez de corte seco.

### Detalhes artísticos / de encenação (novo)

- **Flash preto medido (fato):** a 10 fps entre s 8 e s 11, a luminância
  média do quadro é ~100 (normal) até s 9,3; cai para 79 em s 9,3; fica em
  **23,0 (preto) de s 9,4 a s 9,7**; volta a 64 em s 9,8 e a ~100 em s 9,9.
  Ou seja, um **fade para preto de ~0,4 s totalmente preto** (com fades de
  ~0,1 s em cada lado), centrado em ~s 9,5. É um "piscar"/batida editorial
  — e esconde exatamente a troca de estado do dedo levantado. **[NOVO]**
  A análise existente não registra este flash (a sheet de 12 quadros não o
  capturou).
- **Estrutura de loop (fato):** fade para escuro em s 47–48 e reinício do
  ciclo em s 49 (perfil com dedo levantado, idêntico à abertura). O vídeo é
  um loop fechado com duas batidas editoriais (flash em s 9,5; fade+restart
  em s 48–49).
- **Pixel-art como limite de leitura:** a renderização em pixels grandes
  limita a leitura de microexpressões (olhos e boca têm poucos pixels); os
  estados faciais aqui são discretos (semicerrado/aberto), não contínuos.
- **Saliva desenhada:** os fios são linhas brancas finas e persistentes —
  um elemento gráfico contínuo, não um efeito de um quadro só. É o marcador
  de contato mais legível dos três vídeos.

### O que continua sem confirmação possível pelos quadros (V9)

1. Frequência e amplitude da oscilação da cabeça em perfil (o melhor ângulo
   para medi-la) — exige rastreamento da cabeça a 25 fps.
2. Se a mão do parceiro solta após o corte frontal — fora do enquadramento
   em s 39+; não observável.
3. Postura inferior (ajoelhada? sentada?) — fora do enquadramento, como
   registrado na análise existente.
4. Qualquer afirmação sobre som/vocalização — exige análise da trilha.
5. Se o gesto do dedo tem significado fixo ou é variação livre — um único
   vídeo não generaliza.

### Adendo 2026-12-04 — medição em fps nativo (V9)

- **[FATO] Batida s 30–33:** boca aberta e afastada da peça durante toda a
  batida; cabeça praticamente estática em perfil, queixo elevado; olhos
  **semicerrados** o tempo todo. **[CORREÇÃO]** A saliva **não** forma fio
  contínuo boca↔peça: massa branca rendilhada nos lábios + **fio pendurado
  no queixo, terminando em gota no ar** (~30–50 px, sem tocar a peça). O fio
  **não se rompe** durante a batida (presente em 29,0–34,04 s; mais longo no
  início, ~até o peito em ~30,6 s). Mão do parceiro na cabeça presente em
  29,0–36,0 s, **estática em relação à cabeça**.
- **[FATO] Fluido:** primeiro quadro **34,08 s** (último limpo 34,04 s) —
  transição em 1 quadro (40 ms). Massa branca rendilhada que **aparece de
  repente no ponto de contato**, sem trajetória aérea, sem arco, sem jato
  visível em perfil. **Um único evento; nenhum pulso adicional** — massa
  estática de 34,08 a ~37,9 s; só o **gotejamento por gravidade** evolui
  (fio ~40 px a 34,96 s → ~90 px, até o meio do peito, a 35,96 s). Após o
  fluido, a boca fecha-se sobre a ponta até o dissolve de s 38.
- **[FATO] Nenhuma mudança de expressão no início do fluido** — olhos
  semicerrados antes, durante e depois; sem arregalamento, fechamento
  súbito, sobressalto ou sacudida. **[NÃO OBSERVÁVEL]** pulsação/contração
  da peça (pixel-art, paleta escura, ponta coberta pelo fluido) — limite do
  estilo, não ausência do fenômeno.

---

## Padrões transversais (novos — não estão na análise existente)

1. **A batida pré-clímax de contato interrompido existe nos três vídeos.**
   V7 s 54 (boca fora da peça, olhos fechados, 1 s amostrado); V9 s 30–33
   (boca aberta fora da peça, saliva pingando, ~4 s amostrados); V8 s 36–40
   (peça oculta por 5 s amostrados, quadril mantido). Em todos, o fluido
   aparece no segundo amostrado seguinte ao fim da pausa (V7 s 55, V9
   s 34, V8 s 41). **Hipótese técnica:** a pausa de contato é o marcador
   visual da transição para o clímax — um estado próprio ("pausa") entre o
   loop e o fluido, e não um erro de continuidade. Na ROSE, isso sugere um
   estado de clímax com três fases — pausa → fluido → resíduo — em vez de
   um interruptor único. (Hipótese, não fato: a 1 fps, a pausa pode ser
   fase do ciclo normal amostrada por acaso; exige verificação a fps cheio
   — medir a duração da separação boca↔peça por quadro e comparar com as
   separações do loop.)
2. **O pós-clímax não tem recuperação em nenhum dos três vídeos.** V7:
   fluido persiste + oscilação continua até s 66 (fim do arquivo). V8:
   fluido cessa em s 43, mas o quadril fica elevado e o reflexo sustenta
   boca/olhos bem abertos até s 50, depois fade. V9: resíduo + corte
   frontal + corações até s 46, fade e reinício do loop. **Não há retorno a
   neutro, afastamento ou relaxamento visível em nenhum vídeo.** O que a
   ROSE fizer depois do clímax é decisão de produto sem referência nestes
   vídeos.
3. **A respiração não é mensurável em nenhum dos três a 1 fps.** Em V7
   (closes do tronco), V8 (tronco no espelho) e V9 (peito em perfil), o
   tronco nunca mostra um ciclo independente do movimento principal
   (oscilação da cabeça / oscilação do quadril). **Isto é um achado, não
   uma ausência de dado:** se a ROSE quiser respiração visível, ela tem de
   ser um canal próprio, porque as referências não isolam um ciclo
   respiratório. Método proposto por vídeo na seção (1) de cada um.
4. **A mão é o marcador de continuidade quando a boca sai.** V7: a pegada
   persiste durante a pausa de s 54. V9: a mão do parceiro na cabeça
   persiste durante a pausa de s 30–33, e a saliva mantém a ligação visual.
   V8: não há mão durante a pausa de s 36–40 — e é o único vídeo em que a
   pausa é de peça oculta (não de boca afastada). **Hipótese técnica:** um
   contato secundário contínuo é o que permite a pausa sem que a cena
   pareça "perder" a interação; sem ele, a pausa precisa de outro marcador
   (em V8, o quadril mantido elevado cumpre esse papel).
5. **Os estados de expressão são discretos e recorrentes, não contínuos.**
   V7 tem 4 estados (olhos abertos/"o"; semicerrado/de lado; olhos
   fechados; olhos apertados/boca fora). V8 tem 7 estados no espelho (ver
   lista). V9 tem 2 em perfil + 1 frontal. Em todos, a troca de estado é
   abrupta entre quadros amostrados (não há transição gradual visível a
   1 fps). **Hipótese técnica:** um canal de expressão por estados
   discretos com transições rápidas reproduz melhor estas referências do
   que uma interpolação contínua acoplada à intensidade — mas a velocidade
   real das transições exige medição a fps cheio (a 1 fps, uma transição
   de 0,2 s e uma de 0,9 s são indistinguíveis).
6. **Os fluidos têm gramática própria por vídeo (fato).** V7: estrias no
   cabelo/rosto/peito + fio boca↔peça; evento único, resíduo persistente.
   V8: escorrimento para baixo entre as coxas sobre a cama; cessa em ~1 s.
   V9: respingo ao redor da boca/peça em perfil + cobertura do rosto/peito
   no frontal; resíduo persistente. Em nenhum vídeo há segundo evento de
   fluido. A saliva de V9 é o único fluido **pré-clímax** contínuo do
   conjunto.
7. **Correções à análise existente (resumo):**
   - V8, mão do quadro 5 da sheet: **não toca o quadril** — é uma mão
     levantada junto ao rosto **no espelho**, por ~1 s (s 18), e some em
     s 19. Localização e função corrigidas; a atribuição (mão dela, em
     reflexo) segue como interpretação provável, não fato.
   - V7, cenário: **há cenário legível em s 0 — teclado e mouse sobre uma
     mesa**; a cena se passa embaixo de uma mesa. A análise existente dizia
     "fundo escuro, sem cenário legível".
   - V9, flash preto em ~s 9,5: **medido** (~0,4 s totalmente preto, fades
     de ~0,1 s) e associado à troca de estado do dedo levantado — não
     registrado na análise existente.
   - V9, fim do vídeo: **reinício do loop em s 49** (perfil igual à
     abertura), após fade em s 47–48 — não registrado na análise existente.

### Padrões medidos a fps nativo (2026-12-04)

- **A peça não reage na ejaculação — em nenhum vídeo.** V3 (só a ponta
  visível, sem mudança detectável) e V7 (glande/haste constantes em 7+
  quadros em resolução plena) permitem observar diretamente e não há
  pulsação, latejo, contração ou deslocamento; V8 (peça nunca visível
  36–52 s) e V9 (pixel-art) impedem resolver. A "reação da peça" como
  comportamento observável **não existe nestas referências** — o que existe
  é o fluido e o movimento da mão (só V7, deslizamento lento ~1,8 s).
- **Nenhum espasmo, tremor ou contração corporal no clímax — em nenhum
  vídeo.** V1 (C1 congelado), V3 (só cabeça recua/desce), V4 (só face em
  rampa), V7 (cabeça em balanço suave), V8 (quadril mantém a oscilação lenta
  sem solavanco), V9 (cabeça estática no quadro de transição). A reação ao
  clímax é **facial** (olhos/boca) e, em V3, da cabeça — nunca do tronco.
- **A pausa pré-clímax é um estado medido, não uma hipótese de 1 fps.**
  Durações: V7 ~1,8 s, V9 ~4 s, V8 ~5 s, V3 P1 8 s; o fluido aparece **no
  quadro seguinte** ao fim da pausa nos três vídeos. **V1 é o
  contra-exemplo: não há pausa** — a pausa não é universal.
- **Três gramáticas de fluido, não intercambiáveis.** V3: 4 pulsos de jato
  em arco + acúmulo estático; V7: fios aéreos finos + resíduo estático;
  V8: filete único contínuo por gravidade (~1,3 s); V9: massa estática +
  gotejamento lento. V5: acúmulo/escorrimento em três níveis, nunca jato.
  V6: resíduo/escorrimento, nunca jato em voo capturado.
- **Frequências por regime (medidas, não uma única referência):** traseiro
  com quadril acoplado ~1,0–1,5 Hz (V1-R1 1,3; V2 1,0; V4 1,5; V5 1,0);
  oral com cabeça atuadora ~0,5–0,7 Hz (V3 0,5; V6-A 0,7); V6 rápido
  B ~3,0 Hz, C ~1,6 Hz, D ~2,78 Hz (G21, 2026-12-05); V6-E sem vaivém
  (lambidas em blocos). **V5 não acelera** —
  a progressão é de duty cycle facial e marcadores.
- **Acoplamentos fase↔face (novos):** olhos fechados na fase profunda /
  abertos na retirada (V3, V6-A, V6-D); língua continuamente para fora em
  V5-T1 (não pulsa a ~1,0 Hz — G16, 2026-12-05); olhos/boca em estágios com o ciclo (V1-R1). E o
  inverso: **face desacoplada do ciclo rápido** (V6-B: rampa ~5 s vs. ciclo
  ~0,5 s) e **mão desacoplada** (V6-C: mão levantada sustentada, sem
  frequência própria; V7: mão desliza a ~1,8 s, sem sincronia com o fluido).
- **Quadril acoplado só em V5 (total) e V6-C (parcial).** Em V6-B e V6-D o
  corpo é estático e só a peça se move; em V4 o quadril é quase estático
  (o ciclo é da peça). "Oscilação do quadril acoplada ao vaivém" não é
  regra geral — é propriedade de V5/C.

## Incertezas principais (resumo — só o que é novo aqui)

1. **Respiração** — nenhum ciclo independente mensurável nos três vídeos a
   1 fps. Impacto: médio (define se a respiração é canal próprio ou
   subproduto da oscilação). Como resolver: rastreamento a fps cheio
   (métodos por vídeo na seção (1) de cada um).
2. **Batida pré-clímax como estado próprio** — pode ser fase normal do ciclo
   amostrada por acaso. Impacto: médio (define a máquina de estados do
   clímax). Como resolver: medir a duração da separação boca↔peça (V7/V9)
   e da ocultação da peça (V8) quadro a quadro a fps cheio e comparar com
   as separações do loop.
3. **Velocidade das transições de expressão** — discretas a 1 fps, duração
   real desconhecida. Impacto: baixo-médio (define o tempo de blend do
   canal de expressão). Como resolver: detecção de mudança de estado
   facial a fps cheio.
4. **Mão de V8 (s 18)** — dela (reflexo) ou de outra pessoa. Impacto:
   baixo. Como resolver: inspeção do quadro ampliado + quadros vizinhos a
   24 fps (o gesto dura < 2 s; a 1 fps só há uma amostra).
5. **Áudio (todos)** — trilhas existem (AAC estéreo, 128 kb/s), nada foi
   ouvido. Impacto: médio (vocalizações podem ser o marcador de estado que
   falta — ex.: se há pico vocal na pausa pré-clímax). Como resolver:
   análise da trilha separada (detecção de onsets vocais alinhados à linha
   do tempo visual deste documento).
6. **Pós-clímax** — sem referência de recuperação em nenhum vídeo. Impacto:
   médio (decisão de produto). Como resolver: decisão registrada, não
   medição.

## Arquivos de referência

- Originais: `~/workspace/user/media_library/video/23/…mp4` (V7),
  `~/workspace/user/media_library/video/25/…mp4` (V8),
  `~/workspace/user/media_library/video/c8/…mp4` (V9) — durações e
  resoluções confirmadas por `ffprobe` (V7 66,9 s 720×720@30; V8 52,5 s
  732×720@24; V9 49,7 s 720×720@25; áudio AAC estéreo em todos).
- Pranchas de 12 quadros (análise existente):
  `phase-2-2/video-refs/v7-sheet.jpg … v9-sheet.jpg`.
- Quadros extras desta análise (descartáveis, fora do workspace):
  `/tmp/v789/v7_*.jpg` (67 quadros, 1 fps), `/tmp/v789/v8_*.jpg`
  (53 quadros, 1 fps), `/tmp/v789/v9_*.jpg` (50 quadros, 1 fps),
  `/tmp/v789/v7-a.jpg`, `v7-b.jpg`, `v8-a.jpg`, `v8-b.jpg`, `v9-a.jpg`,
  `v9-b.jpg` (pranchas 6×6 por trechos), `/tmp/v789/v9blk_*.jpg`
  (30 quadros a 10 fps, s 8–11 de V9, para medir o flash preto).
- Análise existente complementada: `phase-2-2/video-analysis.md`.

# Consolidado — estados, o que a ROSE tem, o que falta, critérios para R4/R5

Esta seção é a única parte de síntese do documento. As seções por vídeo acima
são os rascunhos das três frentes, reunidos sem reescrita. Nada aqui escolhe
implementação — só especifica comportamento observável e como verificá-lo.

## Inventário de estados observados nos 9 vídeos

| Estado / canal | Onde aparece | Forma observada |
|---|---|---|
| Loop de contato, regime pulsado com oclusão cíclica | V1-R (~1,5 Hz, estimativa visual) | Peça some/reaparece por oclusão sem afastamento; ritmo legível por contagem de picos |
| Loop de contato, regime contínuo com deformação por pressão | V2 (28,8 s, sem interrupção) | Nádegas achatam/retornam por ciclo; mãos sem soltar o encosto; sem progressão nem clímax |
| Loop de contato, regime mantido com profundidade variável | V3 oral, V7, V9 | Cabeça oscila (~0,5 Hz em V3-O3); profundidade varia; olhos inversamente correlacionados com a profundidade (V3) |
| Contato mediado pelas mãos | V3 (peça entre os seios, mãos pressionando), V6-E (duas mãos, duas peças) | Alterna com o oral por cortes duros (V3: 18,0 s e 61,1 s) |
| Pausa pré-clímax (estado próprio, medido) | V7 53,2–55,0 s (~1,8 s), V8 36–41,7 s (~5 s), V9 s 30–33 (~4 s), V3 P1 63–71 s (8 s); V1 é o contra-exemplo sem pausa | Contato interrompido por 1,8–8 s medidos; fluido no quadro seguinte ao fim da pausa em V7/V8/V9. Durações medidas a fps cheio em 2026-12-04; resta comparar com as separações normais do loop |
| Fluido como estado (aparecer → persistir → limpar → reaparecer) | V5 (aparece ~18,7 s, some ~68–87,6 s, volta ~87,6 s abrupta pela peça), V6-C e V6-D (dois eventos com limpeza no meio; D2 ~358,6–364,7 s) | Ciclo próprio, não evento único; limpeza entre ciclos sem parada do contato |
| Fluido como evento único + resíduo persistente | V4 (fluido já presente a 20,50 s → retirada 22,95–23,00 s → escorrimento), V7 (primeiro quadro 55,07 s, fios aéreos finos, resíduo até s 66,83), V8 (primeira gota 41,7–41,8 s, filete único ~1,3 s), V9 (34,08 s, massa estática, resíduo até s 46), V3 (4 pulsos 74,80–81,30 s + acúmulo persistente) | Resíduo persiste após o evento; em V3 há retomada imediata da oral sem limpeza (79–85 s), inclusive entre os pulsos tardios |
| Clímax elidido (só o estado posterior) | V1 (corte + preto; fluido já presente no primeiro quadro visível, 108,7 s; close estático ~17 s) | O momento não é mostrado; o estado posterior é |
| Expressão por estados discretos, em estágios cumulativos | V1 (F1→F2, rubor crescente), V3 (olhos, saliva ~37 s, suor ~50 s), V5 (rubor → língua → corações ~33 s → suor ~63 s → sopro ~70 s → grade rosa ~78 s), V7 (4 estados), V8 (7 estados no espelho), V9 (2 em perfil + 1 frontal) | Trocas abruptas entre quadros amostrados; nenhuma transição gradual visível a 1 fps |
| Mão livre com estado próprio | V4 (punho no lençol), V5 (régua, 3×), V6-A (segurar o tronco), V6-C (aceno/sorriso durante o fluido), V6-E (segurar a peça escura), V7 (pegada contínua s 13–66), V9 (mão do parceiro na cabeça s 0–37) | Nenhum gesto segue o ciclo do contato; cada um tem lógica própria (social, medição, apresentação, apoio) |
| Retirada como evento de estado | V4 (~23–24 s: peça + mãos do parceiro somem juntas) | Transição explícita, não instante do ciclo |
| Condução por pose (quem conduz o quê) | Assimétrica em V1; parceiro conduz em V2 e V4; personagem conduz em V3, V6-E e nos inserts de V5; inversão de condução em V6-A | Não há um único modelo de iniciativa |
| Gramática de câmera como marcador de estado | V1 (cortes traseira↔frontal, fades), V5 (wipes diagonais, inserts, grade de cor), V6 (tela dividida, cartelas, push-in), V8 (moldura de live), V9 (flash preto, dissolve perfil→frontal, corações) | Transições de estado marcadas sem que o corpo mude de pose — câmera ≠ pose |
| Respiração | Nenhum vídeo | Nenhum ciclo respiratório independente do movimento principal foi observável a 1 fps em nenhum dos 9 vídeos. Achado, não ausência de dado: se a ROSE quiser respiração visível, ela tem de ser um canal próprio |
| Pós-clímax com recuperação | Nenhum vídeo | Nenhum vídeo mostra retorno a neutro, afastamento ou relaxamento após o clímax. O que a ROSE fizer depois do clímax é decisão de produto sem referência nestes vídeos |
| Clímax feminino (espasmo/contração) | Nenhum vídeo resolvível a 1 fps | Todos os "clímax" documentados são ejaculação do POV. Verificar a 10–30 fps nos trechos de fluido, ou registrar como inexistente nestes vídeos |

## O que a ROSE já tem (estado em 5802b16a + R1, conforme roadmap §2 e §5.4)

- Peça com 3 estados, apresentação (`chest_close` como gesto sobreposto),
  autonomia oral, contato peça–corpo analítico por ponto/âncora.
- Reações faciais (`_reactions`, morphs, `buburosto_vitality.gd`) — **existem,
  mas leem o estado lógico errado** (`oral_inside`/`depth` falham quando a
  zona está errada, H-P4-4). A expressão só será confiável quando o estado
  lógico corresponder ao físico (P4).
- Recovery (estado 4), `postural_hold`, `postural_memory` — existem, mas o
  Recovery sequestra a saída do chão (H-P1-2) e a memória nunca é resetada
  em `select_position`.
- Vitalidade/respiração: `buburosto_vitality.gd` existe, mas o
  `vitality_test` é verde contra um stub, não contra a cena (conflito C17
  do roadmap) — o comportamento real de repouso/vitalidade não está provado.
- Contato: sem volumes de seio, nádega, boca ou vagina em nenhum sistema;
  sem fluido como estado; sem pausa pré-clímax; sem retirada como evento;
  sem mão livre com estado próprio; sem condução por pose.

## O que falta, por estado

- **Respiração:** canal próprio (torácico ou facial/gráfico), com ritmo e
  amplitude que mudem com a intensidade — ou decisão registrada de que a
  ROSE não o terá, já que nenhuma referência o isola.
- **Expressão:** canal por estados discretos em estágios cumulativos,
  desacoplado do rig corporal, lido do estado lógico correto (P4). Hoje
  existe como reação, não como máquina de estados.
- **Pausa pré-clímax:** estado próprio entre loop e fluido — **durações
  medidas a fps nativo em 2026-12-04** (V7 ~1,8 s; V9 ~4 s; V8 ~5 s; V3 P1
  8 s; V1 é o contra-exemplo sem pausa). Resta a comparação sistemática com
  as separações normais do loop.
- **Fluido:** máquina de estados aparecer → persistir → limpar →
  reaparecer, ligada ao loop e não só ao clímax; resíduo persistente.
- **Retirada:** transição de estado explícita (V4 como caso de teste).
- **Mão livre:** gesto com estado próprio por pose, independente do ciclo
  de contato (N5, em aberto).
- **Condução:** especificação por pose de quem conduz o quê.
- **Pós-clímax:** comportamento definido por decisão de produto (sem
  referência nos vídeos).
- **Câmera como marcador de estado:** estados de câmera acoplados à
  intensidade, com o corpo parado (R3/R6).

## Critérios verificáveis para R4 (peça e estados) e R5 (contato)

Decisões D2 e D3 já tomadas (2026-12-04) e refletidas aqui: a correção de
contato age **na peça** (o corpo mantém a autonomia; o puxar-o-corpo é
removido) e a arquitetura é **(c) sistema compartilhado com parâmetros por
personagem + (d) CCD/subpassos**. Os critérios abaixo especificam
comportamento observável, não implementação.

| # | Fase | Estado / comportamento | Critério observável | Como verificar |
|---|---|---|---|---|
| R4-S1 | R4 | Pausa pré-clímax | Separação boca↔peça sustentada (>1 s) antes do fluido, com contato secundário contínuo (mão na peça/cabeça, saliva) ou quadril mantido elevado; a pausa não é confundida com as separações do loop. **Durações medidas (2026-12-04):** V7 ~1,8 s; V9 ~4 s; V8 ~5 s; V3 P1 8 s; V1 é o contra-exemplo sem pausa | Sonda headless: duração da separação vs. separações do loop |
| R4-S2 | R4 | Fluido como estado | Transições explícitas aparecer → persistir → limpar → reaparecer; resíduo visível após o evento; limpeza entre ciclos sem parada do contato (V6-C). **Gramáticas medidas (2026-12-04):** V3 — 4 pulsos de jato + acúmulo estático; V7 — fios aéreos finos + resíduo; V8 — filete único contínuo ~1,3 s; V9 — massa estática + gotejamento; V5 — três níveis (ausente/fino/pesado), fase limpa ~68–87,6 s, retorno abrupto pela peça; V6-D — flash → fluido (6,1 s) → flash | Teste de estado (SceneTree): forçar cada transição e assertar o estado; captura no S25 quadro a quadro |
| R4-S3 | R4 | Expressão por estágios cumulativos | Estágios discretos (ex.: olhos → rubor → boca/língua → suor → sopro) que só avançam, sem retorno, durante a progressão; troca abrupta, não interpolação contínua acoplada à intensidade | Teste headless: fixar intensidade e assertar o estágio; captura no S25 comparada aos estágios de V5 |
| R4-S4 | R4 | Retirada como evento | Retirada completa é transição de estado (peça + mãos somem juntas, V4 22,95–23,00 s, ≤0,05 s; V6-D 360,8–364,0 s durante o escorrimento, com retorno imediato ao ciclo), com estado posterior próprio (escorrimento/resíduo), não um instante do ciclo | Teste de estado: retirada total a partir do loop assertando a transição e o estado seguinte |
| R4-S5 | R4 | Condução por pose | Cada pose declara quem conduz o quê (POV, personagem, mão); o modo de condução não muda sem transição de pose | Revisão por pose na suíte de estados; roteiro S25 por pose |
| R4-S6 | R4 | Mão livre com estado próprio | O gesto da mão livre (apoio, aceno, pegada, medição) tem estado independente do ciclo de contato e não o segue | Teste headless: fixar o ciclo e variar o gesto; assertar independência |
| R4-S7 | R4 | Olhos como canal de estado | Em oral, olhos fecham com a profundidade do contato e abrem quando a cabeça se afasta (V3); o canal é legível sem a pose mudar | Teste headless: profundidade × estado dos olhos; captura S25 |
| R5-C1 | R5 | Regimes de contato distintos | Pulsado com oclusão cíclica (V1-R), contínuo com deformação por pressão (V2), mantido com profundidade variável (V3/V7/V9) — "contato" não é um estado único; cada regime tem resposta própria da peça | Sonda de contato por regime: penetração máxima, deformação, oclusão; sem vibração nem teletransporte em nenhum regime |
| R5-C2 | R5 | Perda de contato por regime | Oclusão cíclica sem afastamento (V1-R); nunca (V2); afastamento real com reaproximação lenta de 1–2 s (V3); cada forma exige comportamento diferente da peça (manter, segurar, reaproximar) | Teste por regime: interromper o contato e assertar o comportamento da peça em cada caso |
| R5-C3 | R5 | Contato secundário contínuo | Durante a pausa, um segundo contato (mão na peça/cabeça, saliva) persiste e mantém a continuidade da cena (V7/V9); sem ele, outro marcador sustenta a pausa (quadril mantido, V8) | Teste de pausa: assertar a persistência do contato secundário durante a separação |
| R5-C4 | R5 | Respiração (decisão de canal) | Série de pitch/volume do tórax da BUBUROSTO na sonda a ≥10 fps, repouso vs. intensidade máxima; decidir se o canal é torácico ou facial/gráfico — ou registrar que a ROSE não terá respiração visível | Sonda headless; decisão registrada, não medição de vídeo (nenhum vídeo isola o ciclo) |
| R5-C5 | R5 | Fluido sem clipping | O fluido aparece/persiste/limpa sem atravessar o corpo; a peça não cruza o corpo em nenhum regime, incluindo arraste rápido (CCD/subpassos, D3) | Sonda de contato §8.5 do diagnóstico, por região e por regime, em arraste, pressão, mudança de direção e soltura |
| R4-S8 | R4 | Peça sem reação no clímax | Durante a ejaculação, a peça **não** pulsa, lateja, contrai ou muda de tamanho/posição de forma observável (V3: ponta visível sem mudança detectável; V7: glande/haste constantes em 7+ quadros; V8/V9: não observável por enquadramento/estilo). O clímax é fluido + face, não movimento da peça | Inspeção quadro a quadro em resolução plena; não afirmar pulsação |
| R4-S9 | R4 | Frequências por regime | Cada regime tem sua frequência medida: traseiro com quadril acoplado ~1,0–1,5 Hz (V1-R1 1,3; V2 1,0; V4 1,5; V5 1,0); oral com cabeça atuadora ~0,5–0,7 Hz (V3 0,5; V6-A 0,7); V6 rápido B ~3,0 Hz, C ~1,6 Hz, D ~2,78 Hz (G21 resolvida, 2026-12-05); V6-E sem vaivém (lambidas em blocos ~4 s / pausas ~1,4 s). Sem aceleração dentro do loop em nenhum vídeo medido | Contagem de picos/FFT por regime na sonda; captura S25 por pose |
| R5-C6 | R5 | Ciclo da peça com quadril quase parado (`prone`) | Em `prone` (V4), o ciclo é da peça: pelve com amplitude vertical próxima de zero (desvio-padrão ~0,8 px em 236 px), quadril fixado pela pegada do parceiro + joelhos + peito; oscilar o quadril como em `stand_lean`/`rear` quebra a pose | Série da pelve y na sonda em `prone`, repouso vs. ciclo; contato mãos↔pelve sem fixação no mundo |

O pós-clímax **não** tem critério de vídeo: nenhum vídeo mostra
recuperação. O comportamento pós-clímax da ROSE é decisão de produto a
registrar (N-pós-clímax), não requisito extraído das referências.

## Correções consolidadas à análise existente (`video-analysis.md`)

1. **V2, pose:** não "inclinada sobre o encosto, pernas estendidas para
   trás" — ajoelhada/sentada de frente para o encosto, joelhos bem
   flexionados sobre o assento, tronco debruçado, antebraços no topo do
   encosto; as "pernas estendidas" são as do parceiro em POV.
2. **V1, mãos de A:** entrelaçadas entre os joelhos, não uma em cada coxa.
3. **V1, clímax:** elidido — nenhum jato mostrado; o fluido já está no
   rosto/peito no primeiro quadro visível após o preto (108,7 s).
4. **V3, modos de contato:** dois modos que se alternam — oral e peça
   entre os seios com as mãos pressionando (18–20 s, ~33–36 s, 61–63 s) —
   não só oral.
5. **V5, régua:** o insert ocorre três vezes (0–3, 29–31, 64–67 s), não
   uma só no meio.
6. **V6, segmentação:** B reclassificado — não são planos traseiros do
   quadril; é a professora reclinada de pernas elevadas, vista
   frontal/lateral, com legendas em inglês, terminando em tela dividida
   (~224–231 s). Limites corrigidos: A ~0–155 s, B ~158–231 s,
   C ~232–336 s, D ~337–392 s, E ~396–447 s; intro narrativa de A
   ("After Class with Miss Bigbun", surpresa ~0–19 s) não registrada
   antes; cartela "the next day.." (~393–395 s), cartela Patreon
   (~448–455 s) e logotipo CapCut (~456–457 s).
7. **V7, cenário:** há cenário legível em s 0 — teclado e mouse sobre uma
   mesa; a cena se passa embaixo de uma mesa.
8. **V8, mão de s 18:** não toca o quadril — é uma mão levantada junto ao
   rosto só no espelho, por ~1 s; a atribuição (mão dela, em reflexo)
   segue como interpretação provável.
9. **V9, flash preto:** medido (~0,4 s totalmente preto, s 9,4–9,7, fades
   de ~0,1 s), associado à troca de estado do dedo levantado.
10. **V9, fim:** reinício do loop em s 49 (perfil igual à abertura), após
    fade em s 47–48.
11. **V3, clímax (2026-12-04, 30 fps):** 4 pulsos (74,80–75,75; 76,67–77,08;
    79,03–79,97; 80,80–81,30 s), ~2,8 s de jato em 6,5 s; oral retomada
    entre P3 e P4; acúmulo sem escorrimento; pontas dos dedos pressionando
    os seios visíveis também em O3 e K; saliva filamentosa fina em O3.
12. **V1, R1 ≠ R2 (2026-12-04, 60 fps):** R2 é inserção profunda mantida,
    quase estática; R1 ~1,3 Hz (FFT); sem pausa pré-clímax; C1 com peça
    pixelizada, olho semicerrado, filete do queixo que cresce; C1 termina
    em 125,4 s.
13. **V2, frequência (2026-12-04): ~1,0 Hz** (FFT 1,043 Hz); quadril movido
    pelo impulso do parceiro.
14. **V4 (2026-12-04, 20 fps):** fluido já presente a 20,50 s; flash
    ~20,0–20,4 s; retirada 22,95–23,00 s; mãos saem junto com a peça;
    filete toca o lençol 23,75–24,00 s; "fluido na ponta" não confirmável;
    frequência ~1,5 Hz; quadril quase estático (o ciclo é da peça).
15. **V5 (2026-12-04, 30 fps):** fase limpa ~68–87,6 s; retorno abrupto
    pela peça ~87,6 s; nunca há jato; ritmo ~1,0 Hz constante; língua
    pulsa a ~1,0 Hz em fase; progressão de duty cycle, não de velocidade.
16. **V6 (2026-12-04, 50 fps):** D começa ~358,6 s (não ~364 s), 6,1 s,
    peça fora de quadro 360,8–364,0 s, flashes ~357,6 s e ~364,4 s; C1
    limpa ~288–290 s; A com contato oral raso (ponta nos lábios); C com
    mão levantada sustentada; E com dedos de unhas vermelhas na cabeça.
17. **V7 (2026-12-04, 30 fps):** batida ~1,8 s (53,2–55,0 s), um olho aberto;
    mão fora de quadro na batida; fluido em 55,07 s; fios aéreos finos, sem
    pulsos contáveis; nenhuma reação da peça; mão desliza ~1,8 s.
18. **V8 (2026-12-04, 24 fps; correções 2026-12-05):** primeira gota 41,7–41,8 s; filete único
    ~1,3 s; peça nunca visível 36–52 s; estado (f) **não existe** — (e)→(g)
    direto entre 43,125 s e 43,167 s; (g) inicia **43,17 s**; pausa sem
    oscilação periódica (patamar + recuo).
19. **V9 (2026-12-04, 25 fps):** saliva como fio pendendo do queixo (não
    fio boca↔peça); fluido em 34,08 s, massa estática única; gotejamento
    40→90 px; nenhuma mudança facial no início do fluido; peça não
    observável (pixel-art).
20. **Reação da peça (2026-12-04):** em nenhum dos 9 vídeos a peça pulsa,
    lateja, contrai ou muda de tamanho/posição durante a ejaculação de
    forma observável. Não afirmar pulsação da peça.

## O que continua sem confirmação possível pelos vídeos (consolidado)

| # | Questão | Por que não resolve | Como resolver |
|---|---|---|---|
| 1 | Qualquer conteúdo de áudio (vocalizações, falas, música, sincronia som↔movimento) | Trilhas AAC existem em 8 dos 9 vídeos e não foram ouvidas | Análise da trilha separada: onsets vocais alinhados às linhas do tempo visuais deste documento (maior lacuna restante) |
| 2 | Frequências e amplitudes de respiração e de ciclo de contato | Amostragem de 1–5 fps alisa os ciclos; respiração sobreposta ao contato | Tracking por quadro em fps nativo + FFT (V5 tem 2200×2200 @ 30 fps, resolução suficiente) |
| 3 | Clímax feminino (espasmo/contração) | **Parcialmente resolvido (2026-12-04):** a fps nativo, nenhum espasmo, contração ou tremor é visível nos trechos de fluido de V3, V4, V5, V6-C/D/E, V7, V8 e V9 — só a face reage | Registrar como inexistente nestes vídeos, salvo micro-movimento <1–2 px |
| 4 | Apoios fora de quadro | Braços de V5, pernas de V4, mãos de V6-D, postura inferior de V3/V9 | Decisão de produto/convenção, não medição |
| 5 | Contato boca↔peça em V6-A ("na boca" vs. "junto à boca") | **Resolvido (2026-12-04):** contato raso, ponta nos lábios, a 5 fps | — |
| 6 | Mãos do POV na cabeça em V6-E | **Resolvido quanto à natureza (2026-12-04):** dedos com unhas vermelhas segurando a cabeça/cabelo; autoria POV segue hipótese | — |
| 7 | Autoria do contato traseiro em V1-R; função do pano branco de B; marca no abdômen de A (~93 s) | B não é visível nos quadros traseiros; resolução insuficiente | Decisão de produto; quadro individual em resolução original a ~95 s (marca) |
| 8 | Duração/número de pulsos dos jatos (V3 75–79 s; V6-A/C/D) | **Resolvido para V3 (2026-12-04): 4 pulsos** (74,80–81,30 s), ~2,8 s de jato em 6,5 s. V6: nenhum jato em voo capturado; onsets em A5/E2 seguem abertos | V6-A: 145–150 s; V6-E: 440–443 s, a 10 fps |
| 9 | Pós-clímax | Nenhum vídeo mostra recuperação | Decisão de produto registrada, não medição |

## Fontes e reprodutibilidade

- Vídeos originais em `~/workspace/user/media_library/video/` (hashes e
  durações conferidos em `video-analysis.md`).
- Pranchas de 12 quadros: `phase-2-2/video-refs/v1-sheet.jpg …
  v9-sheet.jpg`.
- Quadros de trabalho desta análise (descartáveis, fora do workspace):
  `/tmp/vstate/` (V1–V3: 1 fps por vídeo + faixas de 5/10 fps + quadros
  individuais em `key/`); `/tmp/vstate/` (V4–V6: 1 fps por vídeo);
  `/tmp/v789/` (V7–V9: 67 + 53 + 50 quadros a 1 fps + pranchas 6×6 +
  quadros a 10 fps de V9 s 8–11). Varredura em fps nativo (2026-12-04):
  `/tmp/v3climax/`, `/tmp/v3p30/`, `/tmp/v3post/`, `/tmp/v1post/`,
  `/tmp/v4out/`, `/tmp/v7climax/`, `/tmp/v8climax/`, `/tmp/v9climax/`,
  `/tmp/p2v1/`–`/tmp/p2v4/`, `/tmp/sheets/`.
- Análise existente complementada: `phase-2-2/video-analysis.md`.
- Roadmap: `docs/roadmap/ROSE_1_4_10_VIDEO_REFERENCE_ROADMAP.md` (§6
  referencia este documento).
