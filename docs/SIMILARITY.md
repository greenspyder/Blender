# Semelhança com as referências — proporções, reação, fluido, roupa, transições e toque

**Status:** especificação de implementação (só documento — nenhuma mudança de
código, nenhum commit, nenhum push)
**Branch:** `rose/buburosto-phase-2-2-refinement` · **HEAD verificado:** `3de8d84`
**Checkout:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`
**Base:** `~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md`
(7.295 linhas, 28 referências — a fonte de todos os números deste documento),
`~/workspace/rose-1.4.10/phase-2-2/CONTROL_INTERFACE_DESIGN.md` (contexto de
diálogo, afeição, tesão, oferta de pose e câmera) e código verificado em
`DynamicInteraction/game/gameplay/` (Godot 4.7.2) no HEAD acima.

**A personagem-referência do produto inteiro é a personagem da referência
principal** (a referência de proporções, spec §2.5.10). Todas as razões
intrínsecas da §1 são medidas nela; as outras referências confirmam ou
estendem os achados, nunca os substituem como alvo de proporção.

**Nota sobre as fontes [A VERIFICAR — ver Apêndice A, item A1]:** a cópia do
spec dentro deste checkout (`docs/phase-2-2/VIDEO_REPRODUCTION_SPEC.md`) tem
3.311 linhas — é um instantâneo antigo, sem as adições posteriores (as
referências mais recentes e os achados negativos medidos). Todas as citações
de seção neste documento referem-se à cópia de trabalho de 7.295 linhas em
`~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md`. Nenhum número
deste documento foi tirado da cópia antiga.

## Convenções deste documento

- **[FATO]** — verificado no código, com arquivo:linha, no HEAD acima, ou
  medido nas referências, com a seção do spec.
- **[FIXO]** — comportamento que a implementação tem de reproduzir exatamente
  como descrito. Não é decisão de gosto.
- **[AUTORIA]** — texto final, número final de apresentação ou desenho final
  que o dono decide. O documento dá o significado e um exemplo; o valor final
  é um passo de autoria separado.
- **[A VERIFICAR]** — divergência entre fontes, número a confirmar ou decisão
  em aberto que o implementador tem de resolver antes de mexer no ponto (ver
  Apêndice A). Marcado, nunca inventado.

## Linguagem

Este documento usa linguagem neutra e técnica: "a peça", "a personagem",
"o ponto de interação", "as mãos dela", "as mãos do parceiro", "o corpo",
"o quadril", "o peito". Nomes de funções, variáveis, poses e arquivos são
citados em inglês, verbatim, entre crases — são identificadores de código,
não descrição. As referências de comportamento são citadas de forma genérica
como "as referências", com a seção do spec como fonte de cada número — nunca
pelo nome do vídeo ou do criador.

## Índice — os 8 tópicos + sequenciamento

| # | Tópico | Seção |
|---|---|---|
| 1 | Proporções — alvos intrínsecos e como medi-los na malha | §1 |
| 2 | Reação — a escada guiada pela magnitude do estímulo | §2 |
| 3 | Gramática do fluido — por zona de contato | §3 |
| 4 | Roupa — comportamento e física de roupas | §4 |
| 5 | Transições — fade, transição simples e transição contínua | §5 |
| 6 | Toque e tecido mole — o corpo sob contato | §6 |
| 7 | O que as referências NÃO mostram | §7 |
| 8 | Atrito no contato — diretriz do dono, 2026-12-08 | §8 |
| — | Sequenciamento e o que este documento não decide | §9 |

Leitura prévia: este documento não repete o que `docs/AFFORDANCES.md` já
cobre (as formas de interação, os ícones, a linha de limite, a remoção dos
botões E/D). A §6 cobre o **comportamento do corpo sob contato**; as
affordances cobrem **como o jogador inicia e configura o contato**. Quando
as duas se tocam, a referência cruzada é explícita.

---

## 1. Proporções — alvos intrínsecos da personagem-referência

[FATO] Os alvos abaixo são proporções **intrínsecas do corpo** (spec
§2.5.10): têm de fazer sentido em todas as poses, não só na pose traseira
da referência principal. Uma razão só é alvo se os dois termos forem medidos
na mesma profundidade e sem encurtamento pela pose — larguras esquerda–
direita no plano frontal são invariantes ao pitch da pelve/tronco; alturas
e profundidades na vista traseira misturam altura e profundidade pelo pitch
(~45°) e pelo squash/stretch do ciclo. Razões que dependem da pose são
registradas como **dependentes de pose e não são alvo** (§1.4).

[FATO] Método de medição nas referências (spec §2.5.10): quadros a 30 fps,
resolução nativa 2200×2200, coordenadas normalizadas (0–1000) com grounding
visual; razões formadas dentro de um mesmo quadro. Largura do quadril estável
entre janelas: 642 / 661 / 646 (média ~650, ±1,5%).

### 1.1 Tabela A — razões intrínsecas (alvos do reshape)

| # | Razão | Alvo medido | Baseline BUBUROSTO | Delta |
|---|---|---|---|---|
| P-1 | Cada nádega / largura do quadril | **0,50 / 0,50** (esq./dir., média das janelas; simétrica dentro do ruído) | 0,39 (AABB da pele, sonda R5, n=72) / 0,415 (elipsóide do código) | **+20–28%** (alargar cada nádega em relação ao quadril) |
| P-2 | Separação entre centros das nádegas / largura do quadril | **0,50** | 0,585 (código) / 0,66 (AABB) | **−15–24%** (centros mais próximos; mesma mudança que P-1, outra expressão) |
| P-3 | Largura de cada seio / separação entre centros dos seios | **1,00** | 0,88 (AABB da pele, sonda R5) | **+14%** (seios relativamente mais largos/próximos; encontram-se na linha média, sem vão) |
| P-4 (proporção) | Altura / largura de cada seio | **1,24–1,54** (central ~1,4) | 0,82 (AABB da pele, média esq./dir.) | **+50–90%** (central ~+70%: seios mais altos em relação à largura) |
| P-5 | Largura do rosto / largura dos ombros | **0,48** | — sem baseline autorada | — medir na malha antes do reshape |
| P-6 | Largura do cabelo / largura dos ombros | **1,39–1,50** (média ~1,45) | — sem baseline autorada | — medir na malha antes do reshape |
| P-7 | Largura do cabelo / largura do rosto | **2,9–3,1** (média ~3,0) | — sem baseline autorada | — medir na malha antes do reshape |
| P-8 | Envergadura dos seios (total) / largura dos ombros | **0,65** | — sem baseline autorada | — medir na malha antes do reshape |
| P-9 | Cada seio / largura dos ombros | **0,32** | — sem baseline autorada | — medir na malha antes do reshape |
| P-10 | Envergadura dos óculos / largura do rosto | **1,14** (medida única) | — acessório, não geometria | — alvo visual (óculos mais largos que o rosto) |

[FATO] Notas da Tabela A (spec §2.5.10):

- **P-1/P-2** — nas referências, as nádegas encontram-se na linha média (a
  fenda é uma linha, sem vão). A baseline da BUBUROSTO vem da amostra fina
  da sonda R5 (n=72) e do elipsóide do código — ambas subestimam a largura
  real da pele (o resto da nádega tem peso dominante nas coxas), então o
  delta verdadeiro fica no extremo inferior da faixa ou menor. [A VERIFICAR]
  Firmar com medição da malha inteira antes do reshape (Apêndice A, A2).
- **P-3** — a separação de centros do elipsóide do código (±38,9 mm →
  77,8 mm; largura/separação 1,39) diverge da AABB da sonda (124 mm; 0,88);
  a referência para a forma visível é a AABB da sonda e o elipsóide é o
  volume de contato — o delta usa a sonda. [A VERIFICAR] Confirmar qual
  geometria o reshape visa (Apêndice A, A3).
- **P-4 (proporção)** — a divergência entre as duas medições frontais (1,24 vs ~1,5) é
  variação de desenho + enquadramento; a faixa é o valor honesto.
- **Nota — colisão de identificador na spec:** a spec usa o mesmo `P-4`
  para a gramática do jato oral (spec §1.4.1) e para esta razão
  (spec §2.5.10). Neste documento os dois usos são desambiguados como
  P-4 (proporção) e P-4 (gramática).
- **P-5–P-9** — não há números autorados para rosto/ombros/cabelo em
  `contact_query.gd` (os volumes do envelope são calculados em runtime em
  `body_envelope.gd`); a malha tem de ser medida antes do reshape para
  calcular o delta. [A VERIFICAR] (Apêndice A, A4).
- **Confirmação independente — P-1** (spec §2.15.1): numa referência traseira
  de outro criador, cada nádega é 0,46–0,51 da largura das nádegas (quadro
  mais frontal: 0,51/0,49; média ~0,48) — confirma P-1 (0,50) fora da
  referência principal. Ressalva: câmera baixa e próxima amplia as nádegas;
  a medida é a largura aparente na banda y 0,45–0,85.

[FIXO] **O delta das nádegas é sobretudo largura, não altura/profundidade.**
Checagem de consistência (spec §2.5.10): assumindo pitch ~45°, a altura
aparente da massa ≈ 0,707×(altura + profundidade) por nádega; na escala da
largura, (altura+profundidade)/largura ≈ 1,59 na referência vs 1,63–1,67 na
BUBUROSTO (AABB/elipsóide) — compatível dentro do ruído. Premissas: pitch
45° [ESTIMATIVA], altura do bbox como mistura altura+profundidade, fase
média. Não é alvo; é checagem de consistência.

### 1.2 Como medir cada razão na malha

[FIXO] Princípios de medição (derivados da regra de classificação do spec
§2.5.10 — só razões intrínsecas são alvo):

1. **Medir larguras no plano frontal, com os dois termos na mesma
   profundidade.** Larguras esquerda–direita são invariantes ao pitch da
   pelve/tronco; alturas e profundidades na vista traseira não são.
2. **Formar a razão dentro de uma mesma medição** (mesma pose, mesma
   escala), como o spec forma razões dentro de um mesmo quadro.
3. **Usar AABB da pele por região** (o mesmo método da baseline da sonda
   R5), não o volume de contato do código (elipsóide) — o alvo é a forma
   visível.
4. **Medir na malha inteira, não numa amostra fina** — a baseline R5 (n=72)
   subestima a largura real (Apêndice A, A2).

[FIXO] Procedimento por razão (pose neutra em pé, braços ao lado do corpo,
sem roupa que comprima a forma — a roupa justa segue o corpo, §4.3, mas a
medida é da pele):

| Razão | Onde medir | Referência |
|---|---|---|
| P-1 (nádega/quadril) | Largura de cada nádega: da linha média (fenda) à borda lateral externa da nádega, na altura do ponto mais largo; largura do quadril: borda a borda no mesmo plano horizontal | AABB da pele da região do quadril; a fenda é uma linha, sem vão |
| P-2 (centros/quadril) | Distância entre os centros (centroides da AABB) de cada nádega, no mesmo plano | Mesma medição que P-1; é a mesma mudança, outra expressão |
| P-3 (seio/separação) | Largura de cada seio na sua maior largura horizontal; separação entre os centros dos seios | AABB da pele do peito; os seios encontram-se na linha média, sem vão |
| P-4 (proporção) | Altura de cada seio (base à ponta, no plano frontal) / largura do mesmo seio | Mesma medição que P-3; a faixa 1,24–1,54 é o alvo, não um ponto |
| P-5 (rosto/ombros) | Largura do rosto (borda a borda, na altura das maçãs do rosto) / largura dos ombros (borda a borda, na linha dos ombros) | Medir na malha antes do reshape — sem baseline autorada |
| P-6 (cabelo/ombros) | Largura do cabelo (extensão máxima lateral, incluindo o volume) / largura dos ombros | Idem; o cabelo é volumoso, até os ombros/parte superior das costas |
| P-7 (cabelo/rosto) | Largura do cabelo / largura do rosto, na mesma medição | Idem |
| P-8 (envergadura dos seios/ombros) | Largura total do peito (borda externa de um seio à borda externa do outro) / largura dos ombros | Idem |
| P-9 (seio/ombros) | Largura de cada seio / largura dos ombros | Idem |
| P-10 (óculos/rosto) | Envergadura dos óculos (borda a borda da armação) / largura do rosto | Acessório, não geometria; alvo visual |

[A VERIFICAR] A pose exata de medição na malha (em pé neutra, ou a pose de
referência do rig) não é definida pelo spec — o spec só exige que os alvos
sejam intrínsecos e que o reshape seja validado na suíte postural inteira
(todas as poses), não só na pose traseira (Apêndice A, A10).

### 1.3 Traços visuais (direção, não geometria)

[FATO] (spec §2.5.10) Cabelo volumoso, ~3× a largura do rosto (P-7),
~1,4–1,5× os ombros (P-6), até os ombros/parte superior das costas, com
ondas/cachos nas pontas e uma mecha longa caindo ao lado do rosto até o
ombro. Óculos redondos, grandes, mais largos que o rosto (P-10, 1,14×),
armação fina escura, assentados baixos no nariz. Brincos de cereja (duas cerejas vermelhas + uma folha verde por orelha, pendem até ~a altura da mandíbula). Unhas com esmalte vermelho. Camisa justa (segue a
cintura, com dobras), manga longa. Estes traços são direção de arte — os
números da Tabela A é que são alvo.

### 1.4 Medidas dependentes de pose — registradas, NÃO são alvo

| # | Razão (aparente) | Valor medido | Por que depende da pose |
|---|---|---|---|
| Q-1 | Cintura / quadril (vista traseira) | 0,51–0,63; cintura = ponto mais estreito da camisa (justa, proxy da cintura) | A cintura está mais longe da câmera que o quadril (a perspectiva a encolhe); a camisa tem dobras e o ponto mais estreito muda com a fase |
| Q-2 | Aspecto da massa do quadril (largura/altura, vista traseira) | 1,72–1,77 (1,89 com a base cortada pelo quadro) | A altura aparente mistura altura e profundidade pelo pitch ~45° + squash/stretch do ciclo (altura visível +80%, §6.3) |
| Q-3 | Largura do cabelo / largura do quadril (vista traseira) | 0,98 | A cabeça está mais longe da câmera que o quadril (a perspectiva a encolhe) |
| Q-4 | Largura das costas (ombros) / largura do quadril (vista traseira) | 0,57 | Ombros mais longe que o quadril (perspectiva) — é um limite inferior do verdadeiro ombro/quadril |

[FATO] Q-1 intrínseco é [NÃO OBSERVÁVEL] nas referências (nenhuma vista com
cintura e quadril na mesma profundidade; os enquadramentos frontais cortam
a cintura). [ESTIMATIVA] com premissa (câmera ~0,5–1,0 m atrás do quadril):
~0,6–0,8 — premissa, não medida, e **não é alvo** (Apêndice A, A9).
Quadril/ombros intrínseco (Q-4) e altura intrínseca das nádegas (Q-2)
também são [NÃO OBSERVÁVEL] na referência principal.

[FATO] **Não observável na referência principal — não estimar:** largura das
coxas (cortadas pela borda do quadro); comprimento das pernas (nunca
totalmente visível — a perna da BUBUROSTO, 0,846 m, não tem contraparte);
comprimento do tronco, ombro→quadril ao longo do corpo (encurtado pelo pitch
~45°; os enquadramentos frontais cortam a cintura/quadril); braços,
comprimento/largura (dobrados à frente do tronco, fora de quadro); profundidade
(projeção) dos seios e das nádegas (vista frontal/traseira — a profundidade é
ao longo da direção de visão); tamanho da cabeça em relação ao corpo
(cabeça/quadril — nunca na mesma profundidade; o substituto intrínseco é
rosto/ombros, P-5).

### 1.5 Regra de não-clipping — etapa do reshape (decidido pelo dono, 2026-12-07)

[FIXO] **Na etapa do reshape, todos os clippings devem ser exterminados.**
Nenhuma parte da peça atravessa a pele em nenhum momento, em nenhuma pose.
A regra é "sem clipping, nunca" — e o comportamento que substitui o clipping
é o corpo/peça se adaptando, não a penetração (spec §2.5.10, regra de
não-clipping):

- **Traseira (nádegas → abertura):** a peça que antes faria clipping na
  nádega **escorrega naturalmente na pele da nádega até a abertura e
  recentraliza em algum momento, sem nenhum clipping**. O contato com a pele
  empurra a peça ao longo da superfície (deslizamento tangencial) em direção
  à abertura, e ela se alinha/entra quando chega lá — nunca atravessa a pele.
  Isto resolve o clipping de ~28–31 mm na entrada (por não haver abertura
  modelada na malha) como parte do trabalho de malha + contato do reshape.
- **Oral (boca):** quando a peça iria fazer clipping numa boca que não abre,
  **a boca abre exatamente no tamanho da peça** (a abertura da boca é
  dirigida pela grossura da peça, até a abertura máxima da boca). **Ou, se a
  peça for muito grande, ela simplesmente não penetra inteiramente** — a
  profundidade de inserção é limitada pela capacidade da boca (a peça para
  onde não cabe, em vez de atravessar). As duas regras se complementam: a
  boca se adapta até o máximo, e além do máximo a inserção é limitada.

[FATO] Implicações (etapa do reshape, não agora): a malha precisa da abertura
modelada e da abertura de boca capaz de acompanhar a grossura da peça (morph
de boca dirigido pela peça); o contato da peça precisa do deslizamento
tangencial sobre a pele; a profundidade de inserção oral é limitada pela
capacidade da boca. Os mecanismos exatos são desenho da etapa do reshape — a
regra aqui é o resultado exigido (zero clipping), não o mecanismo.

---

## 2. Reação — a escada guiada pela magnitude do estímulo

### 2.1 O driver: magnitude do estímulo, dois eixos — não o tempo

[FIXO] **O driver da escada é a magnitude do estímulo (comprimento +
grossura, dois eixos), não o tempo decorrido.** (spec §2.5.3, refinamento
2026-12-06; §2.5.11)

[FATO] A evidência mais limpa (spec §2.5.2): mesma personagem, mesma pose,
mesmo ritmo — só o tamanho da peça muda entre os três inserts de medição, e
a reação escala com ele. Comprimento (fração da régua): ~40% → ~65% →
~100%. Grossura (spec §2.5.11): haste ~132 px → ~215 px → ~265 px
(**×2,01** no total); glande ~115 px → ~201 px → ~271 px (**×2,36**).
R0→R1 as duas dimensões crescem quase igual (comprimento ×1,63, haste
×1,63, glande ×1,75 — crescimento quase isométrico); R1→R2 o comprimento
lidera (×1,54 contra haste ×1,23 e glande ×1,35). Proporção
comprimento/largura: 2,9 / 2,9 / 3,2 — a peça não fica desproporcionalmente
mais grossa no último degrau; fica relativamente mais comprida.

[FATO] A reação escala junto, em cada degrau (spec §2.5.2): no primeiro
degrau, surpresa (olhos bem abertos, boca em "o", rubor leve); no segundo,
olhos semicerrados, língua para fora, rubor mais forte (os marcadores
aparecem no loop seguinte); no terceiro, olhos semicerrados/embaçados,
língua para fora, rubor forte, **gotas de suor no rosto/cabelo**. Nos loops
a escalada é a mesma: contato seco sem fluido → fluido presente → intensidade
alta (marcadores) → fluido pesado → exaustão (suor, sopro) → grade de cor +
fluido de volta.

[FATO] O paralelo oral (spec §2.10.5/§2.10.6): a escada muda no **degrau de
tamanho**, não gradualmente ao longo do tempo. A peça pequena sustenta os
primeiros estágios por ~36 s sem progressão visível; a peça grande produz o
estágio da lágrima em ~30 s (lágrima em ~78 s, ~32 s após o degrau). Grossura
da haste: ~74 px (pequena) → ~122 px (passo 1, ×1,65) → ~144 px (passo 2,
×1,18 sobre o passo 1, ×1,95 sobre a pequena); glande ~60×50 px → ~100×95 px
(×~1,7 em largura, ×~1,9 em altura). Comprimento: [NÃO OBSERVÁVEL] como
razão limpa neste enquadramento.

[FIXO] **O canal de expressão recebe as duas dimensões (comprimento +
grossura) como entrada, não só o comprimento.** R0→R1 as duas crescem juntas
(não dá para atribuir o degrau a uma só); R1→R2 o comprimento lidera. O
driver é bidimensional (spec §2.5.11).

[FATO] O que o código tem hoje (CONTROL_INTERFACE_DESIGN.md §1.6, verificado
no HEAD `3de8d84`): **nenhuma variável de magnitude do estímulo** — a reação
hoje é dirigida por profundidade + velocidade + satisfação (`_reactions`,
`adult_interaction.gd:2026`). Nenhuma escada de marcadores como estágios
cumulativos, nenhum marcador gráfico como sistema, nenhum mecanismo de
diálogo. A escada é trabalho da fase de features, pós-R7 — este documento
define o comportamento que ela tem de reproduzir.

### 2.2 A escada de marcadores — estágios cumulativos

[FIXO] A escada é: **rubor → língua → corações → suor → sopro → grade de
cor** (spec §2.5.3, §2.5.6, §3.1). Cada marcador entra numa faixa distinta e
**não sai mais** — exceto o fluido, que tem ciclo próprio (§3.2). É um
sistema de estados por acúmulo, não por ciclo.

[FATO] Tempos de entrada na referência principal (spec §2.5.6): fluido
~18,7 s → corações ~33 s → suor ~63 s → sopro ~70 s → grade de cor ~78 s.
Cada marcador é um degrau de intensidade que não regride (exceto o fluido,
que some numa fase longa e volta). O vídeo é uma rampa longa (~100 s) em
estágios marcados por entrada de marcadores, sem clímax delimitável.

[FATO] Os estados de expressão são **discretos e recorrentes, não contínuos**
(spec §1.3, §3.1): as trocas são abruptas entre quadros amostrados; nenhuma
transição gradual é visível a 1 fps. Os estágios são cumulativos: entram e não
saem. Os olhos são o canal de estado mais legível: grau de abertura
correlacionado com a profundidade/intensidade do contato. O rubor é o marcador
cromático de intensidade. Os marcadores gráficos (corações, suor desenhado,
linhas de velocidade, nuvens de sopro, grade de cor) são camadas de
apresentação separáveis do rig corporal — correspondem a canais de
expressão/efeito, não a juntas.

[FATO] Velocidade das transições de expressão, medida a fps cheio (spec
§3.1, G12): **snap de keyframe de 1–3 quadros (≤0,03–0,10 s)** para trocas de
estado com a cabeça parada; **rampa contínua de 0,6–1,0 s** para a abertura
dos olhos acoplada à profundidade da cabeça. Latência do aperto dos olhos no
jato oral: ~0,33 s após o início do jato, duração 0,10–0,23 s.

[FIXO] A expressão é **desacoplada do rig corporal**: a pose não muda quando
a expressão muda (spec §3.1, regra 5).

### 2.3 Os canais de expressão — e o que não é canal

[FIXO] O canal de expressão é chaveado por três entradas, e só por elas
(spec §1.4.1, achado 3):

1. **Intensidade acumulada** (a escada de marcadores — §2.2);
2. **Fase do ciclo** (os olhos acoplados à fase do ciclo nas referências
   traseiras com espelho: fechados na fase longa/profunda, abertos na fase
   curta/retirada);
3. **Regime de expressão do vídeo** (sorriso fixo, olhos bem abertos — o
   regime estável de cada cena).

[FATO] A face **não acompanha** o ciclo do quadril nem o balanço (spec
§2.5.5, crops de rosto comparados quadro a quadro): o rosto é o mesmo estágio
de expressão com o quadril mais próximo e mais afastado, e o mesmo nos
extremos de inclinação — olhos semicerrados voltados para a câmera, boca
aberta, língua para fora, rubor forte. **Não há reação por lado** (ela não
reage diferente quando a esquerda vs. a direita está mais alta) **nem reação
por fase** (aproximação vs. retirada). O driver da reação é a intensidade
acumulada e a magnitude do estímulo — não o movimento. O ciclo e o balanço
são canal corporal; a face é canal cumulativo separado.

[FATO] Dois regimes faciais estáveis na referência principal (spec §2.5.5):
"olhar por cima do ombro" (loop) e "surpresa com a régua" (insert) — e dentro
do loop a face progride por estágios cumulativos. Não há expressão de dor,
desconforto ou recusa em nenhum quadro. A única "reação súbita" é a de
surpresa no primeiro insert — e ela se repete igual nos três inserts, ou
seja, é um **gag fixo**, não uma reação ao estado.

[FATO] O primeiro degrau da escada é cruzado depressa (spec §2.5.11, adendo):
~3 s (~3 ciclos) — olhos bem abertos, boca pequena em "o", sem língua, para
olhos semicerrados e língua para fora a partir de ~7 s — e não volta. A
adaptação expressa é rápida, enquanto a adaptação do ritmo leva ~8–10 s
(§3.5).

[FATO] Regime de reação constante (spec §2.2.5): numa referência traseira de
loop estacionário, a expressão é **estável durante 28,8 s**, com
micro-variação (olhos semicerrados, boca em "o" pequeno, cabeça virada) — sem
progressão, sem arco expressivo. O valor de referência aqui é a
**estabilidade**, não a variação: o mesmo patamar de esforço/tensão contida
mantido sem deriva. A escada não progride quando a magnitude não progride.

### 2.4 O que NÃO existe: nenhuma "reação ao fluido"

[FIXO] **Não há "reação ao fluido" em nenhum vídeo. O canal de expressão NÃO
é chaveado pelo evento de fluido.** (spec §1.4.1, achado 3)

[FATO] O onset do fluido não produz mudança de expressão nas referências
orais e traseiras medidas (a expressão é a mesma antes, durante e depois);
numa referência oral, o único gesto acoplado ao fluido é o recuo da cabeça
no início do primeiro jato — os pulsos seguintes não têm recuo; nas
referências traseiras, os olhos são acoplados à fase do ciclo, não ao fluido;
na referência principal, a reação no momento do fluido é um degrau na escada
de marcadores (boca mais aberta, língua) — a mesma escada que progride com a
intensidade acumulada e a magnitude do estímulo, não com o fluido. As reações
que existem vêm **depois** do fluido, não nele (estado de boca e olhos bem
abertos após o fim do escorrimento; aberturas amplas breves da boca após o
fluido, sem jato novo).

[FATO] **Controle positivo** (spec §1.4.1, segunda passada): o rosto
**reage** a um estímulo corporal quando ele existe — o tapa (§6.6) produz
mudança de expressão **no mesmo quadro do impacto** (boca passa a "o", dois
corações surgem no espelho) e a marca persiste até o fade. O mesmo rosto
**não reage** ao onset do fluido: o estado anterior começa antes do fluido e
nenhuma mudança ocorre no onset. A ausência de reação ao fluido não é
insensibilidade do rosto — é que o fluido não é o gatilho; o tapa é.

[FATO] O caso mais forte (spec §2.11.5): numa referência de contato entre os seios, não é só
o onset que não muda o rosto — **nada muda o rosto em nenhum estágio** (uma
única expressão fixa do início ao fim, olhos fechados, mesma boca). O fluido
cai no rosto sem mudar a expressão.

[FIXO] Consequência para a implementação: **nenhuma fala, nenhum estágio da
escada e nenhuma transição de expressão é disparada pelo evento de fluido.**
O fluido é um estado próprio que não dirige o rosto (§3). Isto vale também
para o mecanismo de conversa (CONTROL_INTERFACE_DESIGN.md §4.4): nenhuma
fala marca o fluido.

### 2.5 Ritmo por trecho — a escada não é um relógio

[FATO] O ritmo do quadril varia por trecho, não é constante (spec §2.5.6,
§2.5.9): repetição ~1,0 s num trecho, ~1,4 s noutro, parado noutro, deriva
lenta sem ciclo noutro — **não há ~1,0 Hz constante**. A progressão é de
estágios faciais + marcadores, não de velocidade do quadril — e o quadril nem
sempre oscila. Na referência oral de dois tamanhos, o ritmo **dobra** no
degrau de tamanho (~0,63 Hz → ~1,3 Hz) com um transitório irregular de ~20 s
(spec §2.10.6) — o análogo oral do transitório de adaptação (§3.5).

[FIXO] A escada progride por degraus de magnitude e por intensidade
acumulada, não por um relógio. Um loop estacionário longo com magnitude
constante sustenta o estágio (spec §2.2.5), não o faz avançar sozinho.

---

## 3. Gramática do fluido — por zona de contato

### 3.1 O fluido tem ciclo próprio — não é um evento instantâneo

[FIXO] O fluido tem gramática própria por cena e ciclo próprio:
**aparecer → persistir → limpar → reaparecer** (spec §1.4, §3.2). O erro a
evitar é tratar o fluido como evento instantâneo que some no quadro
seguinte.

[FATO] O ciclo completo medido (spec §1.4, §3.2): na referência principal, o
fluido aparece ~18,7 s, some numa fase limpa longa (~68–87,6 s, ~17 s ou
mais, com o contato continuando) e volta **abrupto em ~87,6–88,0 s, começando
pela peça** (correntes espessas na haste e nas coxas do ponto de vista) e só
depois nas nádegas; **nunca há jato** — os três eventos são
acúmulo/escorrimento. Noutra referência há dois eventos por segmento com
limpeza no meio, e a limpeza não exige parada do contato. O resíduo persiste
após o evento; há retomada imediata do contato sem limpeza.

[FATO] **Saliva e fluido de clímax são fluidos distintos**, com origem e
direção diferentes (spec §1.4, §3.2): a saliva desce da boca por gravidade
(fio fino filamentoso; fio que pende do queixo e termina no ar, sem tocar a
peça — não um fio contínuo boca↔peça); os jatos do clímax sobem de baixo do
quadro em arco sobre a face. Não confundir os dois canais.

[FATO] O que o código tem hoje (`adult_interaction.gd:104–105, 219, 342,
692, 1445`): `satisfaction` 0–100 acumula por taxa e a 100 chama
`_ejaculate()`; o clímax dura `CLIMAX_TIME` 2,4 s e o fluido tem vida
`CUM_LIFE` 4,4 s. [FIXO] O alvo é o ciclo de estados da §3.2
(aparecer/persistir/limpar/reaparecer, com resíduo), não uma vida única
temporizada — a limpeza e o reaparecimento sem parar o contato são
transições explícitas do estado do loop.

### 3.2 A zona de contato separa as gramáticas — não o estado da peça

[FIXO] **O que separa as gramáticas é a zona de contato (oral vs. traseira),
não o estado da peça no onset.** (spec §1.4.1)

[FATO] O estado da peça no onset **não** determina a gramática: os dois
estados produzem as duas gramáticas — fora + aéreo e fora + depositado;
engajada + depositado e engajada + aéreo. O jato oral não muda de gramática
quando a boca volta à peça: o que muda é só a posição da cabeça (recuo nos
primeiros pulsos, reaproximação nos seguintes). Um mesmo evento atravessa os
dois estados — o estado da peça é uma variável que muda **dentro** do
evento, não um atributo do evento.

[FATO] A contagem (spec §1.4.1, tabela comparada, onsets medidos a fps
nativo):

| Zona | Gramática | Contagem |
|---|---|---|
| **Oral** | Aéreo em **3 de 8** — arcos espessos; fios finos; fios finos. As exceções (5 de 8) são depósito: massa estática sem trajetória aérea; respingo/depósito sobre a haste e a base; filetes ligando a boca à peça retirada; correntes escorrendo da boca pelo peito, crescimento gradual; filetes em três ondas | 3 aéreos / 5 depositados |
| **Traseira** | **Nunca jato aéreo: sempre depositado/escorrido** — fio sobre a nádega; filetes sobre o corpo; correntes da região genital; filete único por gravidade; filetes sobre a haste retirada; filetes/gotas sobre a haste exposta e as nádegas — mesmo quando a peça é retirada e mesmo quando a peça sai durante o evento | 0 aéreos |
| **Seios/rosto** | **Depósito** — fios já sobre a pele (rosto/pescoço/peito), sem jato aéreo, sem trajetória visível, com flashes marcando o onset e os engrossamentos | 0 aéreos |

[FIXO] Consequência: **a gramática aérea só existe na zona oral** (3 de 8);
a zona traseira nunca tem aéreo; a zona de seios/rosto também nunca tem
aéreo — depósito em traseira **e** em seios/rosto.

### 3.3 As quatro gramáticas de entrega

[FIXO] São quatro implementações distintas, não variações de uma só (spec
§1.4.1, implicações):

1. **Jato oral (P-4 — gramática) — a gramática de FORA-oral, e só ela.** Arcos balísticos
   espessos, 4 pulsos (os fortes ~0,95 s; os curtos ~0,4–0,5 s), ~2,8 s de
   jato efetivo em 6,5 s de evento, origem na ponta abaixo do quadro,
   alcance até rosto/cabelo, intervalos sem jato de ~0,8–1,95 s entre pulsos,
   acúmulo persistente sem escorrimento depois. [FATO] A reação da peça no
   jato: degrau único de largura (~−11,8% entre janelas limpas), sem
   oscilação em fase com os jatos (spec §6, G23) — ver §7.1.
2. **Depósito traseiro — a gramática de DENTRO.** O fluido aparece sobre o
   corpo como filetes/correntes depositadas (fio fino sobre a nádega;
   filetes sobre ventre/pernas/nádegas; correntes da região genital sobre as
   coxas internas), com ciclo próprio aparecer → persistir → limpar →
   reaparecer, sem parar o contato; a peça pode sair durante o evento e
   voltar após um flash.
3. **Depósito de seios/rosto.** Fios já sobre a pele, sem jato aéreo, sem
   trajetória visível, com 3 flashes marcando o onset e os engrossamentos; o
   contato continua ~3,3 s após o onset e a peça + as mãos saem juntas por
   corte; o resíduo fica congelado ~7 s. Não é P-4 (gramática) (não há jato) e não é o
   depósito traseiro (a zona é seios/rosto).
4. **Depósito oral (respingo).** Respingo branco sobre a haste e a base e
   junto à boca, sem jato aéreo, sem arco, sem trajetória em voo, evento
   único sem pulsos contáveis; a boca sai no onset (~0,1 s), o fluido
   persiste ~5 s, fade, e a peça volta a engajar com resíduo (textura
   hachurada) em grade mais escura. Não é P-4 (gramática) e não é o depósito traseiro (a
   zona é oral).

[FATO] Regimes de entrega do fluido oral depositado (spec §2.26–§2.28):
**crescimento gradual** — a fração de branco cresce monotonicamente ~8,5×
(0,021→0,181) durante a parada da cabeça, sem jato; **três ondas** — cada
onda soma mais fluido que a anterior (picos 0,0205 → 0,0323 → 0,0389), com
recessos parciais entre elas, e os filetes **engrossam em vez de alongar**
depois de chegarem ao peito (alcance máximo, depois acumula em espessura);
**pulsos de jato** — só o jato oral, P-4 (gramática) (§3.3 item 1).

### 3.4 Depois do fluido dentro: vazamento e escorrimento por gravidade

[FIXO] **Depois do fluido depositado dentro, o fluido vaza/escorre para fora por
gravidade** — o fluido é estado do loop, parte do caminho dentro (spec
§1.4.1).

[FATO] Os casos medidos:

- **Escorrimento sobre as coxas internas com a peça fora:** o fluido escorre
  da região genital sobre as coxas internas, para baixo, continua ~3,2 s
  com a peça fora de quadro; flash marca o retorno; o vaivém recomeça e o
  fluido não volta até ~5 s depois. A origem do fluido é a região de
  contato/genital, não a peça ([NÃO OBSERVÁVEL] se é dela ou resíduo da
  peça — nenhum quadro mostra um jato com origem visível).
- **Filete entre as nádegas até o lençol:** retirada total em ≤0,05 s →
  primeiro filete ~0,3–0,45 s depois; filete único escorrendo entre as
  nádegas até o lençol (gravidade, sem pulsos, sem aéreo); o fluido na ponta
  é [NÃO CONFIRMÁVEL] (pixelização — o fluido visível está no sulco dela).
- **Gotejamento por gravidade, poça/estrias:** filete único contínuo por
  gravidade ~1,3 s, sem pulsos, sem jatos aéreos, sem arco; largura estável
  no auge, depois diminui monotonicamente; poça/estrias no lençol a partir
  de ~0,3 s depois do início do filete.
- **Gotejamento sobre a haste exposta:** filetes depositados sobre a haste
  exposta e as nádegas, gotejando por gravidade; o vaivém continua após o
  fluido.

[FIXO] A retirada pode acontecer **durante** o evento, não só antes dele: o
fluido continua escorrendo da região genital com a peça fora — o evento não
termina quando a peça sai. E a retirada total é uma **transição de estado
explícita** (spec §1.6, §3.5): peça + mãos do parceiro somem juntas, com
estado posterior próprio (escorrimento/resíduo), não um instante do ciclo.

### 3.5 Os dois caminhos de entrada do clímax

[FIXO] A máquina de estados do clímax tem dois caminhos de entrada, não um
(spec §1.4.1, §3.3):

- **(i) Caminho fora (pausa → fluido → resíduo):** pausa de contato
  interrompido (medida: ~1,8 s; ~4 s; ~5 s; ~8 s em forma longa) → fluido
  (aéreo em oral, filete por gravidade em traseira) → resíduo persistente.
  Durante a pausa, um contato secundário contínuo mantém a continuidade da
  cena (pegada da mão na peça, mão do parceiro na cabeça + saliva, ou
  oscilação lenta residual do quadril). A pausa é um estado próprio entre o
  loop e o fluido — e o fluido aparece **no quadro seguinte** ao fim da
  pausa. [FATO] A pausa **não é universal**: há casos sem pausa (clímax
  elidido — o contato é contínuo até o fade; boca engajada até o flash, fluido
  simultâneo à saída; fluido durante o regime de lambidas, sem pausa
  pré-fluido).
- **(ii) Caminho dentro (fluido como estado do loop):** o fluido aparece,
  persiste, limpa e reaparece sem pausa, sem retirada e sem parar o contato
  (a referência principal — fluido como estado do loop, sem clímax
  delimitável; dois eventos com limpeza no meio, contato contínuo; com a
  retirada no meio do evento e o retorno marcado por flash). A terceira
  gramática é o **elidido**: fade/corte no clímax e fluido já presente como
  estado no plano seguinte, sem onset mostrado.

[FATO] **Avanço lento como transitório de degrau de tamanho** (spec §2.5.11,
adendo 2026-12-06): quando a magnitude do estímulo dá um degrau para cima
(peça maior), o avanço começa lento (**~1,8× o avanço estacionário**) e
facilita para o avanço estacionário em **~8–10 s (~8–10 ciclos)**, ficando
rápido depois — a transição é brusca, sem evento editorial visível. [FIXO]
**Não** implementar avanço permanentemente mais lento para peça maior (o
estacionário é independente do tamanho: avanço ~11 quadros com a peça pequena
e ~10,75 quadros com a peça 1,63× maior — iguais, dentro da incerteza), e
**não** condicionar a facilitação ao fluido visível (o fluido é outro canal,
com seu próprio instante de entrada, ~18,7 s; os ciclos rápidos já existem
antes do fluido, e a aceleração acontece com o fluido já presente).
[INTERPRETAÇÃO] Leitura para a implementação: implementar o avanço lento
como **transitório de degrau de tamanho**, não como propriedade permanente
nem como regra geral das primeiras entradas. O caso limpo é o início do
trecho com a peça maior; com a peça menor, o avanço **não** é seletivamente
mais lento (razão avanço/retirada 0,92 nos primeiros ciclos e 0,92 no
estacionário).

[FATO] A "resistência" da grossura **não** aparece como avanço mais lento no
ciclo (avanço ≈ retirada em todos os trechos medidos) — aparece como
**encaixe**: a peça grossa mantém a fenda aberta e visível (a cúpula fica
visível entre as nádegas com a coluna da haste abaixo), a fina some (só uma
pontinha no extremo de retirada). [FIXO] Implementar (i) a abertura do
portal/fenda escalando com a grossura, e (ii) a escada de reações recebendo as
duas dimensões como magnitude do estímulo — **não** implementar a resistência
como avanço mais lento na entrada (contradiz as referências).

### 3.6 O que o fluido não faz

[FIXO] O fluido **não** dirige o rosto (§2.4), **não** muda a gramática do
evento quando a peça muda de estado (§3.2), e **não** exige parada do contato
para limpar (§3.1). O pós-clímax — retorno a neutro, afastamento ou
relaxamento — **não tem referência em nenhum vídeo** (spec §1.9): o que a
ROSE fizer depois do clímax é decisão de produto, não reprodução. Ver §7.4.

---

## 4. Roupa — comportamento e física de roupas

### 4.1 A regra de produto (decisão do dono, 2026-12-06)

[FIXO] **Se a roupa for removida totalmente, ela some. Se não for removida
totalmente, ela permanece** (spec §2.12.4 — regra de produto, decisão do
dono, não fato do vídeo). É a regra do mecanismo de interação com roupa:
remoção total → desaparece; remoção parcial/abertura → permanece no corpo,
no estado aberto.

[FATO] Os dois casos que fixam a regra:

- **Some:** o sutiã — desliza para baixo e desaparece em ~0,2 s (spec
  §2.11.4).
- **Permanece:** o onesie — aberto, mas continua vestido no corpo, no estado
  aberto (spec §2.12.4); o pijama também permanece aberto no corpo; o jeans
  puxado até as coxas e a jaqueta pendurada atrás dela permanecem visíveis
  (spec §2.20.3).

### 4.2 Os dois modos de abertura de roupa

[FATO] Contraste completo (spec §2.12.4):

| | Pelo parceiro | Por ela mesma |
|---|---|---|
| Quem abre | Mãos flutuantes (POV), sem corpo visível | A mão esquerda dela |
| Peça | Pijama (botões) + sutiã | Onesie (zíper) |
| Mecanismo | Desabotoar em dois tempos (abre → fecha → abre); sutiã desliza para baixo e some em ~0,2 s | Zíper desce em um puxão contínuo lento-rápido-lento; as abas se afastam com atraso e a roupa fica aberta no corpo |
| Mãos dela | Estáticas, nunca participam | A esquerda executa tudo; a direita fica parada ao lado do corpo |
| Rosto | Uma expressão fixa o vídeo inteiro | 3 estágios (semicerrado → fechado → olhos bem abertos na câmera no instante da revelação) |
| Fim da roupa | O sutiã some (removido totalmente); o pijama fica aberto no corpo | O onesie fica aberto no corpo (não removido) |

[FATO] **Desabotoar em dois tempos** (spec §2.11.4): duas mãos flutuantes,
uma por aba, trabalham a frente do pijama — começam juntas no centro (sobre
os botões, dedos entrelaçados); puxam as abas para os lados (1º tempo,
~0,58–1,0 s — abertura parcial só no alto, gola/decote, sutiã visível na
fresta); **voltam juntas e o pijama fecha** (~1,1–1,25 s); puxam de novo e o
pijama abre por inteiro (2º tempo, ~1,3–1,5 s — maior pico de diferença do
trecho). Depois de aberto, as abas ficam caídas para os lados do tronco e as
mãos saem de quadro. Os botões não são mostrados soltando um a um — a
abertura é o **afastamento das abas**, não o desabotoar botão a botão.

[FATO] **Retirar o sutiã** (spec §2.11.4): uma só mão flutuante (~2,4–4,35 s),
palma para baixo, dedos apontando para baixo, pressiona o centro do abdômen
logo abaixo do sutiã (âncora/pressão — não puxa o sutiã por cima); em
~4,3–4,5 s o sutiã **desliza para baixo como um todo** (bojos + alças) com
blur de movimento vertical e some abaixo do quadro em ~0,2 s. Não há
desengate visível — o mecanismo desenhado é **deslizar para baixo e sumir**,
não desabotoar/desenganchar. [NÃO OBSERVÁVEL] o caminho exato das alças. A
calça do pijama não é tocada (cordão/laço na cintura visível em todos os
quadros; nenhuma mão se aproxima da cintura).

[FATO] **O zíper** (spec §2.12.4): o cursor desce em um puxão contínuo,
**lento-rápido-lento** — posições medidas: ~0,35 → 0,439 (0,33 s) → 0,529
(0,50 s) → 0,676 (0,60 s) → 0,773 (0,67 s) → 0,863 (0,83 s) → 0,872 (1,00 s)
→ 0,910 (1,50 s) → repouso ~0,90. Velocidades: início lento ~0,53
alturas/s (0,17–0,50 s), meio rápido ~1,4 alturas/s (0,50–0,83 s), parado a
partir de ~1,00 s. Percurso total 0,35 → 0,90 = 0,55 da altura do quadro.
**Não há paradas nem hesitações na descida** — um só puxão, com o meio mais
rápido que o início e o fim. A abertura acompanha o cursor **com atraso — e
continua depois que ele para**: o cursor já está na cintura em 0,67 s, mas a
largura segue crescendo até ~1,9 s — as abas seguem se afastando depois que
o cursor passa, empurradas pelos seios. O "pop" (1,50–1,57 s, a largura salta
0,528 → 0,619) e o "squash" (1,60–1,63 s) são dos seios, não do cursor (que
já está parado).

[FATO] **A mão dela no zíper** (spec §2.12.4): a mão esquerda dela pinça o
cursor (polegar + indicador, pinça fina — não punho fechado nem pegada de
força). A mão começa levantada, junto à boca; entre 0,17–0,33 s ela desce ao
peito e pinça o cursor de fato; depois segue o cursor para baixo e fica em
repouso sobre ele de ~1,5 s ao fim. A mão direita nunca participa.

[FATO] **A roupa que desce mas não some** (spec §2.20.3): o jeans é puxado
para baixo com as duas mãos, desce até as coxas e fica lá (não sai do quadro,
não some); a jaqueta é retirada mas fica pendurada atrás dela (visível ainda
em t=6,5 s). A peça íntima permanece vestida o segmento inteiro. [FIXO]
Baixar uma peça é um estado legítimo (a peça fica onde parou), não uma
transição para "sumiu". É a segunda referência de auto-despir do conjunto
(aqui ela tira a própria roupa em pé, com as próprias mãos, em dois gestos) —
referência para o mecanismo de auto-despir da personagem (a agência dela
sobre a própria roupa) e para a jogabilidade de conversa com recompensa.

[FIXO] O que o mecanismo **não** precisa inventar: botão a botão, desengate
do sutiã, zíper subindo de volta, retirada total do onesie, e qualquer
interação com a parte de baixo (fora do quadro nas referências).

### 4.3 Física de roupas — a referência do balanço

[FATO] A referência de física de roupas é o close do peito com blusa justa
(spec §2.14): 42,19 s @ 60 fps, câmera fixa, um estado único estacionário —
só o balanço do peito com a roupa, sem peça, sem fluido, sem parceiro, sem
toque. O vídeo vale como **referência de funcionamento, não de estilo**; a
referência de personagem do produto continua sendo a da §1.

[FIXO] Os três comportamentos de tecido, em ordem de importância (spec
§2.14.3):

1. **O tecido justo segue o corpo com lag zero.** O ponto do V (ponto mais
   baixo da pele na coluna central) segue o centroide do peito com
   correlação **+0,953, lag 0 quadros** a 60 fps. É o comportamento central
   da referência.
2. **O decote estica.** A largura da pele em y=0,40 é anti-correlacionada
   com o centroide (−0,738) e em y=0,50 é positivamente correlacionada
   (+0,842): quando o peito sobe, o decote estreita em cima e alarga
   embaixo (e vice-versa) — o V respira, a borda do decote estica e recolhe
   com o balanço. **Não é o tecido deslizando sobre o corpo: é a abertura
   do V mudando de forma.**
3. **O pingente é um pêndulo — o único elemento solto, com movimento
   próprio.** Balança em x na frequência do balanço (faixa 6,4% da largura)
   e tem componente vertical sobre uma deriva lenta dominante. [ESTIMATIVA]
   Não afirmar um lag do pingente a partir desta medida (a máscara é pequena
   e ruidosa).

[FATO] O balanço (spec §2.14.3): **~1,75 Hz (período ~0,57 s), um único
regime** — todos os sinais do peito concordam (centroide 1,756 Hz, ponto do
V 1,756 Hz, decote 1,828 Hz, pingente em x 1,733 Hz, laço em x 1,756 Hz).
**Isto é balanço, não respiração** — 1,75 Hz = 105 ciclos por minuto, rápido
demais para respiração; não há componente respiratória lenta separável (a FFT
não tem pico abaixo de 0,5 Hz). Amplitudes (fração do quadro, sinais
suavizados em 0,25 s): centroide vertical da pele ±5% ao redor da média
(faixa 10,0% da altura do quadro); ponto do V faixa 14,8% da altura; largura
do decote em y=0,40 faixa 18,8% da largura; pingente em x faixa 6,4% da
largura; laço em y faixa 5,6% da altura. O laço **cavalga o tecido** (move-se
em x na frequência do balanço, quase não se move em y) — vai junto com a
roupa, não tem movimento próprio.

[FIXO] Para o mecanismo genérico (sandbox, follow-up do S2i): o caso de
referência é **tecido justo com ponto de referência travado ao corpo +
abertura que estica + acessório pendular** — não tecido solto. Não há tecido
solto balançando, onda viajante nem dobra que se propaga neste vídeo: a blusa
é justa e o movimento é todo do corpo, com o tecido acompanhando. [A VERIFICAR]
As amplitudes acima são frações do quadro; a conversão para unidades do corpo
na implementação do balanço/tecido não está definida (Apêndice A, A8).

---

## 5. Transições — fade, transição simples e transição contínua

[FIXO] Há **três gramáticas de transição**, e não são intercambiáveis (spec
§2.20.6, §2.16.3, §1.5):

| Gramática | Quando | Referência |
|---|---|---|
| **Fade + recarregar** | Troca de pose | Decisão de produto (2026-12-06); as mudanças de pose acontecem dentro de fades |
| **Movimento contínuo** | Transição simples dentro da mesma cena (mesma cama, mesmo engajamento) | A transição sutil de deitar na cama (§5.2) |
| **Corte** | Montagem entre dois momentos da mesma personagem | O corte entre dois momentos (§5.3) |

### 5.1 Troca de pose: fade + recarregar

[FIXO] **A troca de pose é fade + recarregar na nova pose.** As mudanças de
pose acontecem dentro de fades (decisão registrada, 2026-12-06; CONTROL_
INTERFACE_DESIGN.md §1.5). O precedente: todas as mudanças de pose numa
referência de duas personagens acontecem dentro de fades para preto, e as
fronteiras de segmento de uma compilação são fades para preto.

[FATO] O fade existe no código no HEAD verificado (`gameplay/gameplay.gd`):
`select_position` (:213) arma o fade; `_step_fade` (:299) é a máquina —
**fase 1 escurece em 0,30 s** (`FADE_OUT`, :70), **fase 2 segura 0,50 s no
preto** (`FADE_HOLD`, :71) com **a troca da pose no primeiro quadro da fase
2** (não no último da fase 1 — há ao menos um quadro inteiro de tela preta
com a pose antiga ainda ativa antes do corte), **fase 3 clareia em 0,40 s**
(`FADE_IN`, :72). Um segundo pedido durante o fade substitui a pose pendente;
voltar para a pose atual cancela a troca e clareia de volta. Isto resolve o
[A VERIFICAR] do desenho de controle (§1.5), que não tinha confirmado onde o
fade vivia no código.

[FATO] O desenho de controle (§1.5) cita um blend de câmera de 2,4 s em
`select_position`; o blend **não foi removido** — vive em
`sex_positions.gd:57` (`const BLEND:=2.4`), usado em `:216–218`
(`move_toward(blend,1.,dt*BLEND)`) e `:236` (`lerpf(BLEND,TRACK,blend)`),
não no `gameplay.gd`. [A VERIFICAR] A constante é uma **taxa**, não uma
duração: `move_toward(blend,1.,dt*BLEND)` completa o blend em ~0,42 s
(1/2,4) — o "blend de 2,4 s" do desenho de controle não é literal no código;
confirmar a duração real do blend (Apêndice A, A7).

[FIXO] A troca de pose limpa o estado da pose anterior: `select_position`
chama `_apply_position` (`gameplay.gd:254`), que chama `cancel_gestures()`
(:255), `clear_pose_residual()` (:257 e :282) e `_resolve_reset()` (:288).
As affordances não criam
transição nova nem mudam a existente (AFFORDANCES.md §7.4).

### 5.2 Transição simples: a qualidade sutil de deitar na cama (futuro)

[FIXO] **As transições simples de posição, futuramente, devem ter a qualidade
sutil da referência de deitar na cama** — sem corte nem fade, com o corpo em
movimento contínuo (decisão do dono, 2026-12-07). Isto **não** contradiz o
fade + recarregar para troca de pose (§5.1): é o modelo para transições
simples **dentro da mesma cena** (mesma cama, mesmo engajamento), não para
trocar de pose.

[FATO] O que torna a transição sutil — medido (spec §2.16.3): entre ~1,75 s
e ~2,5 s (**~0,75 s**) ela reclina de sentada ereta para deitada de costas,
em movimento contínuo. Medidas: o brilho da banda superior do quadro vai de
~80 (cabeceira escura) para ~177 (lençol branco) — em t=2,0 s está em 116,5
(meio da transição) e em t=2,5 s em 164,6 (pronta); as maiores diferenças
quadro a quadro do clipe inteiro se concentram nos quadros 105–123
(t=1,75–2,05 s); o centroide vertical do rosto desce de 0,153 (primeiros
0,5 s) para 0,201 (últimos 0,5 s); as coxas se abrem mais (joelhos para
fora).

[FIXO] Os cinco traços que a tornam "sutil" (spec §2.16.3, leitura para
replicar):

1. **Não há corte nem fade** — o corpo se move continuamente (a maior
   diferença quadro a quadro do clipe é 6,15, na transição — valor baixo, de
   movimento contínuo, não de corte).
2. **A câmera não se move** — o rosto fica no mesmo lugar do quadro
   (centroide vertical ~0,15–0,20 o clipe inteiro), então o olho não registra
   troca de cena.
3. **O recline é parcial e modesto** — o tronco inclina para trás, a cabeça
   desce só ~0,05 da altura do quadro, o tronco quase não encurta.
4. **A ação não pausa** — o engajamento continua durante a transição (a peça
   continua no canal e a janela raio-X continua visível o tempo todo). A
   transição acontece *dentro* da ação, não entre duas ações.
5. **A mudança de fundo é consequência do corpo se mover**, não uma troca de
   cenário (a cabeceira escura "sobe" para fora do quadro e o lençol branco
   toma o lugar).

[FATO] O rosto acompanha a transição: olhos abertos (t=0–1,5 s) → olhos
fechados + sorriso em t≈2,5 s (logo após deitar) → olhos abertos com a boca
levemente aberta em t=5–6,9 s. A expressão muda com a transição e com a
intensidade acumulada, não com nenhum evento de fluido (não há evento de
fluido no clipe). As mãos do parceiro seguram os quadris/coxas o clipe
inteiro, sem soltar — é o apoio/controle do quadril dela durante o recline e
o engajamento.

[FIXO] Âmbito: o modelo vale para **deitar na cama e outras transições
simples** — em vez do fade + recarregar de hoje. É trabalho futuro (fase de
features), não da refatoração atual.

### 5.3 Corte: montagem entre momentos

[FATO] O corte é a gramática da montagem entre momentos (spec §2.20.6): um
clipe corta entre dois momentos da mesma personagem no mesmo quarto (corte
único em t=4,95 s, maior diff quadro a quadro 51,61, vizinhos ~0,0–0,2) —
**não fade, não movimento contínuo**. O contraste com §5.2: aqui a troca de
momento usa corte; o fade é a gramática da troca de pose; o movimento
contínuo é a gramática da transição simples. [FIXO] Não usar corte para
troca de pose (é fade) nem para transição simples (é movimento contínuo).

### 5.4 Transições contínuas com física — o planejador

[FIXO] **Dentro do loop, com a peça engajada, as transições contínuas usam
física — não fade, não corte, não teletransporte.** A Active Body é a única
autoridade motora do corpo (regra da casa); nenhum mecanismo de transição
escreve nos ossos nem aplica força fora dela.

[FATO] O mecanismo confirmado é o **planejador (S2h) — fila de waypoints
entre poses** (`r6-logs/R6P5_3_COUPLING.md` §4): a fila ganha um passo
explícito com **condição de saída exata e observável** — o exemplo medido é
o passo "descarregar e replantar o pé direito atrás do corpo (z<0) **antes**
do passo de inclinação do tronco para a frente", com condição de saída
(z<0 com o joelho >85°). Sem o waypoint, a transição continua a depender da
colocação do pé que o assentamento aceitou às cegas. O plano é o conserto
robusto; o estado atual (ease da escala da pelve) é "passa nas 2 corridas",
não "provado robusto" — uma transição passa a 3 mm do limiar
(`chest_close→stand_lean`, dy 0,117, limiar 0,12) e outra a 13 mm
(`chair→stand_lean`, dy 0,107).

[FATO] A **trava de pé** (`ROSE_FOOT_LOCK`, `rig/active/foot_lock.gd`) **não
existe mais no código**: o mecanismo foi **removido na rodada 4 do S25**
(`c664ead`, "Remove disabled foot_lock mechanism and its flags", 341 linhas
removidas) — nem o arquivo nem a constante ocorrem no checkout. Antes da
remoção ela estava desligada por defeito por decisão de produto, e o achado
que a manteve desligada foi este: com o spread restaurado, a trava
**piorava** a pose traseira (3/3 falhas com a trava ligada, contra 0/0
desligada; `r6-logs/R6P5_3_COUPLING.md:117`,
`r6-logs/R6P3_4_REAR_POSTURAL.md:108`). Não há "continuar desligada" a
decidir: o planejador é o único mecanismo atual de transição contínua, e
qualquer trava futura teria de ser re-autorada e re-medida na pose traseira.

[FATO] A subida ajoelhado→em pé **não é uma rota**: é um blend de referência
do compositor com o motor de recuperação (estado 4) — 16/16 nas 2 corridas
com a trava desligada (`hand-rise-port/HAND_RISE_PORT_SCOPE.md`). Não há
fila de poses, waypoint intermediário, nem pose de agachamento com as mãos
no chão na ROSE.

[A VERIFICAR] **"Subida assistida"** (Apêndice A, A6): o escopo do porte do
mecanismo de subida assistida pelas mãos conclui **NÃO PORTAR** — a subida
já passa 16/16, não existe pose de agachamento com as mãos no chão, e o
portão não teria o que medir durante a subida (as mãos nunca tocam o chão
nela). Portar "como rota" exigiria primeiro **inventar** a rota na ROSE —
isto é trabalho de planejador (S2h), não um porte de mecanismo. Este
documento regista o planejador como o mecanismo das transições contínuas e
marca a subida assistida como decisão em aberto, não como mecanismo
confirmado.

### 5.5 Câmera ≠ pose — e o corte de olhar

[FATO] Trocas de enquadramento acontecem sem nenhuma mudança corporal (spec
§1.2): a ROSE deve trocar de câmera sem tocar na pose. Critério: trocar a
câmera no meio de um loop e verificar que pose, apoios e fase da oscilação
permanecem idênticos.

[FATO] O olhar para trás (~180°) é impossível por torção — o corte N2 é o
dispositivo do produto (CONTROL_INTERFACE_DESIGN.md §1.4): em `rear`, ciclo
de 20 s, corte entre 9 s e 13 s (4 s), lente a 0,45 m na frente do rosto, FOV
55°. É **corte duro** (a lente salta e volta, sem travelling) e **só de
câmera** — o corpo não sente o corte. [FATO] Estado atual no código: o corte automático N2 está **DESLIGADO** por decisão do dono na rodada 4 do S25 (`sex_positions.gd:220–227` — `cut_active` fica sempre falso e o mecanismo fica dormente para um gatilho explícito futuro; `camera_overlay.gd:33,113`). O N2 é o dispositivo do desenho, não do build atual. A estimativa medida do olhar nas
referências é giro de cabeça + torção de tronco, não torção cervical de
~180°: o rosto em 3/4 dá yaw cabeça-vs-pelve ~120–150° (central ~135°),
composto de torção do tronco ~30–45° + yaw da cabeça ~70–90° + leve
inclinação (spec §2.15.5).

---

## 6. Toque e tecido mole — o corpo sob contato

Esta seção cobre o **comportamento do corpo sob contato**. As affordances
(`docs/AFFORDANCES.md`) cobrem **como o jogador inicia e configura o
contato** (as formas, os ícones, a linha de limite, a remoção dos botões
E/D) — aqui não se repete nada disso.

### 6.1 O ponto de contato acompanha o segmento

[FIXO] **O ponto de contato segue o segmento que toca** (spec §1.1, padrão
de contato dominante em todas as referências). A falha a evitar é o ponto
fixo no mundo enquanto o corpo oscila — que produz penetração, perda de
contato ou vibração. Critério: em oscilação, o ponto de contato desloca-se
com o segmento com atraso indetectável a 1 fps.

[FATO] Os casos: peça↔quadril, mão↔peça, mão↔cabeça, mãos do parceiro↔
quadril. A pegada de fixação das mãos do parceiro no quadril viaja com o
quadril — as mãos não ficam fixas no mundo (spec §2.4.4: duas mãos segurando
o quadril/nádegas de forma contínua por ~23 s, posição praticamente fixa,
com microajustes que acompanham a oscilação do quadril; somem do quadro
junto com a peça na retirada).

### 6.2 Os regimes de contato — não um estado único

[FIXO] O contato tem regimes distintos, cada um com resposta própria da peça
(spec §3.4):

1. **Pulsado com oclusão cíclica** — a peça some/reaparece por oclusão sem
   afastamento; ritmo legível por contagem de picos.
2. **Contínuo com deformação por pressão** — as nádegas achatam-se/alargam-se
   e retornam, em fase com o movimento; sem perda de contato (spec §2.2.4:
   o contato é contínuo com deformação cíclica, não pulsado com perda — o que
   varia é a **pressão**, lida pela deformação das nádegas e pelo
   deslocamento do quadril).
3. **Mantido com profundidade variável** — a cabeça oscila; a profundidade
   varia; os olhos são inversamente correlacionados com a profundidade.
4. **Mediado pelas mãos** — alterna com o oral por cortes duros.
5. **Contínuo com ciclo parcial sem perda** — a peça nunca sai por completo
   até a retirada ou o fim do vídeo.

[FATO] Perda de contato por regime: oclusão cíclica sem afastamento;
nunca; afastamento real com reaproximação lenta de 1–2 s; só por
corte/edição; retirada como evento de estado (§3.4).

### 6.3 Deformação por pressão — o que é medido

[FATO] Deformação por pressão (spec §6, G24 — parcialmente resolvido):
largura aparente varia ciclicamente **~11–13% da largura local** (11–13% a
~0,8 Hz num trecho traseiro; 10,8% a 1,41 Hz noutro); deformação local de
silhueta no ponto de contato **≤ ~7% da largura local** (mediana ~5%). A
divisão entre escala (perspectiva) e espalhamento lateral segue
[NÃO OBSERVÁVEL] numa única vista 2D. Sem escala em mm nas referências.

[FATO] Checagem com o dent atual: o cap do dent da sonda R5 (21 mm ≈ 19% da
largura da nádega da BUBUROSTO, ~110 mm) é compatível em ordem de grandeza
com a variação cíclica total, mas **sem confirmação de indentação localizada
dessa profundidade** — o dent segue como escolha de implementação, não valor
medido (spec §6, G24).

[FIXO] O tecido mole deforma sob pressão e se recupera — a deformação é
**cíclica e travada ao ciclo de contato**, não permanente. A largura aparente
varia com o ciclo; a indentação local é pequena (≤~7%) face à variação total
(~11–13%).

[FATO] O que o código tem hoje: `hip_contact.gd` — um contato independente
por lado, com mola por lado (ganho 230, amortecimento 18) e peso travado em
[−0,12, 1]; pressão 0,72→1,0 com o arraste; escreve os morphs
`contact_left`/`contact_right` (`hip_contact.gd:43–53`). O driver analítico
de pressão por lado vive em `_hand_dent` (`adult_interaction.gd:2142`), que
alimenta `hip_contact.driver_press` (:2208–2221). Os morphs de pressão do
peito são `breast_press_l`/`breast_press_r` e os de cisalhamento
`breast_shear_l`/`breast_shear_r`/`glute_shear_l`/`glute_shear_r`
(`adult_interaction.gd:194–196`).

### 6.4 Movimento secundário — segue com atraso e se acomoda

[FIXO] **O tecido mole do peito e do quadril tem movimento secundário: segue
o movimento com atraso e se acomoda** — não é rígido com o esqueleto, nem
independente dele.

[FATO] Os casos medidos:

- **Balanço do peito** (spec §2.14.3): ~1,75 Hz, centroide ±5% da altura do
  quadro; o tecido justo segue o corpo com lag zero, mas o balanço em si é
  movimento secundário do tecido — ver §4.3.
- **Rolamento da pelve** (spec §2.5.4): inclinação do contorno superior
  ~3–5° (lado direito mais baixo) como traço estático + balanço travado ao
  ciclo que **inverte a inclinação nos extremos** no regime de alta
  intensidade; balanço lateral ~1,5% da largura do quadro na frequência do
  ciclo; **alongamento vertical de ~30% na aproximação** (razão de aspecto
  da massa visível ~1,6 com o quadril mais afastado → ~1,1 com o quadril
  mais próximo; largura quase constante ±10%, altura visível +80%).
- **Balanço das bolas travado ao vaivém** (spec §2.27.2): a borda inferior
  desce ~31 px na retirada e sobe na inserção, travada ao ciclo de 0,6 Hz —
  descida ~13 quadros (0,54 s), subida ~10 quadros (0,42 s), embaixo ~17
  quadros por ciclo. É balanço, não contração (§7.1).
- **Abertura que se conforma ao diâmetro local** (spec §2.25.2): a fenda
  (~30–35 px) abre para oval (~45–47 px, ~1,5×) **antes do contato** (em
  parte porque as mãos espalham as nádegas), estica ao máximo na glande
  (~60+ px, ~2×) e fecha parcialmente ao redor da haste (~40 px — a haste é
  mais fina que a glande). A abertura nunca é atravessada nem fica aberta
  num buraco fixo — ela é uma fenda que se deforma. As mãos do parceiro
  pressionam/espalham as nádegas e ajudam a abrir a abertura antes do
  contato — um mecanismo secundário de abertura (mãos → nádegas → abertura).

[FATO] **Sucção como canal de fase** (spec §2.24.2): a bochecha **afunda
visivelmente quando ela puxa para trás** (concavidade clara ao redor da boca,
boca puxada para dentro ao redor da haste) e fica **cheia/neutra** na posição
funda — a bochecha alterna entre cheia (fundo) e afundada (recuada) a cada
ciclo. É um canal de expressão acoplado à fase do ciclo oral, não ao fluido
(não há evento de fluido). O ciclo é assimétrico: recuo lento (~1 s) e
empurrão rápido (~0,3–0,4 s), período ~2,07–2,1 s (~0,48 Hz).

[FATO] O que o código tem hoje: `_chest_jiggle` (`adult_interaction.gd:1986`)
— o balanço dos seios segue o vaivém e a lambida, composto com repouso,
volume do toque e respiração. [FIXO] O alvo é o comportamento desta seção
(deformação cíclica travada ao ciclo + movimento secundário com atraso e
acomodação), não só a amplitude do balanço.

### 6.5 Pegada — fixação vs. deslizamento

[FATO] Há dois modos de pegada nas referências, e não se confundem (spec
§2.11.4, §2.7.4, §3.4):

- **Fixação:** as mãos seguram e pressionam; quem se move é a peça. A
  pegada na zona do peito é fixa — comparação ampliada da mão em fase baixa e fase
  alta: mesma posição, mesma curvatura dos dedos, sem abertura ou fechamento
  mensurável. As mãos **seguram e pressionam**; a compressão fecha o sulco
  ao redor da peça. É o modo fixação (manter a peça no eixo), não o modo
  deslizamento. O que as referências **não** mostram é a variação de pressão
  (abrir/fechar mais): a pegada é uma só, fixa, do início ao fim — a variação
  de aperto por lado é trabalho sem referência de variação nestas referências.
- **Deslizamento lento:** a mão dela na peça desliza ao longo da haste em
  ciclos lentos e suaves — um ciclo completo sobe-desce em **~1,5 s**
  (consistente com o período de ~1,8 s ±0,2 s já registrado), independente da
  oscilação da cabeça e dos eventos de fluido. A pegada é um "power frouxo" —
  dedos enrolados em torno da haste com curvatura rasa, sem fechar o punho ao
  redor do dorso; a curvatura varia levemente com a posição do deslizamento
  (mais enrolada junto à glande, mais estendida no meio da haste), **não com
  a intensidade ou o clímax**. A pegada **não muda de tipo em nenhum
  momento**; não há aperto/soltura legível com a intensidade, a batida ou o
  fluido. A mão entra quando a peça se alinha (a mão toma a peça e a fixa no
  eixo para a boca trabalhar) e **não solta mais** (presente em todos os
  quadros de s 13 a s 66).

[FIXO] A pegada da mão é um **estado com persistência própria**,
independente do ciclo boca↔peça — se a mão soltar junto com a boca, o quadro
da pausa pré-clímax não é reproduzível (spec §2.7.4, [HIPÓTESE]).

### 6.6 O tapa — o canal de impulso

[FATO] O tapa é um **gesto de impulso**, diferente do dent de pressão
sustentada (spec §2.8.10; CONTROL_INTERFACE_DESIGN.md §2.6, Q8 — referência
respondida 2026-12-07): dois tapas (contatos 18,25–18,29 s e 19,71–19,75 s);
a mão entra pela base do quadro, palma espalmada sobre a nádega, dedos juntos
apontando para cima-esquerda, e levanta imediatamente após o contato — **não
há apoio nem deslizamento; o contato dura 2 quadros, 0,08 s**. Blur de
impacto de 1–2 quadros ~0,71–0,75 s após cada contato, **só na nádega
atingida** (unilateral — os blurs de pico de ciclo são bilaterais). **Marca
vermelha em forma de impressão da mão** a partir de 19,04 s, unilateral, que
persiste até o fade (~51 s) sem desaparecer. **Reação no mesmo quadro do
primeiro impacto** (boca passa a "o", dois corações surgem no espelho).
**Ritmo acelera após os tapas** (intervalos ~0,9 s antes → ~0,55 s em 25–30 s → ~0,45 s em 30–36 s);
a causalidade com os tapas é [INTERPRETAÇÃO] (pode ser também a subida
pré-clímax); os intervalos são [FATO]. O tapa **não muda a gramática** do
evento de fluido: o fluido continua depositado, sem jato aéreo — o tapa é um
canal de impulso (golpe + resposta do tecido + reação), não um canal de
fluido.

[FIXO] O tapa entra no modelo como gesto de impulso do usuário sobre o corpo
dela — golpe + impulso de contato + resposta do tecido + reação (a escada
como consequência, não como comando). Não é pressão sustentada, não é dent.

---

## 7. O que as referências NÃO mostram

[FIXO] Dizer plainly onde não há evidência, em vez de preencher a lacuna.
Cada item abaixo é ausência medida ou lacuna explícita do spec (§6) — não
opinião.

### 7.1 Pulso da peça e contração das bolas no clímax — não se confirmam

[FATO] A hipótese de que o evento de fluido tem um pulso visível da haste e uma
contração distinta das bolas **não se confirma nas referências** (spec
§1.4.1, nota transversal 2026-12-08; §2.26.3, §2.27.2–§2.27.3; §6, G23):

- **A haste não pulsa:** a largura da haste é constante 74–76 px durante
  todo o evento de fluido numa referência oral; noutra referência traseira,
  as medidas de diâmetro variam só com a fase do vaivém, sem espessamento
  rítmico independente; numa terceira, a ponta medida a fps nativo mostra um
  **degrau único** de largura (~−11,8% entre janelas limpas), **sem
  oscilação em fase com os jatos** — o desenho da ponta é pixel-idêntico
  entre os intervalos, com os pulsos entre eles.
- **As bolas balançam com o vaivém, sem contração própria:** na única
  referência com as bolas visíveis, a borda inferior delas desce ~31 px na
  retirada e sobe na inserção, travada ao ciclo de 0,6 Hz, sem evento
  distinto de subida/aperto e sem encolhimento mensurável. Nas outras duas
  referências do mesmo grupo, as bolas não são visíveis e o pulso é
  [NÃO OBSERVÁVEL] (numa delas, a peça nem aparece).

[FIXO] **O pulso da haste e a contração das bolas no clímax NÃO são
comportamentos de referência** — não há um evento de "pulsar + contrair"
para animar. O que há para animar é o **balanço das bolas travado ao vaivém**
e o **crescimento do fluido** (gradual ou em ondas). O rig da peça facilita a
contração das bolas (osso dedicado) — isto é suporte para o balanço/aperto
das bolas no vaivém, **não** evidência de que as bolas contraem no clímax; e
o pulso não é facilitado diretamente (sem shape key de pulso nem osso de
pulso; o modificador de onda do modelo não transfere para o Godot).

### 7.2 Alternância literal das nádegas — não se confirma

[FATO] A leitura "uma sobe enquanto a outra desce" **não se confirma** (spec
§2.5.4, §2.15.3): o topo da nádega esquerda e da direita movem-se
**juntos** (correlação **+0,98–1,00**, atraso 0 quadros em todas as janelas
medidas; +0,979 na seção estacionária de outra referência; +0,88 no vídeo
inteiro) — **não há oscilação vertical em anti-fase**. O que há é o
**rolamento da massa (~3–5°) + balanço lateral ~1,5% + alongamento vertical
~30%** — como rotação da pelve, não duas alturas. Ver §6.4.

### 7.3 Pós-clímax — sem referência

[FATO] **Nenhuma referência mostra retorno a neutro, afastamento ou
relaxamento após o clímax** (spec §1.9): close estático pós-clímax e
créditos; retomada imediata do contato sem limpeza; estado estático com
escorrimento até o fade; termina em contato, no auge dos marcadores; cortes
para o próximo segmento; fluido persiste até o fim do arquivo. **O que a
ROSE fizer depois do clímax é decisão de produto sem referência nestas
referências** (spec §5).

### 7.4 Respiração — sem ciclo independente observável

[FATO] **Nenhum ciclo respiratório independente do movimento principal foi
observável em nenhuma referência** (spec §1.8): a respiração está sobreposta
ao ciclo de contato; o tronco nunca mostra um ciclo independente da oscilação
da cabeça/quadril. O balanço de ~1,75 Hz da referência de roupas é
**balanço, não respiração** (§4.3). Se a ROSE quiser respiração visível, ela
tem de ser um **canal próprio**, porque as referências não isolam um. As
referências usam a face e marcadores gráficos como canais de estado no lugar
da respiração.

### 7.5 Clímax feminino — nenhum visível

[FATO] A fps nativo, **nenhum espasmo, contração ou tremor corporal é
visível** nos trechos de fluido medidos — só a face reage (e, num caso, a
cabeça recua/desce). Nenhuma referência mostra clímax feminino distinto;
todos os "clímax" são ejaculação do ponto de vista (spec §6, G3). Registrar
como inexistente nestas referências, salvo medição de micro-movimento <1–2 px
(fora do alcance das resoluções).

### 7.6 Outras lacunas explícitas

[FATO] (spec §6)

- **Áudio (G1) — a maior lacuna restante:** trilhas existem em 13 das 28
  referências e não foram ouvidas; 15 referências não têm áudio. Nada sobre
  vocalização, falas ou sincronia som↔movimento pode ser afirmado.
- **Origem do fluido traseiro com a peça fora (G26):** nenhum quadro mostra
  a origem — [NÃO OBSERVÁVEL] se é dela ou resíduo da peça.
- **Mecanismo interno do zíper e caminho das alças do sutiã:** [NÃO
  OBSERVÁVEL] — não inventar (§4.2).
- **Profundidade exata de inserção numa referência pixelizada:** [NÃO
  OBSERVÁVEL] — só o comprimento visível fora do corpo e a posição do
  quadril (spec §2.4.4).
- **Intumescimento/lubrificação numa referência de loop estacionário:**
  [NÃO OBSERVÁVEL] (spec §2.2.4).
- **Apoios fora de quadro** (braços, pernas, mãos, pés): decisão de
  produto/convenção por pose, não medição (G4).
- **Se a mão livre segue o ciclo:** em nenhuma referência o gesto da mão
  livre segue o ciclo do contato — cada gesto tem lógica própria (spec
  §1.10).
- **Duração/número de pulsos dos jatos fora da referência oral principal:**
  resolvido para a principal (4 pulsos); nas outras, nenhum jato em voo
  capturado nas janelas medidas (G8).

---

## 8. Atrito no contato

[Diretriz do dono, 2026-12-08 13:52] Medir o atrito da peça nos locais da
personagem é necessário — sem isso, as interações não fazem sentido. Cada
local tem um perfil de atrito diferente, e o atrito é o que dá a sensação de
resistência e de contato real — ele alimenta a resposta do corpo e a reação.

Esta seção especifica o comportamento do atrito. A honestidade primeiro: as
referências **não medem nenhum coeficiente de atrito**. O que elas dão são
**assinaturas indiretas** de resistência (§8.2) e **limites do que não
existe** (§8.5). Todo número de atrito a implementar é [A VERIFICAR] —
especificação de comportamento a medir/definir, não fato medido.

### 8.1 O que é o atrito no contato

[FIXO] O atrito no contato é a resistência tangencial ao deslizamento
relativo entre duas superfícies em contato, e depende de três entradas —
nenhuma delas é uma constante do material sozinha:

1. **Pressão normal** — quanto as superfícies são pressionadas uma contra a
   outra. Sem pressão normal não há atrito: é a pressão que "liga" o atrito.
   No corpo, a pressão normal vem do contato mantido (a peça pressionada
   contra a superfície, a mão apertando, o tecido justo contra a pele) e da
   deformação do tecido mole (§6.3) — a superfície deformada envolve o
   objeto e aumenta a área de contato.
2. **Superfície/local** — cada local tem um perfil diferente: a pele da
   nádega, a abertura, a boca, o peito, a mão. O perfil de um local é a
   combinação da sua geometria (plana, curva, fenda que se abre), da sua
   deformabilidade (tecido mole que cede e se conforma — §6.4) e do seu
   estado (seco, com fluido, com saliva).
3. **Velocidade relativa** — a velocidade do deslizamento entre as
   superfícies. O atrito estático segura sem deslizamento (a pegada que não
   escorrega, a mão que não desliza no encosto); o atrito dinâmico resiste
   ao deslizamento em curso (a mão que desliza ao longo da haste, a peça que
   escorrega na pele até a abertura). A transição entre segurar e deslizar
   é o comportamento — não um número.

[FIXO] O atrito **não** é um coeficiente único do produto. É um **perfil por
local e por estado**, com pelo menos dois regimes (segurar / deslizar) e uma
transição entre eles. Um só número global — para todos os locais, em todos os
estados — contradiz a diretriz do dono e as assinaturas das referências.

[FATO] O que o código tem hoje: **não existe nenhum modelo de atrito para o
contato peça↔corpo.** Busca por `friction` em `gameplay/` e `rig/` no HEAD
verificado: zero ocorrências. O contato hoje é feito por molas de agarramento
(`core.apply_grip`, `adult_interaction.gd:1906–1915`) e por uma força central
na pelve de 18 N × `opens` (`:1915`) — sem termo tangencial de resistência
ao deslizamento. O único atrito que existe no código é **de tecido, não de
corpo**: `cloth/material_profile.gd:8` (`friction:=.5`, faixa 0–0,95),
aplicado no solucionador de tecido (`cloth/xpbd.gd:319,327–328` — o
deslizamento tangencial é amortecido pelo atrito do material), e os perfis de
tecido do laboratório (`direct/fabric_profile.gd:22`, `friction:=.52`;
presets: `direct/fabrics/silk.tres` 0,21 (seda), `direct/fabrics/heavy_cotton.tres` 0,65 (algodão pesado), `direct/fabrics/stretch.tres` 0,71 (stretch)). [FIXO] Estes valores
são parâmetros de **tecido** — não devem ser reutilizados como atrito de
contato corpo↔peça sem medição (Apêndice A, A14).

### 8.2 O que as referências mostram sobre resistência — as assinaturas

[FATO] Nenhuma referência mede atrito. O que elas mostram são assinaturas de
resistência — comportamentos que só existem porque há atrito, ou que mudam
quando a resistência muda. Cada assinatura é citada com a sua seção de
origem; nenhuma vira coeficiente.

**Assinatura 1 — a resistência é encaixe, não tempo** (spec §2.5.11). A peça
grossa mantém a fenda aberta e fica visível nela; a fina some. O tempo do
ciclo não fica mais lento com a grossura (avanço ≈ retirada em todos os
trechos). [INTERPRETAÇÃO] A resistência que a grossura cria é **normal**
(abre e mantém aberta a fenda — aumenta a pressão normal e a área de
contato), não **tangencial** (não atrasa o deslizamento). Para o atrito: a
grossura entra no perfil pelo lado da pressão normal e da conformação da
abertura (§6.4), não como um freio no avanço.

**Assinatura 2 — o avanço lento é transitório de degrau, não atrito
permanente** (spec §2.5.11, adendo). Quando a magnitude dá um degrau para
cima, o avanço começa lento (~1,8× o estacionário) e facilita em ~8–10 s.
[FIXO] Isto é o transitório de adaptação — **não** é "peça maior = mais
atrito para sempre" (o estacionário é independente do tamanho, §3.5). Para o
atrito: se houver um estado de "adaptação" no perfil, ele é **transitório**
(~8–10 s após um degrau de magnitude) e volta ao estacionário — não é uma
propriedade permanente da peça maior.

**Assinatura 3 — a lubrificação visível não marca a mudança de ritmo** (spec
§2.5.11, adendo). O fluido (lubrificação visível) aparece tarde (~18,7 s);
os ciclos rápidos já existem antes dele, e a aceleração acontece com o fluido
já presente. **Lubrificação visível e ritmo são canais separados.** [FIXO]
Não condicionar a facilitação do avanço ao fluido visível (§3.5). Para o
atrito: as referências **não resolvem** se a lubrificação baixa o atrito — a
adaptação acontece sem fluido visível (Apêndice A, A13). O estado "lubrificado"
existe como canal (o fluido está presente ou não, §3.1), mas o seu efeito
sobre o atrito é [A VERIFICAR], não fato medido.

**Assinatura 4 — a peça escorrega na pele até a abertura** (spec §2.5.10,
regra de não-clipping). O contato com a pele empurra a peça ao longo da
superfície (deslizamento tangencial) em direção à abertura, e ela se
alinha/entra quando chega lá — nunca atravessa a pele. [FIXO] O contato
peça↔pele tem um **regime de deslizamento tangencial guiado**: a peça segue
a superfície até a abertura, em vez de penetrar. Isto exige atrito dinâmico
baixo o bastante para o deslizamento acontecer — e é a única assinatura das
referências que fixa uma direção do atrito (deslizar, não agarrar) num local
(a pele da nádega, na entrada).

**Assinatura 5 — a mão desliza devagar ao longo da haste** (spec §2.7.4). Um
ciclo completo sobe-desce em ~1,5 s (~1,8 s ±0,2 s), independente da oscilação
da cabeça e dos eventos de fluido; a pegada é frouxa, a curvatura varia com a
posição do deslizamento (mais enrolada junto à glande, mais estendida no meio
da haste), **não com a intensidade ou o clímax**; a pegada não muda de tipo
em nenhum momento. [INTERPRETAÇÃO] O deslizamento da mão é um regime de
**atrito dinâmico estável e lento** — a mão nem agarra a ponto de travar
(não há ponto fixo) nem escorrega livre (o movimento é lento e controlado,
~1,5–1,8 s por ciclo). A pegada frouxa é o meio-termo: pressão normal baixa
o bastante para deslizar, alta o bastante para manter o contato.

**Assinatura 6 — a sucção é resistência direcional** (spec §2.24.2–§2.24.3).
A bochecha afunda na retirada (sucção) e fica cheia na posição funda; o
ciclo é assimétrico — recuo lento (~1 s), empurrão rápido (~0,3–0,4 s).
[INTERPRETAÇÃO] O ciclo oral tem **resistência dependente da direção**: a
retirada custa mais que a entrada. Isto é consistente com sucção (pressão
negativa na retirada) somada ao atrito — mas o spec atribui o achado à
sucção, não ao atrito. Registar como resistência direcional observada, sem
atribuir fração ao atrito (Apêndice A, A12).

**Assinatura 7 — o tecido justo não desliza sobre o corpo** (spec §2.14.3).
O decote estica (a abertura muda de forma) em vez de o tecido deslizar — e o
ponto do V segue o corpo com lag zero (correlação +0,953, lag 0). [FIXO] O
contato tecido-justo↔pele é **regime de segurar (atrito estático)**: o tecido
acompanha o corpo sem deslizamento relativo. É o oposto da assinatura 4 —
mesma física, regime oposto, local diferente.

**Assinatura 8 — pegadas que seguram sem deslizar** (spec §2.2.4, §2.11.4,
§2.4.4). Mãos no encosto: contato contínuo e sem soltura por 28,8 s, sem
deslizamento, reposicionamento ou troca de mão. Pegada na zona do peito: fixa, sem
abrir/fechar com o ciclo — as mãos seguram e pressionam, quem se move é a
peça. Mãos do parceiro no quadril: viajam com o quadril, sem deslizar sobre
ele. [FIXO] Estes são regimes de **segurar**: pressão normal alta, velocidade
relativa zero, sem deslizamento — o atrito estático sustenta a pegada.

**Assinatura 9 — o tapa não desliza** (spec §2.8.10). O contato dura 2
quadros (0,08 s), sem apoio nem deslizamento — a mão levanta imediatamente
após o contato. [FIXO] O tapa é impulso, não atrito sustentado (§6.6): não há
regime de deslizamento a modelar no tapa — há um pico de pressão normal
instantâneo e a resposta do tecido.

### 8.3 Como o atrito varia por local e por estado — especificação a definir

[FIXO] O perfil de atrito é **por local e por estado**. A tabela abaixo é a
especificação do que cada local precisa — os valores são [A VERIFICAR]
(Apêndice A, A11–A12); o que é [FIXO] é a **estrutura** (que locais existem,
que regimes cada um tem, e o que muda com o estado).

| Local | Regime dominante | O que muda com o estado |
|---|---|---|
| **Pele da nádega (entrada)** | Deslizar tangencial guiado até a abertura (§8.2, assinatura 4) | A pressão normal sobe com a grossura (a fenda abre e envolve — §6.4); o estado seco/lubrificado é [A VERIFICAR] |
| **Abertura** | Conformação ao diâmetro local (§6.4: fenda ~30–35 px → oval ~45–47 px → ~60+ px na glande → ~40 px na haste) | A resistência escala com a grossura (encaixe, §8.2 assinatura 1); a adaptação é transitória ~8–10 s após degrau de magnitude (§8.2, assinatura 2) |
| **Boca** | Deslizar com sucção direcional (§8.2, assinatura 6); a boca abre exatamente no tamanho da peça (§1.5) | A abertura da boca é dirigida pela grossura (até o máximo); além do máximo, a inserção é limitada — a resistência vira limite, não atrito |
| **Peito (contato entre os seios)** | Segurar — pegada fixa, a peça move-se entre os seios (§8.2, assinatura 8); o sulco fecha ao redor da haste por compressão | A compressão das mãos define a pressão normal; o sulco abre/fecha sutilmente com a posição da peça |
| **Mão↔peça** | Deslizar lento e estável, ~1,5–1,8 s por ciclo (§8.2, assinatura 5) | A curvatura da pegada varia com a posição do deslizamento, não com a intensidade — o perfil não muda com a escada |
| **Mão↔encosto / mão↔quadril** | Segurar — sem deslizamento (§8.2, assinatura 8) | A pegada é apoio/ancoragem; não há regime de deslizamento a modelar |
| **Tecido justo↔pele** | Segurar — lag zero, sem deslizamento relativo (§8.2, assinatura 7) | O decote estica em vez de deslizar; o atrito estático sustenta o acompanhamento |

[FIXO] **O estado "lubrificado" é um estado do perfil, não um número.**
Quando o fluido está presente (§3.1 — aparecer/persistir/limpar/reaparecer),
o perfil do local muda de estado (seco → com fluido). **Como** muda — quanto
baixa a resistência tangencial, se baixa — é [A VERIFICAR] (Apêndice A,
A13): as referências mostram o fluido presente e mostram a adaptação, mas
não mostram o fluido a causar a adaptação.

[FIXO] **A grossura entra no atrito pela pressão normal, não como freio.**
Peça mais grossa = abertura maior = mais superfície em contato = mais
pressão normal = mais resistência total — mas **não** avanço mais lento no
estacionário (§8.2, assinatura 1). Implementar a grossura como aumento de
pressão normal e de área de contato; nunca como multiplicador de tempo de
avanço.

### 8.4 Como o atrito se conecta com a deformação e com a escada

[FIXO] O atrito alimenta a resposta do corpo e a reação — nesta ordem, sem
atalhos:

1. **Atrito → deformação (§6.3).** A pressão normal do contato deforma o
   tecido mole (o dent por lado, a abertura que se conforma ao diâmetro
   local, a fenda que abre com a grossura). A deformação é a leitura visível
   da pressão normal — e a pressão normal é a entrada do atrito. Sem
   deformação medida, não há pressão normal para o atrito usar.
2. **Deformação → magnitude do estímulo (§2.1).** A grossura que abre a
   fenda e a abertura é a mesma grossura que entra no driver da escada como
   segundo eixo (comprimento + grossura). O atrito não alimenta a escada
   diretamente — alimenta-a **através** da magnitude: a resistência que se
   sente é a grossura a trabalhar contra o tecido, e é a grossura que a
   escada lê.
3. **Magnitude → escada (§2.2).** A escada progride por degraus de magnitude
   e intensidade acumulada — nunca pelo evento de fluido (§2.4) e nunca por
   um relógio. O atrito não é um driver da escada; é o mecanismo físico que
   faz a magnitude ser sentida como resistência no contato.

[FIXO] **O atrito não chaveia a expressão.** Como o fluido (§2.4), o atrito
não é um gatilho de estágio da escada e não é um gatilho de fala. A escada lê
magnitude + intensidade acumulada; o atrito é o que torna a magnitude
tangível no contato — a sensação de resistência e de contato real — não um
canal de expressão próprio.

[FATO] A cadeia que as referências sustentam, sem inventar elos: grossura
medida (§2.5.11) → abertura que se conforma ao diâmetro local (§2.25.2) →
escada que escala com a magnitude (§2.5.2). O elo "atrito" entre a grossura e
a sensação é a diretriz do dono — a sua existência como mecanismo é
[FIXO] por decisão; os seus valores são [A VERIFICAR].

### 8.5 O que as referências NÃO mostram sobre atrito

[FIXO] Dizer plainly — nenhum número de atrito neste documento é medido.
Tudo o que segue é ausência, não lacuna a preencher com estimativa:

- **Nenhum coeficiente de atrito** — estático ou dinâmico — foi medido em
  nenhuma referência, em nenhum local. Não existe "o atrito da pele é X"
  nas referências. Qualquer número que a implementação usar é [AUTORIA] com
  medição a confirmar, ou [A VERIFICAR] (Apêndice A, A11).
- **Nenhum perfil de atrito por local** foi medido. A tabela da §8.3 é
  estrutura de especificação (que locais, que regimes), não medição. A
  diferença entre locais é diretriz do dono + assinaturas qualitativas —
  não há série medida por local para calibrar (Apêndice A, A12).
- **Se a lubrificação baixa o atrito — não resolvido.** A adaptação do ritmo
  (~8–10 s) acontece antes do fluido visível (~18,7 s) e sem ele; os ciclos
  rápidos já existem antes do fluido. As referências não mostram o fluido a
  causar a adaptação — mostram os dois canais separados (Apêndice A, A13).
- **A fração do atrito na resistência direcional da sucção — não
  resolvida.** A assimetria do ciclo oral (recuo lento, empurrão rápido) é
  atribuída à sucção no spec (§2.24.2–§2.24.3); quanto dela é atrito é
  [NÃO OBSERVÁVEL] (Apêndice A, A12).
- **Atrito do tecido sobre a pele fora do caso justo — não mostrado.** A
  única referência de tecido↔pele é o tecido justo que **não** desliza
  (§8.2, assinatura 7). Tecido solto a deslizar sobre a pele não aparece
  em nenhuma referência.
- **Resistência da roupa a ser puxada (zíper, botões) — não medida como
  atrito.** O zíper tem perfil de velocidade (lento-rápido-lento, §4.2) e o
  desabotoar tem dois tempos — mas nenhum dos dois é medido como força ou
  resistência. Não converter o perfil de velocidade do zíper num coeficiente
  de atrito.

[FIXO] **Método para resolver os [A VERIFICAR] do atrito** (não inventar
números): medir no aparelho (S25) e na sonda — (i) a força tangencial
necessária para deslizar a peça na entrada, por grossura, em estado seco vs.
com fluido presente; (ii) o tempo de deslizamento da mão ao longo da haste
por pressão de pegada; (iii) a assimetria recuo/empurrão no ciclo oral por
estado. Até lá, os perfis da §8.3 são estrutura sem valores — a implementação
não deve fixar coeficientes "plausíveis" sem os registar como [AUTORIA] com
medição pendente.

---

## 9. Sequenciamento e o que este documento não decide

[FATO] **Anatomia/clipping antes do toon; visão raio-X é trabalho futuro**
(decisão do dono, 2026-12-08): a sequência é reshape para as proporções da
§1, modelar a abertura, fazer a boca abrir exatamente no tamanho da peça,
impor zero clipping (§1.5) e construir a visão raio-X — com o toon aplicado
depois, sobre o corpo corrigido.

[FATO] A visão raio-X nas referências (spec §2.16.2, §2.18.2, §2.17.3): o
canal mostrado como no vídeo — a peça dentro dele; janela oval sobre o
quadril mostrando o canal em corte de perfil; a janela surge no meio do
clipe (fade-in ~0,5 s). É trabalho futuro (fase de features), não da
refatoração atual. A ROSE não tem pose de quatro — a referência traseira de
quatro é referência de pose para uma futura pose.

[FATO] O que este documento **não** decide (vai para os documentos próprios):

- **Diálogo, afeição e tesão** — CONTROL_INTERFACE_DESIGN.md §4/§6: o
  mecanismo de conversa lê a escada (§2); nenhuma fala é chaveada pelo
  fluido (§2.4); a afeição é um número único que decide os desbloqueios; o
  tesão é da personagem, sobe em proporção à afeição e pode subir mais que
  ela com magnitude alta; tesão muito alto desbloqueia cenas surpresa
  (iniciativa dela, detalhe de autoria). Os limiares numéricos não foram
  fixados.
- **Oferta de pose** — CONTROL_INTERFACE_DESIGN.md §4.6: quando o usuário
  agarra e move ela de um jeito que parece tentar deixá-la numa posição, ela
  pergunta por legenda se quer que ela fique naquela posição — mas só quando
  a personagem já tem bastante afeto na barra (§6.3); se aceitar,
  ocorre a transição normal com o **fade** (§5.1); se recusar/não responder,
  nada muda. A detecção de intenção de pose é trabalho novo.
- **Joystick/câmera** — CONTROL_INTERFACE_DESIGN.md §8.2: órbita por
  joystick na estação; o botão do canto superior direito passa a ser "voltar
  à visão padrão". Os limites da órbita são critério a fixar na
  implementação.
- **Pós-clímax** — decisão de produto sem referência (§7.3).

---

## Apêndice A — Pontos [A VERIFICAR]

| # | Ponto | O que falta |
|---|---|---|
| A1 | A cópia do spec no checkout está desatualizada | `docs/phase-2-2/VIDEO_REPRODUCTION_SPEC.md` tem 3.311 linhas (instantâneo antigo); as citações deste documento referem-se à cópia de trabalho de 7.295 linhas em `~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md`. Confirmar qual é a cópia canónica e refrescar a do checkout — este documento não a alterou. |
| A2 | Baselines P-1/P-2 — medir a malha inteira | A baseline R5 (n=72) e o elipsóide do código subestimam a largura real da pele; o delta verdadeiro fica no extremo inferior de +20–28% ou menor. Firmar com medição da malha inteira antes do reshape. |
| A3 | P-3 — divergência elipsóide vs. AABB | O elipsóide do código dá separação ±38,9 mm (razão 1,39); a AABB da sonda dá 124 mm (razão 0,88). O spec usa a sonda como referência da forma visível; confirmar qual geometria o reshape visa. |
| A4 | P-5–P-9 — sem baseline autorada | Não há números autorados para rosto/ombros/cabelo. Medir na malha (cintura, ombros, cabeça, cabelo) antes do reshape para firmar os deltas. |
| A5 | P-10 — medida única | Óculos/rosto 1,14 é uma só medição (um quadro frontal). Confirmar com segunda medição antes de fixar como alvo. |
| A6 | "Subida assistida" — conflito com o escopo decidido | O escopo do porte do mecanismo de subida assistida pelas mãos conclui **NÃO PORTAR** (`hand-rise-port/HAND_RISE_PORT_SCOPE.md`, 2026-12-06). O planejador (S2h) é o mecanismo confirmado das transições contínuas (§5.4). Confirmar se alguma subida assistida é querida ou se o planejador é o único mecanismo. |
| A7 | Blend de câmera de 2,4 s — existe, como taxa | O blend vive em `sex_positions.gd:57` (`const BLEND:=2.4`), usado em `:216–218` e `:236` — não no `gameplay.gd`. A constante é uma taxa (`move_toward(blend,1.,dt*BLEND)` → blend completo em ~0,42 s), não uma duração de 2,4 s. Confirmar a duração real do blend de câmera. |
| A8 | Amplitudes do balanço — frações do quadro | As amplitudes da §4.3 (centroide ±5%, ponto do V 14,8%, decote 18,8%) são frações do quadro, não unidades do corpo. A conversão para a implementação do balanço/tecido não está definida. |
| A9 | Q-1 cintura/quadril intrínseco — [NÃO OBSERVÁVEL] | A estimativa ~0,6–0,8 do spec é premissa (câmera ~0,5–1,0 m atrás do quadril), não medida. Não é alvo; não estimar além dela. |
| A10 | Pose de medição na malha — não definida | O spec exige alvos intrínsecos e validação na suíte postural inteira, mas não define a pose de medição na malha. A pose neutra em pé da §1.2 é proposta deste documento — confirmar antes do reshape. |
| A11 | **Nenhum coeficiente de atrito medido** | Nenhuma referência mede atrito estático ou dinâmico, em nenhum local. Todos os valores de atrito da §8 são especificação a definir — medir no aparelho/sonda pelo método da §8.5 antes de fixar números. |
| A12 | **Perfil de atrito por local — sem série medida** | A tabela da §8.3 é estrutura (locais e regimes), não calibração. A diferença entre locais e a fração do atrito na resistência direcional da sucção são [NÃO OBSERVÁVEL] nas referências. |
| A13 | **Lubrificação baixa o atrito? — não resolvido** | A adaptação do ritmo precede o fluido visível; os canais são separados (spec §2.5.11). O efeito do estado lubrificado sobre o atrito é [A VERIFICAR], não fato. |
| A14 | **Atrito de tecido ≠ atrito de corpo** | Os valores de atrito que existem no código (`cloth/material_profile.gd:8`, `friction:=.5`; `direct/fabric_profile.gd:22`, `friction:=.52`; presets seda 0,21 / algodão 0,65 / stretch 0,71) são parâmetros de tecido. Não os reutilizar como atrito de contato corpo↔peça sem medição. |

## Apêndice B — Índice de fontes

| Assunto | Fonte principal |
|---|---|
| Proporções, regra de não-clipping | Spec §2.5.10; confirmação P-1 §2.15.1 |
| Escada de reação, magnitude bidimensional | Spec §2.5.2, §2.5.3, §2.5.11; §2.10.5–§2.10.6 (paralelo oral); §1.3, §3.1 |
| Gramática do fluido, caminhos do clímax | Spec §1.4, §1.4.1, §1.5, §1.6, §3.2, §3.3; §2.26–§2.28 (crescimento/ondas) |
| Roupa, regra some/permanece | Spec §2.11.4, §2.12.4, §2.20.3 |
| Física de roupas | Spec §2.14.3 |
| Transições (fade, sutil, corte, planejador) | Spec §2.16.3, §2.20.6, §1.2; `r6-logs/R6P5_3_COUPLING.md` §4; `hand-rise-port/HAND_RISE_PORT_SCOPE.md` |
| Toque, deformação, pegada, tapa, sucção | Spec §1.1, §1.10, §3.4, §6 (G24), §2.2.4, §2.4.4, §2.5.4, §2.7.4, §2.8.10, §2.11.4, §2.24.2, §2.25.2–§2.25.3, §2.27.2 |
| Atrito (assinaturas e limites) | Spec §2.5.10 (deslizamento tangencial), §2.5.11 (resistência/encaixe, adaptação, lubrificação), §2.7.4 (deslizamento da mão), §2.14.3 (tecido que não desliza), §2.24.2–§2.24.3 (sucção direcional), §2.2.4/§2.4.4/§2.11.4 (pegadas que seguram), §2.8.10 (tapa) |
| O que não há | Spec §1.8, §1.9, §6 (G1, G3, G8, G23, G26); §2.26.3, §2.27.2–§2.27.3 (pulso/bolas) |
| Diálogo, afeição, tesão, oferta de pose, câmera | CONTROL_INTERFACE_DESIGN.md §4, §4.6, §6, §8 |
| Código verificado (HEAD `3de8d84`) | `gameplay/gameplay.gd:70–72,213,299` (fade); `gameplay/adult_interaction.gd:104–105,194–196,219,342,692,1445,1906–1915,1986,2026,2142,2208–2221` (satisfação, fluido, morphs, jiggle, reações, dent); `gameplay/hip_contact.gd:43–53` (mola por lado); `cloth/material_profile.gd:8`, `cloth/xpbd.gd:319,327–328` (atrito de tecido) |
