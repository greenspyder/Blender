# ROSE 1.4.10 — Roadmap orientado por referências de vídeo

Status: **planejamento e auditoria, atualizado em 2026-12-04 com o estado real da Fase 2.2 — R0, R1 e R2 concluídas, R3 em andamento.** A Fase 3 não começou. Este documento está no repositório (`docs/roadmap/` na branch `rose/buburosto-phase-2-2-refinement`, commit `c5c75b4`, empurrado para o remoto em 2026-12-04).

| | |
|---|---|
| Repositório | `greenspyder/Blender` |
| Branch | `rose/buburosto-phase-2-2-refinement` (HEAD `3f6f607`, empurrada para o remoto em 2026-12-04) |
| Baseline da fase | `5802b16a6c809e783c8920ce2d5dcc06bd31a9b3` |
| Motor | Godot `4.7.2.stable.official.ed1daf0bf` |
| Personagem prioritária | BUBUROSTO |
| Fase atual | Phase 2.2 — BUBUROSTO Postural & Interaction Refinement |
| Diagnóstico de partida | `phase-2-2/DIAGNOSIS_2_2.md` (13 seções + apêndice) |
| Análise de vídeos | `phase-2-2/video-analysis.md` (943 linhas, V1–V9) |
| Auditoria de repositório | `phase-2-2/repo-audit.md` (866 linhas, 19 seções) |
| Decisões pendentes | `phase-2-2/DECISIONS_D1_D5.md` (D1–D5) |
| Referência de prone | `phase-2-2/PRONE_REFERENCE.md` + `prone-reference.jpg` |
| Aparelho de referência | Samsung Galaxy S25 |

## Atualização 2026-12-04 — estado da Fase 2.2

- **R0, R1 e R2 concluídas; R3 em andamento; R4/R5/R6/R7 pendentes.** Branch `rose/buburosto-phase-2-2-refinement` criada a partir de `5802b16a`, 16 commits acima da baseline (8 da R1, 4 da R2, 4 de documentação), HEAD `3f6f607`, empurrada para o remoto.
- **D1–D5 todas decididas por Lucas em 2026-12-04** (D1 joelhos, D2 correção na peça, D3 (c)+(d), D4 oral, D5 botão desabilitado). Ver §8.1.
- **V4 confirma D1 (joelhos)** — a "divergência V4 vs. D1" da primeira versão estava errada e foi corrigida; ver §1 V4 e §1.10 item 6.
- **Varredura em fps nativo (2026-12-04):** V3 com 4 pulsos de jato medidos; peça sem reação observável no clímax (R4-S8); frequências por regime (R4-S9); ciclo da peça com quadril quase parado em prone (R5-C6). Ver §6.1.
- **Varredura de medição (2026-12-05):** lacunas G21, G16, G22+G18, G12+G15, G24, G23+G7 fechadas (áudio G1 fora por decisão do usuário). **V6-B ~3,0 Hz, C ~1,6 Hz, D ~2,78 Hz** (G21 — não há um único "~2 Hz"); **V5 quadril por trecho** (T1 ~1,03 s, T2 parado, T3 ~1,37 s, T4-close 0,50 s, T5/T6 deriva lenta — sem "~1,0 Hz constante" do quadril); **V8 pausa sem oscilação periódica** (patamar + recuo); **V5-T2 onset ~18,7 s**; **V6-E2 onset ~440,2 s** com filetes finos em voo (única gramática aérea de V6); **V6-A5 sem depósito** — [NÃO OBSERVÁVEL] a 360p; **expressão em dois regimes** (snap 1–3 q vs. rampa 0,6–1,0 s — R4-S3); **V8 sem travamento boca↔quadril, V7 com travamento em lag zero** (G15); **deformação aparente ~11–13%** da largura local (G24); **ponta de V3 com degrau único de −11,8%** através de P1, sem pulsação rítmica (G23); **marca abdominal de V1: anel oval estático** (G7 — desenho, não fluido; espiral vs. anel [NÃO OBSERVÁVEL]). Ver §6.1 e a spec §§6–7 (itens 25–33).
- **Sandbox S2 entregue** (merge `ca6021d`): modelo de carga, estratégia de quadril, faixas por perfil; ajoelhar 3/8 ordem-dependente — não portar ainda. O porte para a ROSE entra como refinamento da R3/R5, quando o código chegar.
- **Limite da R3 orientado por Lucas:** não implementar na ROSE o que o Claude Code fará no sandbox — mecanismo de ajoelhar/levantar, contato com CCD e modelo de carga ficam fora da R3; a R3 cobre só o específico da ROSE.

## O que este documento é — e o que não é

O objetivo não é reproduzir poses estáticas. É reproduzir a experiência
observada nos vídeos: posturas e suas características, transições naturais,
orientação e movimentação de tronco/quadril/pernas/braços/cabeça,
apoios/equilíbrio/distribuição de peso, comportamento físico durante as
interações, alinhamento entre personagem e objetos interativos, contato
físico consistente sem atravessamentos ou movimentos artificiais, respostas
corporais e recuperação após manipulações, continuidade, estabilidade e
naturalidade.

O roadmap é orientado pelo resultado final desejado (os vídeos), com o
estado real do repositório como ponto de partida. Onde os vídeos não
cobrem algo — e há um buraco grande nisso, §1.10 — o documento diz
explicitamente, em vez de inventar.

Método: os vídeos foram analisados quadro a quadro a partir de contact
sheets de 12 quadros (`phase-2-2/video-refs/v1-sheet.jpg … v9-sheet.jpg`),
com mapeamento V1–V9 confirmado por `ffprobe` (durações medidas 136,9 /
28,8 / 93,6 / 27,4 / 100,3 / 457,5 / 66,9 / 52,5 / 49,7 s). Nenhum ângulo,
altura, amplitude ou velocidade foi medido por fotogrametria: todos os
valores qualitativos abaixo são estimativas visuais 2D sem escala. Onde um
critério verificável é proposto, ele vem com a incerteza e o método de
medição no projeto. **Nenhuma estimativa desta análise é especificação
fechada.**

Convenção: (a) **fatos observáveis** = o que os quadros mostram;
(b) **interpretações prováveis** = leitura plausível; (c) **hipóteses
técnicas** = propostas a validar; (d) **confirmações necessárias** = o que
falta decidir ou medir. "Oral" é tratado como **zona de interação**, não
como pose: ocorre sobre `low_front` (frontal) ou sobre `rear`/`prone`
conforme o enquadramento.

---

## 1. Análise individual dos vídeos

### V1 — Duas personagens, em pé curvada + interação frontal com o tronco (136,9 s)

**Arquivo:** `49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4`
· 546×720 @ 60 fps · Autoria visível: `@Hothot841` · Cenário: beco urbano
noturno.

**(a) Fatos observáveis.** Duas personagens. A (foco, capuz preto com
orelhas de gato, meias listradas) permanece **em pé, curvada para a
frente** durante toda a duração: tronco inclinado ~45–70° da vertical
(estimativa), joelhos levemente flexionados, **mãos apoiadas nas próprias
coxas/joelhos**, pés plantados no chão, afastamento próximo à largura dos
ombros. A câmera **alterna por corte** entre vista traseira (quadril como
ponto mais alto) e vista frontal de três-quartos (tronco exposto, rosto
visível, olhos semicerrados, boca entreaberta). Na segunda metade, B se
posiciona **à frente de A**, com as mãos no quadril/abdômen de A e o rosto
próximo ao tronco de A. A mantém a curvatura e as mãos nas coxas. Não há
plano de recuperação (A não volta à postura ereta em cena).

**(b) Interpretações prováveis.** A curvatura é uma **pose mantida**, não um
movimento: a oscilação é pequena e rítmica, centrada no quadril, com o
tronco como massa que acompanha. O contato de B produz as reações faciais
de A; A não inicia contato com as mãos. A troca traseira↔frontal é
**decisão de câmera**, não transição corporal.

**(c) Hipóteses técnicas.** Pose-base: `stand_lean` (em pé curvada, mãos nas
coxas) vista por trás + `chest_close` (tronco frontal próximo) como **dois
enquadramentos da mesma pose**, não duas poses. Se a ROSE trocar de pose
para trocar de câmera, o desenho está errado: o que muda é a câmera, o
corpo fica. Apoios: pés no chão (único apoio de peso) + mãos nas próprias
coxas (apoio secundário). Atuador: quadril (flexão/extensão rítmica de
pequena amplitude) + coluna torácica acompanhando. A segunda personagem
está fora do escopo de personagem única da ROSE; o equivalente jogável é
a **peça interativa** ocupando o papel de B (contato no quadril/abdômen/
tronco), o que exige que a peça tenha um ponto de contato móvel que
acompanhe a oscilação do quadril sem atravessar o corpo. Reação facial:
olhos semicerrados, boca entreaberta, rubor — camada de expressão acoplada
à intensidade do contato, não à pose.

**(d) Confirmações necessárias.** Ângulo exato tronco/quadril de
`stand_lean` na ROSE hoje vs. o do vídeo (sonda: pitch do tronco da
referência vs. físico). Se as mãos nas coxas são apoio com transferência
de peso ou apenas repouso visual. Como a peça deve se comportar quando a
câmera é frontal (`chest_close`) — decisão de produto (D2).

**Critérios verificáveis.** Tronco em `stand_lean`: pitch ~45–70° da
vertical, estável ±5° durante a oscilação. Quadril: ponto mais alto do
corpo; pelve estável ±3 cm durante o loop. Mãos: contato contínuo com as
coxas, sem deslizamento nem flutuação. Oscilação: periódica, centrada no
quadril; tronco e cabeça acompanham sem atraso visível. Corte de câmera:
trocar traseira↔frontal não altera pose, apoios nem fase da oscilação.

**Mapeamento ROSE.** Existe: `stand_lean` + `chest_close` (enquadramento
frontal). Não existe: segunda personagem interativa. Exige do contato:
peça com ponto móvel no quadril/abdômen acompanhando a oscilação. Exige
de transição: nenhuma corporal — só corte de câmera.

### V2 — Inclinada sobre cadeira, vista traseira, loop curto (28,8 s)

**Arquivo:** `77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4`
· 868×720 @ 30 fps · Cenário: interior escuro, cadeira de encosto alto.

**(a) Fatos observáveis.** Uma personagem, cabelo preto preso com laço rosa,
meias longas pretas. **Uma única tomada, câmera fixa**, vista traseira de
três-quartos, os 28,8 s inteiros — os 12 quadros são praticamente
idênticos. Tronco inclinado para a frente, **mãos segurando o topo do
encosto da cadeira** (dedos visíveis sobre o encosto), tronco inclinado para a frente sobre o encosto, quadril e coxas sobre o assento, joelhos bastante flexionados; pés fora do enquadramento. (Correção 2026-12-04: a personagem está **sentada/ajoelhada sobre o assento da cadeira, de frente para o encosto** — as formas pálidas alongadas na borda esquerda, lidas antes como pernas dela, são as pernas do parceiro em POV; a hipótese "pernas estendidas para trás" é refutada.) Oscilação rítmica de
pequena amplitude centrada no quadril; as mãos **não soltam o encosto**;
a cabeça permanece virada de lado. Não há entrada na pose, saída dela,
troca de câmera ou segundo personagem visível (o parceiro/peça aparece
apenas como massa clara na borda esquerda).

**(b) Interpretações prováveis.** É um **loop de pose mantida**, não uma
cena com arco: 29 s de um único ciclo repetido. O encosto da cadeira é o
**apoio principal do tronco** (braços estendidos, mãos agarradas), não um
assento: o peso está distribuído entre mãos/encosto e pernas.

**(c) Hipóteses técnicas.** Pose-base: variante de `chair` que **não
existe** na ROSE: `chair` hoje é sentada (assento sob pelve/coxas). Aqui a
cadeira é usada como **apoio frontal para o tronco inclinado** (mãos no
encosto, tronco horizontal, pelve sem assento). É uma pose nova ou uma
variante de apoio de `chair`/`stand_lean` — decidir na especificação
(N3). Apoios: mãos no encosto (apoio de peso, com pegada) + pernas em
extensão parcial atrás. O encosto precisa ser um corpo estático com altura
e posição conhecidas para o IK das mãos ter alvo. Atuador: quadril,
oscilação de pequena amplitude; braços em extensão quase isométrica.
Contato: a peça entra por trás; o quadril oscila em torno do ponto de
contato. Exige que o ponto de contato da peça **acompanhe a pelve** e que
a pelve não derive — o diagnóstico já registra deriva de `rear` (5,0 cm
em x e 5,1 cm em z em 600 quadros); este vídeo é o caso de teste mais
simples para travar essa deriva, porque a câmera é fixa e a pose é única.

**(d) Confirmações necessárias.** Os pés tocam o chão ou estão suspensos?
Não visível — decide se as pernas são apoio ou massa pendurada. Altura do
encosto em relação à pelve e distância horizontal tronco–encosto (não
extraível sem escala). Se a variante entra como pose nova ou variante de
`chair` (N3).

**Critérios verificáveis.** Tronco próximo da horizontal (±10°), estável
durante o loop. Mãos: pegada contínua no topo do encosto, sem
deslizamento. Quadril: oscilação periódica de pequena amplitude, sem
deriva líquida em 30 s (pelve x/z: amplitude e posição média inicial vs.
final). Pernas: joelhos com flexão leve constante; pés — a confirmar.

**Mapeamento ROSE.** Existe (parcial): `chair` — mas só como sentada; a
variante de apoio frontal **não existe**. Exige do contato: ponto de
contato da peça acompanhando a pelve em oscilação; trava de deriva da
pelve (caso de teste mínimo). Exige de transição: nenhuma visível.

### V3 — Ruiva, POV frontal, oral + apresentação do tronco (93,6 s)

**Arquivo:** `c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4`
· 720×720 @ 30 fps · Autoria: PeachyPop34 · Cenário: quarto rosa.

**(a) Fatos observáveis.** Uma personagem, ruiva, laço azul grande, sardas.
**POV em primeira pessoa, câmera fixa frontal**, do início ao fim. Quadro
1: apenas a peça em POV contra o quarto vazio. A partir do quadro 2 ela
está presente, **de frente para a câmera, tronco ereto ou levemente
inclinado para a frente**, com o tronco apresentado em direção à câmera
(próximo à lente nos quadros 3–4). A cabeça se aproxima e se afasta da
câmera em movimento rítmico; as mãos aparecem junto à peça em alguns
quadros (quadro 2). Os olhos olham para a câmera na maior parte do tempo;
boca entreaberta; expressões variam. O enquadramento corta o corpo na
altura do tronco/quadril: **nada abaixo do tronco é visível**. Quadros
finais: close do rosto, olhos fechados; último quadro é tela de Patreon.

**(b) Interpretações prováveis.** A personagem está ajoelhada ou sentada de
frente para o POV, mas a postura inferior é **inferência, não fato**. A
apresentação do tronco em direção à câmera é um gesto ativo (ela empurra
o tronco para a lente), não apenas proximidade de câmera. A variação de
expressão está sincronizada com a intensidade do contato, funcionando como
o principal indicador de estado da cena.

**(c) Hipóteses técnicas.** Pose-base: `low_front` frontal (ajoelhada de
frente para o POV) com **zona oral ativa**. O tronco apresentado é
`chest_close` como gesto sobreposto (inclinação do tronco para a câmera),
não uma troca de pose. Apoios: desconhecidos (fora de quadro) — hipótese
de trabalho: joelhos no chão + tronco ereto; sem evidência visual, a
especificação não pode fixar os apoios (registrar como parâmetro livre,
N6). Contato: peça em POV com eixo aproximadamente horizontal em direção
ao rosto; a cabeça se move ao longo do eixo da peça (aproximação/
afastamento), não a peça em direção à cabeça. Exige: alinhamento contínuo
boca↔eixo da peça; limite de profundidade de aproximação; mãos da
personagem como contato secundário na peça (quadro 2), com pegada que
acompanha o movimento da cabeça. Câmera: POV fixo a altura do rosto
ajoelhado — a altura da câmera define a altura da cabeça; na ROSE, isso
é a altura do alvo da cabeça em `low_front`, que precisa ser um
parâmetro, não um acidente de enquadramento.

**(d) Confirmações necessárias.** Postura inferior (ajoelhada? sentada? em
pé curvada?) — **não observável**; decidir por convenção de produto (N6).
Profundidade e velocidade da aproximação da cabeça (medição pendente por
análise quadro a quadro). Se a apresentação do tronco é gesto do jogador
ou autônoma (decisão de produto).

**Critérios verificáveis.** Alinhamento: eixo boca–peça mantido durante a
aproximação; desvio lateral abaixo de tolerância a definir. Profundidade:
aproximação máxima sem interpenetração visível cabeça–peça. Tronco: gesto
de apresentação = inclinação para a frente a partir do ereto, reversível.
Expressão: olhos/boca variam com a intensidade do contato.

**Mapeamento ROSE.** Existe: `low_front` (frontal) + zona oral;
`chest_close` como gesto sobreposto. Não existe: nada de pose — mas os
**apoios inferiores não são especificáveis** por este vídeo. Exige do
contato: alinhamento boca–eixo da peça; limite de profundidade; mão
secundária na peça. Exige de transição: entrada da personagem em quadro
(corte, não transição corporal).

