# Análise de estados — V7, V8 e V9 (respiração, toque, reações, clímax, interação)

**Data:** 2026-12-04 · **Baseline:** `5802b16a` · **Natureza:** análise APENAS
(documentação). Nada implementado, nenhuma branch criada, nenhum commit feito,
nenhum arquivo do repositório tocado.

**Complementa:** `phase-2-2/video-analysis.md` (postura, transição, contato,
arquitetura). Este documento cobre o que aquela análise **não** documentou
sistematicamente: mudanças de estado ao longo da cena — respiração, toque,
reações, progressão/clímax e interação entre as personagens — mais detalhes
artísticos e de encenação. Onde este documento corrige a análise existente,
isso está marcado como **[CORREÇÃO]**.

## Método e limites (ler antes de usar os tempos)

- **Fonte primária:** 170 quadros extraídos com `ffmpeg` a **1 quadro por
  segundo** (`/tmp/v789/v7_*.jpg`, `v8_*.jpg`, `v9_*.jpg` — descartáveis, fora
  do workspace), lidos em pranchas de 6×6 por trechos (s 0–35 e s 36–fim) e em
  quadros individuais nos momentos-chave. Numeração: quadro `vN_MMM.jpg` =
  segundo `MMM−1` (ex.: `v7_025.jpg` = s 24).
- **Quadros individuais lidos:** V7 — s 0, s 12, s 13, s 24, s 54, s 55;
  V8 — s 9, s 15, s 17, s 18, s 19, s 20, s 41, s 42; V9 — s 8 (prancha),
  s 10, s 11, s 12, s 35, s 38. Tempos têm incerteza de **±1 s** (amostragem
  de 1 fps), exceto onde indicado.
- **Áudio:** `ffprobe` confirma trilha de áudio em **todos os três vídeos**
  (AAC LC estéreo, 128 kb/s; V7 44,1 kHz, V8 e V9 48 kHz). **Não foi ouvido
  nada**: vocalizações, gemidos e qualquer som são registrados como
  **"não avaliável por quadros"** em todo o documento. Nada sobre áudio é
  afirmado aqui.
- **Convenção de linguagem** (a mesma da análise existente): **(a) fatos
  observáveis** = o que os quadros mostram; **(b) interpretações prováveis**
  = leitura plausível do que os quadros sugerem; **(c) hipóteses técnicas** =
  propostas de implementação a validar; **(d) confirmações necessárias** = o
  que falta decidir ou medir. Nada abaixo foi medido por fotogrametria; não
  há ângulos, alturas, frequências ou amplitudes numéricas — onde um número
  aparece, é contagem de quadros ou luminância média, com o método descrito.
- **Tom:** técnico e clínico, como na análise existente. O detalhamento
  erótico fica no mínimo necessário para especificar estados e contato.
- **Poses ROSE citadas:** `low_front` (V7, V9) e `rear` (V8), conforme
  `video-analysis.md`. "Oral" é zona de interação, não pose.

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
    s 37–41. Único trecho prolongado de olhos fechados antes do clímax.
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
   clímax — exige rastreamento da cabeça a 30 fps.
2. Fase entre expressão (a)/(b) e posição da cabeça — idem.
3. Qualquer afirmação sobre som/vocalização — exige análise da trilha de
   áudio (não feita; a trilha existe).
4. Posição e papel da segunda mão — nunca visível.
5. Se o rubor é animado por intensidade ou é um estado fixo com variação de
   enquadramento — exige medição de cor por região ao longo do tempo.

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
| s 30–33 | Peça visível; no espelho, olhos fechados, boca pequena. |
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
  - (a) **Boca bem aberta, olhos semicerrados:** s 9–14, s 24–27 — coincide
    com os trechos de peça visível.
  - (b) **Olhos fechados, boca fechada (leve sorriso):** s 15–17 — coincide
    com peça oculta / quadril afastado.
  - (c) **Boca em "o", olhos fechados:** s 19–20 (inclui o blur de impulso).
  - (d) **Olhos fechados, boca pequena:** s 30–33.
  - (e) **Olhos abertos, boca fechada, leve sorriso:** s 41 (início do
    fluido).
  - (f) **Boca em "o" pequeno, olhos abertos para a câmera:** s 42 (jato).
  - (g) **Boca bem aberta, olhos bem abertos:** s 43–50, sustentado por
    ~8 s — o estado pós-clímax mais longo dos três vídeos.
- **Correlação expressão↔fase do quadril (interpretação provável, com
  ressalva):** (a) acompanha peça visível/quadril próximo; (b) acompanha
  peça oculta/quadril afastado. A 1 fps isso é uma correlação entre
  amostras, não uma prova de travamento de fase — exige verificação a
  24 fps (estado da boca no espelho × largura do quadril por quadro).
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
2. Se a mão de s 18 é a dela (reflexo) ou de outra pessoa — o quadro não
   resolve; a posição favorece reflexo próprio, sem prova.
3. Fase exata entre expressão no espelho e posição do quadril — exige
   medição a 24 fps.
4. Período e amplitude da oscilação do quadril; velocidade de pico no blur
   de s 20 — exige série a 24 fps (o blur indica pico, não o quantifica).
5. Qualquer afirmação sobre som/vocalização — exige análise da trilha.
6. Apoios (joelhos/mãos na cama) — continuam não visíveis, como registrado
   na análise existente.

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
