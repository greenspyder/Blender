# Análise de estados — V1, V2 e V3 (respiração, toque, reações, progressão/clímax, interação)

**Data:** 2026-12-04 · **Natureza:** análise APENAS (documentação). Nada implementado,
nenhuma branch, commit, build ou ZIP. Rascunho de trabalho para o documento final
consolidado (coordenador).
**Complementa:** `video-analysis.md` (postura, transição, contato, arquitetura).
Este documento cobre o que aquela análise **não documentou sistematicamente**:
mudanças de estado ao longo do tempo, respiração, evolução do toque, reações
faciais/corporais, progressão e clímax, interação entre personagens, e aspectos
artísticos/detalhistas (marcadores gráficos de estado).

## Método e limites

- **Fonte primária:** quadros extraídos com `ffmpeg` em `/tmp/vstate/` (descartável):
  1 quadro/s de cada vídeo na íntegra (V1: 137 quadros; V2: 29; V3: 94), lidos em
  pranchas rotuladas por segundo; faixas a 5 fps em trechos de ritmo (V1 traseira
  10–20 s; V2 0–10 s; V3 oral 40–50 s; V1 corte 107,5–110,5 s a 10 fps); quadros
  individuais em resolução original nos momentos de transição (V1 8,5 / 30,5 /
  58,5 / 107,5 / 109 / 125 s; V2 2 / 8 / 15 / 22 s; V3 4,5 / 18,5 / 61,5 / 74,5 /
  75,5 / 79 / 86 s).
- **Detecção de cortes:** `ffmpeg select='gt(scene,…)'` — V1 limiar 0,4; V2/V3 limiar
  0,35. Fades graduais não disparam o detector e foram identificados visualmente.
- **Áudio:** os três vídeos **têm** trilha de áudio AAC estéreo 128 kb/s de duração
  integral (V1 48 kHz; V2 44,1 kHz; V3 48 kHz), verificada por `ffprobe`.
  **Nenhum conteúdo de áudio foi ouvido.** Vocalizações, falas, música e gemidos
  são **não avaliáveis por quadros** em todo o documento; onde o quadro sugere
  som (boca aberta, texto de crédito de música), isso está marcado como tal.
  Único dado sonoro indireto: a tela final de V3 credita "Music: Elevator
  Decorator by s c p", logo V3 contém ao menos uma faixa musical.
- **Tempos:** aproximados, com incerteza de ±1 s na amostragem de 1 fps (±0,5 s
  onde há corte detectado ou faixa de alta densidade). Tempos de corte do detector
  são exatos a ±0,1 s.
- **Convenção (igual à análise existente):** **[FATO]** = o que os quadros mostram;
  **[INTERPRETAÇÃO]** = leitura plausível do que sugerem; **[HIPÓTESE]** = proposta
  técnica a validar no projeto; **[A CONFIRMAR]** = informação que os vídeos não
  resolvem, com o método proposto para medi-la.
- **O que NÃO foi medido:** nenhuma frequência, amplitude ou ângulo abaixo foi
  medido por fotogrametria ou tracking. As estimativas de ritmo ("~1,5 Hz") são
  contagens visuais de picos em faixas de 5 fps, com incerteza explícita; não
  tratar como especificação fechada.
- **Nomes:** V1 — personagem **A** (capuz com orelhas de gato, cabelo longo
  castanho-avermelhado) e personagem **B** (menor, cabelo curto escuro, camisa
  branca). V2/V3 — personagem única + POV (parceiro/peça fora de quadro ou
  parcial).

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
| C1 | 109–~125,5 s | **Close pós-clímax.** Rosto e tronco de A com fluido branco já presente no primeiro quadro visível; peça atravessada sobre o rosto (oral); mão de A em "V" junto ao rosto; língua para fora; olhos fechados. Perna/pé de B à direita do quadro. |
| Créditos | ~125,5–134,5 s | Tela de agradecimento sobre imagem desfocada; 135–136,9 s preto. |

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
- **[A CONFIRMAR]** A marca circular pálida no abdômen de A visível a partir de
  ~93 s em E1 (anel claro sobre o baixo-abdômen, junto à mão de B): fluido?
  Detalhe de desenho (umbigo)? Artefato de compressão? Não resolvido nos
  quadros de 1 fps; verificar em quadro individual em resolução original em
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
| O3 | 36–61,1 s | Oral retomada; olhos fechando progressivamente; filetes de saliva da boca para o peito a partir de ~37 s; olhos quase sempre fechados a 48–60 s. **Corte a 61,1 s.** |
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
  - O3 (36–61 s): fechamento progressivo — semicerrados a 36–40 s, quase
    sempre fechados a 48–60 s; reaberturas breves (ex.: ~51 s, ~57 s).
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
  implementáveis: (i) **jato** — projéteis/arcos com origem na peça e alcance
  até rosto/cabelo, duração ~3–4 s; (ii) **acúmulo** — fluido como estado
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
| 1 | Frequências e amplitudes de respiração e de ciclo de contato (todos) | Amostragem de 1–5 fps alisa os ciclos; respiração sobreposta ao contato | Tracking por quadro em fps nativo (marcadores: esterno, cabeça, pelve, largura das nádegas) + FFT; ver propostas por vídeo |
| 2 | Qualquer conteúdo de áudio (vocalizações, falas em V3 ~30 s, música) | Áudio existe (AAC 128 kb/s) e não foi ouvido | Ouvir a trilha / transcrever; anotar eventos sonoros por segundo |
| 3 | Função do pano branco de B (V1) | Nenhum quadro mostra o pano tocando algo além da boca de B | Não resolvível por vídeo; decidir por convenção ou descartar como detalhe de cena |
| 4 | Causa da marca circular pálida no abdômen de A (V1, ~93 s) | Resolução/compressão insuficientes a 1 fps | Quadro individual em resolução original a ~95 s |
| 5 | Picos de diferença entre quadros em V1 (40,6 s e 94,0 s) | Sem mudança de enquadramento visível na amostragem | Verificar faixa de 60 fps ao redor dos instantes (flash? micro-movimento?) |
| 6 | Duração exata e número de pulsos dos jatos (V3, 75–79 s) | Amostragem de 1 fps | Extrair 75–79 s a 30 fps e contar arcos por quadro |
| 7 | Frequência do ciclo de deformação (V2) | Deformação sutil, amostragem insuficiente | Frame-differencing na região do quadril a 30 fps |
| 8 | Autoria do contato traseiro em V1-R (B opera a peça?) | B não é visível nos quadros traseiros | Não resolvível por vídeo; decisão de produto (na ROSE, a peça é o agente) |
| 9 | Pés/pernas abaixo do joelho (V2) e postura inferior (V3) | Fora de quadro em todos os quadros | Não resolvível por vídeo; decidir por convenção de produto |
| 10 | Se V1-F2/F3 e V1-E1 têm aceleração de ritmo face a F1/R1 | Ritmo legível só por contagem de picos, feita só em R1 (10–20 s) | Contar picos de visibilidade da peça em R2 e em E1 (movimento da cabeça de B) nas mesmas janelas |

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