### V4 — Prone na cama, ALVO de prone (27,4 s)

**Arquivo:** `9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4`
· 800×590 @ 20 fps, sem áudio · Cenário: cama branca, lençol; gorro de
Papai Noel ao lado da cabeça. **É a mesma cena da `prone-reference.jpg`**
(confirmado visualmente: mesma personagem, mesma cama, mesmo gorro,
mesma composição). Este vídeo é o alvo visual canônico de prone da Fase
2.2.

**(a) Fatos observáveis.** Uma personagem, cabelo castanho curto, **deitada
de bruços sobre a cama** em todos os 12 quadros. Corpo **horizontal**: tronco estendido, rosto virado de lado (olhando para a câmera/esquerda),
**braços estendidos para a frente junto à cabeça**, mãos espalmadas no
lençol; **coxas descendo em ângulo acentuado do quadril até os joelhos apoiados na cama, canelas estendidas para trás sobre a cama a partir dos joelhos**, pés fora do enquadramento ou na
borda. **Quadril como ponto mais alto do corpo**; peito apoiado na cama;
nádegas elevadas em relação ao peito. Não há enrolamento ou dobra de
quadril em nenhum quadro. A peça entra por trás, em
eixo aproximadamente horizontal, alinhada ao quadril. Movimento rítmico
de pequena amplitude: o quadril oscila verticalmente de forma sutil; o
tronco permanece apoiado; a cabeça permanece virada de lado, com
expressão variando. A câmera é **fixa, lateral-traseira, levemente
elevada**, sem corte e sem movimento durante os 27,4 s. Não há entrada na
pose nem saída dela no vídeo.

**(b) Interpretações prováveis.** O apoio é **nos joelhos e no peito** (joelhos na cama sustentando o quadril, peito apoiado, mãos ancorando o lençol): as coxas descem em ângulo acentuado do quadril até os joelhos — é isso que permite
o tronco horizontal com o quadril elevado sem que o corpo role ou dobre.
A oscilação do quadril é **pequena e vertical**, não um vaivém horizontal
grande: o movimento é absorvido pela flexão lombar e pela deformação do
lençol, não por deslocamento do corpo inteiro.

**(c) Hipóteses técnicas.** Pose-base: `prone` — o alvo da D1. Contraste
direto com o estado atual medido no diagnóstico: pelve 0,446–0,459 m nas
transições (`chest_close→prone`, `low_front→prone`) com o corpo dobrado,
vs. pelve 0,177 m na prone direta (dentro da faixa do teste, mas sem
demonstrar o elevado). O vídeo mostra **quadril elevado + tronco
horizontal + corpo estendido** simultaneamente — os três juntos, não um de
cada vez. Apoios: joelhos apoiados na superfície sustentando o quadril, peito apoiado; braços
estendidos para a frente com as mãos no lençol (apoio secundário,
estabiliza o ombro e impede rolamento lateral); canelas estendidas para trás a partir dos joelhos.
Sem os joelhos como apoio, o alvo elevado é inalcançável
só por referência (diagnóstico H-P0-2) — este vídeo é a evidência visual
de que o apoio nos joelhos é parte da pose, não um detalhe. Articulações
ativas: lombar (flexão/extensão sutil que produz a oscilação do quadril);
quadril flexionado (coxas em ângulo acentuado, joelhos na cama); ombros em
flexão à frente (~180°, braços estendidos); cervical com rotação lateral
mantida (rosto de lado). Contato: peça em eixo horizontal traseiro,
alinhada ao quadril elevado; o ponto de contato acompanha a oscilação
vertical do quadril. Regiões de colisão críticas: nádegas/quadril ↔ peça;
joelhos ↔ cama; peito ↔ cama. Estabilidade: o corpo não deriva lateralmente
nem gira sobre o eixo longitudinal — a cabeça virada de lado e os braços
estendidos funcionam como estabilizadores anti-rolamento.

**(d) Confirmações necessárias.** **D1 — apoio decidido em 2026-12-04 (joelhos); valores-alvo medidos na R2** (pelve 0,400 m, tronco −0,493, joelho 108°). Resta a ancoragem de cadeia fechada que faz os joelhos carregarem o peso de fato (na R2 eles pairam ~0,10 m). O vídeo mostra
*que* o quadril está elevado, não *quanto* em metros nem *sobre o quê*.
Altura do quadril em relação ao peito (diferença vertical peito↔quadril)
— não extraível sem escala; medir no projeto com a BUBUROSTO como
referência de proporção (usar `leg` como unidade, como o diagnóstico
faz). Como a personagem **chega** a prone e como **sai**: as transições
`chest_close→prone` e `low_front→prone` continuam sendo o problema medido
e este vídeo não as cobre.

**Critérios verificáveis.** Tronco horizontal (±10° do plano da cama) ao
longo de toda a pose. Quadril: ponto mais alto do corpo; pelve acima do
peito (diferença a quantificar em `leg`). Extensão: tronco estendido, coxas em ângulo acentuado do quadril até os joelhos (joelho ~108°), canelas estendidas para trás sobre a cama; sem enrolamento. (Correção 2026-12-04: a primeira versão dizia joelho ~0–10° — errado; o joelho flexionado é o que sustenta o quadril.) Braços: estendidos para
a frente, mãos no lençol, sem flutuação. Rolamento: sem rotação lateral do
tronco durante a oscilação. Contato peça: eixo horizontal traseiro; sem
penetração visível peça↔quadril; sem teletransporte. Deriva: sem
deslocamento líquido do corpo em 27 s.

**Mapeamento ROSE.** **R2 concluída em 2026-12-04:** o alvo visual foi atingido — causa raiz era o giro `Rx(−90°)` autorado para a Rosé (frente −Z) deitando a BUBUROSTO (frente +Z) de costas; corrigido espelhando o giro por rig. Prone direto: pelve 0,45–0,47 m, tronco −0,25 a −0,39, `peito_up` −0,57 a −0,73; suíte própria da BUBUROSTO 0/0 (8 falhas com o código antigo revertido). Limitação: joelhos pairam ~0,10 m sem carregar peso. Não existe: transição de entrada que preserve a extensão em todos os casos (prone de retorno ainda falha no teste da Rosé — ver §3.2). Exige do contato: ponto de contato da peça acompanhando a oscilação
vertical do quadril; colisão quadril↔peça sem penetração; apoio
nos joelhos e no peito (joelhos↔cama, peito↔cama). Exige de transição: entrada em prone (não
coberta pelo vídeo) e saída (`prone→stand_lean`, que hoje se recupera
após assentar).

### V5 — De óculos, curvada em quatro apoios, POV traseiro (100,3 s)

**Arquivo:** `e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4`
· 2200×2200 @ 30 fps · Autoria: PeachyPop34 · Cenário: laboratório.

**(a) Fatos observáveis.** Uma personagem, cabelo castanho volumoso, óculos,
brincos de cereja, camisa branca. **POV traseiro em primeira pessoa,
câmera praticamente fixa**, enquadrando as costas/quadril da personagem e
o rosto dela virado por cima do ombro para a câmera. Postura: **curvada
sobre quatro apoios** — joelhos apoiados, tronco inclinado para a frente
(~45° da vertical, estimativa), quadril elevado e projetado para trás. A
cabeça está virada ~180° (rosto para trás, olhando para a câmera) durante
todo o vídeo. Os braços não são visíveis no POV traseiro. Movimento
rítmico de avanço/recuo do quadril em relação ao POV; o rosto permanece
apontado para a câmera.

**(b) Interpretações prováveis.** A torção cervical é um gesto mantido, não
um instante. O rosto voltado para a câmera durante `rear` é a solução de
enquadramento deste vídeo para o mesmo problema que V8 resolve com espelho
e V1/V7 com corte para close frontal.

**(c) Hipóteses técnicas.** Pose-base: `rear` (curvada, quadril para trás,
POV traseiro). A torção cervical (cabeça ~180° virada) é um **gesto
sobreposto** que exige pescoço com alcance de rotação suficiente e que não
quebre o alinhamento do tronco — na ROSE, verificar o limite de yaw
cervical da BUBUROSTO antes de prometer esse gesto (N2). Apoios: joelhos
no chão/superfície + mãos/antebraços à frente (hipótese — não visível). Se
as mãos não têm apoio, o tronco é sustentado só por joelhos + quadril, o
que muda o equilíbrio. Atuador: quadril (avanço/recuo rítmico) + lombar.
A cabeça é estabilizada em contra-rotação: enquanto o quadril oscila, o
rosto permanece apontado para a câmera — exige desacoplamento
cabeça↔tronco (o olhar não acompanha a oscilação). Contato: peça em POV
traseiro, eixo horizontal, alinhada ao quadril; o ponto de contato
acompanha o avanço/recuo do quadril. Sem deriva líquida do quadril em
relação ao POV. Câmera: POV traseiro fixo a altura do quadril — a altura
da câmera é o parâmetro que define o enquadramento; na ROSE, a câmera
traseira de `rear` deve mirar o quadril, não o centro do corpo.

**(d) Confirmações necessárias.** Posição dos braços/mãos (apoio à frente?
dobrados? fora de quadro?) — **não observável**; decidir por convenção
(N6). Amplitude do avanço/recuo do quadril e se há deriva líquida em 100
s. Alcance de rotação cervical da BUBUROSTO (a cabeça virada por cima do
ombro pode exceder o rig atual).

**Critérios verificáveis.** Tronco inclinado ~45° da vertical, estável;
quadril como ponto mais alto. Cabeça: yaw ~180° (rosto para trás) mantido
durante a oscilação do quadril. Quadril: oscilação periódica avanço/recuo
sem deriva líquida em 100 s. Apoios: joelhos em contato contínuo com a
superfície; mãos — a confirmar. Contato peça: eixo horizontal traseiro;
sem penetração; sem perda de alinhamento quando o quadril recua.

**Mapeamento ROSE.** Existe: `rear` (pose-base) + gesto de cabeça virada
(a validar no rig). Não existe: insert frontal (régua) — é linguagem de
câmera, não pose. Exige do contato: ponto de contato acompanhando o
avanço/recuo do quadril; alinhamento peça–quadril estável. Exige de
transição: nenhuma visível.

### V6 — Compilação (457,5 s): professora loira + supina de pernas para cima + oral

**Arquivo:** `69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4`
· 360×360 @ 50 fps · Autoria: PeachyPop34 · Cenário: sala de aula, depois
praia, depois interior escuro. **É uma compilação de cenas distintas** —
os segmentos são separados por cortes, não por transições corporais.

**Segmentação (grade extra de 1 quadro/30 s; limites com incerteza de
±30 s):** A ~0–150 s: professora loira de óculos, suéter vermelho: frontal
POV, apresentação do tronco + oral; expressões de surpresa → envolvimento.
B ~150–240 s: mesma personagem, planos traseiros aproximados do quadril
(curvada). C ~240–330 s: mesma personagem curvada de costas (saia),
virando o rosto para a câmera, sorrindo; gesto de mão. D ~330–390 s:
mesma personagem **supina, deitada de costas, pernas para cima** (joelhos
flexionados, pés no ar), frontal. E ~390–458 s: personagem de cabelo
escuro, óculos, oral em POV (duas peças em quadro em alguns momentos;
mão segurando).

**(a) Fatos observáveis.** A: câmera frontal, POV. Tronco apresentado para
a câmera, mãos próximas ao tronco; cabeça se aproxima/afasta da peça;
expressões marcadas. A personagem está sentada/ajoelhada atrás de uma
mesa (o móvel não é distinguível no enquadramento). B: planos traseiros
fechados no quadril curvado; pouca informação de pose. C: curvada de
costas com saia, tronco inclinado, quadril projetado para trás; ela
**vira o rosto por cima do ombro** e sorri para a câmera; uma das mãos
aparece em gesto próximo ao quadril. D: deitada de costas sobre superfície
clara (praia), **pernas elevadas e abertas, joelhos flexionados, pés no
ar**; tronco visível frontalmente; a peça aparece em POV central. A
personagem olha para a câmera por entre as pernas. Não há apoio sob as
pernas — elas são sustentadas no ar. E: oral em POV frontal; **duas peças
em quadro** em alguns momentos (uma central, uma lateral); uma mão segura
uma das peças; expressões de esforço/concentração.

**(b) Interpretações prováveis.** A compilação reutiliza a mesma personagem
em poses distintas sem mostrar nenhuma transição entre elas: cada segmento
é uma cena independente. O valor de referência é o **catálogo de poses**,
não a continuidade. O segmento D é o único vídeo do conjunto que mostra
uma pose **supina com pernas elevadas** — e o faz sem nenhum apoio visível
sob as pernas, sustentadas por esforço muscular (na animação, por desenho).
O segmento E é o único com **duas peças simultâneas** em quadro — fora do
escopo de peça única da ROSE.

**(c) Hipóteses técnicas.** Poses: A = `low_front` + `chest_close` (igual
a V3); B/C = `rear` / `stand_lean` (igual a V5/V1); **D = pose nova —
supina de pernas para cima**, sem equivalente na ROSE (não é `surface`,
que é deitada e está depreciada; não é `prone`); E = `low_front` oral.
D (supina pernas para cima) — exigências: pelve apoiada na superfície,
tronco supino, quadril flexionado ~90°+, joelhos flexionados, pés no ar
sem apoio; o peso do tronco está na superfície, o peso das pernas é
sustentado pela musculatura do quadril/abdômen — no Active Body, isso
exige torque de quadril mantido contra a gravidade, sem apoio externo. É
o inverso do problema de prone: aqui o desafio é **sustentar membros no
ar**, não apoiar o tronco. C: cabeça virada por cima do ombro com sorriso
— mesmo requisito cervical de V5, somado a expressão (sorriso como estado,
não reação). E: duas peças simultâneas — se for levado a sério, exige duas
instâncias de contato com alvos distintos (boca + mão). Hipótese: fora de
escopo da Fase 2.2; registrar como requisito futuro (N1/N4).

**(d) Confirmações necessárias.** Tempos exatos de corte entre segmentos
(medição pendente: detecção de cena). Segmento A: sentada ou ajoelhada
atrás da mesa? (não visível — igual a V3). Segmento D: ângulo de flexão
do quadril e dos joelhos; se os pés se apoiam em algo fora de quadro (não
parece — fundo de praia aberto). Se a pose supina de pernas para cima é
requisito da Fase 2.2 ou backlog (N1 — decisão de produto; não há menção
a ela no diagnóstico).

**Critérios verificáveis.** D — pelve: apoiada na superfície, sem deriva.
D — pernas: quadril flexionado, joelhos flexionados, pés no ar sem apoio
e sem queda progressiva (ângulos estáveis ao longo do segmento). D —
tronco: supino, cabeça visível entre as pernas, olhar para a câmera. A/C/E:
mesmos critérios de V3/V5 (alinhamento boca–peça; cabeça virada).

**Mapeamento ROSE.** Existe: `low_front`, `chest_close`, `rear`,
`stand_lean`. Não existe: **supina de pernas para cima** (pose nova,
segmento D); cena com duas peças simultâneas (segmento E). Exige do
contato: D — contato peça↔quadril supino com pernas elevadas (alinhamento
muda com a flexão do quadril); E — dois pontos de contato simultâneos
(futuro). Exige de transição: nenhuma entre segmentos (cortes).

### V7 — Cabelo roxo escuro, oral em POV, mão segurando (66,9 s)

**Arquivo:** `23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4`
· 720×720 @ 30 fps · Autoria: PeachyPop34 · Cenário: fundo escuro.

**(a) Fatos observáveis.** Uma personagem, cabelo roxo escuro preso, olhos
verdes, top roxo. **POV frontal, câmera fixa**, do início ao fim. Postura:
de frente para a câmera, tronco inclinado para a frente sobre a peça;
**uma das mãos segura a peça** (dedos fechados, unha roxa) durante quase
todo o vídeo; a outra mão não aparece. A cabeça se move ritmicamente ao
longo do eixo da peça (aproximação/afastamento); o tronco acompanha com
leve inclinação; os olhos olham para a câmera ou se fecham; expressões
variam com a intensidade. Quadro 6 (meio): **close do tronco** — o
enquadramento corta para o peito em primeiro plano, sem o rosto. É um
corte de câmera, não mudança de pose. Quadros finais: rosto em close,
olhos fechados; sem plano de recuperação.

**(b) Interpretações prováveis.** A mão segurando a peça é o **controle de
profundidade**: ela fixa a peça enquanto a cabeça se move — o movimento
relativo cabeça↔peça é produzido pela cabeça, com a mão como referência
estável. O close do tronco (quadro 6) tem a mesma função do gesto de
apresentação de V3: mostrar o tronco próximo à câmera como plano de
reação.

**(c) Hipóteses técnicas.** Pose-base: `low_front` oral frontal (igual a
V3), com a diferença central de que **a mão da personagem é um contato
ativo e contínuo na peça**. Exige: IK da mão com alvo na peça + pegada que
se mantém durante o movimento da cabeça (a mão não solta quando a cabeça
recua). Contato: três pontos simultâneos — boca↔peça (eixo), mão↔peça
(pegada), tronco↔câmera (apresentação). A mão e a boca movem-se em
coordenação: a mão guia, a boca segue. Se a mão for implementada como pose
estática, o movimento da cabeça vai parecer desconectado da peça. Câmera:
POV fixo; close do tronco é corte de câmera (troca de enquadramento sem
troca de pose — igual a V1).

**(d) Confirmações necessárias.** Onde está a segunda mão (apoio? fora de
quadro?) — não observável. A mão segura a peça o tempo todo ou solta em
algum momento? (nos 12 quadros, segura em todos os que a mostram).
Velocidade/frequência do movimento da cabeça — medir por análise quadro a
quadro (não feito).

**Critérios verificáveis.** Mão: pegada contínua na peça, sem deslizamento
nem soltura durante o ciclo. Boca: alinhamento com o eixo da peça durante
aproximação/afastamento. Tronco: inclinação para a frente estável, com
oscilação acoplada à cabeça. Corte de câmera: close do tronco não altera
pose nem fase do movimento.

**Mapeamento ROSE.** Existe: `low_front` + zona oral. Não existe: nada de
pose — mas a **mão ativa na peça** é um requisito de contato que a ROSE
precisa explicitar (N5: a mão é contato da personagem, não da peça). Exige
do contato: pegada mão↔peça com alvo móvel; alinhamento boca↔peça;
coordenação mão–cabeça. Exige de transição: nenhuma.

### V8 — Cabelo roxo, live no celular, curvada traseira com espelho (52,5 s)

**Arquivo:** `25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4`
· 732×720 @ 24 fps · Cenário: quarto, cama, espelho/painel ao fundo;
enquadramento de "live" (celular no início, texto "LIVE P.M 5:00" /
"REFRESH A.M 3:00 For 1Q35" sobreposto).

**(a) Fatos observáveis.** Quadros 1–2: **celular segurado por uma mão**,
tela mostrando a personagem de frente (cabelo roxo-azulado, roupa xadrez
verde/vermelha, apontando para a câmera). Quadros 3–12: **vista traseira**
da personagem curvada sobre a cama, com um **espelho/painel à direita
mostrando o rosto e o tronco dela de frente**, simultaneamente. Postura
(quadros 3–12): tronco inclinado para a frente sobre a cama, quadril
elevado e projetado para trás, pernas estendidas para trás com meias
longas escuras; braços estendidos à frente (não visíveis em detalhe —
presumivelmente apoiados na cama). A cabeça aparece **no espelho**, de
frente, com expressões variando (boca aberta, olhos semicerrados). Quadro
5 (meio): **uma mão toca o quadril/nádega** por um instante (mão de outro
agente, entrando pela esquerda do quadro). Nos demais quadros a mão não
aparece. Movimento: oscilação rítmica do quadril (avanço/recuo + leve
variação vertical); o tronco acompanha; o reflexo no espelho acompanha as
expressões. Quadro 7: close traseiro com motion blur do quadril
(movimento rápido). Quadros finais: sem plano de recuperação.

**(b) Interpretações prováveis.** O espelho é a **solução de
enquadramento** para mostrar o rosto enquanto o corpo está de costas — a
mesma necessidade que V5 resolve com a cabeça virada. Aqui a cabeça fica
alinhada ao tronco (sem torção) e o rosto é visto por reflexão. O celular
do início é moldura narrativa ("live"): a cena é apresentada como
transmissão. O texto sobreposto sugere interface de live, não elemento do
mundo. A mão do quadro 5 é contato de outro agente (equivalente ao papel
de B em V1): breve, pontual, no quadril.

**(c) Hipóteses técnicas.** Pose-base: `rear` (curvada sobre a cama,
quadril para trás) — variante com apoio na cama em vez de joelhos no chão;
ou `stand_lean` com apoio frontal na cama. A distinção joelhos-no-chão
vs. corpo-apoiado-na-cama não é resolvível pelos quadros (pernas
estendidas para trás, joelhos não visíveis com clareza). Espelho: na ROSE,
o equivalente funcional é uma **segunda câmera (face-cam) ou um espelho
renderizado** mostrando o rosto durante `rear`. Hipótese de implementação:
câmera secundária com enquadramento frontal do rosto, exibida como inset
ou como reflexão — decisão de produto e de custo (duas câmeras no S25).
Alternativa mais barata: o gesto de cabeça virada de V5/V6-C, que usa uma
só câmera (N2). Apoios: tronco apoiado na cama (mãos/antebraços à frente
— hipótese); pernas estendidas atrás, pés na cama ou fora dela (não
confirmado). Contato: mão externa breve no quadril (quadro 5) + peça por
trás (visível nos quadros 8–9, eixo horizontal traseiro). A mão externa
exige um ponto de contato **transitório** (entra, toca, sai) — diferente
do contato contínuo da peça. Movimento rápido: o blur do quadro 7 indica
pico de velocidade da oscilação do quadril — o sistema de contato precisa
acompanhar sem vibrar nem perder o alinhamento em picos de velocidade
(relacionado à proibição de "teletransporte/vibração" do adendo da Fase
2.2).

**(d) Confirmações necessárias.** Apoios exatos (joelhos? tronco na cama?
mãos onde?) — **não resolvível** pelos quadros. Se o espelho é requisito
(face-cam) ou se a cabeça virada (V5) é aceita como substituto — decisão
de produto com custo de performance no S25 (N2). A mão do quadro 5 é de
outro personagem ou da própria personagem (alcançando para trás)? Não
distinguível — muda o requisito (contato externo vs. IK do próprio braço).

**Critérios verificáveis.** Quadril: oscilação periódica sem deriva; pico
de velocidade sem perda de contato. Espelho/face-cam: rosto visível e
sincronizado com a pose durante `rear` (se adotado). Mão transitória:
contato breve no quadril sem penetração e sem deslocar a pose. Tronco:
inclinado, estável, sem rolamento lateral.

**Mapeamento ROSE.** Existe: `rear` (pose-base). Não existe: espelho/
face-cam simultânea ao `rear`; contato transitório de mão externa no
quadril. Exige do contato: ponto de contato da peça acompanhando
oscilação com pico de velocidade; contato transitório de mão. Exige de
transição: nenhuma (o vídeo começa na pose; o celular inicial é moldura).

### V9 — Cabelo verde, pixel-art, oral de perfil, mão na cabeça (49,7 s)

**Arquivo:** `c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4`
· 720×720 @ 25 fps · Cenário: fundo escuro com nuvens; parceiro visível
apenas como massa escura à esquerda.

**(a) Fatos observáveis.** Uma personagem, cabelo verde longo, **vista de
perfil** durante quase todo o vídeo (quadros 1–9). Corpo ereto/ajoelhado
de lado para a câmera; cabeça inclinada para trás (pescoço estendido,
queixo elevado); tronco ereto. **Uma mão escura (do parceiro) repousa
sobre o topo da cabeça dela** em todos os quadros de perfil — contato
contínuo, sem movimento visível da mão. A mão dela: quadros 1–4, **dedo
indicador levantado** (gesto); quadros 5–8, mão abaixada ao lado do corpo;
quadro 9, mão não visível. A cabeça se move ritmicamente (avanço/recuo em
perfil) ao longo do eixo horizontal da peça; o tronco acompanha com leve
balanço; olhos semicerrados/fechados; expressões variam. Quadros 10–11:
**corte para close frontal** do rosto (olhos fechados, corações ao redor,
expressão de reação). Quadro 12: tela escura (fim). Não há plano de
recuperação corporal.

**(b) Interpretações prováveis.** O perfil é o enquadramento que **mostra a
geometria do contato** (eixo horizontal, cabeça inclinada para trás, mão
na cabeça) com mais clareza que qualquer POV frontal: é o melhor vídeo do
conjunto para especificar alinhamento. A mão na cabeça é **guia/
estabilizador**, não força: ela repousa, não empurra visivelmente — a
cabeça se move por conta própria sob a mão. O dedo levantado é gesto de
personagem (comunicação), não parte da pose — mas mostra que a mão livre
tem gestos próprios durante o contato.

**(c) Hipóteses técnicas.** Pose-base: `low_front` oral em **perfil** (a
pose é a mesma de V3/V7; o que muda é a câmera: perfil lateral em vez de
POV frontal). Prova de que `low_front` oral precisa funcionar em **pelo
menos dois enquadramentos** (frontal e perfil) sem mudar a pose. Cabeça:
extensão cervical mantida (queixo elevado, rosto para cima) + movimento
rítmico ao longo do eixo da peça. Exige pescoço com extensão suficiente e
alvo de cabeça que se mova ao longo do eixo sem perder a extensão.
Contato mão–cabeça: ponto de contato contínuo no topo da cabeça, com a
mão acompanhando o movimento da cabeça (a mão não fica fixa no mundo
enquanto a cabeça oscila — ela viaja com a cabeça). É o mesmo padrão de
"ponto de contato que acompanha" exigido para a peça no quadril em V1/V2/
V5 — aqui aplicado à cabeça. Generalização: **todo contato mantido deve
acompanhar o segmento que toca**. Mão livre: gesto (dedo levantado) e
depois repouso — a mão livre tem estados próprios (gesto → repouso)
independentes do ciclo de contato. Câmera: perfil fixo + corte para close
frontal no final (igual a V1/V7: corte de câmera, não transição corporal).

**(d) Confirmações necessárias.** Postura inferior (ajoelhada? sentada?) —
**não visível** (o enquadramento corta abaixo do tronco na maior parte dos
quadros). A mão na cabeça pertence ao parceiro ou é um elemento de cena?
(forma escura, sem detalhe — assume-se parceiro). Amplitude do movimento
da cabeça em perfil — medir por análise quadro a quadro (não feito; o
perfil é o melhor ângulo para medi-la).

**Critérios verificáveis.** Eixo: cabeça move-se ao longo do eixo
horizontal da peça, sem desvio vertical sistemático. Pescoço: extensão
mantida (queixo elevado) durante todo o ciclo. Mão na cabeça: contato
contínuo no topo da cabeça, acompanhando o movimento, sem penetração no
cabelo/crânio. Perfil ↔ frontal: mesma pose nos dois enquadramentos; só
a câmera muda.

**Mapeamento ROSE.** Existe: `low_front` + zona oral. Não existe: nada de
pose — mas o **perfil como enquadramento de referência** para validar
alinhamento é um requisito de teste (o POV frontal esconde desvios de eixo
que o perfil revela). Exige do contato: ponto de contato mão↔cabeça que
acompanha a cabeça; alinhamento boca↔peça em eixo horizontal; mão livre
com gestos. Exige de transição: nenhuma.

### 1.10 Conclusões transversais dos vídeos

1. **Nenhum vídeo mostra uma transição corporal completa.** Todos começam
   na pose, ou cortam entre poses/ângulos. As transições que a Fase 2.2
   precisa corrigir (`chest_close→prone`, `low_front→prone`,
   `prone→stand_lean`) **não têm referência nestes vídeos** — a
   especificação de transição terá de vir de decisão de produto e de
   medição no projeto, não daqui. Este é o maior buraco de evidência do
   conjunto.
2. **O padrão de contato dominante é um só:** ponto de contato que acompanha
   o segmento que toca (peça↔quadril em V1/V2/V4/V5/V8; mão↔peça em V7;
   mão↔cabeça em V9). A falha a evitar é o ponto fixo no mundo enquanto o
   corpo oscila — que produz penetração, perda de contato ou vibração.
   Generalização: **todo contato mantido deve acompanhar o segmento que
   toca.**
3. **Câmera ≠ pose.** Em V1, V3, V5, V6, V7 e V9, trocas de enquadramento
   (traseira↔frontal, POV↔close, perfil↔frontal) acontecem sem nenhuma
   mudança corporal. A ROSE deve trocar de câmera sem tocar na pose — e o
   teste correspondente é trocar a câmera no meio de um loop e verificar
   que nada no corpo muda. Hoje, `attach_to` reparenteia o `pivot` da peça
   à **câmera** (`adult_interaction.gd:906-917`): qualquer movimento de
   câmera arrasta a peça junto — o oposto do que os vídeos exigem.
4. **O rosto precisa ser visível durante `rear`.** Três soluções aparecem
   nos vídeos: cabeça virada por cima do ombro (V5, V6-C), espelho (V8) e
   corte para close frontal (V1, V7). A escolha entre elas é decisão de
   produto com custo (rig cervical vs. segunda câmera vs. corte) — N2.
5. **Poses novas ou variantes identificadas:** (i) `chair` inclinada sobre
   o encosto (V2, N3); (ii) **supina de pernas para cima** (V6-D, N1) — a
   única pose inteiramente nova do conjunto, com o problema inverso ao de
   prone (sustentar pernas no ar em vez de apoiar o tronco); (iii)
   espelho/face-cam durante `rear` (V8, N2); (iv) duas peças simultâneas
   (V6-E, N4, backlog).
6. **V4 é o alvo de prone, confirmado como cena inteira** (não só um quadro):
   tronco horizontal, quadril como ponto mais alto, corpo estendido, braços
   à frente, apoio nos joelhos. Ele confirma D1 (joelhos); os valores-alvo foram medidos na R2 (pelve 0,400 m, tronco −0,493, joelho 108°). Faltam as transições de entrada em todos os casos e a ancoragem dos joelhos (na R2 eles pairam ~0,10 m sem carregar peso).
7. **Apoios são o ponto mais fraco da evidência.** Em V2 (pés), V3 (tudo
   abaixo do tronco), V5 (braços), V8 (joelhos/mãos) os apoios não são
   visíveis. Nenhuma especificação de apoio pode ser fechada só com estes
   vídeos — cada caso precisa de decisão registrada (convenção de produto,
   N6) ou de material complementar.
8. **A expressão facial é um canal separado do rig corporal.** Em V1, V3,
   V6-A, V7 e V9, olhos/boca/rubor variam com a intensidade do contato e
   funcionam como o principal indicador de estado da cena. Na ROSE, as
   reações já existem (`_reactions`, morphs, `buburosto_vitality.gd`), mas
   são lidas de `oral_inside`/`depth` — que hoje falham quando a zona
   está errada (H-P4-4). A expressão só será confiável quando o estado
   lógico corresponder ao físico (P4).

---

## 2. Matriz de correspondência — referências × sistemas atuais

Legenda: **Existe** = sistema presente e aproveitável · **Corrigir** = existe
parcialmente, com defeito medido · **Ampliar** = existe a base, falta
capacidade · **Não existe** = ausente · **Compartilhado** = código
compartilhado entre personagens, dados por personagem · **BUBUROSTO** =
parâmetros/dados específicos dela.

| Experiência (vídeos) | Sistema ROSE | Estado | O que falta / dependência |
|---|---|---|---|
| Prone horizontal deitada, quadril mais alto, corpo estendido (V4) | Base 8, `tick()` de piso, `fit_floor_reference`, transição 2,6 s, `pose:"prone"` | **Corrigir** | R2 concluída (2026-12-04): giro espelhado por rig (causa raiz); pelve direta 0,45–0,47 m; suíte própria 0/0. Falta: ancoragem de cadeia fechada — joelhos pairam ~0,10 m sem carregar peso; joelho de chão com gate na orientação do tronco (R2); pernas com memória semeada (R2); IK de pé no chão tentada em 3 variantes e revertida (não serve para bruços). |
| Prone: peça em eixo horizontal acompanhando oscilação vertical do quadril (V4) | Peça analítica (`tip` vs âncora), `_place_attached`, `approach` | **Não existe** (como contato) | Contato peça–corpo não existe; ponto fixo vs. segmento que oscila. Depende de D2/D3 (R5). |
| Inclinada em pé, mãos nas coxas, oscilação do quadril (V1) | `stand_lean` (base 0), `adjust_reference` (lombar +16°, peito +18°, cabeça −6°) | **Existe** (direta) / **Corrigir** (transição) | Direta correta no headless da BUBUROSTO (tronco 0,977, pés no chão). Defeito é de transição: `floor_pose` travado, Recovery, raiz virtual/`foot_goals` (H-P1-1–H-P1-5). Mãos nas coxas: apoio ou repouso — a confirmar. |
| Inclinada sobre encosto, tronco horizontal, mãos agarradas (V2) | `chair` (sentada) + `place_pose_support` (só assento) | **Não existe** (variante) | Variante nova de `chair` ou pose nova (N3). Exige encosto como corpo estático com altura/posição conhecidas (alvo de IK das mãos) + trava de deriva da pelve (caso de teste mínimo). |
| Oral em POV frontal, cabeça ao longo do eixo da peça (V3, V7) | `low_front` + zona oral; `_mouth_point` medido na malha; `_place_attached`; `_oral_track`; autonomia oral | **Corrigir** | Modo oral é o mais completo do jogo; defeitos pontuais: H-P4-1 **resolvido na R2** (3 falhas orais sumiram; entrada 24→21); `manual_override` permanente (H-P4-2), caixas de contato vs. `_real_contact` diferentes (H-P4-3), harness do teste de clímax sem `zone_mode` (H-P4-4). Altura do alvo da cabeça em `low_front` precisa virar parâmetro. |
| Oral de perfil, mesmo pose, outra câmera (V9) | Mesma `low_front` + zona oral; câmera de estação (`want()`) | **Ampliar** (teste) | Nada de pose — mas o perfil como enquadramento de referência para validar alinhamento é requisito de teste (o POV frontal esconde desvios de eixo). Teste de troca de câmera no loop. |
| Apresentação do tronco para a câmera (V1, V3, V6-A, V7) | `present("chest")`, `_present_point`, `_show_chest(.28)`, `_presentation_hands`, morphs `CHEST_MORPHS` | **Corrigir** | Existe e passa no teste, mas `_present_point("chest")` está fora do canal mamário (C15: teste e diagnóstico divergem sobre "entre os seios"). Apresentação como gesto sobreposto (inclinação reversível) vs. troca de pose — especificar. |
| Curvada em quatro apoios, POV traseiro, rosto visível (V5, V6-C) | `rear` (base 3), `rear_horizontal()`, câmera traseira, `hold_stance` | **Corrigir** | Rear assenta com os dois pés por 720 quadros, estado 1. Falta: estabilidade (deriva 5 cm) — em correção na R3; gesto de cabeça virada (~180° de yaw cervical — R0 mediu: máximo +51,05°, cadeia ~128°, fallback N2 necessário) + desacoplamento cabeça↔tronco (olhar fixo na câmera durante a oscilação). |
| Curvada sobre cama com espelho mostrando o rosto (V8) | `rear` + câmera traseira | **Não existe** (face-cam) | Espelho/face-cam simultânea ao `rear` (N2: segunda câmera vs. cabeça virada vs. corte). Contato transitório de mão externa no quadril (entra, toca, sai). Pico de velocidade da oscilação do quadril sem perda de contato. |
| Supina de pernas para cima (V6-D) | Base 7 (`tick()` de piso, pitch −8°) — `surface` foi depreciada na R1 | **Não existe** (pose nova) | Pose inteiramente nova (N1: 2.2 ou backlog?). Exige sustentar pernas no ar (torque de quadril mantido contra a gravidade, sem apoio) — problema inverso ao de prone. A base 7 sobrevive via menu "Base do corpo", mas não é esta pose. |
| Mão segurando a peça, pegada contínua (V7) | `procedural_hands` (visuais, sem força); `_drag_part` / `apply_grip` | **Ampliar** | Mãos são visuais; a pegada ativa exige IK da mão com alvo móvel na peça + coordenação mão–cabeça (N5). A mão é contato da personagem, não da peça. |
| Mão na cabeça, contato contínuo que acompanha (V9) | `procedural_hands` (visuais) | **Ampliar** | Ponto de contato mão↔cabeça acompanhando a cabeça (mesmo padrão "todo contato mantido acompanha o segmento que toca"). Mão livre com gestos próprios (dedo levantado → repouso). |
| Contato de mão externa breve no quadril (V8 q.5) | `hip_contact.gd` (toque de quadril por elipsoide) | **Corrigir** | Elipsoide medido na Rosé, reutilizado na BUBUROSTO sem re-medição. Contato transitório (entra/toca/sai) não existe como conceito. Ambiguidade: mão externa ou da própria personagem (incerteza 9). |
| Transições entre poses (nenhum vídeo cobre) | `start_pose_transition` / `blend_from`, durações por posição, `postural_memory`, `observe_recovery` | **Corrigir** | R2 corrigiu `chest_close→prone` e `low_front→prone` (pelve 0,43–0,45 m, tronco −0,25 a −0,34); prone de retorno ainda falha no teste da Rosé. Saída do chão para `stand_lean` é defeito de transição — em correção na R3. **Nenhuma referência nos vídeos** — especificar por decisão de produto + medição, não por vídeo. |
| Troca de câmera sem tocar na pose (V1, V3, V5, V6, V7, V9) | Câmera de estação (`want()`), `camera_overlay.gd` (`framing`, `station_push`/`station_gap`), `attach_to` | **Corrigir** | `attach_to` reparenteia o `pivot` da peça à **câmera**: qualquer movimento de câmera arrasta a peça junto — o oposto do que os vídeos exigem. Invariante nova: câmera ≠ pose (teste: trocar a câmera no meio de um loop, pose idêntica). |
| Expressão facial acoplada à intensidade (V1, V3, V6-A, V7, V9) | `_reactions`, morphs, `buburosto_vitality.gd`, `observation.gd` | **Corrigir** | Reações existem, mas leem `oral_inside`/`depth`, que falham quando a zona está errada (H-P4-4). A expressão só será confiável quando o estado lógico corresponder ao físico (P4). Canal expressão↔intensidade separado do rig corporal. |
| Contato contínuo sem clipping, em qualquer pose | XPBD (tecido, varrido) + corpos rígidos + peça analítica (ponto vs âncora) | **Não existe** (peça–corpo) | Três sistemas que não se falam; peça sem volume/varredura/resolução; autoridade invertida (contato puxa o corpo até a peça). Ver §5. D2/D3 decididas em 2026-12-04 (correção na peça; (c)+(d)). R5 por último, após R2–R4 estáveis. |
| Duas peças simultâneas (V6-E) | Peça única (`pivot`/`tip`/`base`) | **Não existe** | Fora de escopo da Fase 2.2 (N4, backlog explícito). Exigiria duas instâncias de contato com alvos distintos. |
| Estabilidade durante a oscilação, sem deriva (V2, V5, V8) | `support_response`, `postural_memory`, Recovery, `hold_stance` | **Corrigir** | Deriva de rear medida (5 cm em 600 quadros, sem decaimento). Hipóteses H-P2E-1–H-P2E-6, nenhuma confirmada. V2 é o caso de teste mínimo (câmera fixa, pose única). |
| Recuperação após manipulação | Recovery (estado 4), `postural_hold`, `postural_memory` | **Corrigir** | Recovery sequestra a saída do chão (H-P1-2); memória nunca resetada em `select_position` (H-P2E-2). Nenhum vídeo mostra recuperação corporal — especificar por medição. |

**Compartilhado vs. específico da BUBUROSTO.** Compartilhado (código,
uma só implementação): matemática de contato (varredura, projeção,
deslizamento, telemetria), `drive()`/`floor_pose`, transições
(`blend_from`), `support_response`, Recovery, câmera de estação, testes
de regressão. Específico da BUBUROSTO (dados por personagem): volumes de
cavidade/região, âncoras (`BUBUROSTO_ANCHORS`), faixas posturais medidas
nela (não copiar as da Rosé), `radius_factor`/torques, solas, altura da
câmera, limites de yaw cervical. O erro a não repetir: `hip_contact.gd`
usa o elipsoide da Rosé na BUBUROSTO sem re-medição; `sex_positions.gd`
usa os mesmos `push/reach/height/floor/zoom` para as duas personagens.

---

## 3. Diagnóstico técnico consolidado

### 3.1 Estado real do projeto (auditoria, somente leitura)

Checkout confirmado: branch `rose/piece-initial-entry-1.4.10`, HEAD
`5802b16a6c809e783c8920ce2d5dcc06bd31a9b3`, árvore de código limpa (só
`.godot/` + 8 `.uid` gerados pelo import). Correção de registro: o caminho
`phase-2-2/proj-5802/` citado no briefing **não existe**; o checkout
verificado está em `phase-2-1-2/proj-5802/`. O AGENTS.md do checkout é
idêntico ao do workspace.

O jogo existe de ponta a ponta: 9 posições registradas, menu, câmera de
estação, Active Body, peça com 3 estados, apresentação, autonomia oral,
contato de quadril, tecido XPBD. **Os defeitos são de mecanismo e de
medida, não de ausência de sistema.** Nada foi validado no Galaxy S25:
`S25_RESULTADO_2_1_2.md` é um modelo com checkboxes vazios (correção ao
diagnóstico, que dizia "em branco": o arquivo tem 2.438 bytes, está
não-preenchido); a única evidência de aparelho é a foto do prone enrolado.

**Atualização 2026-12-04:** os parágrafos acima são o retrato da auditoria no `5802b16a`. Desde então: branch `rose/buburosto-phase-2-2-refinement` criada, R0/R1/R2 concluídas, HEAD `3f6f607`, empurrada para o remoto. A suíte própria da BUBUROSTO existe (`tests/buburosto_postural_fidelity_test.gd`, 0/0); a evidência de aparelho continua sendo só a foto do prone enrolado — nada foi validado no S25.

### 3.2 Problemas estruturais (do diagnóstico, confirmados pela auditoria)

1. **Prone não deita (P0, o mais grave).** Nas transições a pelve
   estaciona em 0,446–0,459 m com o peito virado para baixo
   (`peito_up` −0,33/−0,35); na direta, pelve 0,177 m "passa" no teste da
   Rosé num corpo dobrado (`pelve_up`/`peito_up` 0,23). Causas ordenadas:
   joelho de chão 0,22 sem gate segurando a pelve; nenhum apoio físico sob
   pelve/peito (`place_pose_support` só cria assento para `chair`); tronco
   físico não segue a referência (contato decide; mola sem componente
   normal quando apoiada; torque de pelve 113 N·m vs 150 padrão); pernas em
   FK puro sem alvo de pé + memória de perna que solta. V4 mostra o que
   falta: apoio nos joelhos (joelhos na cama sustentando o quadril) + braços à
   frente como anti-rolamento. **Resolvido na R2 (2026-12-04):** a causa raiz era o giro `Rx(−90°)` autorado para a Rosé (frente −Z) deitando a BUBUROSTO (frente +Z) de costas; corrigido espelhando o giro por rig. Prone direto: pelve 0,45–0,47 m, tronco −0,25 a −0,39, `peito_up` −0,57 a −0,73; suíte própria 0/0 (8 falhas com o código antigo revertido). Limitação: joelhos pairam ~0,10 m sem carregar peso; ancoragem de cadeia fechada é trabalho futuro.
2. **Contato peça–corpo não existe.** A peça é um `Node3D` cinemático com
   um ponto (`tip`) medido contra âncoras; sem volume, varredura, normal
   ou resolução. O único sensor é um `Area3D` de detecção (duas esferas
   r = 0,042) usado só para escolher uma string de tipo. A peça é
   teletransportada por lerp, sem limite de deslocamento por tick; o corpo
   se move depois que a peça foi posicionada — e na direção errada
   (`apply_grip` puxa o corpo até o tip). Não há volume de seio, nádega,
   boca ou vagina em nenhum sistema. Três implementações órfãs de
   superfície corporal (`mechanics/moving_contact.gd`,
   `dynamic/contact.gd`, `mechanics/soft_tissue.gd`) sem uso no caminho
   peça–corpo.
3. **A autoridade do contato está invertida (D2 — decidida em 2026-12-04: a correção age na peça; remover o puxão do corpo).** Hoje o contato puxa o
   corpo até a peça — o código ainda puxa; a remoção é a R5. Cada opção de arquitetura pressupõe uma resposta
   diferente para "a correção age na peça, no corpo, ou em ambos, e em que
   ordem" — e a inversão atual contamina qualquer medição de contato.
4. **A evidência quantitativa é da personagem errada.** 11 das 13 suítes
   rodam na Rosé por omissão (perfil padrão `rig/rose_131.tres`); só
   `stability_hotfix_test` e a suíte própria da BUBUROSTO rodam nela. Postura 15→7, entrada 21→24, 3 orais novas — tudo medido na
   Rosé. A sonda da fase 2.2 é a primeira medição direta das 6 poses na
   BUBUROSTO no 5802. **Atualização 2026-12-04 (R2):** a suíte própria da BUBUROSTO existe e passa 0/0, com faixas medidas nela (prone pelve 0,38–0,52 m, `chest_up < −0,40`). As outras 11 suítes continuam rodando na Rosé por omissão.
5. **Estados de interação não correspondem ao físico (P3/P4).**
   `_presenting()` é verdadeiro em toda posição com chave `pose`, mesmo
   sem apresentação — zera `oral_feed` e desliga grip/`_lean`/autonomia
   em low_front. `present_kind` é pegajoso entre posições. `manual_override`
   é permanente após o arraste e mata `oral_feed` até o jogador arrastar
   de volta até quase zero. As caixas de contato e de `_real_contact`
   divergem (1,15/1,35 vs 1,0). O nascimento da peça já é inserido em
   rear/chair/stand_lean (0,082–0,086, teste espera < 0,005), por
   auto-inserção. O sinal do arraste é invertido em estações vaginais.
6. **Rear deriva; stand_lean quebra na transição.** Rear: pelve deriva
   5,0 cm em x e 5,1 cm em z em 600 quadros após assentar, sem decaimento
   (limit-cycle ou deriva sustentada). Stand lean: direta correta, saída
   do chão quebrada (`floor_pose` travado durante a transição, Recovery
   sequestrando a virada, raiz virtual/`foot_goals` obsoletos). **Em correção na R3 (2026-12-04).**
7. **Surface depreciada na R1 (botão desabilitado como "depreciada") — e o tronco dela não se resolve removendo-a.**
   Tronco direto fora da faixa nos dois commits (+0,09 no 5802, faixa <
   −0,02), indistinguível do prone (diferença 0,01, precisa > 0,2). O
   assistente 0,22 do 5802 **não** é exclusivo da surface (vive no ramo
   `floor_pose` e também sustenta o prone): "remover a surface" não remove
   o assistente nem resolve o tronco dela. A base 7 ("Deitada") sobrevive
   via menu "Base do corpo" e precisa continuar funcionando.
8. **Câmera arrasta a peça.** `attach_to` reparenteia o `pivot` à câmera:
   qualquer movimento de câmera arrasta a peça junto — o oposto do
   invariante "câmera ≠ pose" que os vídeos exigem.

### 3.3 Dependências (ordem em que as coisas travam)

```
D1 (prone: alvo + apoio) ──→ R2 prone ──→ R2 suíte BUBUROSTO ──→ R7  [D1 decidida 2026-12-04; R2 concluída]
D4 (low_front: oral) ──→ R4 low front  [D4 decidida 2026-12-04]
D5 (Surface: desabilitado) ──→ R1 depreciação ──→ R2 suíte, roteiro S25, rascunho da suíte  [D5 decidida; R1 concluída]
D2 (autoridade: peça) ──→ D3 (arquitetura (c)+(d)) ──→ R5 contato (por último)  [D2/D3 decididas 2026-12-04]
R0 instrumentação ──→ R2/R3/R4 (sondas apontam o motor antes de mexer)
R2 (prone) ──→ R4 rear-alinhamento (âncoras giram com o tronco) e H-P4-1 (oral depende da geometria do corpo)
R4 (low_front: _presenting) ──→ apresentação/grip/_lean/autonomia/reações em TODAS as posições com pose
R3 (rear: estabilidade) ──→ support_response + postural_memory (compartilhados por todas as poses em pé)
R5 (contato) ──→ R2–R4 estáveis primeiro (não misturar causas)
```

Dependências transversais: o motor de chão é compartilhado por
surface/oral/prone — mudar o joelho de chão move a regressão oral e a
postura; medir as 13 suítes a cada commit, não só no fim.
`_presenting()` é lido em 8 lugares — mudar sua semântica exige regressão
de apresentação em todas as posições com `pose`. `fit_skin_contact` é
one-shot no `_ready`: morphs depois da inicialização não realimentam o
colisor físico. A peça roda por último no tick: o corpo se move no tick
seguinte sem consultar a peça. Uma única corrida por commit em todas as
fases até aqui — repetir as suítes-chave duas vezes na 2.2 para estimar
variação entre execuções. **Medido na R2: 13 suítes × 2 corridas com logs byte-idênticos — determinístico, sem flakiness.**

### 3.4 Riscos

- **Motor de chão compartilhado:** corrigir o joelho de chão para o prone
  pode mover a regressão oral e a postura. Mitigação: 13 suítes a cada
  commit + sonda de prone por quadro.
- **A suíte nova da BUBUROSTO pode mostrar que ela nunca passou nos
  critérios da Rosé.** Tratar como achado, não como motivo para afrouxar
  faixas (VALIDATION.md: não afrouxar asserção para ficar verde). **Resolvido (R2, 2026-12-04): a suíte existe, 0/0, com faixas medidas na BUBUROSTO.**
- **Contato sem D2/D3 vira retrabalho.** **D2/D3 decididas em 2026-12-04 (correção na peça; (c)+(d)).**
- **Generalizar o contato cedo demais.** Provar primeiro na BUBUROSTO,
  depois extrair o compartilhado.
- **Desempenho no S25 desconhecido.** Nenhuma medição no aparelho de
  `adult.step`/`cloth.step`, latência dedo→peça, taxa de eventos de
  arraste, nem térmica com tecido + peça + autonomia. O tick P99 Linux
  (27,17→29,46 ms) é do tecido no runner, não orçamento de S25.
- **Ferramenta de captura quebrada.** `posture_capture.gd` trava em
  headless (SIGTERM após ~28 min, `snap()` aguarda `frame_post_draw` sem
  renderização). Capturas posturais headless precisam de outro caminho
  (sonda numérica + S25).
- **Variação entre execuções desconhecida.** **Medida na R2: regressão 13 suítes × 2 corridas com logs byte-idênticos — determinística.**
- **Yaw cervical pode não alcançar a cabeça virada (V5/V6-C).** **Medido na R0: yaw máximo cabeça-vs-peito +51,05°, cadeia total ~128° contra ~180° necessários — o fallback (N2) é necessário.**
- **Supina de pernas para cima (V6-D) é pose nova com sustentação de
  membros no ar.** Se entrar na 2.2, é trabalho de porte parecido com o
  do prone, no sentido inverso.

---

## 4. Roadmap revisado

Agrupado por entrega técnica, com aceite claro por etapa. A ordem é a do
diagnóstico (C1–C12) revisada pelos vídeos: a depreciação e a instrumentação
primeiro, prone e suíte própria em seguida, estabilidade/transições e
peça/estados depois, contato por último, e as poses novas só com decisão
de produto. **Nenhuma etapa é considerada concluída só porque os testes
headless passaram** — cada uma tem aceite visual e, onde indicado, aceite
no Galaxy S25.

### R0 — Decisões e instrumentação (pré-requisito, sem código de jogo)

| Campo | Conteúdo |
|---|---|
| Identificador | R0 — Decisões D1–D5 + sondas de leitura |
| Objetivo | Travar as decisões que bloqueiam a implementação e medir o que hoje é hipótese, antes de mexer em qualquer mecanismo |
| Referências | Diagnóstico §§2–8; vídeos V4 (D1), V7/V9 (D2/D3) |
| Sistemas | `tests/` (sondas novas, padrão SceneTree); `DECISIONS_D1_D5.md` |
| Dependências | Nenhuma de código; depende só das respostas do usuário (D1–D5) |
| Implementação | Responder D1–D5 (folha em `phase-2-2/DECISIONS_D1_D5.md`). Sondas de leitura, sem mudar comportamento: sonda de prone (tronco da referência vs físico, torques vs teto, `grounded`/normais, `flex_error` do joelho); sonda de transição chão→`stand_lean` (`floor_pose`, `state`, `recovery_phase`); série temporal de rear (COM, `steps`, `confidence`, `pose_gap`); sonda de contato da peça (diagnóstico §8.5, itens 1–2 como leitura: tunelamento por arraste, penetração ao longo da haste). Medir o limite de yaw cervical da BUBUROSTO (para N2) e o ganho px→m real do arraste |
| Testes | Sondas rodam e reproduzem os números do diagnóstico (prone 0,446–0,459 m nas transições; deriva de rear ~5 cm) |
| Aceite | D1–D5 respondidas por escrito; sondas reproduzem os números-base; yaw cervical medido; ganho de arraste medido |
| Risco | Baixo — nada de jogo muda |
| Validação | Headless |
| Status (2026-12-04) | **Concluída.** D1–D5 decididas por Lucas; sondas medidas (yaw cervical máximo +51,05°, cadeia ~128° vs ~180° — fallback N2 necessário; ganho de arraste rear 1,755 mm/px, oral 0,921 mm/px; joelhos assentam ~110–115° com torque ~31% do teto — bloqueio geométrico, não de torque). |

### R1 — Depreciação da Surface + higiene documental

| Campo | Conteúdo |
|---|---|
| Identificador | R1 — Surface fora da experiência jogável |
| Objetivo | Surface inacessível ao jogador por qualquer caminho, com código, configurações, identificadores e histórico preservados para retomada futura |
| Referências | Diagnóstico §7; decisão de produto (Surface depreciada, não reinterpretada) |
| Sistemas | `gameplay/sex_positions.gd`, `gameplay/ui/actions_view.gd`, `gameplay/gameplay.gd` (select_position, save), `tests/postural_fidelity_test.gd`, `tests/presentation_position_test.gd`, `tests/stability_hotfix_test.gd`, `tests/posture_capture.gd` |
| Dependências | D5 (omitir botão ou desabilitado); R0 (decisão) |
| Implementação | Flag `"deprecated":true` na entrada `"surface"` (`sex_positions.gd:28`); `list_playable()` filtrado (não mudar `list()`, que continua o registro completo); `actions_view.gd:30,132` usa `list_playable()`; guardas em `select_position` e em `select()`; guarda na restauração de save (sem ele, um save antigo ressuscita a posição); `save_preferences()` grava `"free"` se depreciado. **Não tocar:** `ORDER`, `BASES[7]`, ramos `gameplay.gd:482,521,564,569` e `adult_interaction.gd:2023,2117` (código morto, inofensivo, útil se revertida). Atualizar os 4 arquivos de teste que referenciam surface; `adaptive_pose_control_test.gd` **não** muda (testa a base 7, que sobrevive). Atualizar o roteiro S25 (item 1: "Surface direta") e o rascunho da suíte (que mantém o critério de tronco negativo da surface e o check surface≠prone). Registrar a decisão em CHECKPOINT.md (hoje em zero arquivos) |
| Testes | Teste novo de depreciação: surface fora do menu, rejeitada por `select_position`, rejeitada na restauração de save, base 7 intacta, demais poses intactas. 12 suítes (11 + depreciação) sem regressão (repetir 2×) |
| Aceite | Surface não acessível pelo jogador nem acionada indiretamente; base 7 funciona; nenhum outro teste quebra |
| Risco | Baixo — mecanismo mapeado; o maior risco é esquecer o guarda do save ou apagar a base 7 por engano |
| Validação | Headless + S25 (menu sem a posição) |
| Status (2026-12-04) | **Concluída.** 8 commits acima de `5802b16a` (HEAD `e5d7cdd`); botão renderizado desabilitado como "depreciada" (D5); `surface_deprecation_test` 0/0; sem regressão de produto confirmada. |

### R2 — Prone fundamental + suíte postural própria da BUBUROSTO

| Campo | Conteúdo |
|---|---|
| Identificador | R2 — Prone deitada (V4) + prova na BUBUROSTO |
| Objetivo | A BUBUROSTO deita de bruços como em V4 — tronco horizontal, quadril como ponto mais alto, corpo estendido, pernas acompanhando, postura estável depois de soltar os controles — e isso é provado por uma suíte própria dela, não pela da Rosé |
| Referências | V4 (alvo canônico); `prone-reference.jpg`; diagnóstico §§2, 9, 13 |
| Sistemas | `gameplay/gameplay.gd:487-577` (`tick()`, `fit_floor_reference()`), `rig/active/active_body.gd:304-308` (joelho de chão), `rig/active/postural_memory.gd:173-246` (pernas no chão), `rig/full_body_pose.gd:101` (IK de perna), `tests/buburosto_postural_fidelity_test.gd` (novo) |
| Dependências | D1 decidida (joelhos + valores-alvo medidos na R2); R0 (sondas); R1 (suíte sem surface) |
| Implementação | Conforme D1 (decidida em 2026-12-04: os próprios joelhos, sem corpo externo): causa raiz encontrada e corrigida — o giro `Rx(−90°)` era da Rosé (frente −Z) e deitava a BUBUROSTO (frente +Z) de costas; espelhado por rig. Joelho de chão com gate na orientação do tronco; memória de perna semeada; IK de pé no chão tentada em 3 variantes e revertida (não serve para bruços — ver R2_C4). Corrigir a cadeia de deitado: orientação aplicada além da pelve; pernas com alvo de pé no chão (IK de perna no chão); memória de perna sem soltar. **Não** resolver só elevando a referência espacial; não chamar os grips proibidos. Suíte nova seguindo `BUBUROSTO_POSTURAL_SUITE_DESIGN.md`: 5 poses (sem surface), visita direta + 20 transições, assentamento, assinatura (y, tronco, apoio, pés, mãos, base), repetição `dy < 0,12` / `dtrunk < 0,28`, troca de personagem padrão de `stability_hotfix_test.gd`, falha explícita se não for BUBUROSTO. **Faixas medidas na BUBUROSTO, não copiadas da Rosé** — inclui medir o alvo de prone (D1) e a orientação real do tronco (`pelve_up`/`peito_up`, direção peito→pelve vs chão), não só altura da pelve. Transições cobertas: `chest_close→prone`, `low_front→prone`, `prone→stand_lean` |
| Testes | Suíte nova roda na BUBUROSTO, concorda com o aparelho, repetição (duas corridas no mesmo commit). Critérios de V4: tronco horizontal (±10° do plano da cama); quadril ponto mais alto (pelve acima do peito, diferença quantificada em `leg`); tronco estendido, coxas em ângulo acentuado até os joelhos (joelho ~108°), canelas para trás; braços estendidos à frente, mãos no lençol; sem rolamento lateral; sem deriva em 27 s |
| Aceite | Prone direta e após `chest_close`/`low_front` atingem o alvo de V4 na BUBUROSTO, medidas pela suíte nova; captura S25 em ângulo equivalente a V4 (lateral-traseira, levemente elevada) confirma o mesmo corpo |
| Risco | Alto — mecanismo central do P0, toca o motor de chão compartilhado com surface/oral; regressão postural é o modo de falha esperado. A suíte nova pode expor que a BUBUROSTO nunca passou nos critérios da Rosé — tratar como achado |
| Validação | Headless (sonda + suíte, 2×) + S25 (captura em ângulo equivalente a V4) |
| Status (2026-12-04) | **Concluída.** 4 commits (`67e7ad2`, `5494378`, `e832a02`, `d1766ca`); prone direto pelve 0,45–0,47 m, tronco −0,25 a −0,39, `peito_up` −0,57 a −0,73 (referência: pelve 0,400 m, tronco −0,493, joelho 108°); suíte nova 0/0 nas 2 corridas, 8 falhas com o código antigo revertido; entrada da peça 24→21 (3 orais sumiram; 1 falha nova: "ação cíclica aceita na cadeira"); regressão 39 falhas/corrida, determinística. **Limitação:** joelhos pairam ~0,10 m sem carregar peso — ancoragem de cadeia fechada é trabalho futuro. Sem validação no S25. |

### R3 — Estabilidade e transições: rear não deriva, stand_lean sobrevive à saída do chão

| Campo | Conteúdo |
|---|---|
| Identificador | R3 — Estabilidade de rear + transições chão→pé |
| Objetivo | Rear mantém a pose sem deriva contínua; transições de saída do chão chegam a `stand_lean` com a postura correta; câmera muda sem tocar na pose |
| Referências | V1 (stand_lean mantida), V2 (caso de teste mínimo de deriva), V5/V8 (rear com oscilação sem deriva), diagnóstico §§3–4 |
| Sistemas | `rig/active/support_response.gd`, `rig/active/postural_memory.gd`, `gameplay/gameplay.gd:384-460,471-472,547,580-611,683`, `rig/full_body_pose.gd:101-148`, `rig/ground_balance.gd`, `gameplay/adult_interaction.gd:1552-1563,1926-1962`, `gameplay/adult_interaction.gd:906-917` (`attach_to`), `gameplay/camera_overlay.gd` |
| Dependências | R0 (sondas apontam o motor: passo repetido? memória defasada? laço de referência? Recovery?); R2 (prone estável antes de medir rear) | **Limite orientado por Lucas (2026-12-04): não implementar na ROSE o que o Claude Code fará no sandbox — mecanismo de ajoelhar/levantar, contato com CCD e modelo de carga ficam fora da R3; a R3 cobre só o específico da ROSE (rear, transição do stand_lean, câmera≠pose, falha da cadeira).** |
| Implementação | Conforme a sonda indicar: passo de apoio repetido (`support_response`, cooldown), `reset()` da memória postural em `select_position` (lifecycle, não ganho), laço referência↔mola, Recovery redisparando. Para `stand_lean`: `floor_pose` travado durante a transição, Recovery sequestrando a virada, raiz virtual/`foot_goals` obsoletos, alcance de `solve_leg`. Invariante câmera ≠ pose: desacoplar o `pivot` da peça da câmera (o `attach_to` atual reparenteia à câmera) — a peça acompanha o corpo, não a câmera. Teste de troca de câmera no meio de um loop |
| Testes | Série temporal de rear com amplitude decaindo após a transição; `stability_observation_test` sem regressão; transições chão→`stand_lean` por origem, com postura correta após assentar; teste de câmera: trocar traseira↔frontal no loop, pose idêntica. Critérios de V2: tronco próximo da horizontal, mãos com pegada contínua, pelve sem deriva líquida em 30 s. Critérios de V5: tronco ~45°, cabeça virada mantida, quadril sem deriva em 100 s |
| Aceite | Rear sem deriva líquida em 600 quadros após assentar; `stand_lean` correta após transição de cada origem de chão; trocar de câmera não altera pose, apoios nem fase |
| Risco | Médio-alto — `support_response` e memória postural são compartilhados por todas as poses em pé; a transição chão→pé é compartilhada por todas as saídas do chão |
| Validação | Headless (séries temporais, 2×) + S25 (loop de rear e de stand_lean) |
| Status (2026-12-04) | **Em andamento.** Coordenador despachado; sem resultado ainda. |

### R4 — Peça e estados de interação: o alvo certo, o estado certo

| Campo | Conteúdo |
|---|---|
| Identificador | R4 — Low front, oral e alinhamento de rear |
| Objetivo | Low front seleciona a peça e o alvo corretos; as interações orais atualizam corretamente suas condições; a peça nasce fora da cavidade e o arraste tem o sinal certo — o estado lógico corresponde ao estado físico real |
| Referências | V3/V7/V9 (oral), V6-A/E (apresentação), diagnóstico §§5–6 |
| Sistemas | `gameplay/adult_interaction.gd` (`_presenting`, `present_kind`, `_contact_kinds`, `_grip_kind`, `manual_override`, `oral_feed`, `_real_contact`, `_place_attached`, `_auto_insertion`, `_depth_axis`, `_presentation`), `gameplay/sex_positions.gd` (`low_front.primary`), `gameplay/hip_contact.gd` |
| Dependências | D4 decidida em 2026-12-04 (oral — confirmado pelos vídeos V3/V6/V7/V9); R0 (medição H-P4-1: geometria do toque em oral em 523 vs 5802 — H-P4-1 resolvido na R2); R2 (prone muda as âncoras — rear-alinhamento após R2) |
| Implementação | `_presenting()`: distinguir "posição com `pose`" de "peça apresentada" (reformulação de invariante, lida em 8 lugares — regressão de apresentação em todas as posições com `pose`). `clear_pose_residual`: resetar `present_kind`/`state` na troca de posição. Reavaliar `manual_override`/`oral_feed` a partir de `zone.depth` medida, não só de `manual_insert_target ≤ 0,005`; alinhar as caixas de contato e de `_real_contact`; corrigir o harness de `adult_oral_climax_test.gd` (roda sem `zone_mode`). Rear: eixo de entrada, autonomia de inserção, sinal do arraste — correção de modelo, **não** offsets arbitrários; `hip_contact`: re-medir o elipsoide na BUBUROSTO, não copiar o da Rosé. Altura do alvo da cabeça em `low_front` vira parâmetro (V3: a altura da câmera define a altura da cabeça). Critérios de V9: perfil como enquadramento de validação do alinhamento boca–peça |
| Testes | Teste de transição `chest_close → low_front` (peça/alvo corretos); `low_front` ATTACHED sem apresentação (`oral_feed` e contato funcionam); arraste oral registra condição e satisfação após soltar; `adult_oral_climax_test` passa sem afrouxar a asserção; profundidades iniciais dentro do esperado; arraste manual com sinal correto; confirmação visual no S25. Critérios de V3/V7: alinhamento boca–eixo mantido, profundidade máxima sem interpenetração, pegada da mão contínua (se N5 incluída — ver R5). Novos critérios da varredura em fps nativo (2026-12-04): R4-S8 — a peça **não** reage no clímax (sem pulsação/latejo/contração observável; não afirmar pulsação); R4-S9 — frequências por regime (traseiro acoplado ~1,0–1,5 Hz; oral ~0,5–0,7 Hz; V6 rápido B ~3,0 Hz, C ~1,6 Hz, D ~2,78 Hz — corrigido em 2026-12-05, G21) |
| Aceite | Low front com o alvo oral (D4 decidida em 2026-12-04); oral registra condição e satisfação após soltar o arraste; peça nasce fora da cavidade em rear/chair/stand_lean; arraste com sinal correto |
| Risco | Médio — o fluxo oral é o mais ramificado do jogo; mudar `manual_override` afeta autonomia e satisfação; `_presenting()` afeta 8 leitores |
| Validação | Headless (13 suítes, 2×) + S25 (oral em POV e em perfil — V9 prova que o perfil revela desvios que o POV esconde) |

### R5 — Contato físico peça–corpo

| Campo | Conteúdo |
|---|---|
| Identificador | R5 — Contato contínuo sem clipping (por último) |
| Objetivo | A peça respeita a superfície e a geometria corporal da BUBUROSTO: contato contínuo (não só detecção por ponto), sem penetração perceptível, sem vibração, teletransporte ou separação artificial, com deslizamento coerente — inclusive em movimentos rápidos |
| Referências | V1/V2/V4/V5/V8 (ponto de contato que acompanha o segmento); V7 (pegada mão–peça); V9 (mão–cabeça); diagnóstico §8 |
| Sistemas | Conforme a opção (ver §5): `cloth/body_envelope.gd`, `cloth/controller.gd`, `cloth/xpbd.gd` (via API pública), `mechanics/moving_contact.gd`, `gameplay/adult_interaction.gd` (peça, `apply_grip`), `rig/active/active_body.gd` (`fit_skin_contact`) |
| Dependências | D2/D3 decididas em 2026-12-04 (correção na peça; (c) compartilhado + (d) CCD); R0 (sonda §8.5: tunelamento, penetração ao longo da haste, corpo movendo-se após a peça, estabilidade parada, defasagem do envelope, custo, cobertura de proxies); R2–R4 estáveis primeiro (não misturar causas) |
| Implementação | Ver §5: caminho recomendado (c) — sistema compartilhado de consulta de contato com dados por personagem, provado primeiro na BUBUROSTO, implementado como (a) generalizada (consulta analítica contra volumes do envelope + volumes de cavidade/região autorados e medidos para a BUBUROSTO), com (d) CCD/subpassos como complemento obrigatório para movimentos rápidos. Inclui: volumes de cavidade/região para BUBUROSTO (autoria medida — seio, nádega, boca, vagina, hoje inexistentes como volume); portais de entrada (cavidades precisam de portal, não só volume de exclusão); regra de despenetração para o estado "já penetrando" (estação com tip cravado); telemetria de penetração; mão como ponto de contato da personagem (N5, se incluída aqui). **Não fazer:** segundo solver redundante sem justificativa medida; forças arbitrárias; deslocamentos fixos para mascarar penetração; teletransporte como correção |
| Testes | Sonda de penetração (§8.5): tunelamento por arraste rápido (deslocamento do tip por tick vs 0,042 m / 0,037 m); penetração ao longo da haste (N pontos tip→base contra os volumes, como sonda); corpo movendo-se após a peça (deslocamento atribuível a `apply_grip`); estabilidade com usuário parado (jitter do tip, deriva de `manual_insert`/`auto_insert`/`oral_feed`, satisfação sem entrada); arraste rápido sem tunelamento; S25: sem clipping perceptível, sem vibração, sem teletransporte, em arraste, pressão, mudança de direção e liberação. Novo critério R5-C6 (2026-12-04): em `prone` o ciclo é da peça com o quadril quase parado (pelve com amplitude vertical próxima de zero) — oscilar o quadril como em `stand_lean`/`rear` quebra a pose. **[Adendo 2026-12-05, G16]** O contraste medido: em `rear` (V5) o quadril oscila por trecho (T1 repetição ~1,03 s, T3 ~1,37 s, T4-close 0,50 s; T2 parado; T5/T6 deriva lenta) e em V8 a pausa é patamar + recuo sem periodicidade — a série temporal da pelve é trem de impulsos irregulares, não senoide única; o "driver da oscilação lenta do rear" não tem correspondente periódico lento nos vídeos |
| Aceite | Zero penetração perceptível da peça em qualquer posição corporal testada, inclusive em arraste rápido; peça acompanha o corpo sem atravessá-lo; estabilidade com o usuário parado; custo medido no S25 dentro do orçamento |
| Risco | Alto — maior trabalho da fase, toca três sistemas, desempenho no S25 desconhecido. Fazer por último, com R2–R4 estáveis |
| Validação | Headless (sonda de penetração, 2×) + S25 (obrigatório — clipping é visual malha-vs-malha, nenhum proxy mede) |

### R6 — Catálogo de poses e enquadramento (só com decisão de produto)

| Campo | Conteúdo |
|---|---|
| Identificador | R6 — Poses novas e rosto visível em rear |
| Objetivo | Completar o catálogo de poses dos vídeos e resolver como o rosto fica visível durante `rear`, sem prometer o que o rig não alcança |
| Referências | V2 (chair inclinada), V6-D (supina pernas para cima), V5/V6-C/V8 (rosto em rear), V7/V9 (mão ativa) |
| Sistemas | `gameplay/sex_positions.gd` (registro), `gameplay/gameplay.gd` (`tick()`, `fit_floor_reference`, `place_pose_support`), `rig/active/active_body.gd` (torque de quadril), `gameplay/procedural_hands.gd`, câmera (`want()`, `camera_overlay.gd`) |
| Dependências | N1 (supina: 2.2 ou backlog?), N2 (cabeça virada vs face-cam vs corte), N3 (chair inclinada: pose nova ou variante?), N5 (mão ativa: escopo); R0 (yaw cervical medido); R2 (apoio nos joelhos e sustentação — a supina é o problema inverso do prone) |
| Implementação | **Supina de pernas para cima (V6-D), se N1 disser 2.2:** pose nova — pelve apoiada, tronco supino, quadril flexionado ~90°+, joelhos flexionados, pés no ar sem apoio; exige torque de quadril mantido contra a gravidade, sem apoio externo. **Chair inclinada sobre encosto (V2), se N3 disser pose/variante:** encosto como corpo estático com altura/posição conhecidas (alvo de IK das mãos), tronco horizontal, pelve sem assento. **Rosto em rear (N2):** conforme a decisão — cabeça virada (se o yaw cervical medido alcançar ~180°), face-cam/segunda câmera (custo no S25), ou corte para close frontal (V1/V7). **Mão ativa (N5):** IK da mão com alvo móvel na peça (V7) e na cabeça (V9), coordenação mão–cabeça; mão livre com gestos próprios. Registrar as convenções de apoio por pose (N6) onde os vídeos não mostram os apoios |
| Testes | Critérios de V6-D: pelve apoiada sem deriva; pernas com ângulos estáveis, pés no ar sem queda progressiva; tronco supino. Critérios de V2: tronco horizontal, pegada contínua, pelve sem deriva. Critérios de rosto em rear: conforme a solução escolhida (yaw medido / face-cam sincronizada / corte sem mudar a pose) |
| Aceite | Conforme N1/N2/N3/N5 decidirem; cada pose nova entra na suíte da BUBUROSTO (R2) com faixas medidas nela |
| Risco | Médio — a supina é trabalho de porte parecido com o do prone, no sentido inverso; a face-cam tem custo de duas câmeras no S25 |
| Validação | Headless + S25 (ângulos equivalentes aos vídeos) |

### R7 — Regressão geral, documentação e ZIP

| Campo | Conteúdo |
|---|---|
| Identificador | R7 — Fechamento da Fase 2.2 |
| Objetivo | Provar que nada regrediu, documentar o estado real e empacotar a build de validação Android |
| Referências | Diagnóstico §12 (C12); este roadmap |
| Sistemas | Todas as suítes; `CHECKPOINT.md`, `TECHNICAL_DEBT.md`, `NEXT_STEPS_3.md` (ou próximo sequencial); `DynamicInteraction/package_integration.py` |
| Dependências | R1–R6 concluídos |
| Implementação | Rodar as 13 suítes (11 + depreciação + BUBUROSTO) na baseline 5802 vs ponta da branch (repetir 2×; a R2 já mediu 13 suítes × 2 corridas, logs byte-idênticos, 39 falhas/corrida), a nova suíte da BUBUROSTO, o teste de depreciação (R1) e os testes novos de R2–R6; revisar logs/warnings/erros; atualizar CHECKPOINT.md (incluir a seção 2.1.2 que falta e a 2.2), TECHNICAL_DEBT.md, NEXT_STEPS_3.md (ou próximo sequencial), relatório de validação da Phase 2.2 e documentação dos testes da BUBUROSTO; corrigir os conflitos C1–C18 (§8) ou registrá-los como débitos abertos. Gerar ZIP de validação Android só com `package_integration.py`, com SHA-256, sem anexar a release antiga |
| Testes | Matriz completa de regressão + sonda de penetração + suíte da BUBUROSTO |
| Aceite | Regressão documentada (não escondida); ZIP íntegro, importa e sobe a cena principal; nada declarado resolvido sem prova; aprovação headless não é homologação Android |
| Risco | Baixo |
| Validação | Headless + S25 (roteiro de validação com os 7 itens + ângulos equivalentes aos vídeos) |

### Ordem e dependências (resumo)

```
R0 decisões D1–D5 + sondas (sem código de jogo)
  → R1 depreciação Surface + higiene documental
  → R2 prone (V4) + suíte BUBUROSTO
  → R3 estabilidade rear + transições chão→pé + câmera ≠ pose
  → R4 peça e estados (low front, oral, alinhamento rear)
  → R5 contato físico (por último, após D2/D3)
  → R6 poses novas e rosto em rear (só com N1/N2/N3/N5)
  → R7 regressão geral + docs + ZIP
```

---

## 5. Plano de evolução da arquitetura

### 5.1 Postura: do "planta a pelve no chão" ao apoio nos joelhos

O problema estrutural de prone (e, por extensão, de qualquer pose de
chão) é que o `tick()` de piso constrói o pedido do zero com plant zero
e a orientação de deitado é aplicada **só ao osso da pelve, depois do
solver**. O corpo físico não segue a referência porque o contato decide
— e não há contato sob o tronco. A evolução necessária, em ordem:

1. **Apoio físico como parte da pose (R2).** `place_pose_support()` hoje
   só cria/mostra assento para `chair`. Prone elevado (D1) exige os joelhos
   como apoio (joelhos na cama sustentando o quadril, peito apoiado); V4
   mostra que o apoio nos joelhos é parte da pose, não um detalhe. O apoio
   é dado da pose, não parâmetro de tuning. **R2 (2026-12-04):** a referência de joelhos foi implementada e o gate do assistente passou a exigir orientação real do tronco; a pelve direta foi a 0,45–0,47 m. Resta a ancoragem: os joelhos pairam ~0,10 m sem carregar peso — cadeia fechada é trabalho futuro (o porte do modelo de carga do sandbox é o caminho).
2. **Cadeia de deitado completa.** Orientação aplicada à cadeia
   (pelve→lombar→peito), não só à pelve; pernas com alvo de pé no chão
   (IK de perna no chão, hoje FK puro); memória de perna sem soltar.
3. **Medida de orientação, não só de altura.** A suíte nova mede
   `pelve_up`/`peito_up` e direção peito→pelve vs chão — o escalar
   (peito−pelve)·UP não distingue estendido de dobrado, e foi isso que
   deixou o corpo enrolado "passar" no teste.
4. **Supina de pernas para cima (R6, se N1).** O inverso: sustentar
   membros no ar exige torque de quadril mantido contra a gravidade, sem
   apoio externo — novo regime de sustentação, não variação do de prone.

### 5.2 Transições: especificar o que nenhum vídeo mostra

Nenhum vídeo mostra uma transição corporal completa. A especificação de
transição terá de vir de decisão de produto + medição, com estes
invariantes, extraídos dos problemas medidos:

- A transição preserva a extensão do corpo (não dobra o tronco para
  chegar a prone; não enrola as pernas).
- `floor_pose` não fica travado durante a saída do chão; Recovery não
  sequestra a virada; raiz virtual e `foot_goals` são reconciliados ao
  sair do chão.
- A memória postural é resetada em `select_position` (lifecycle).
- A transição tem duração e curva medidas (hoje: prone 2,6 s, surface
  3,4 s, recuperação 1,25 s) e estabilidade após assentar (sem deriva,
  sem Recovery redisparando).
- **Câmera ≠ pose:** trocar de câmera no meio de um loop não altera pose,
  apoios nem fase. Isso exige desacoplar o `pivot` da peça da câmera
  (R3).

### 5.3 Contato: comparação das opções e recomendação

**Decidido em 2026-12-04 (D2/D3): a correção age na peça (remover o puxão do corpo); arquitetura (c) compartilhada + (d) CCD.** Hoje o contato ainda puxa o corpo até a peça (`apply_grip`); a inversão atual contamina qualquer medição — a remoção é a R5.

| | (a) Estender proxies existentes | (b) Peça como partícula/corpo no XPBD | (c) Sistema compartilhado, parâmetros por personagem | (d) CCD / subpassos |
|---|---|---|---|---|
| Ideia | Peça consulta os volumes do envelope e/ou formas rígidas, com teste de segmento varrido (haste) e projeção para fora ao longo da normal, com deslizamento tangencial | Tip/haste como partículas XPBD (ou `hold`) nos subpassos do tecido, herdando contato varrido, atrito e `limit_surface_travel` | Uma única consulta — "dado um segmento (ou ponto + raio), devolva penetração, normal, ponto de superfície e região" — dados por personagem, código compartilhado | Limitar o deslocamento da peça por subpasso a uma fração do menor raio relevante e testar o segmento entre a posição anterior e a nova, no ritmo da física (120 Hz) |
| Custo | Médio — o teste varrido já existe; o trabalho duro é modelar as regiões que faltam | Médio-alto — reutiliza o solver, mas a peça rígida e cinemática lutaria com o solver a cada tick | Alto no início (autoria de dados por personagem antes de qualquer ganho); menor depois (elimina a triplicação) | Baixo — menor mudança |
| Precisão | Limitada pela cápsula por segmento: não representa seio, nádega, boca ou vagina; cápsula "gorda" empurra a peça para fora do contato pretendido (falso positivo nas cavidades, que precisam de **portais de entrada**); envelope com até ~55 ms de defasagem | Limitada pela correção por passada (`xpbd.gd:386`), insuficiente para arraste rápido — a dívida do tecido prova o limite (calça pico 52,62 mm, passo 69,99 mm). Não sabe "deslizar uma haste ao longo de uma superfície" sem modelo segmento-vs-volume | Tão precisa quanto os dados por personagem. Risco de generalizar cedo demais (provar primeiro na BUBUROSTO, depois extrair o compartilhado). Precisa versionar junto com o perfil (`.tres`) | Não corrige proxies errados; não resolve o estado "já penetrando" (precisa de regra de despenetração). A 120 Hz um arraste rápido ainda pode mover mais que o raio por tick |
| Compatibilidade | **Compatível.** Reutiliza geometria já medida; respeita a autoridade do Active Body (a correção é no transform cinemático da peça, não em forças no corpo); precedente de `fit_skin_contact` | **Tensão.** AGENTS.md proíbe alterar `cloth/xpbd.gd` sem pedido com defeito medido — só via API pública existente ou com essa aprovação. Acopla a peça (rígida, presa à câmera) ao solver do tecido (deformável) | **Compatível**, como consulta analítica pura ((a) generalizada) ou como serviço usado também pelo XPBD ((b) generalizada). A escolha entre as duas formas não pode ser tomada sem as medições do §8.5 do diagnóstico | **Compatível.** Não toca `xpbd.gd` nem `make_segment` |
| Desempenho Android | Baixo custo marginal (consulta analítica por tick contra volumes já existentes) | Custo de mais partículas e broadphase no laço do tecido — **desconhecido, precisa de orçamento** | Custo de uma consulta por tick; broadphase compartilhada reduz duplicação. **Desconhecido no S25** | Custo por subpasso precisa de orçamento. O tecido já faz subpassos e mesmo assim tem resíduo — CCD sozinho não é prova |
| Manutenção | Baixa: reaproveita o envelope; o custo é a autoria dos volumes de região | Alta: qualquer mudança no XPBD afeta a peça | Média: um só lugar para a matemática; dados por personagem versionados com o perfil. Elimina a triplicação | Baixa, mas não resolve o problema de fundo — o débito retorna |

**Recomendação (com justificativa, não por conveniência): (c) como
direção, implementada como (a) generalizada, com (d) como complemento
obrigatório — e (b) rejeitada salvo medição em contrário.**

- (c) é a única opção que elimina a triplicação de implementações de
  superfície corporal (envelope, `moving_contact`, `contact`,
  `soft_tissue`) e que respeita a exigência de dados por personagem sem
  tocar na Rosé legada ao calibrar a BUBUROSTO. A matemática já existe e
  está duplicada (`body_envelope.gd:140,196,240`; `xpbd.gd:577`;
  `moving_contact.gd:35`); o que falta é unificá-la numa consulta só.
- (a) sozinha é o caminho pragmático, mas insuficiente como arquitetura
  final: a cápsula por segmento não representa as regiões que importam
  (seio, nádega, boca, vagina) e produz falso positivo nas cavidades sem
  portais de entrada. Implementar (c) como "(a) generalizada" significa:
  a consulta analítica contra volumes do envelope **mais** os volumes de
  cavidade/região autorados e medidos para a BUBUROSTO — o trabalho duro
  é a autoria dos dados, não o teste.
- (d) é necessário, não opcional: sem varredura, um arraste rápido
  atravessa qualquer volume, por melhor que ele seja. Mas (d) sozinho não
  corrige proxies errados nem o estado "já penetrando" — por isso é
  complemento, não arquitetura.
- (b) é rejeitada como caminho principal porque: a peça é rígida e
  cinemática (presa à câmera) e lutaria com o solver a cada tick; a
  correção por passada do XPBD é provadamente insuficiente para arraste
  rápido (a dívida do tecido: calça pico 52,62 mm); o XPBD não acopla
  rotação de corpo rígido; e alterá-lo exige aprovação que não existe.
  (b) só volta à mesa se a sonda §8.5 mostrar que nenhuma consulta
  analítica pode hospedar o contato — medição, não preferência.
- **Porta de decisão:** a escolha final entre "(c) como consulta
  analítica pura" e "(c) como serviço usado também pelo XPBD" só pode ser
  tomada após as medições da sonda §8.5 (R0). Até lá, (c) é a direção e
  (a)+(d) é a implementação.

**O que NÃO fazer:** segundo solver redundante sem justificativa medida
(já existem Godot Physics + XPBD + analítico); forças arbitrárias (o
padrão atual já puxa o corpo até o tip — estender isso troca penetração
por oscilação); deslocamentos fixos para mascarar penetração (já existem
presets posicionais; adicionar mais esconde o defeito e quebra a
continuidade do contato — vetado pelo usuário); teletransporte como
correção (`detach()` já solta a peça para 0,78 m; qualquer recolocação
precisa ser limitada, contínua e medida).

### 5.4 Interação: estados que correspondem ao físico

- `_presenting()` distingue "posição com `pose`" de "peça apresentada"
  (reformulação de invariante, R4).
- `present_kind`/`state` resetados na troca de posição.
- `manual_override`/`oral_feed` reavaliados a partir de `zone.depth`
  medida, não só de `manual_insert_target ≤ 0,005`.
- Caixas de contato e de `_real_contact` alinhadas.
- Auto-inserção: a peça nasce fora da cavidade; o arraste tem o sinal
  certo em estações vaginais.
- A peça acompanha o corpo, não a câmera (desacoplar o `pivot`).
- Mãos: a mão é contato da personagem, não da peça — IK com alvo móvel
  (V7/V9), coordenação mão–cabeça; mão livre com gestos próprios.
- Expressão facial como canal separado, lido do estado lógico correto
  (só confiável após R4).
- **R4-S8 (2026-12-04):** a peça **não** reage no clímax — sem pulsação, latejo ou contração observável em nenhum vídeo; o clímax é fluido + face. Não afirmar pulsação.
- **R4-S9 (2026-12-04; corrigido 2026-12-05, G21):** frequências por regime medidas — traseiro acoplado ~1,0–1,5 Hz (V1-R1 1,3; V2 1,0; V4 1,5; V5 1,0); oral ~0,5–0,7 Hz (V3 0,5; V6-A 0,7); V6 rápido B ~3,0 Hz, C ~1,6 Hz, D ~2,78 Hz (não um único "~2 Hz": B e D estavam aliased a 5 fps). V5: ritmo do quadril por trecho, não "~1,0 Hz constante" (G16, 2026-12-05).
- **R5-C6 (2026-12-04):** em `prone` o ciclo é da peça com o quadril quase parado (amplitude vertical da pelve próxima de zero).

---

## 6. Plano de testes

### 6.1 Automatizados (perfil explícito da BUBUROSTO)

- **Suíte postural própria da BUBUROSTO** (`tests/buburosto_postural_fidelity_test.gd`,
  **concluída na R2 (2026-12-04), 0/0 nas 2 corridas**): 5 poses (sem surface), visita direta + 20 transições,
  assentamento, assinatura, repetição `dy < 0,12` / `dtrunk < 0,28`, troca
  de personagem padrão de `stability_hotfix_test.gd`, falha explícita se
  não for BUBUROSTO. Faixas medidas nela — inclui orientação real do
  tronco (`pelve_up`/`peito_up`), não só altura da pelve. Medidas: prone pelve 0,38–0,52 m, `chest_up < −0,40` (não 0,04–0,22 m da Rosé). Prova contra o comportamento antigo: 8 falhas com o código antigo revertido. Transições
  cobertas: `chest_close→prone`, `low_front→prone`, `prone→stand_lean`,
  chão→`stand_lean` por origem, estabilidade em rear.
- **Depreciação de Surface** (R1): surface fora do menu, rejeitada por
  `select_position`, rejeitada na restauração de save, base 7 intacta,
  demais poses intactas.
- **Peça e estados** (R4): transição `chest_close → low_front`
  (peça/alvo corretos); `low_front` ATTACHED sem apresentação
  (`oral_feed` e contato funcionam); arraste oral registra condição e
  satisfação após soltar; profundidades iniciais; sinal do arraste em
  estações vaginais; `adult_oral_climax_test` sem afrouxar a asserção.
- **Estados de interação** (R4/R5 — critérios observáveis em
  `phase-2-2/video-state-analysis.md`, seção consolidada, itens R4-S1–S9
  e R5-C1–C6): pausa pré-clímax **medida** (V7 ~1,8 s, V9 ~4 s, V8 ~5 s, V3 8 s; V1 sem pausa como contra-exemplo); **V3 com 4 pulsos de jato medidos** (74,80–75,75; 76,67–77,08; 79,03–79,97; 80,80–81,30 s; ~2,8 s de jato em 6,5 s; oral retomada entre P3 e P4); **peça sem reação no clímax (R4-S8)**; **frequências por regime (R4-S9)**; **ciclo da peça com quadril quase parado em prone (R5-C6)**; fluido como estado
  (aparecer → persistir → limpar → reaparecer) com resíduo persistente;
  expressão por estágios cumulativos discretos, lida do estado lógico
  correto; retirada como evento de estado; mão livre com estado próprio;
  condução por pose; regimes de contato distintos e perda de contato por
  regime. A respiração não tem critério de vídeo (nenhum dos 9 vídeos
  isola um ciclo respiratório) — o canal é decidido por sonda headless,
  não por referência.
- **Estabilidade e transições** (R3): série temporal de rear (amplitude
  decaindo após a transição); transições chão→`stand_lean` por origem;
  teste de câmera (trocar traseira↔frontal no loop, pose idêntica).
- **Contato e penetração** (R5, sonda §8.5 do diagnóstico): (1)
  tunelamento por arraste rápido — deslocamento do tip por tick vs
  0,042 m (raio do sensor) e 0,037 m (raio da glande); (2) penetração ao
  longo da haste — N pontos tip→base contra os volumes do envelope, como
  **sonda**, não correção; (3) corpo movendo-se após a peça —
  deslocamento de pelve/cabeça/peito atribuível a `apply_grip`; (4)
  estabilidade com usuário parado — jitter do tip, deriva de
  `manual_insert`/`auto_insert`/`oral_feed`, satisfação sem entrada; (5)
  defasagem do envelope (idade da caixa vs deslocamento do osso); (6)
  custo (`adult.step` e `cloth.step` µs/tick); (7) cobertura de proxies
  (distância âncora→superfície do envelope/colisor por região).
- **Regressões:** as 13 suítes (11 + depreciação + BUBUROSTO) em baseline 5802 vs ponta da branch, a cada commit (não só no fim) e **repetidas 2×** para estimar variação
  entre execuções — **a R2 mediu 13 suítes × 2 corridas com logs byte-idênticos (39 falhas/corrida): determinístico, sem flakiness.** Não afrouxar
  asserção para ficar verde; não alterar critérios de testes para passar.
- **Repetibilidade:** duas corridas no mesmo commit para as suítes-chave
  (`postural_fidelity_test` da BUBUROSTO, `piece_initial_entry_test`,
  sonda de penetração).

### 6.2 Validação visual (comparação com os vídeos, ângulos equivalentes)

| Vídeo | Ângulo de referência | O que comparar |
|---|---|---|
| V4 (prone) | Lateral-traseira, levemente elevada, câmera fixa | Tronco horizontal, quadril ponto mais alto, corpo estendido, braços à frente, coxas em ângulo até os joelhos, canelas estendidas para trás; peça em eixo horizontal traseiro; sem penetração peça↔quadril |
| V9 (oral) | Perfil lateral fixo | Alinhamento boca–peça em eixo horizontal; extensão cervical mantida; mão na cabeça acompanhando; o perfil revela desvios que o POV frontal esconde |
| V1 (stand_lean) | Traseira ↔ frontal por corte | Mesma pose nos dois enquadramentos; tronco 45–70°, mãos nas coxas, quadril ponto mais alto |
| V2 (chair inclinada) | Traseira de três-quartos, câmera fixa | Tronco horizontal, mãos com pegada no encosto, pelve sem deriva em 30 s |
| V5/V6-C (rear) | POV traseiro | Tronco ~45°, quadril sem deriva em 100 s, cabeça virada (se N2) mantida durante a oscilação |
| V8 (rear + espelho) | Traseira + reflexo | Quadril sem deriva; pico de velocidade sem perda de contato; rosto visível e sincronizado (se face-cam adotada) |
| V6-D (supina) | Frontal | Pelve apoiada sem deriva; pernas com ângulos estáveis, pés no ar sem queda progressiva |
| V3/V7 (oral frontal) | POV frontal fixo | Alinhamento boca–eixo; profundidade sem interpenetração; pegada da mão contínua (V7); close do tronco sem mudar a pose |

Capturas em ângulos equivalentes, com personagem, roupa, câmera e
configuração gráfica identificáveis. Comparação de postura e alinhamento,
identificação de diferenças visuais relevantes. Critérios de estado para
a comparação visual — estágios cumulativos de expressão (V5), pausa
pré-clímax (V7/V8/V9), resíduo persistente após o fluido, mão como
marcador de continuidade quando a boca sai — em
`phase-2-2/video-state-analysis.md`, seção consolidada. A especificação
completa de reprodução por cena — postura, linha do tempo de estados com
durações e gatilhos, respiração, toque, reações, progressão/clímax,
interação, câmera quadro a quadro e critérios verificáveis por
comportamento — está em `phase-2-2/VIDEO_REPRODUCTION_SPEC.md` (§2 por
cena, §3 máquinas de estado, §4 índice cena → fase, §5 decisões de
produto, §6 lacunas). **Headless verde não é homologação.**

### 6.3 Validação Android (Galaxy S25, dispositivo de referência)

- Estabilidade durante interações (sem travamentos, sem degradação física
  ao longo da sessão).
- Desempenho e temperatura: `adult.step`/`cloth.step` µs/tick no aparelho,
  custo da consulta de contato (R5), custo da face-cam se adotada (N2);
  térmica com tecido + peça + autonomia.
- Comportamento sob diferentes taxas de atualização (física a 120 Hz sob
  carga térmica; `fixed-fps` vs quadros reais).
- Latência dedo→peça e taxa de eventos de arraste no Android (o arraste
  rápido é o caso que mais atravessa volumes).
- Ausência de clipping perceptível, vibração e teletransporte em arraste,
  pressão, mudança de direção e liberação (critérios do Adendo 4).
- Roteiro de validação: os 7 itens do roteiro S25 (surface e prone
  diretos — surface sai após R1; `chest_close → prone`; `low_front →
  prone`; entrada inicial em rear, chair e stand_lean; interações orais;
  apresentação e posicionamento) + ângulos equivalentes aos vídeos (§6.2).
- Registrar em `S25_RESULTADO_2_1_2.md` (modelo existente, ainda
  não-preenchido) e no relatório de validação da fase.

---

## 7. Arquivos e módulos envolvidos (com justificativa)

### 7.1 Núcleo do jogo

| Arquivo | Papel | Por que está aqui |
|---|---|---|
| `gameplay/gameplay.gd` (1.333 linhas) | Cena de jogo: `select_position`, `select_base`, `tick()` de piso, `fit_floor_reference`, `adjust_reference`, `observe_recovery`, `place_pose_support`, `tick_reference`, `_physics_process`, entrada/toque, saves | Ponto de entrada de todas as posições; dono do `tick()` de chão, da Recovery e do save que ressuscita a surface (R1–R3) |
| `gameplay/sex_positions.gd` (180 linhas) | Registro `POSITIONS`/`ORDER`, `select`, `want()` (câmera de estação), `step` | Único registro canônico das posições; único lugar onde a flag `deprecated` entra (R1); `low_front.primary` (D4) |
| `gameplay/adult_interaction.gd` (2.246 linhas) | Peça, âncoras, zonas, contato analítico, apresentação, autonomia, reações, morphs, mãos | Maior arquivo do jogo; concentra todos os defeitos P2–P4 e a inversão de autoridade do contato (R4, R5) |
| `gameplay/ui/actions_view.gd` (158 linhas) | Menu "Posição", menu "Base do corpo", cartões de ação | Único caminho jogável para as posições; ponto 3 da depreciação (R1) |
| `gameplay/hip_contact.gd` (51 linhas) | Toque de quadril (elipsoide + mola amortecida + morphs) | Elipsoide da Rosé reutilizado na BUBUROSTO — re-medir (R4) |
| `gameplay/observation.gd` (106 linhas) | Olhar solto, `rest()` sobre `core.skin` | Olhar solto congela a estação e prende a peça |
| `gameplay/buburosto_vitality.gd` (92 linhas) | Repouso da BUBUROSTO | Só fora de posição/contato; desliga o olhar durante a interação |
| `gameplay/camera_overlay.gd` (94 linhas) | `framing`, `station_push`/`station_gap`/`station_shift`, `aim_view` | A peça "cravada na lente" vive aqui; câmera ≠ pose (R3) |
| `gameplay/character_manager.gd` (62 linhas) | Troca de personagem (`select_character`) | A BUBUROSTO só entra por aqui ou por save; padrão da cena é Rosé |
| `gameplay/procedural_hands.gd` (192 linhas) | Mãos visuais (`sync`, `orient`, `pose`) | Mãos são visuais; não aplicam força — pegada ativa é R5/R6 (N5) |
| `gameplay/action_composer.gd` / `action_library.gd` | Bases (`BASES[0..8]`) e ações cíclicas | `BASES[7]` sobrevive à depreciação; `flex` alimenta `_auto_insertion` |

### 7.2 Rig e Active Body

| Arquivo | Papel | Por que está aqui |
|---|---|---|
| `rig/active/active_body.gd` (445 linhas) | Corpos, juntas, `drive()`, `apply_grip`, `make_segment`, `fit_skin_contact`, `present()` | Única autoridade motora; dono do joelho de chão 0,22, do `support_scale` 0,82, do momento de tronco 0,85 e do `apply_grip` (R2, R5) |
| `rig/active/lab.gd` (661 linhas) | `_physics_process`, `tick_reference`, `postural_region`, `start_pose_transition`, `create_seat`, `pull_segment` | Ordem do quadro; `postural_region` liga a memória postural |
| `rig/active/pose_reference.gd` (116 linhas) | Referência dinâmica: `capture`, `apply`, `snapshot`, `blend_from` | Foto da transição e blend (R3) |
| `rig/active/postural_memory.gd` (246 linhas) | Memória postural + `floor_leg_reference` | Nunca resetada em `select_position`; pernas no chão decaem a 0 a 3/s (R2, R3) |
| `rig/active/support_response.gd` (69 linhas) | `offset`, `brace`, `traction`, passo (`steps`, cooldown 0,32 s) | Passo repetido é H-P2E-1 (deriva de rear, R3) |
| `rig/active/muscle_profile.gd` (56 linhas) | Ganhos, `STATES`, `max_force`/`max_torque` padrão | Padrão contra o qual os valores da BUBUROSTO são menores |
| `rig/active/buburosto_muscles.tres` | `radius_factor`, `max_force`, `max_torque` da BUBUROSTO | Orçamento de torque menor (H-P0-5, não testada) |
| `rig/active/segment.gd` (41 linhas) | Segmento rígido; aviso "Velocidade excepcional" | Ruído nos logs das duas medições da 2.1.2; causa não investigada |
| `rig/full_body_pose.gd` (175 linhas) | `apply` (FK + `solve_leg`), IK de perna | Plant zero no chão; `solve_leg` só mistura com `support_weights > 0`; alcance limitado (R2, R3) |
| `rig/ground_balance.gd` (129 linhas) | `integrate`, casco de apoio, `height`/`velocity` | Altura virtual da raiz; não chamado no `tick()` de piso (R3) |
| `rig/character_profile.gd` (156 linhas) | Limites, `contact_band = 0,045`, `balance_gain = 0,65`, `pose_response = 8` | Limites herdados pelas duas personagens |
| `rig/buburosto.tres` / `rig/rose_131.tres` | Perfil da personagem (ossos, massa, solas, colisores, câmera) | Proporções da BUBUROSTO (leg 0,846, massa 46 kg, só pelve com caixa) |

### 7.3 Tecido e contato

| Arquivo | Papel | Por que está aqui |
|---|---|---|
| `cloth/xpbd.gd` (603 linhas) | Solver XPBD do tecido; `solve_surface_contacts`, `solve_hold`, `project`, `limit_surface_travel` | **Não alterar sem pedido com defeito medido (AGENTS.md).** Opção (b) o reutilizaria só via API pública (R5) |
| `cloth/body_envelope.gd` (287 linhas) | Envelope de pele; `contact`, `capsule_entry`, `ray_entry`, refit a 1/18 s | Primitivas de varredura reutilizáveis (opções (a)/(d)); defasagem até ~55 ms (R5) |
| `cloth/controller.gd` (424 linhas) | Figurino, `collision_shapes()`, `step`, qualidade | `collision_shapes()` agrega plano + envelope + formas dos corpos — a lista que a opção (a) consultaria (R5) |
| `mechanics/moving_contact.gd` | Elipsoides fixos, `sweep(a, b, radius)` segmento-vs-elipsoide | **Órfão**: a primitiva que falta à peça (R5) |
| `dynamic/contact.gd` | Zonas fixas + `sample` | **Órfão** (R5) |
| `mechanics/soft_tissue.gd` | Envelopes `chest_press`/`hip_press`, centros fixos no bind | **Órfão**: só visual; não realimenta nenhum proxy (R5) |

### 7.4 Testes e ferramentas

| Arquivo | Papel |
|---|---|
| `tests/postural_fidelity_test.gd` (91 linhas) | Suíte postural da Rosé; 6 poses + 30 transições. Ajustar com a depreciação (R1) |
| `tests/buburosto_postural_fidelity_test.gd` (novo) | Suíte postural própria da BUBUROSTO (R2) |
| `tests/piece_initial_entry_test.gd` | Entrada da peça; 24 falhas no 5802. Afirma sobre `_zone` |
| `tests/adult_present_test.gd`, `tests/adult_gameplay_test.gd`, `tests/adult_position_test.gd`, `tests/adult_underdesk_test.gd`, `tests/adult_oral_climax_test.gd`, `tests/presentation_position_test.gd` | Apresentação, gameplay, posições, autonomia oral, clímax oral, specs por posição (R1, R4) |
| `tests/stability_hotfix_test.gd` | **BUBUROSTO**: 20 ciclos livres + 6 posições; padrão de troca de personagem |
| `tests/hip_contact_gameplay_test.gd` | **BUBUROSTO**: contato de quadril por vértice de malha |
| `tests/stability_observation_test.gd`, `tests/vitality_test.gd` | Olhar solto; Vitality (stub, não a cena — C17) |
| `tests/posture_capture.gd`, `tests/stability_capture.gd` | Capturas; `posture_capture` **trava em headless** (C18) |
| `tests/adaptive_pose_control_test.gd` | Base 7; **continua válido após a depreciação** |
| `tests/cloth_skin_sweep_test.gd`, `tests/cloth_contact_test.gd` | Telemetria de penetração do tecido; padrão a reaproveitar para a sonda da peça (R5) |
| `phase-2-2/probe_buburosto.gd` + `probe-5802-buburosto.log` | Sonda própria da BUBUROSTO (fora do repositório); primeira medição direta das 6 poses na BUBUROSTO no 5802 |

---

## 8. Decisões pendentes e conflitos

### 8.1 D1–D5 — já existem, não são novas (status em 2026-12-04)

Ver `phase-2-2/DECISIONS_D1_D5.md`. Resumo do status em 2026-12-04 — **D1–D5 todas decididas; não repeti-las como se fossem novas**:

| # | Decisão | Status |
|---|---|---|
| D1 | Prone: alvo baixo ou elevado? Se elevado, qual apoio físico sob pelve/peito e qual altura/tronco-alvo? | **Decidida por Lucas em 2026-12-04: os próprios joelhos** (joelhos na superfície, coxas sustentando a altura da pelve, tronco horizontal, peito apoiado; sem corpo externo, cunha ou travesseiro). Valores-alvo medidos na R2 (pelve 0,400 m, tronco −0,493, joelho 108°). Resta a ancoragem de cadeia fechada (joelhos pairam ~0,10 m sem carregar peso). V4 confirma D1 — a "divergência V4 vs. D1" da primeira versão estava errada. |
| D2 | Contato: a correção age na peça, no corpo, ou em ambos, e em que ordem? | **Decidida por Lucas em 2026-12-04: a correção age na peça; remover o puxão do corpo** (`apply_grip`). O corpo mantém a autonomia; a peça é contida pelo contato. Implementação na R5. |
| D3 | Contato: opção (a), (b), (c) ou (d) — ou combinação? | **Decidida por Lucas em 2026-12-04: fazer o recomendado** — (c) sistema compartilhado com parâmetros por personagem + (d) CCD/subpassos como complemento obrigatório. Implementação na R5. |
| D4 | Low front deve favorecer zona oral ou vaginal? | **Decidida por Lucas em 2026-12-04: oral** — confirmado pelos vídeos (V3, V6, V7, V9 mapeiam `low_front` para a zona oral). Restam os dois defeitos de código independentes (H-P3-1/H-P3-2), corrigidos na R4. |
| D5 | Surface: omitir o botão ou renderizá-lo desabilitado como "depreciada"? | **Decidida por Lucas em 2026-12-04: botão desabilitado como "depreciada"** (não omitido — contra a recomendação do diagnóstico). R1 concluída. |

### 8.2 Decisões novas criadas pelos vídeos (só estas dependem do usuário)

| # | Decisão | Opções | Bloqueia | Contexto |
|---|---|---|---|---|
| N1 | Supina de pernas para cima (V6-D) é requisito da Fase 2.2 ou backlog? | 2.2 / backlog | R6 | Única pose inteiramente nova do conjunto. Se entrar na 2.2, é trabalho de porte parecido com o do prone, no sentido inverso (sustentar pernas no ar). Não há menção a ela no diagnóstico |
| N2 | Rosto visível durante `rear`: cabeça virada, espelho/face-cam ou corte para close frontal? | Cabeça virada (V5/V6-C) / face-cam ou espelho (V8) / corte (V1/V7) | R6 | Cabeça virada: R0 mediu yaw máximo +51,05° (cadeia ~128° vs ~180°) — **não alcança; fallback necessário**. Face-cam custa uma segunda câmera no S25. Corte é o mais barato e já existe como linguagem (V1/V7) |
| N3 | Variante chair inclinada sobre encosto (V2): pose nova ou variante de `chair`? | Pose nova / variante de `chair` / fora de escopo | R6 | Afeta menu e transições. O encosto como corpo estático é requisito em qualquer variante |
| N4 | Duas peças simultâneas (V6-E): entra em algum momento? | Backlog explícito / fora de escopo | Nada na 2.2 | Registrado como backlog; exigiria duas instâncias de contato com alvos distintos |
| N5 | Mão ativa na peça (V7) e na cabeça (V9): escopo da 2.2? | Incluir em R5 (IK com alvo móvel + coordenação mão–cabeça) / visual apenas / deferir | R5/R6 | A mão é contato da personagem, não da peça. Sem decisão, a mão continua visual e o movimento da cabeça parecerá desconectado da peça |
| N6 | Convenções de apoio por pose onde os vídeos não mostram os apoios (V2 pés; V3 postura inferior; V5 braços; V8 joelhos/mãos; V9 postura inferior) | Decisão registrada por pose / material complementar | R2/R6 | Nenhuma especificação de apoio pode ser fechada só com estes vídeos |
| N7 | Se o yaw cervical não alcançar a cabeça virada (V5/V6-C): qual fallback? | Face-cam / corte para close / gesto reduzido | R6 | **Medido na R0 (2026-12-04): yaw máximo cabeça-vs-peito +51,05°, cadeia total ~128° contra ~180° necessários — o fallback é necessário.** Resta decidir qual (N2). |

### 8.3 Conflitos registrados (documentação × testes × implementação)

Registrados, não resolvidos silenciosamente. Os mais graves (lista
completa: auditoria §14, C1–C18):

- **C9 — Prone: alvo vs teste vs nome.** GUIDELINE.md pede "De bruços com
  quadril alto"; `POSITIONS["prone"].name = "De bruços elevada"`; o teste
  aceita bruços baixo (y 0,04–0,22, tronco −0,06–0,45). **Parcialmente
  resolvido por V4 + `prone-reference.jpg`:** o alvo visual é deitada de
  bruços com quadril alto. **Resolvido em 2026-12-04:** D1 decidida (joelhos) e valores-alvo medidos na R2 (pelve 0,400 m, tronco −0,493); a suíte da BUBUROSTO aceita pelve 0,38–0,52 m com `chest_up < −0,40` e reprova o corpo dobrado (8 falhas com o código antigo). Resta a ancoragem dos joelhos.
- **C13 — Surface = chão vs cena de referência.** TECHNICAL_DEBT.md:
  "Sobre superfície é o chão"; a depreciação tira a "mesa" de escopo, mas
  o prone elevado (D1) reabre a mesma pergunta com outro nome — V4 mostra
  que o apoio nos joelhos é parte da pose. A resposta
  a C13 é a decisão D1, não a depreciação.
- **C1 — Comentário do pitch −8° mente.** `gameplay.gd:537` promete tronco
  "perto de −0,22"; medido +0,09 (Rosé) e +0,044 (BUBUROSTO). Corrigir o
  comentário no mesmo tipo de commit que mexer no pitch.
- **C2 — CHECKPOINT sem 2.1.2.** O arquivo de estado oficial termina na
  2.1.1; o relatório 2.1.2 e o ZIP candidato existem. Atualizar em R7.
- **C3–C7 — Documentos desatualizados com afirmações falsas.**
  TECHNICAL_DEBT ("testes ainda não executados", folga da surface 0,58/
  0,32 vs código 0,28/0,18); NEXT_STEPS §1 (baseline sem nenhuma medição
  correspondente); `next_steps_2.md` §6.3 (`observation.rest()` "ainda lê
  `sk`"); NEXT_STEPS_3 §3 item 1 ("11 testes não executados após
  `29853c4`"). Corrigir em R7 ou registrar como débitos abertos.
- **C10 — Números da mensagem do commit 5802 sem origem rastreável**
  ("12 falhas"/"6 falhas" vs medido 15/7). Não citar a mensagem do commit
  como medição.
- **C11 — Relatório 2.1.1 vs baseline fresca do 523.** Explicação: a 2.1.1
  tem como base o `877e0ce`, não o `523cac0`. A comparação correta é 5802
  vs baseline fresca do 523.
- **C15 — `_present_point("chest")` vs teste.** O ponto fica fora do canal
  mamário; `adult_present_test` PASS no 5802 aceita o ponto atual. Teste e
  diagnóstico divergem sobre o que é "entre os seios".
- **C16 — Testes leem `sk`, não o corpo físico.** `adult_position_test` e
  `presentation_position_test` consultam `g.sk` (esqueleto numérico) nas
  asserções; a Fase 1 migrou `observation.rest()` para `core.skin`, mas as
  asserções não. Revisar sem afrouxar.
- **C17 — `vitality_test` verde vs comportamento real.** Usa
  `tests/vitality_stub.gd` (jogo e corpo falsos), não `main.tscn`; 2
  ERRORs `!is_inside_tree` nos logs. O verde não prova a Vitality no jogo
  real.
- **C18 — `posture_capture.gd` trava em headless.** `snap()` aguarda
  `frame_post_draw` sem renderização. Capturas posturais headless precisam
  de outro caminho (sonda numérica + S25).
- **C8 — CHECKPOINT: "falha conhecida de `adult_position_test` na câmera
  traseira".** A asserção passa desde a Fase 1; o que resta é quadro visual
  ruim + "base presa no quadril".
- **C12 — Correção de registro.** O diagnóstico dizia
  "`S25_RESULTADO_2_1_2.md` está em branco"; o arquivo tem 2.438 bytes e
  é um modelo com checkboxes vazios — está não-preenchido, não vazio.
- **C14 — ARCHITECTURE.md:** cabeçalho diz "1.4.9.3", conteúdo descreve o
  estado 5802.
- **C4 — Folga da surface no TECHNICAL_DEBT** (ver C3–C7).

### 8.4 O que os NEXT_STEPS propõem e NÃO existe (não confundir)

NEXT_STEPS.md §5 e `next_steps_2.md` §§1–6 propõem — **nada disso existe
no código**: peça ancorada ao quadril (sem ficar presa na lente); 3 modos
canônicos (`oral`/`vaginal`/`chest`) com `cycle_present()` ciclando os 3;
geometria de titjob com canal ao longo do esterno; ritmo de clímax 25–45 s;
`wetness`/`wet_depth` em `DihSkin`; olhar ativo com `eye_rest`; jiggle
estendido para `chest` e vaginal; háptica de encaixe/batida/ejaculação;
suor/micro-brilho. Registrar como proposta evita que o roadmap seja lido
como se esses sistemas já existissem. Nenhum deles entra nas fases R0–R7;
se algum for desejado, é decisão de produto separada, após a Fase 2.2.

---

## 9. Próximo passo recomendado

**Status em 2026-12-04: R0, R1 e R2 concluídas; R3 em andamento (rear, stand_lean, câmera≠pose). O texto abaixo é o plano original, mantido como registro — os itens 1–5 já aconteceram.**

**A primeira implementação a executar após a aprovação do usuário é R0 +
R1: responder D1–D5 (e, com elas, N1–N7 onde bloqueiam) e, na mesma
entrega, depreciar a Surface.**

Ordem concreta:

1. **Usuário responde D1–D5** (folha de uma página em
   `phase-2-2/DECISIONS_D1_D5.md`) **+ N1, N2, N3 e N5** (as novas que
   bloqueiam R6/R5; N4 e N7 podem esperar — N4 é backlog, N7 depende de
   medição). Uma linha por decisão basta.
2. **Criar a branch** `rose/buburosto-phase-2-2-refinement` a partir de
   `5802b16a` (não criada até aqui).
3. **R0 — instrumentação:** sondas de leitura (prone, transição chão→
   `stand_lean`, série de rear, contato §8.5) + medição do yaw cervical
   e do ganho px→m do arraste. Sem mudar comportamento de jogo.
4. **R1 — depreciação da Surface** (C1 do diagnóstico): flag + filtro +
   guardas (menu, `select_position`, save) + ajuste dos 4 testes +
   registro da decisão em CHECKPOINT.md. Verificação: teste novo de
   depreciação + 12 suítes repetidas 2×.
5. **R2 — prone (V4) + suíte da BUBUROSTO**, com o apoio físico decidido
   em D1.

Por que começar por R1 e não pelo prone: a depreciação é o trabalho
menor, com o mecanismo mapeado e o risco baixo; ela limpa a suíte
postural (que perde a surface e o check surface≠prone) e o roteiro S25
antes que o prone e o contato sejam medidos contra eles. Começar pelo
prone sem D1 seria implementar contra um alvo sem apoio físico definido —
exatamente o erro que produziu o corpo enrolado.

**O que NÃO fazer em seguida:** não iniciar a Fase 3; não implementar o
contato (R5) antes de D2/D3 e das sondas; não criar a pose supina (R6)
antes de N1; não prometer a cabeça virada (V5) antes de medir o yaw
cervical; não declarar nada resolvido sem prova no S25.

**Estado atual (2026-12-04):** D1–D5 decididas; branch criada e empurrada (HEAD `3f6f607`); R2 verificada (regressão 13 suítes × 2 corridas, 39 falhas/corrida, determinística). Próximo: concluir a R3 com o limite orientado por Lucas (sem ajoelhar/levantar, sem contato com CCD, sem modelo de carga — o específico da ROSE apenas; o porte do sandbox entra como refinamento quando o código da S2/S3 chegar), depois R4 (low front, oral, alinhamento do rear — D4 decidida: oral), R5 (contato (c)+(d) — D2/D3 decididas), R6 (só com N1/N2/N3/N5) e R7 (regressão + docs + ZIP). N2 segue aberta (qual fallback, já que o yaw não alcança); N1, N3, N5 seguem abertas.

---

## Apêndice — fontes e arquivos

- Análise de vídeos: `phase-2-2/video-analysis.md` (V1–V9, sheets em
  `phase-2-2/video-refs/v1-sheet.jpg … v9-sheet.jpg`; originais em
  `~/workspace/user/media_library/video/{49,77,c0,9d,e6,69,23,25,c8}/…mp4`;
  quadros extras descartáveis em `/tmp/vrefs/`).
- Análise de estados: `phase-2-2/video-state-analysis.md` (respiração, toque,
  reações, progressão/clímax, interação — 2.566 linhas após a varredura em fps nativo de 2026-12-04).
- Especificação de reprodução: `phase-2-2/VIDEO_REPRODUCTION_SPEC.md` (por
  cena: postura, linha do tempo de estados, respiração, toque, reações,
  progressão/clímax, interação, câmera, critérios verificáveis; §3 máquinas
  de estado; §4 índice cena → fase; §5 decisões de produto; §6 lacunas; 3.177 linhas após a varredura em fps nativo de 2026-12-04).
- Diagnóstico: `phase-2-2/DIAGNOSIS_2_2.md` (§§0–13 + apêndice).
- Auditoria: `phase-2-2/repo-audit.md` (§§0–17).
- Decisões: `phase-2-2/DECISIONS_D1_D5.md`; referência de prone:
  `phase-2-2/PRONE_REFERENCE.md` + `prone-reference.jpg` (V4 é a mesma
  cena em movimento).
- Rascunho da suíte: `phase-2-1-2/BUBUROSTO_POSTURAL_SUITE_DESIGN.md`.
- Relatório 2.1.2: `VALIDATION_1_4_10_PHASE_2_1_2_CANDIDATE.md`; logs em
  `phase-2-1-2/logs-523/` e `phase-2-1-2/logs-5802/`; roteiro S25 em
  `phase-2-1-2/S25_ROTEIRO_2_1_2.md`; folha de registro em
  `phase-2-1-2/S25_RESULTADO_2_1_2.md` (modelo, não-preenchido).
- Sonda da fase 2.2: `phase-2-2/probe_buburosto.gd`,
  `phase-2-2/probe-5802-buburosto.log`.
- Checkout verificado: `phase-2-1-2/proj-5802/` (branch `rose/buburosto-phase-2-2-refinement`, HEAD `3f6f607`, empurrada para o remoto em 2026-12-04 — https://github.com/greenspyder/Blender/tree/rose/buburosto-phase-2-2-refinement).
- R2: `phase-2-2/r2-logs/R2_C3.md`, `R2_C4.md`, `R2_C5.md`, `REGRESSION_R2.md` (regressão 13 suítes × 2 corridas, 39 falhas/corrida).
- Sandbox S2: modelo de carga, estratégia de quadril, faixas por perfil (merge `ca6021d` no main do sandbox; ajoelhar 3/8 ordem-dependente — código não está neste disco).
  Correção: `phase-2-2/proj-5802/` não existe no disco.
- ZIP candidato: `phase-2-1-2/ROSE_1_4_10_Phase_2_1_2_Candidate_5802b16a.zip`
  (43.871.966 bytes, SHA-256
  `fa1c8e41c04e8d4f303404d9818b61e430c7aca071bb5f3270829727219b1958`).
