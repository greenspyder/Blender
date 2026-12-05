# Especificação de reprodução dos vídeos de referência — ROSE 1.4.10, Fase 2.2

**Data:** 2026-12-04 · **Baseline:** `5802b16a` · **Personagem prioritária:** BUBUROSTO
**Natureza:** especificação APENAS. Nada foi implementado, nenhuma branch criada,
nenhum commit feito, nenhum arquivo do repositório tocado por este documento.
**Fontes:** `video-analysis.md` (postura, transição, contato, arquitetura),
`video-state-analysis.md` (estados, respiração, toque, reações, clímax,
interação — 2.240 linhas), `docs/roadmap/ROSE_1_4_10_VIDEO_REFERENCE_ROADMAP.md`
(R0–R7, decisões), `phase-2-2/DIAGNOSIS_2_2.md` (diagnóstico técnico).
Vídeos originais em `~/workspace/user/media_library/video/`; pranchas de quadros
em `phase-2-2/video-refs/v1-sheet.jpg … v9-sheet.jpg`.

## Changelog

- **2026-12-04 — Varredura em fps nativo (detalhes sexuais).** Quatro frentes
  de medição quadro a quadro nos trechos de clímax/fluido e de contato rítmico
  dos 9 vídeos (V3 30 fps, V7 30 fps, V8 24 fps, V9 25 fps, V4 20 fps, V5
  30 fps, V6 50 fps, V1 60 fps, V2 30 fps). Achados incorporados nas seções
  correspondentes e no consolidado (§§1, 3, 5, 6, 7): **V3 — 4 pulsos de
  jato** (74,80–75,75; 76,67–77,08; 79,03–79,97; 80,80–81,30 s; ~2,8 s de
  jato em 6,5 s de evento; oral retomada entre os pulsos 3 e 4); **reação da
  peça: não observável em nenhum vídeo** (V3/V7: ponta visível sem mudança
  detectável; V8: peça nunca visível 36–52 s; V9: pixel-art impede resolver);
  frequências medidas por FFT/contagem (V1-R1 ~1,3 Hz; V2 ~1,0 Hz; V4
  ~1,5 Hz; V5 ~1,0 Hz; V6-A ~0,7 Hz, B ~3,0 Hz, C ~1,6 Hz, D ~2,78 Hz (G21 resolvida, 2026-12-05), E sem vaivém); pausa
  pré-clímax medida (V7 ~1,8 s; V9 ~4 s; V8 ~5 s; **V1 não tem pausa**);
  V6-D corrigido (fluido começa ~358,6 s, não ~364 s; retirada total da peça
  360,8–364,0 s durante o escorrimento); V5 com fase limpa longa
  (~68–87,6 s) e retorno abrupto pela peça (~87,6 s). Lacunas resolvidas:
  G5, G6, G8 (V3), G10, G13; parcialmente: G3, G7, G14, G15, G18; novas:
  G21–G26. Correções consolidadas: §7.1 itens 14–24.
- **2026-12-05 — Varredura de medição (lacunas importantes).** Seis frentes
  quadro a quadro para fechar G21, G16, G22+G18, G12+G15, G24, G23+G7 (áudio
  G1 fora por decisão do usuário — sem caminho de desenvolvimento de áudio na
  ROSE). Achados incorporados nas seções correspondentes e no consolidado
  (§§1, 2, 3, 5, 6, 7): **V6-B ~3,0 Hz, C ~1,6 Hz, D ~2,78 Hz** (B e D
  estavam aliased a 5 fps — não há um único "~2 Hz"); **V5 quadril por
  trecho** (T1 ~1,03 s, T2 parado, T3 ~1,37 s, T4-close 0,50 s, T5/T6 deriva
  lenta — não há "~1,0 Hz constante" do quadril); **V8 pausa sem oscilação
  periódica** (patamar + recuo, não período ~2 s); **V5-T2 onset ~18,7 s**;
  **V6-E2 onset ~440,2 s** com filetes finos em voo (única gramática aérea
  de V6); **V6-A5 sem depósito** — [NÃO OBSERVÁVEL] a 360p; **expressão em
  dois regimes** (snap 1–3 q vs. rampa 0,6–1,0 s); **V8 sem travamento
  boca↔quadril, V7 com travamento em lag zero**; **deformação aparente
  ~11–13%** da largura local (dent da R5 compatível em ordem de grandeza);
  **ponta de V3 com degrau único de −11,8%** através de P1, sem pulsação
  rítmica; **marca abdominal de V1 confirmada como anel estático**
  (desenho, não fluido). Lacunas resolvidas: G7 (marca), G12, G15, G16
  (período/amplitude), G18 (onset E2), G21, G22, G23 (V3); parcialmente: G16
  (velocidade de pico), G18 (A5), G24. Correções consolidadas: §7.1 itens
  25–33.

## 0. Como ler este documento — e o que "reproduzir" significa aqui

### 0.1 Objetivo

Este documento existe para que uma IA (ou uma pessoa) consiga reproduzir as
cenas dos 9 vídeos apenas lendo ele — sem voltar aos vídeos. Para cada cena ele
especifica: postura completa, linha do tempo de estados com durações e
gatilhos, respiração, toque, reações, progressão e clímax, interação entre as
personagens, câmera quadro a quadro, e os critérios verificáveis de cada
comportamento, com tolerâncias quando mensuráveis.

"Reproduzir" aqui significa **equivalência de comportamento observável**, não
identidade de pixel: a mesma pose, os mesmos estados, as mesmas transições, os
mesmos regimes de contato, os mesmos marcadores de câmera — dentro das
tolerâncias declaradas. Nenhum vídeo é uma especificação fechada de ângulos em
metros: os vídeos são imagens 2D sem calibração de escala, amostrados a 1 fps
na maior parte da análise, sem áudio ouvido. Onde este documento não pode
fechar um número, ele diz que não pode, marca a incerteza e dá o método para
medi-la no projeto.

### 0.2 Convenções de status — ler antes de implementar qualquer item

Cada afirmação carrega um marcador. **Nunca trate uma estimativa como fato.**

- **[FATO]** — observável diretamente nos quadros (durações, cortes, posições,
  presenças/ausências, sequências). Pode ser usado como requisito.
- **[ESTIMATIVA]** — valor aproximado extraído visualmente, com incerteza
  declarada (ex.: frequências por contagem de picos, ângulos por inspeção 2D).
  Pode ser usado como alvo inicial; deve ser re-medido no projeto antes de
  virar critério de aceite.
- **[HIPÓTESE]** — proposta de implementação derivada dos fatos. Deve ser
  validada por sonda ou captura antes de virar requisito.
- **[DECISÃO PENDENTE]** — só o usuário pode decidir. Não há resposta nos
  vídeos nem no código. A implementação não pode inventá-la.
- **[NÃO OBSERVÁVEL]** — fora de quadro, sem áudio, ou abaixo do limiar da
  amostragem. Registrar como lacuna (§6), não como ausência do fenômeno.

Tempos: aproximados, incerteza de ±1 s salvo onde indicado (cortes detectados
por variação de cena, flash de V9 medido a 10 fps). Ângulos: estimativas visuais
2D salvo onde indicado. Frequências citadas (~1,5 Hz em V1-R, ~0,5 Hz em V3-O3)
são estimativas visuais por contagem de picos, com incerteza registrada nas
fontes.

### 0.3 Estado das decisões no momento de escrita deste documento

| Decisão | Status em 2026-12-04 | Efeito nesta especificação |
|---|---|---|
| D1 — Prone: apoio físico | **Decidida:** ela se apoia nos próprios joelhos (joelhos na superfície, coxas sustentando a altura da pelve, tronco horizontal para a frente, peito apoiado, pernas dobradas a partir dos joelhos; nenhum apoio externo, cunha ou travesseiro). Alturas-alvo de pelve/tronco a medir na BUBUROSTO depois de implementar | A especificação de V4 confirma D1: quadros revistos em 2026-12-04 a pedido do usuário mostram os joelhos na cama sustentando o quadril elevado (coxas em ângulo acentuado, canelas para trás). Ver §2.4. R2 em andamento |
| D2 — Contato: onde age a correção | **Decidida:** age na peça; remover o puxar-o-corpo (`apply_grip`) | Todo contato especificado aqui age sobre a peça; o corpo mantém a autonomia |
| D3 — Contato: arquitetura | **Decidida:** (c) sistema compartilhado com parâmetros por personagem + (d) CCD/subpassos | Os regimes de contato do §3 são especificados contra essa arquitetura |
| D4 — Low front: zona favorecida | **Decidida:** oral (confirmado por V3, V6, V7, V9) | `low_front` oral em todas as cenas |
| D5 — Surface: botão | **Decidida:** desabilitado como "depreciada" | R1 concluída (8 commits, HEAD `e5d7cdd`); `surface` não aparece em nenhuma cena desta especificação |
| N1 — Supina pernas para cima (V6-D): 2.2 ou backlog? | **[DECISÃO PENDENTE]** | V6-D especificado como pose nova; implementação só com a decisão |
| N2 — Rosto visível em `rear`: cabeça virada, espelho/face-cam ou corte? | **[DECISÃO PENDENTE]** (N7 respondida: ver abaixo) | As três soluções estão especificadas por vídeo; a escolha é de produto |
| N3 — Chair inclinada (V2): pose nova ou variante de `chair`? | **[DECISÃO PENDENTE]** | V2 especificado como variante de apoio; o registro no menu depende da decisão |
| N4 — Duas peças simultâneas (V6-E) | Backlog explícito | Especificado em V6-E, fora do escopo da 2.2 |
| N5 — Mão ativa na peça/cabeça (V7/V9): escopo da 2.2? | **[DECISÃO PENDENTE]** | Mão ativa especificada por cena; inclusão em R5 depende da decisão |
| N6 — Convenções de apoio onde os vídeos não mostram | **[DECISÃO PENDENTE]** | Cada lacuna de apoio está registrada por cena (§6); cada uma precisa de convenção registrada |
| N7 — Fallback se o yaw cervical não alcançar a cabeça virada | **Respondida como medição (R0):** yaw máximo cabeça-vs-peito +51,05° (limite 40° no perfil), cadeia total ~128° contra ~180° necessários; rosto não fica visível em `rear` (149–173° da câmera traseira). Fallback (N2) necessário | V5/V6-C não podem ser reproduzidos por torção cervical sozinha; o fallback é N2 |

**Estado do trabalho em 2026-12-04:** R0 concluída (branch
`rose/buburosto-phase-2-2-refinement` criada, instrumentação medida); R1
concluída (Surface depreciada, 8 commits); **R2 em andamento** (prone com apoio
nos joelhos + suíte postural própria da BUBUROSTO). R3, R4 e R5 aguardam R2.
Nenhum ZIP gerado; nada validado no Galaxy S25.

### 0.4 Poses ROSE citadas

`chair`, `prone`, `chest_close`, `low_front`, `stand_lean`, `rear` — conforme o
diagnóstico da Fase 2.2. `surface` está depreciada (R1) e não aparece. "Oral" é
zona de interação, não pose. `chest_close` é gesto de apresentação sobreposto a
uma pose, não uma pose — exceto onde indicado.

---

## 1. Regras transversais (valem para todas as cenas)

Estas regras são o contrato comum. Cada cena do §2 as instancia; nenhuma cena
as contradiz.

### 1.1 Ponto de contato que acompanha o segmento

**[FATO, transversal]** O padrão de contato dominante em todos os vídeos é um
só: o ponto de contato segue o segmento que toca. Peça↔quadril (V1/V2/V4/V5/
V8), mão↔peça (V7), mão↔cabeça (V9), mãos do parceiro↔quadril (V4), mão
esquerda↔peça clara (V6-E). A falha a evitar é o ponto fixo no mundo enquanto
o corpo oscila — que produz penetração, perda de contato ou vibração.
**[HIPÓTESE]** Generalização de implementação: todo contato mantido deve ter
como alvo o segmento tocado, não um ponto no mundo. Critério: em oscilação,
o ponto de contato desloca-se com o segmento com atraso indetectável a 1 fps
(verificar a fps cheio em R5).

### 1.2 Câmera ≠ pose

**[FATO, transversal]** Em V1, V3, V5, V6, V7 e V9, trocas de enquadramento
(traseira↔frontal, POV↔close, perfil↔frontal, insert frontal) acontecem sem
nenhuma mudança corporal. A ROSE deve trocar de câmera sem tocar na pose.
Critério verificável: trocar a câmera no meio de um loop e verificar que pose,
apoios e fase da oscilação permanecem idênticos (teste de R3).
**[FATO]** A gramática de câmera é parte do estado: cortes duros, fades para
preto, wipes diagonais, tela dividida, cartelas de diálogo e de passagem de
tempo, grade de cor, flash preto, dissolve — todos marcam transições de estado
sem que o corpo mude de pose. Na ROSE, isso corresponde a estados de câmera
acoplados à intensidade, com o corpo parado.

### 1.3 Expressão por estados discretos em estágios cumulativos

**[FATO, transversal]** Os estados de expressão são discretos e recorrentes,
não contínuos: V7 tem 4 estados; V8 tem 7 estados no espelho; V9 tem 2 em
perfil + 1 frontal; V5 tem a escada rubor → língua → corações → suor → sopro
→ grade rosa. As trocas são abruptas entre quadros amostrados; nenhuma
transição gradual é visível a 1 fps. Os estágios são cumulativos: entram e não
saem (exceto o fluido, que tem ciclo próprio — ver §1.4).
**[HIPÓTESE]** Um canal de expressão por estados discretos com transições
rápidas reproduz melhor estas referências do que uma interpolação contínua
acoplada à intensidade. A velocidade real das transições exige medição a fps
cheio (a 1 fps, uma transição de 0,2 s e uma de 0,9 s são indistinguíveis).
**[FATO]** Os olhos são o canal de estado mais legível do conjunto: grau de
abertura correlacionado com a profundidade/intensidade do contato (V3: cabeça
embaixo → olhos fechados; cabeça afastada → olhos abertos). O rubor é o
marcador cromático de intensidade (cresce de F1 a C1 em V1; constante em V2;
estágios em V5).
**[HIPÓTESE]** Os marcadores gráficos de estado (corações, suor desenhado,
linhas de velocidade, nuvens de sopro, grade de cor) são camadas de
apresentação separáveis do rig corporal — na ROSE, correspondem a canais de
expressão/efeito, não a juntas.

### 1.4 Fluido como estado com ciclo próprio

**[FATO, transversal]** O fluido tem gramática própria por vídeo e ciclo
próprio: aparecer → persistir → limpar → reaparecer. Em V5 aparece ~18,7 s,
some (~68–87,6 s — fase limpa longa, ~17 s ou mais, com o contato continuando)
e volta **abrupto em ~87,6–88,0 s, começando pela peça** (correntes espessas
na haste e nas coxas do POV) e só depois nas nádegas; **nunca há jato em V5**
— os três eventos são acúmulo/escorrimento. Em V6-C e V6-D há dois eventos
por segmento com limpeza no meio (C1 limpa em ~288–290 s; D2 começa
**~358,6 s**, não ~364 s, dura ~6,1 s, com a peça fora de quadro em
360,8–364,0 s durante o escorrimento, e flashes brancos em ~357,6 s e
~364,4 s marcando abertura/fechamento); em V4 há evento único → retirada →
escorrimento; em V3, V7, V8 e V9 há evento único + resíduo persistente. Em
V6-E há a única gramática aérea de V6: **filetes finos em voo** — arcos
brancos finos no ar sobre o cabelo/rosto a partir de ~440,2 s, que pousam e
viram depósito denso em ~0,8 s (distinto do jato espesso em arco de V3 e do
filamento esticado de V6-C1). Em V5-T2 e V6-A não há componente aérea: T2 é
escorrimento (filete depositado) e A5 não tem evento resolvível. A
limpeza entre ciclos não exige parada do contato (V6-C).
**[HIPÓTESE]** Implementar fluido com transições explícitas
aparecer/persistir/limpar/reaparecer, ligadas ao loop e não só ao clímax.
O erro a evitar é tratar a ejaculação como evento instantâneo que some no
quadro seguinte.
**[FATO]** Saliva e fluido de clímax são fluidos distintos, com origem e
direção diferentes: a saliva desce da boca por gravidade (V3, a partir de
~37 s, fio fino filamentoso em O3, distinto do fluido do clímax; V9, fio que
**pende do queixo e termina no ar, sem tocar a peça** — não um fio contínuo
boca↔peça); os jatos do clímax sobem de baixo do quadro em arco sobre a face
(V3, 4 pulsos 74,80–81,30 s). Em V7 o fluido é fios aéreos finos + resíduo
estático; em V8, filete contínuo único por gravidade (~1,3 s), sem componente
aérea; em V9, massa estática no ponto de contato + gotejamento lento — três
gramáticas distintas, não intercambiáveis.

### 1.5 Pausa pré-clímax (hipótese de estado próprio)

**[FATO, transversal — medido a fps nativo em 2026-12-04]** Uma pausa de
contato interrompido precede o fluido em V7, V9 e V8, com durações medidas
quadro a quadro: V7 — boca fora da peça **~1,8 s (53,2–55,0 s)**, um olho
aberto de lado + outro fechado (não ambos fechados), lábios fechados, cabeça
estática; V9 — boca aberta fora da peça **~4 s (s 30–33)**, fio de saliva
pendendo do queixo sem tocar a peça; V8 — peça oculta **~5 s (36–41,7 s)**,
com o quadril em patamar perto + recuo, **sem oscilação periódica** durante
a pausa (G16, 2026-12-05 — a estimativa de "período ~2 s" era amostragem
esparsa). Em todos, o fluido aparece **no
quadro seguinte ao fim da pausa** (V7 55,07 s; V9 34,08 s; V8 41,7–41,8 s).
A pausa é um estado próprio ("pausa") entre o loop e o fluido — máquina de
estados do clímax em três fases: pausa → fluido → resíduo. **Ressalva
restante:** a comparação da duração da pausa com as separações normais do
loop ainda não foi feita quadro a quadro (método no §6, G13 parcialmente
resolvido). **[FATO]** V1 é o contra-exemplo: **não há pausa pré-clímax** —
E1 (100–108 s) é contínuo e estacionário até o fade; a transição para o
clímax é puramente editorial. A pausa não é universal; é propriedade de
V7/V8/V9 (e, em forma longa, de V3 — P1, 63–71 s).
**[FATO]** Durante a pausa, um contato secundário contínuo mantém a
continuidade da cena: a pegada da mão na peça (V7 — com a ressalva de que a
mão está **fora de quadro durante a batida** 53,2–55,0 s, de modo que a
continuidade da pegada nesse intervalo é [NÃO OBSERVÁVEL]), a mão do
parceiro na cabeça + saliva (V9); em V8, sem mão, a oscilação lenta residual
do quadril cumpre esse papel (o "quadril mantido" de 1 fps é, a 24 fps, uma
oscilação lenta que continua).

### 1.6 Retirada como evento de estado

**[FATO]** A retirada completa da peça é uma transição de estado explícita,
não um instante do ciclo. V4 (**22,95–23,00 s**, ≤0,05 s — 1 quadro a 20 fps):
peça + mãos do parceiro somem juntas (as mãos saem durante a retirada,
~23,4–23,8 s, não em E3); estado posterior próprio (escorrimento/resíduo,
~24–27 s). Em V5, a perda de contato só ocorre por corte para o insert da
régua (edição, não física). Em V6, há **uma** retirada total dentro de um
segmento: V6-D, peça fora de quadro **360,8–364,0 s** durante o escorrimento
do fluido, com retorno imediato ao ciclo em ~364,8 s (sem reaproximação
lenta). **Nenhum vídeo mostra a personagem reagindo à perda de contato** (não
há "reaproximação" como evento, exceto o retorno lento de V3, que é um estado
próprio de aproximação de 1–2 s).

### 1.7 Condução por pose — quem conduz o quê

**[FATO, transversal]** Não há um único modelo de iniciativa. Assimétrica em
V1 (B conduz o contato, A reage); parceiro conduz em V2 e V4; personagem
conduz em V3, V6-E e nos inserts de V5; inversão de condução em V6-A (ela
repreende/flerta, depois o POV conduz); ela conduz o olhar e o POV o contato
em V5/V8. **Cada pose deve declarar quem conduz o quê** (POV, personagem,
mão); o modo de condução não muda sem transição de pose.
**[FATO]** Para a ROSE (personagem única + peça), o papel do parceiro equivale
à peça + câmera: a peça é o agente que se aproxima e mantém contato, e a
personagem reage sem iniciar contato com as mãos — exatamente o comportamento
de A em V1 (F/R e E1).

### 1.8 Respiração — canal próprio a medir, não observável nos vídeos

**[FATO, transversal — achado, não ausência de dado]** Nenhum ciclo
respiratório independente do movimento principal foi observável a 1 fps em
nenhum dos 9 vídeos. Em V1/V2, a respiração está sobreposta ao ciclo de
contato; em V3, só é legível na pausa P1 (63–71 s); em V4–V9, o tronco nunca
mostra um ciclo independente da oscilação da cabeça/quadril. Se a ROSE quiser
respiração visível, ela tem de ser um canal próprio, porque as referências não
isolam um. **Método:** série de pitch/volume do tórax da BUBUROSTO na sonda a
≥10 fps, repouso vs. intensidade máxima; decidir se o canal é torácico ou
facial/gráfico — ou registrar que a ROSE não terá respiração visível.
**[FATO]** Os vídeos usam a face e marcadores gráficos como canais de estado
no lugar da respiração (boca, rubor, suor, sopro, corações).

### 1.9 Pós-clímax — sem referência em nenhum vídeo

**[FATO, transversal]** Nenhum vídeo mostra retorno a neutro, afastamento ou
relaxamento após o clímax. V1: close estático pós-clímax (109–125,4 s) e
créditos — a única evolução é um filete de fluido que desce do queixo ao
peito e **cresce** (~70 px em ~15 s, ~5 px/s); a peça sobre o rosto é
pixelizada e estática; o olho visível está semicerrado, não fechado. V3:
retomada imediata da oral sem limpeza (e retomada **entre** os pulsos 3 e 4),
depois cartão. V4: estado estático com escorrimento até o fade (~27,2 s).
V5: termina em contato, no auge dos marcadores. V6: cortes para o próximo
segmento. V7: fluido persiste até o fim do arquivo (66,83 s) — boca termina
em "o" pequeno **fora** da ponta, olhos bem abertos; há gapes de boca
escancarada em ~56,3 s e ~60,9–61,2 s sem jato novo. V8: quadril elevado +
reflexo em estado (g) sustentado até ~50 s, fade 51–52 s. V9: resíduo + corte
frontal + corações até o fade e reinício do loop. **O que a ROSE fizer depois
do clímax é decisão de produto sem referência nestes vídeos** — ver §5.

### 1.10 Mão livre com estado próprio

**[FATO, transversal]** Em nenhum vídeo o gesto da mão livre segue o ciclo do
contato: aceno (V6-C), régua (V5), segurar o tronco (V6-A), segurar a peça
escura (V6-E), punho no lençol (V4), pegada contínua (V7), mão do parceiro na
cabeça (V9), mãos entrelaçadas entre os joelhos (V1), mãos no encosto (V2).
Cada gesto tem lógica própria (social, medição, apresentação, apoio, fixação).
**[HIPÓTESE]** Na ROSE, a mão livre não pode ser só "IK seguindo o corpo": o
gesto precisa de estado independente do ciclo de contato.

---

## 2. Especificação por cena

Cada cena segue a mesma estrutura: identificação; postura; linha do tempo de
estados (durações e gatilhos); respiração; toque; reações; progressão e
clímax; interação; câmera; critérios verificáveis. Os tempos são aproximados
(±1 s) salvo indicação contrária.

### 2.1 V1 — Duas personagens, em pé curvada + abraço frontal + close pós-clímax

**Arquivo:** `49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4`
· **Duração:** 136,9 s · **Resolução:** 546×720 @ 60 fps · **Estilo:** pixel-art,
paleta roxa noturna; beco urbano (cartaz "CAT", ar-condicionado, grafite "I
love"). **Autoria visível:** @Hothot841 / シュナイダー.

#### 2.1.1 Postura

- **[FATO]** Personagem A (foco): em pé, curvada para a frente, durante toda a
  duração. Tronco inclinado ~45–70° em relação à vertical **[ESTIMATIVA]**;
  joelhos levemente flexionados (~15–30° estimados); pés plantados no chão,
  afastamento próximo à largura dos ombros.
- **[FATO, correção à análise existente]** Mãos de A: **entrelaçadas, juntas,
  penduradas entre os joelhos**, encostadas na face interna das coxas/joelhos,
  durante todo F1–F3 e (tanto quanto visível) R1–R2. Os dedos não se abrem nem
  mudam de posição entre os cortes; a única variação é o balanço do conjunto
  com a oscilação do quadril. O contato é mão↔mão + mãos↔face interna das
  coxas. **[NÃO OBSERVÁVEL]** se é apoio com transferência de peso ou mero
  repouso.
- **[FATO]** Personagem B (menor, cabelo curto escuro): em pé atrás/à esquerda
  de A em F/R, segurando um pano branco junto à própria boca com as duas mãos
  durante todo 0–58 s, sem soltar em nenhum quadro; olhos fechados ou
  semicerrados; o pano não toca A. **[NÃO OBSERVÁVEL]** a função do pano.
- **[FATO]** Segunda metade (E1): B à frente de A, rosto enterrado no peito de
  A, mãos no quadril/abdômen de A. A mais ereta que em F1–F3, braços ao lado
  do corpo, mãos abertas e relaxadas.
- **[FATO]** Apoios: pés no chão (único apoio de peso certo) + mãos nas
  próprias coxas (apoio secundário, a confirmar). Joelho não é o atuador do
  movimento. Atuador: quadril (flexão/extensão rítmica de pequena amplitude)
  + coluna torácica acompanhando; ombros e cabeça quase fixos em relação ao
  tronco; a cabeça vira para a câmera nos planos frontais.
- **Pose ROSE:** `stand_lean` (em pé curvada, mãos nas coxas) vista por trás +
  `chest_close` (tronco frontal próximo) como **dois enquadramentos da mesma
  pose**, não duas poses.

#### 2.1.2 Linha do tempo de estados

| Trecho | Tempo | Estado | Gatilho da transição |
|---|---|---|---|
| F1 | 0–9,2 s | Frontal três-quartos. A curvada, mãos entrelaçadas entre os joelhos; B atrás/à esquerda, pano junto à boca | Início do vídeo |
| T1 | 9,2 s | **Corte** frontal → traseira (detector de cena) | Corte de câmera; pose inalterada |
| R1 | 9,2–31,2 s | Traseira. Peça visível em pulsos rítmicos por baixo/entre as nádegas; quadril oscila | Corte |
| T2 | 31,2 s | **Corte** traseira → frontal | Corte; pose inalterada |
| F2 | 31,2–45,6 s | Frontal três-quartos, mesma pose. Rubor de A mais intenso que em F1; olhos mais fechados. Pico de diferença entre quadros a 40,6 s sem mudança de enquadramento visível **[NÃO OBSERVÁVEL]** (verificar faixa de 60 fps) | Corte |
| T3 | 45,6 s | **Corte** frontal → traseira | Corte |
| R2 | 45,6–54,3 s | Traseira, mesmo loop de R1 | Corte |
| T4 | 54,3 s | **Corte** traseira → frontal | Corte |
| F3 | 54,3–~58 s | Frontal, breve; mesmo patamar de F2 | Corte |
| T5 | ~58–60 s | **Fade para preto** (~58,5 s imagem escurecida; 59 s preto) e fade-in para novo bloco | Fade editorial |
| E1 | 60–107,6 s | **Abraço frontal.** B à frente de A, rosto enterrado no peito de A, mãos no quadril/abdômen de A. A mais ereta, braços ao lado. Pico de diferença entre quadros a 94,0 s sem mudança visível **[NÃO OBSERVÁVEL]** | Fade |
| T6 | 107,6–109 s | **Fade para preto** (107,6–108,6 s preto) e fade-in (108,7–109 s) | Fade editorial |
| C1 | 109–125,4 s | **Close pós-clímax.** Rosto e tronco de A com fluido branco já presente no primeiro quadro visível; peça atravessada sobre o rosto (oral) — **pixelizada**; mão de A em "V" junto ao rosto; língua para fora; olho visível **semicerrado** (não fechado). Perna/pé de B à direita do quadro; mão de B no canto superior direito | Fade; o clímax é elidido (não mostrado) |
| Créditos | ~125,4–134,5 s | Tela de agradecimento sobre imagem desfocada; 135–136,9 s preto | Fim |

**[FATO]** A progressão é marcada por **trocas de bloco**, não por aceleração
dentro de um bloco: o ritmo do loop traseiro (R1 vs. R2) não muda de forma
legível entre 9 e 54 s; o que progride é (a) a expressão de A (F1→F2),
(b) a troca de contato traseiro → abraço frontal (fade T5), (c) o fade para
o close pós-clímax (T6). Dentro de cada bloco, o movimento é estacionário.

#### 2.1.3 Respiração

- **[FATO]** Em F1–F3 o peito/tronco de A desloca-se verticalmente em ritmo
  visível nas pranchas de 1 fps, mas esse deslocamento está **sobreposto à
  oscilação do quadril** e não é separável dela por inspeção visual: não há
  quadro em que o tronco suba sem o quadril oscilar. Em R1/R2 o peito não é
  visível; o único movimento respiratório inferível é a oscilação vertical do
  quadril/nádegas.
- **[FATO]** Em E1 o movimento dominante lento é a expansão do abdômen/peito
  de A entre quadros de 1 fps (volume do tronco maior a 65 s que a 64 s,
  menor novamente a 66 s), sobreposto a micro-deslocamentos laterais da cabeça
  de B. As costas de B também se deslocam verticalmente de forma lenta e
  regular.
- **[INTERPRETAÇÃO]** A respiração é desenhada como **movimento de tronco
  inteiro**, não como expansão localizada do tórax: peito, abdômen e ombros
  movem-se juntos. Não há inspiração/expiração marcada por pausa ou por
  mudança de ritmo.
- **[NÃO OBSERVÁVEL]** Frequência e amplitude respiratórias em cada bloco, e
  se a respiração acelera com a progressão. **Método:** série por quadro
  (60 fps) da coordenada vertical de um marcador no esterno/mamilo nos blocos
  frontais, com FFT para separar a componente lenta (respiração) da componente
  rápida (oscilação do quadril); comparar F1 vs. F2 vs. E1.

#### 2.1.4 Toque (três regimes distintos — implementar como estados)

- **(i) Contato traseiro pulsado com oclusão cíclica (R1/R2). [FATO]** A peça
  aparece e desaparece em pulsos: visível em quadros alternados da faixa de
  5 fps (10–20 s), padrão visível–oculta–visível repetindo-se a cada ~3
  quadros de 0,2 s, i.e. ciclo de **~0,6 s (~1,5 Hz, [ESTIMATIVA] ±0,3 Hz)**.
  Quando visível, emerge por baixo/entre as nádegas em eixo vertical; quando
  oculta, está dentro do corpo/contato. **[INTERPRETAÇÃO]** O contato é
  **intermitente por ciclo**: cada pulso tem perda aparente de contato visual
  seguida de retorno — mas "perda" aqui é oclusão pelo corpo, não afastamento
  no espaço; a peça não é vista se afastando do corpo entre os pulsos.
- **(ii) Contato frontal contínuo e quase estático (E1). [FATO]** As duas mãos
  de B ficam **no quadril/abdômen de A** por todo 60–107,6 s, dedos espalmados,
  sem soltura. A mão direita de B desliza lentamente do quadril para o
  baixo-abdômen ao longo do bloco; a esquerda permanece no quadril. O rosto
  de B fica enterrado entre os seios/no peito de A, com micro-movimentos
  laterais. A não toca B com as mãos: os braços de A pendem ao lado do corpo,
  mãos abertas e relaxadas.
- **(iii) Contato oral contínuo com a mão livre em gesto independente (C1).
  [FATO]** A peça está **atravessada sobre o rosto de A** (oral) com contato
  contínuo boca↔peça em todos os quadros de 109–125 s; a mão direita de A faz
  o gesto "V" (indicador e médio estendidos) junto à face, sem tocar a peça;
  a mão esquerda não é visível. Fluido branco cobre rosto, cabelo e peito de
  A desde o primeiro quadro do bloco.
- **[HIPÓTESE]** As transições (i)→(ii) e (ii)→(iii) são escondidas por fade;
  a ROSE deve implementar os três regimes como estados distintos, não como um
  único "contato".

#### 2.1.5 Reações (a expressão é o indicador de estado principal)

- **[FATO] A, F1 → F2 → F3:** F1 (0–9 s): olhos semicerrados olhando para a
  câmera, boca pequena em "o", rubor leve nas bochechas. F2 (31–45 s): olhos
  mais fechados (pálpebras ~3/4 fechadas), boca entreaberta maior, rubor mais
  extenso e saturado, sobrancelhas levemente levantadas. F3 (54–58 s): mesmo
  patamar de F2. **[INTERPRETAÇÃO]** A pose não muda, o rosto muda.
- **[FATO] B, F1–F3:** olhos fechados ou quase, boca coberta pelo pano, rubor
  leve. Nenhuma variação facial legível entre F1 e F3. B não olha para a
  câmera nem para A (rosto voltado para baixo).
- **[FATO] A, E1:** olhos fechados na maior parte do bloco, cabeça inclinada
  para trás, boca entreaberta; em alguns quadros (~84 s, ~90 s) a boca abre-se
  mais e a cabeça inclina-se mais para trás, retornando em seguida. Não há
  sobrancelha franzida nem tensão visível no pescoço: o relaxamento é o estado
  dominante.
- **[FATO] A, C1:** olhos fechados, língua estendida para fora, boca aberta ao
  redor da peça, rubor intenso, gesto "V" mantido sem variação por ~17 s. O
  quadro é quase estático: entre 109 e 125 s só mudam o brilho (fade-in) e o
  comprimento aparente de um filete de fluido que desce do queixo para o
  peito.
- **[INTERPRETAÇÃO]** O gesto "V" e a língua para fora são **poses de reação
  mantidas**, não respostas transitórias a um estímulo pontual: não há
  estímulo visível que os dispare dentro do bloco C1 (o estímulo — a
  ejaculação — está fora de quadro, no fade).
- **[NÃO OBSERVÁVEL]** Vocalização associada às aberturas de boca de A em E1
  (~84 s, ~90 s) e em C1 — trilha de áudio existe, não foi ouvida.

#### 2.1.6 Progressão e clímax (clímax elidido)

- **[FATO]** Nenhum jato de ejaculação é visível em nenhum quadro de V1. A
  sequência é: E1 termina em fade para preto (107,6–108,6 s) → fade-in
  (108,7–109 s) → C1 já mostra A com **fluido branco no rosto, no cabelo e
  no peito**, peça na boca, gesto "V". A faixa de 10 fps em 107,5–110,5 s
  confirma: o fluido já está presente no primeiro quadro visível após o preto
  (108,7 s). **[INTERPRETAÇÃO]** O clímax (de B, por ejaculação sobre o rosto
  de A) é **elidido**: o vídeo corta o momento e mostra apenas o estado
  posterior, mantido por ~17 s. Não há espasmo corporal, contração ou mudança
  postural de A marcando o clímax — A não tem clímax próprio visível e
  separável; o estado C1 é o "depois" de B.
- **[FATO]** Depois do clímax: C1 é estático e sem recuperação postural: A não
  se levanta, não limpa o fluido, não muda de pose; o fluido permanece e um
  filete desce lentamente do queixo — e **cresce** durante C1 (109 → 119 s),
  não é estático. A única evolução mensurável em 109–125,4 s é esse filete:
  ~70 px em ~15 s (~5 px/s), sem gotas se desprendendo. A peça sobre o rosto
  é **pixelizada** (mosaico de censura) e estática por ~16 s, sem pulsação
  detectável; o olho visível (esquerdo) está **semicerrado**, com cílios
  visíveis, olhando para baixo — não fechado. C1 termina em **125,4 s**
  (início do desfoque + créditos). O vídeo termina em créditos sobre a
  imagem desfocada — não há plano de A voltando a ficar em pé ou de B se
  afastando.
- **[FATO, adendo 2026-12-04 — medição em fps nativo]** **R1 ≠ R2 (correção):**
  em R1 (12–22 s) o ciclo tem retirada parcial visível (haste exposta
  ~50–70 px, base sempre engajada, nunca retirada total) a **~1,3 Hz**
  (13 picos/10 s; FFT 1,3 Hz — refina a estimativa anterior de ~1,5 ± 0,3 Hz);
  em R2 (46–54 s) o regime é outro — **inserção profunda mantida, quase
  estática**: só uma pontinha branca na borda inferior do quadro, sem haste
  exposta em 40 quadros, sem ciclo mensurável (energia de movimento ~5×
  menor que R1). A diferença R1→R2 é de **profundidade**, não de ritmo.
  Deformação das nádegas em R1 é sutil e cíclica (fenda abre/fecha alguns px;
  borda inferior sobe/desce ~5–10 px); em R2 as nádegas estão pressionadas
  juntas, fenda fechada. **Não há pausa pré-clímax em V1:** E1 (100–108 s) é
  contínuo e estacionário até o fade (escurecimento ~107,6 s), sem
  afrouxamento, afastamento, desaceleração ou mudança de pegada — a transição
  para o clímax é puramente editorial. A marca circular pálida no abdômen de
  A (~93 s) é, em 95–107 s, uma marca estática em **anel** — [FATO,
  confirmado 2026-12-05 em quadro individual em resolução original]:
  contorno rosa-pálido em oval (~53×47 px, centro ~(255,425)), bbox
  51–55 × 52–54 px e área 1097–1211 px estáveis (±5%) em
  95/96/100/102/104/106 s, sem movimento, crescimento ou escorrimento até o
  fade a 107,6 s — **desenho deliberado, não fluido**. [NÃO OBSERVÁVEL] se o
  contorno é espiral ou anel simples (a resolução pixel-art não resolve a
  estrutura interna); [HIPÓTESE] é o umbigo estilizado em anel (nenhum outro
  umbigo visível no abdômen em 90–107 s). Nenhuma mão toca a peça em F/R; em E1 as mãos de B
  ficam fixas no quadril/abdômen de A sem deslizamento. **[NÃO OBSERVÁVEL]**
  a natureza da faixa escura em arco na base da peça em R1 (alça? mão de B?
  detalhe de desenho?) e a fase quadril↔peça em R1 (método: correlação
  cruzada a 60 fps entre brilho da ROI da peça e y da borda das nádegas).
- **[HIPÓTESE]** Para a ROSE, o equivalente jogável do clímax de V1 não é um
  "pico de movimento", e sim uma **transição de estado por fade/corte para um
  estado posterior persistente** (fluido presente como estado do corpo/roupa,
  pose mantida, sem retorno automático). Se a ROSE mostrar o jato, isso é uma
  decisão de produto que **vai além** do que V1 demonstra.
- **[FATO, resolvido 2026-12-05]** A marca circular pálida no abdômen de A
  em E1 (anel claro sobre o baixo-abdômen, junto à mão de B) é um desenho
  estático (anel), não fluido — ver acima. Resta [HIPÓTESE] se é o umbigo
  estilizado; [NÃO OBSERVÁVEL] espiral vs. anel simples.

#### 2.1.7 Interação entre as personagens

- **[FATO]** Quem conduz cada momento: em F/R, **ninguém conduz visivelmente**
  — A mantém a pose, B observa de trás segurando o pano; não há contato entre
  elas (B não toca A; a peça age por trás, sem agente visível). Em E1, **B
  conduz**: B aproxima-se, abraça, enterra o rosto, segura o quadril; A recebe
  passivamente (braços ao lado, sem tocar B, sem se afastar). Em C1, **B está
  fora de quadro** salvo perna/pé à direita; A mantém o gesto sozinha.
- **[FATO]** Não há sincronia de movimento entre A e B em nenhum bloco: em
  F/R, A oscila e B está parada; em E1, B move a cabeça lateralmente enquanto
  A está quase imóvel; em C1, só A está enquadrada. A única sincronia é
  **expressiva**: o rubor e o fechar dos olhos de A acompanham a proximidade
  de B em E1.
- **[INTERPRETAÇÃO]** A dinâmica é de **assimetria estável**: A é o corpo
  exposto e reativo; B é o agente que se aproxima, toca e depois sai de
  quadro. A troca de papéis não ocorre. Para a ROSE (personagem única +
  peça), o papel de B equivale à peça + câmera: a peça deve ser o agente que
  se aproxima e mantém contato, e a personagem reage sem iniciar contato com
  as mãos.
- **[NÃO OBSERVÁVEL]** Se B é a mesma personagem que opera a peça em R1/R2
  (B está atrás de A em F1, mas não é visível em R1/R2): os quadros traseiros
  não mostram B; a autoria do contato traseiro é inferência, não fato.

#### 2.1.8 Câmera (quadro a quadro)

- **[FATO]** Cortes duros traseira↔frontal em 9,2 / 31,2 / 45,6 / 54,3 s
  (detector de cena, limiar 0,4); fades para preto em ~58–60 s e 107,6–109 s.
  Nenhum travelling contínuo: são cortes. A troca de ângulo **não altera
  pose, apoios nem fase da oscilação** — é decisão de câmera, não transição
  corporal.
- **[FATO]** O close final (C1) é o mesmo recurso de "corte para close frontal"
  de V7: muda o enquadramento sem mudar a pose.

#### 2.1.9 Detalhes artísticos

- Pixel-art com contorno duro e poucos tons; a escuridão roxa do beco faz o
  corpo claro de A "saltar" — o rubor (rosa saturado) é o principal marcador
  cromático de intensidade, crescendo de F1 a C1.
- O pano branco de B é o único objeto branco "ativo" da primeira metade; some
  após o fade T5 sem explicação — é também um marcador de bloco.
- O gesto "V" de C1 e a língua para fora são os únicos gestos simbólicos do
  vídeo (comunicação com o espectador, não com B).

#### 2.1.10 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V1-C1 | Tronco em `stand_lean` | Pitch ~45–70° da vertical, estável durante a oscilação | **[ESTIMATIVA]** ±5°; sonda headless: pitch tronco referência vs. físico |
| V1-C2 | Quadril | Ponto mais alto do corpo; altura da pelve estável durante o loop | ±3 cm; série por quadro da pelve y |
| V1-C3 | Mãos entrelaçadas | Contato contínuo entre os joelhos, sem deslizamento visível nem flutuação | Captura S25 + inspeção quadro a quadro |
| V1-C4 | Oscilação traseira | Movimento periódico centrado no quadril; tronco e cabeça acompanham sem atraso visível; regime pulsado com oclusão cíclica ~1,3 Hz (R1) | **[ESTIMATIVA]** ±0,3 Hz (FFT 1,3 Hz a 60 fps); amplitude/frequência da pelve e do tronco na série |
| V1-C5 | Corte de câmera | Trocar traseira↔frontal não altera pose, apoios nem fase da oscilação | Teste: trocar câmera no meio do loop, pose idêntica |
| V1-C6 | Expressão | Olhos/boca/rubor progridem F1→F2 (olhos mais fechados, boca maior, rubor mais extenso) com a pose inalterada | Estágios discretos; captura S25 comparada aos estágios |
| V1-C7 | Clímax elidido | Transição por fade/corte para estado posterior persistente com fluido presente; sem pico de movimento; sem retorno automático | Teste de estado: após o clímax, fluido persiste e pose é mantida |
| V1-C8 | Dois regimes de profundidade (R1 ≠ R2) | R1: ciclo com retirada parcial visível (~1,3 Hz); R2: inserção profunda mantida, quase estática, sem ciclo mensurável — a diferença é de profundidade, não de ritmo | Sonda: profundidade da peça × movimento da pelve em R1 vs. R2; energia de movimento ~5× menor em R2 |
| V1-C9 | Sem pausa pré-clímax | E1 contínuo e estacionário até o fade, sem afrouxamento, afastamento, desaceleração ou mudança de pegada | Teste de estado: 8 s antes do fade sem mudança de regime |

### 2.2 V2 — Inclinada sobre cadeira, tomada única, loop estacionário

**Arquivo:** `77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4`
· **Duração:** 28,8 s · **Resolução:** 868×720 @ 30 fps · **Estilo:** desenho
pintado com contorno branco grosso, paleta escura e quente; marca d'água
`@BranuZZZ` / `Bramus` no canto inferior direito durante todo o vídeo.
Cenário interior escuro, pouco legível.

#### 2.2.1 Postura — correção à análise existente (ler primeiro)

- **[FATO, verificado em quadros individuais em resolução original a 2 s e
  8 s]** A análise existente descreveu "pernas estendidas para trás com
  joelhos levemente flexionados; pés fora do enquadramento" e "mãos segurando
  o topo do encosto". Os quadros em resolução original mostram outra
  configuração: a personagem está **sentada/ajoelhada sobre o assento da
  cadeira, de frente para o encosto** — quadril e coxas sobre o assento,
  joelhos **bastante flexionados** (coxas dobradas sob o quadril, meias pretas
  longas), tronco inclinado para a frente **sobre o encosto**, os dois
  antebraços apoiados sobre o topo do encosto, uma mão com os dedos curvados
  agarrando a borda superior e a outra pousada aberta sobre o topo. As formas
  pálidas e alongadas na borda esquerda do quadro — lidas antes como pernas
  dela — são as **pernas do parceiro em POV**; a peça entra por trás, pela
  esquerda, e é visível no quadrante superior esquerdo, inclinada para baixo,
  com filete de fluido. As pernas dela abaixo do joelho **não são visíveis**
  (sob o assento/fora de quadro) — continuam sem confirmação, mas a hipótese
  "estendidas para trás" é **refutada**: as coxas estão dobradas, não
  estendidas.
- **[FATO]** Consequência: a variante de `chair` aqui não é "inclinada sobre o
  encosto com pernas estendidas", e sim **ajoelhada/sentada de frente para o
  encosto, tronco debruçado sobre ele, quadril elevado sobre o assento**. O
  apoio principal é assento (quadril/coxas) + encosto (tronco/braços), não
  encosto sozinho.
- **[FATO]** Tronco próximo da horizontal **[ESTIMATIVA]** ±10°; cabeça virada
  de lado, rosto parcialmente visível, expressão estável.
- **Pose ROSE:** variante de `chair` que **não existe** na ROSE: `chair` hoje
  é sentada (assento sob pelve/coxas). Aqui a cadeira é usada como **apoio
  frontal para o tronco inclinado** (mãos no encosto, tronco horizontal, pelve
  sem assento próprio — a pelve está sobre o assento). **[DECISÃO PENDENTE
  N3]** pose nova ou variante de `chair`? Afeta menu e transições. O encosto
  como corpo estático com altura/posição conhecidas é requisito em qualquer
  variante.

#### 2.2.2 Linha do tempo de estados

| Trecho | Tempo | Estado | Gatilho |
|---|---|---|---|
| U1 | 0–28,8 s | **Um único estado contínuo.** Detector de cortes (limiar 0,35): **zero cortes**. Uma tomada, câmera fixa, vista traseira de três-quartos. Nenhuma entrada, saída, troca de câmera ou segundo personagem enquadrado | — |

Não há segmentação temporal em V2: todo o conteúdo abaixo descreve variações
**dentro** desse único estado.

#### 2.2.3 Respiração

- **[FATO]** O peito está pressionado contra o encosto e não é visível; não há
  expansão torácica observável. Os únicos movimentos respiratórios plausíveis
  são (a) a subida/descida lenta dos ombros e da parte superior das costas,
  (b) o balanço sutil do tronco sobre o encosto. Ambos são de amplitude muito
  pequena e indistinguíveis, na amostragem de 1–5 fps, da oscilação imposta
  pelo contato traseiro.
- **[INTERPRETAÇÃO]** A respiração, se desenhada, está **amortecida pelo
  apoio**: com o tronco debruçado no encosto, o tórax não pode expandir
  livremente, e o vídeo transfere o movimento visível para quadril/nádegas e
  ombros.
- **[NÃO OBSERVÁVEL]** Frequência respiratória e se ela existe como camada
  separada do ciclo de contato. **Método:** série por quadro (30 fps) da
  coordenada vertical do ombro visível e da borda superior das costas;
  comparar o espectro com o da deformação das nádegas — se houver pico de
  baixa frequência distinto do ciclo de contato, é respiração.

#### 2.2.4 Toque

- **[FATO] Mãos ↔ encosto:** contato **contínuo e sem soltura** por 28,8 s.
  Uma mão agarra a borda superior do encosto (dedos curvados sobre a borda,
  visíveis a 2 s e 8 s); o outro antebraço repousa sobre o topo, mão aberta.
  Não há deslizamento, reposicionamento ou troca de mão. **[INTERPRETAÇÃO]**
  É um apoio de peso com pegada (não repouso visual): os dedos curvados e a
  tensão do antebraço indicam sustentação — mas a força não é mensurável nos
  quadros.
- **[FATO] Peça ↔ corpo:** a peça (POV, vinda de trás/esquerda) mantém contato
  com a região traseira durante todo o vídeo; nos quadros individuais a peça
  é visível no quadrante superior esquerdo com um filete de fluido pendente.
  As nádegas **deformam-se ritmicamente**: achatam-se/alargam-se e retornam,
  em fase com o movimento das pernas do parceiro na borda esquerda
  (avanço/recuo). **[INTERPRETAÇÃO]** O contato é **contínuo com deformação
  cíclica**, não pulsado com perda: ao contrário de V1-R, a peça não some por
  oclusão — a perda de contato não ocorre; o que varia é a **pressão**, lida
  pela deformação das nádegas e pelo deslocamento do quadril.
- **[FATO]** Não há toque da personagem em si mesma nem toque de mão no
  quadril/peça. As mãos nunca deixam o encosto.
- **[NÃO OBSERVÁVEL]** Frequência do ciclo de deformação (contagem visual na
  faixa de 5 fps, 0–10 s, não foi conclusiva: a deformação é sutil e a
  amostragem alisa os picos; estimativa fraca de ~1 ciclo a cada 1–2 s,
  **não usar como número**). **Método:** tracking da largura/altura aparente
  das nádegas por quadro a 30 fps, ou diferença entre quadros
  (frame-differencing) na região do quadril, com pico de espectro.

#### 2.2.5 Reações (estado de reação constante)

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
- **[NÃO OBSERVÁVEL]** Vocalização (a boca em "o" sugere som, mas é não
  avaliável por quadros).

#### 2.2.6 Progressão e clímax (não há)

- **[FATO]** **Não há progressão nem clímax observável.** Nenhum parâmetro
  visível (ritmo, amplitude, expressão, fluido, enquadramento) muda de patamar
  entre 0 e 28,8 s. O filete de fluido na peça está presente desde o início.
  Não há jato de ejaculação, espasmo, mudança de pose ou fade. O vídeo começa
  e termina no mesmo estado — é um loop, não uma cena com arco.
- **[FATO, adendo 2026-12-04 — medição em fps nativo]** Frequência resolvida:
  **~1,0 Hz** (FFT 1,043 Hz da energia de diferença entre quadros, 0–28,8 s
  a 30 fps — idêntica no ROI do quadril e no ROI das pernas do parceiro; a
  contagem de picos dá 2,09 Hz, que é o 2º harmônico, não o fundamental).
  Estável do início ao fim, sem aceleração. Contato contínuo, sem retirada:
  a ponta desloca-se em pequena amplitude; a deformação das nádegas é cíclica
  (achatam/alargam, fenda abre/fecha) e a compressão máxima coincide com o
  avanço das pernas do parceiro — **o quadril dela é movido pelo impulso
  dele** (deformação por pressão), não por extensão ativa. Marcador de fase:
  **brilho especular branco forte** na parte superior da nádega, que realça
  na compressão máxima; filete fino de fluido pendente da ponta da peça
  desde os primeiros quadros, sem evolução. Mãos dela travadas no encosto o
  vídeo inteiro (uma agarra a borda superior, o outro antebraço repousa no
  topo), sem deslizamento. **[NÃO OBSERVÁVEL]** intumescimento/lubrificação
  genital dela (região oclusa pelo ângulo traseiro).
- **[INTERPRETAÇÃO]** V2 funciona como **referência de regime estacionário**:
  o que ele especifica para a ROSE é como um contato traseiro contínuo se
  mantém sem derivar (quadril sem deslocamento líquido, mãos sem soltar,
  expressão sem colapsar) — e o que ele **não** especifica é qualquer transição
  de intensidade.
- **[HIPÓTESE]** Se a ROSE usar V2 como teste de estabilidade, o critério é
  "28 s sem deriva líquida do quadril e sem perda de pegada", não "chegar ao
  clímax".

#### 2.2.7 Interação entre as personagens

- **[FATO]** O parceiro existe apenas como **pernas na borda esquerda + peça
  no quadrante superior esquerdo**; rosto, tronco e mãos dele não são visíveis.
  As pernas dele avançam/recuam em fase com a deformação das nádegas dela.
- **[INTERPRETAÇÃO]** O movimento é **conduzido pelo parceiro**: o corpo dela
  é reativo e contido (braços travados no encosto, tronco apoiado); a
  iniciativa rítmica vem das pernas/peça dele. Ela não empurra o quadril para
  trás de forma ativa e legível — o quadril desloca-se por deformação/impulso,
  não por extensão voluntária. (Leitura com incerteza: a 1–5 fps não se
  distingue impulso externo de movimento ativo de pequena amplitude.)
- **[FATO]** Não há contato visual mútuo pleno: ela olha por cima do ombro na
  direção da câmera/POV, mas o parceiro não tem rosto visível — o "olhar" é
  dirigido ao observador, não a um interlocutor enquadrado.
- **[NÃO OBSERVÁVEL]** Se as pernas da borda esquerda são do parceiro ou
  parte do cenário/móvel — a forma (pele, articulação de joelho) indica
  pernas, mas a oclusão impede certeza total; verificar em quadro individual
  a 0 s e 15 s.

#### 2.2.8 Câmera

- **[FATO]** Uma única tomada, câmera fixa, vista traseira de três-quartos,
  28,8 s, zero cortes. O enquadramento corta o parceiro e os pés dela: a
  oclusão é parte da composição, não acidente — o vídeo mostra só o necessário
  para o loop.

#### 2.2.9 Detalhes artísticos

- Contorno branco grosso ao redor da personagem (estilo "adesivo") separa o
  corpo do fundo escuro; o brilho nas nádegas/coxas é o único marcador de
  umidade, constante.
- A marca d'água do autor é permanente; não há texto, corações ou efeitos de
  velocidade — V2 não usa marcadores gráficos de intensidade (ao contrário de
  V3). A intensidade é comunicada só pelo corpo.

#### 2.2.10 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V2-C1 | Tronco | Próximo da horizontal, estável durante o loop | **[ESTIMATIVA]** ±10°; pitch do tronco na sonda |
| V2-C2 | Mãos | Pegada contínua no topo do encosto, sem deslizamento | Captura S25 quadro a quadro |
| V2-C3 | Quadril | Oscilação periódica de pequena amplitude, sem deriva líquida em 30 s | Pelve x/z: amplitude e posição média inicial vs. final; é o caso de teste mínimo de deriva de `rear` (diagnóstico: 5,0 cm em x e 5,1 cm em z em 600 quadros) |
| V2-C4 | Contato | Contínuo com deformação cíclica por pressão; sem perda de contato; peça acompanha a pelve | Sonda de contato por regime (R5-C1) |
| V2-C5 | Expressão | Patamar fixo: olhos semicerrados + boca em "o" + cabeça virada, mantidos 29 s sem deriva | Estágio único estável; captura S25 |
| V2-C6 | Apoios | Assento sob quadril/coxas + encosto sob tronco/braços; pés — **[NÃO OBSERVÁVEL]** (decidir por convenção N6) | Decisão registrada por pose |

### 2.3 V3 — Ruiva, POV frontal, oral + contato com o tronco, com clímax visível

**Arquivo:** `c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4`
· **Duração:** 93,6 s · **Resolução:** 720×720 @ 30 fps · **Estilo:** cartoon
plano e saturado (rosa/laranja), laço azul grande, sardas, logotipo "34" com
pêssego no canto inferior direito durante todo o vídeo. **Autoria visível:**
PeachyPop34 (Patreon). Cenário quarto rosa, porta ao fundo.

#### 2.3.1 Postura

- **[FATO]** Uma personagem, ruiva, laço azul grande, sardas, olhos azuis.
  **POV em primeira pessoa, câmera fixa frontal**, do início ao fim.
- **[FATO]** Quadro 1: apenas a peça em POV contra o quarto vazio — a
  personagem ainda não entrou em quadro. A partir do quadro 2 ela está
  presente, **de frente para a câmera, tronco ereto ou levemente inclinado
  para a frente**, com o tronco apresentado em direção à câmera (próximo à
  lente nos quadros 3–4).
- **[FATO]** O enquadramento corta o corpo na altura do tronco/quadril:
  **nada abaixo do tronco é visível** em nenhum quadro. Pernas, joelhos,
  apoios e chão não aparecem. **[NÃO OBSERVÁVEL]** a postura inferior
  (ajoelhada? sentada? em pé curvada?) — decidir por convenção de produto,
  não por este vídeo. Hipótese de trabalho: joelhos no chão + tronco ereto.
- **[FATO]** A cabeça se aproxima e se afasta da câmera em movimento rítmico;
  as mãos aparecem junto à peça em alguns quadros (quadro 2). Os olhos olham
  para a câmera na maior parte do tempo; boca entreaberta; expressões variam
  (olhos abertos → semicerrados → fechados).
- **Pose ROSE:** `low_front` frontal (ajoelhada de frente para o POV) com
  **zona oral ativa** (D4: oral). O tronco apresentado é `chest_close` como
  gesto sobreposto (inclinação do tronco para a câmera), não uma troca de pose.
- **[FATO, correção à análise existente]** Os quadros mostram **dois modos de
  contato que se alternam** — oral e contato da peça entre os seios (com as
  mãos pressionando os seios) — e os "closes do tronco" são **cortes duros**
  (detector: 18,0 s e 61,1 s), não apenas gestos.

#### 2.3.2 Linha do tempo de estados

| Trecho | Tempo | Estado | Gatilho |
|---|---|---|---|
| W | 0–~3,5 s | Cartão de aviso (fundo preto, "WARNING", logotipo de scooter) | Início |
| T0 | ~3,5–4 s | Fade-in; quarto vazio, peça em POV | Fade |
| O1 | 4–7 s | Entrada da personagem; oral ativa, plano médio. **Corte a 7,0 s** | Entrada por corte |
| O1b | 7–8,5 s | Oral, plano mais fechado. **Corte a 8,5 s** | Corte |
| O2 | 8,5–18 s | Oral em close, cabeça em movimento rítmico, olhos variando. **Corte a 18,0 s** | Corte |
| B1 | 18–~20 s | **Close do tronco:** cabeça fora do quadro (só a boca no topo a 18,5 s); peça entre os seios; pontas dos dedos pressionando os seios. Saída por zoom-out ~19–20 s (sem corte detectado) | Corte duro |
| M1 | ~20–25,1 s | Plano médio; rosto de volta, olhos na câmera, corações rosa flutuando junto ao rosto a ~21–22 s. **Corte a 25,1 s** | Zoom-out + corte |
| M2 | 25,1–~33 s | Plano mais aberto; ela olha para a câmera e para os lados, boca abrindo/fechando (movimento de lábios, ~30–31 s língua visível); coração flutuante a ~28–29 s | Corte |
| B2 | ~33–36 s | Boca em "o"; ponta da peça reaparece entre os seios | Transição de modo |
| O3 | 36–61,1 s | Oral retomada; olhos fechando ciclicamente com o vaivém (~2 s); a 48–50 s semicerrados (não confirmado "quase sempre fechados"); filetes de saliva da boca para o peito a partir de ~37 s. **Corte a 61,1 s** | Retorno ao modo oral |
| B3 | 61,1–~63 s | **Close do tronco** (corte): boca no topo do quadro, peça entre os seios com filete de fluido, dedos nas laterais dos seios | Corte duro |
| P1 | ~63–71 s | **Pausa:** plano médio afastado, oral interrompida, respiração visível, olhos semicerrados, boca pequena entreaberta, mãos fora de quadro | Afastamento da cabeça |
| O4 | ~71–75 s | Reaproximação: cabeça desce em direção à peça, olhos bem abertos, boca aberta | Reaproximação lenta |
| K | 74,80–81,30 s | **Clímax:** 4 pulsos de jato (P1 74,80–75,75; P2 76,67–77,08; P3 79,03–79,97; P4 80,80–81,30 s) em arcos sobre rosto/cabelo/laço/seios; olhos apertados no jato e depois bem abertos; boca aberta; cabeça recua em P1 e desce em 77–79 s; oral retomada entre P3 e P4 | Jato (ver §2.3.6) |
| O5 | 79–82,9 s | Oral retomada com fluido no rosto; peça na boca; linhas de velocidade irradiando a 79 s; gota/filete branco pendente da boca. **Corte a 82,9 s** | Retomada sem limpeza |
| M3 | 82,9–~88,5 s | Plano médio afastado, pós-clímax: fluido permanece no rosto/cabelo/seios, olhos semicerrados, leve sorriso, sem limpeza | Corte |
| Fim | 89–92,5 s | Cartão "JOIN ME ON PATREON"; 93–93,6 s preto | Fim |

#### 2.3.3 Respiração

- **[FATO]** Durante a oral (O1–O3), o peito desloca-se verticalmente **em
  fase com o movimento da cabeça** (a cabeça desce → o tronco acompanha para
  baixo; a cabeça sobe → o tronco sobe); não há componente respiratória
  separável visualmente. Em P1 (63–71 s), com a oral interrompida, a
  respiração torna-se o **movimento dominante**: expansão lenta e regular do
  peito/abdômen entre quadros de 1 fps (volume do tronco maior a 66 s que a
  64 s), sem movimento de cabeça associado.
- **[INTERPRETAÇÃO]** A respiração só é legível quando o contato pausa — o
  vídeo a usa como **estado de repouso entre esforços**, não como camada
  contínua. O ritmo em P1 é lento e regular (ordem de 1 ciclo a cada ~3–4 s
  por inspeção das pranchas, **[ESTIMATIVA]** fraca).
- **[NÃO OBSERVÁVEL]** Frequência respiratória em P1 vs. frequência do
  movimento da cabeça em O3, e se a respiração acelera antes do clímax (O4).
  **Método:** série por quadro (30 fps) da coordenada vertical do esterno nos
  trechos P1 e O4; série da coordenada vertical da cabeça em O3; comparar
  espectros.

#### 2.3.4 Toque (dois modos que se alternam)

- **Modo oral (O1, O2, O3, O4, O5). [FATO]** Contato boca↔peça contínuo dentro
  de cada trecho, com a cabeça movendo-se **ao longo do eixo da peça**
  (aproximação/afastamento). A profundidade varia por ciclo: a cabeça desce
  até a peça desaparecer parcialmente entre os seios/atrás da boca e sobe até
  a ponta reaparecer. Ritmo do movimento da cabeça em O3: ciclo de **~2 s
  (~0,5 Hz, [ESTIMATIVA] ±0,15 Hz)** — cabeça embaixo (boca na peça) → em
  cima → embaixo. **[INTERPRETAÇÃO]** O contato oral é **mantido com
  profundidade variável**, não intermitente: a boca não solta a peça entre os
  ciclos; o que varia é o quanto a peça está inserida.
- **Modo contato com o tronco (B1, B2, B3). [FATO]** A peça fica **entre os
  seios**, e as **mãos dela pressionam os seios juntos** ao redor da peça —
  pontas dos dedos visíveis nas laterais dos seios (61,5 s e 74,5 s em
  resolução original; também a 18,5 s). A ponta da peça é visível entre os
  seios, com filete de fluido (61,5 s). As mãos **não** tocam a peça
  diretamente neste modo; o contato é peça↔seios, mediado pela pressão das
  mãos.
- **[FATO] Mãos:** visíveis junto à peça nos quadros iniciais (~4–5 s, junto
  à base da peça); depois **fora de quadro** durante a maior parte da oral
  (O2–O3); reaparecem como pressão dos seios em B1/B3. Nunca há pegada
  mão↔peça ao estilo de V7 — a mão aqui é **mão↔próprio corpo** (pressionar
  os seios), não mão↔peça.
- **[FATO] Perda e retorno de contato:** a boca perde contato com a peça nas
  transições O2→B1 (a cabeça sai do quadro para cima, a peça passa aos seios),
  B1→M1 (a peça some do quadro quando ela se afasta), O3→B3→P1 (a cabeça
  afasta-se e a oral cessa por ~8 s), P1→O4 (retorno gradual, cabeça descendo).
  Em cada retorno, o primeiro contato é **lento e visível** (cabeça descendo
  em direção à peça, boca aberta antes do contato), não um encaixe súbito.
  **[HIPÓTESE]** O retorno lento do contato é um estado próprio
  ("aproximação") com duração da ordem de 1–2 s, distinto do ciclo rítmico —
  na ROSE, a reaproximação da cabeça à peça após uma pausa não deve ser
  instantânea.

#### 2.3.5 Reações (olhos como canal de estado)

- **[FATO] Olhos (o canal de estado mais legível de V3):** O1 (4–8 s): olhos
  bem abertos, olhando para a câmera. O2 (8,5–18 s): olhos semicerrados, olhar
  alternando câmera/para baixo; a 13 s olhos fechados por um instante. M1–M2
  (20–33 s): olhos bem abertos, olhar direto na câmera e para os lados;
  sobrancelhas levantadas. O3 (36–61 s): fechamento cíclico com o vaivém
  (~2 s) — semicerrados a 36–40 s; a 48–50 s semicerrados (o "quase sempre
  fechados a 48–60 s" não se confirma); reaberturas breves (~51 s, ~57 s).
  P1 (63–71 s): semicerrados, olhar na câmera, pálpebras pesadas.
  O4–K (71–79 s): bem abertos (71–74 s) → apertados no jato (75–76 s) → bem
  abertos olhando para cima (79–82 s). M3 (83–88 s): semicerrados, olhar na
  câmera.
- **[INTERPRETAÇÃO]** O grau de abertura dos olhos é **inversamente
  correlacionado com a profundidade/intensidade do contato**: cabeça embaixo
  (contato profundo) → olhos fechados; cabeça afastada (pausa, olhar) → olhos
  abertos. É um canal de estado quase contínuo, não binário.
- **[FATO] Boca:** durante a oral, lábios ao redor da peça; entre os ciclos,
  boca em "o" pequeno (33–35 s) ou lábios entreabertos com língua visível
  (30–31 s, movimento de lábios que sugere fala — **fala não avaliável por
  quadros**). Em P1, boca pequena entreaberta, sem língua. No clímax (75–78
  s), boca bem aberta; em O5 (79–85 s), boca novamente ao redor da peça com
  filete branco pendente do lábio inferior.
- **[FATO] Saliva:** filetes brancos finos da boca para o peito/seios a partir
  de ~37 s, aumentando até ~50 s; gotas no queixo e no peito. Distinção
  observável: os filetes de saliva descem **da boca para baixo** (gravidade);
  os jatos do clímax (75 s) sobem **de baixo do quadro em arco sobre a face**.
  São dois fluidos com origem e direção diferentes.
- **[FATO] Marcadores gráficos de estado (arte):** corações rosa flutuando
  junto ao rosto a ~21–22 s e ~28–29 s (só nos trechos de olhar para a
  câmera, nunca durante a oral profunda); gotas de suor desenhadas na testa a
  partir de ~50 s e bem visíveis a 74,5 s; linhas de velocidade irradiando do
  rosto a 79 s; rubor nas bochechas constante, sem progressão legível (a
  saturação rosa é alta desde o início). **[INTERPRETAÇÃO]** Corações = estado
  de **engajamento/olhar** (recompensa visual do contato visual); suor = estado
  de **esforço acumulado** (aparece tarde); linhas de velocidade = **pico de
  intensidade** (só no pós-jato). São três marcadores distintos, não um único
  "nível de excitação".
- **[NÃO OBSERVÁVEL]** Se há fala em M2 (30–31 s, movimento de lábios) —
  trilha de áudio existe, não foi ouvida.

#### 2.3.6 Progressão e clímax (jatos em arco + acúmulo + retomada)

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
- **[FATO] Clímax — ejaculação observável: 4 pulsos, medidos quadro a quadro
  a 30 fps (2026-12-04 — corrige "início entre 74,5 e 75,5 s", "vários
  filetes de 75 a ~78 s" e "duração ~3–4 s"):**

  | Pulso | Início | Fim | Duração |
  |---|---|---|---|
  | P1 | 74,80 s | ~75,7–75,8 s | ~0,95 s |
  | P2 | 76,67 s | ~77,0–77,1 s | ~0,4 s |
  | P3 | 79,03 s | ~79,9–80,0 s | ~0,94 s |
  | P4 | 80,80 s | ~81,3 s | ~0,5 s |

  Intervalos sem jato: ~0,9 s (75,75→76,67), ~1,95 s (77,08→79,03) e ~0,8 s
  (79,97→80,80). Tempo total de jato ≈ 2,8 s; extensão total do evento
  74,80–81,30 s = **6,5 s**. P1 e P3 são os mais fortes (jato grosso e
  contínuo); P2 e P4, mais curtos e finos. Origem única: a ponta da peça, no
  decote entre os seios. Arco principal sobe quase vertical, passa
  boca/nariz/testa e alcança o laço e além da borda superior; P3 desvia para
  a esquerda a partir de ~79,33 s; P4 arqueia para a direita. Arcos
  secundários a partir de ~75,2 s (sobre o laço, ambos os lobos, e o cabelo
  dos dois lados); em P3–P4 há 2–3 filetes simultâneos. Zonas atingidas:
  testa, bochechas, nariz, queixo, cabelo, laço (frente e verso), seios
  (camada branca a partir de P1) e a borda inferior do quadro (um filete
  pousa sobre o corpo do POV em P1). A 79 s, close com linhas de velocidade
  irradiando, olhos bem abertos olhando para cima, peça na boca com gota
  pendente. **[INTERPRETAÇÃO]** A ejaculação é desenhada como **arcos
  balísticos** (trajetória curva, origem abaixo do quadro, alcance até o topo
  da cabeça/laço) seguidos de **acúmulo persistente** — não como borrifo
  difuso nem como camada instantânea. A grade de cor do fundo muda para
  rosa/magenta **durante** o jato (a partir de 75,0 s, com linhas de
  velocidade nas bordas) — camada de apresentação acoplada ao clímax.
- **[FATO] Reação da peça (o ponto central da medição):** só a ponta da peça
  é visível (no decote, entre os seios); o corpo da peça nunca aparece.
  Comparando a ponta antes (74,77 s), durante (75,63–75,70 s; 76,67 s) e
  entre os jatos (76,60 s): **nenhuma mudança rítmica detectável de tamanho,
  posição ou rigidez** — confirmado por medição a 30 fps em resolução
  original (2026-12-05, G23): largura aparente da ponta (maior corrida rosa
  saturada) — pré-P1 (74,00–74,77 s) média 105,4 px (n=15, DP 3,4);
  I2 (77,08–79,03 s) média 93,0 px (n=44, DP 1,8); pós-P4 (81,30–84,00 s)
  média 93,4 px (n=36). Há um **degrau único de −11,8% (105,4 → 93,0 px)
  através de P1** — o instante exato não é observável (ponta ocluída pelo
  jato em P1 e coberta de fluido em I1); **sem oscilação em fase com os
  jatos**: I2→pós-P4 +0,5%, desenho da ponta pixel-idêntico entre I2 e
  pós-P4 (diferença média 7,3 px na região da ponta, com P3/P4 entre elas),
  estável dentro de I2 (DP 1,8 px). Altura da ponta acompanha o degrau
  (~114–120 px pré-P1 → ~98–110 px I2); escala de referência (distância
  inter-areolar) constante ~261 px (±1%) — o degrau não é zoom. [HIPÓTESE]
  redesenho em ~0,89× coincidente com o recuo da cabeça e o reenquadramento
  em P1 — não mudança de tamanho da peça. **Não há pulsação, latejo ou
  contração rítmica. Não afirmar pulsação da peça.**
- **[FATO] Reação dela durante o clímax:** P1 — olhos bem abertos pré-jato →
  apertados/fechados durante o jato (74,8–75,5) → semiabertos no fim; boca
  em "o" pequeno → aberta; **a cabeça recua para cima/para trás no início do
  jato** (o enquadramento aperta entre 74,77 e 75,0 s). Intervalo 1
  (75,8–76,67): olhos bem abertos para cima, boca aberta, língua para fora
  sobre a ponta (76,6 s). P2: olhos bem abertos, boca aberta, sem recuo
  adicional. Intervalo 2 (77,1–79,0): a cabeça **desce lentamente** em
  reaproximação (~1,9 s); olhos semicerrados; chega à peça ~79,0 s. P3–P4:
  olhos bem abertos para cima durante os jatos; boca aberta ao redor do jato;
  após 81,3 s os olhos vão se semicerrando, leve sorriso, contato oral
  contínuo. **Nenhum espasmo, contração ou tremor corporal visível** — só a
  cabeça (recuo em P1, descida lenta em 77–79 s) e a face.
- **[FATO] Durante e depois — correção de estado (O5):** a oral não é
  "retomada" só depois dos jatos. A boca chega à peça ~79,0 s e o contato
  oral existe **entre P3 e P4** (80,0–80,8 s, boca na ponta, olhos bem
  abertos para cima) e continua depois de P4 (81,3 s em diante) — os pulsos
  3 e 4 atravessam a cena **com a boca já na peça**; o jato passa por
  cima/ao lado da boca aberta, não com a cabeça afastada como em P1–P2.
  Após cada pulso, o fluido pousado **permanece exatamente onde caiu**, como
  cordões/fios brancos estáticos sobre rosto, cabelo e laço, e como camada
  branca sobre os seios — entre 79 e 85,4 s (10 fps) **não há escorrimento,
  deslizamento, gotejamento nem desvanecimento** do acúmulo. Um filete fino
  branco pende do lábio inferior/queixo até os seios a partir de ~79,0 s e
  permanece até 85,4 s. **Sem limpeza** em nenhum quadro de 79–85,4 s. De
  83 a 88 s, plano médio: fluido permanece no rosto, cabelo, laço e seios;
  olhos semicerrados; leve sorriso; respiração lenta. Não há plano de
  recuperação postural (ela não se levanta nem se afasta; o vídeo corta para
  o cartão do Patreon a 89 s).
- **[HIPÓTESE]** Para a ROSE, o clímax de V3 decompõe-se em três sub-estados
  implementáveis: (i) **jato** — 4 pulsos com origem na peça e alcance até
  rosto/cabelo, ~2,8 s de jato efetivo em 6,5 s de evento (P1/P3 fortes
  ~0,95 s; P2/P4 curtos ~0,4–0,5 s); (ii) **acúmulo** — fluido como estado
  persistente em rosto/cabelo/tronco (não some entre quadros, não escorre);
  (iii) **retomada** — o contato oral recomeça sem limpar o fluido, inclusive
  **entre** os pulsos tardios. O erro a evitar é tratar a ejaculação como
  evento instantâneo que some no quadro seguinte — e o erro oposto, tratar o
  jato como contínuo: há intervalos sem jato de ~0,8–1,95 s entre pulsos.
- **[FATO, adendo 2026-12-04]** Saliva em O3 (40–50 s): fio branco fino e
  vertical pendente do lábio inferior, descendo sobre a peça; gotículas
  brancas sobre o peito/seios. Ausente em O2; presente a partir de ~37 s e
  em todos os quadros amostrados de 40–50 s — acúmulo progressivo, sem
  limpeza. A saliva é fina e filamentosa, distinta do fluido do clímax
  (espesso, em arco). **[NÃO OBSERVÁVEL]** se há fios contínuos boca→peito.
- **[NÃO OBSERVÁVEL]** Reação da peça (pulsar/contrair) — corpo fora de
  quadro; ponta visível sem mudança detectável. Profundidade oral em cm
  (método: distância vertical boca→ponta da peça normalizada pela largura
  dos seios no mesmo quadro, a 30 fps, em O2 e O3). Excursão da cabeça O2
  vs. O3 (o tracking do laço falhou por corte de enquadramento; medir y do
  nariz/queixo relativo à ponta da peça).

#### 2.3.7 Interação entre as personagens

- **[FATO]** Só há uma personagem visível + POV. O "parceiro" é a peça em
  primeira pessoa e, implicitamente, o observador: ela **olha para a câmera**
  nos trechos M1–M2, P1 e M3, e **desvia o olhar/fecha os olhos** durante a
  oral profunda. A interação é, portanto, **personagem ↔ observador**, mediada
  pelo olhar — não há segundo corpo com quem sincronizar.
- **[FATO] Quem conduz:** ela conduz o ritmo (a cabeça dela produz o
  movimento; a peça/POV é estática em posição). O POV não empurra, não recua,
  não muda de altura — toda a variação de profundidade vem dela.
  **[INTERPRETAÇÃO]** É o inverso de V2 (onde o parceiro conduz) e de V1-R
  (onde o ritmo é do quadril dela, mas a peça é o agente traseiro): em V3 a
  personagem é o **atuador** e o POV é o **referencial fixo**.
- **[FATO] Sincronia:** não há outro corpo para sincronizar; a sincronia
  interna é cabeça↔olhos↔mãos: cabeça embaixo → olhos fechados → pontas dos
  dedos pressionando os seios (visíveis nas bordas inferiores do quadro);
  cabeça em cima → olhos abertos na câmera → mesma pressão de dedos. As mãos
  não mudam de estado com o ciclo — só a cabeça e os olhos ciclam.
  **[CORREÇÃO 2026-12-04]** Os documentos diziam que as mãos estavam fora de
  quadro durante a maior parte da oral (O2–O3) e só reapareciam em B1/B3: as
  **pontas dos dedos estão presentes também em O3** (43,8 s) e no **clímax K**
  (74,8 s, dedos dos dois lados dos seios, pressionando-os juntos durante o
  jato); só o corpo das mãos fica fora de quadro. A compressão dos seios é
  contínua, não pulsada — não varia com o ciclo da cabeça.
- **[HIPÓTESE]** Para a ROSE, V3 especifica o modo **personagem-atuadora**: o
  alvo da cabeça move-se ao longo do eixo fixo da peça, o olhar alterna
  câmera/baixo conforme a profundidade, e as mãos têm estado próprio
  (pressionar os seios) que só existe no modo de contato com o tronco.

#### 2.3.8 Câmera

- **[FATO]** POV frontal fixo, com cortes duros em 7,0 / 8,5 / 18,0 / 25,1 /
  61,1 / 82,9 s (detector, limiar 0,35) e zoom-out ~19–20 s sem corte. Os
  closes do tronco (18 s e 61,1 s) mudam também o **modo de contato**
  (oral → tronco), ao contrário de V1, onde o corte não muda o contato.
- **[FATO]** A altura da câmera define a altura da cabeça — na ROSE, isso é a
  altura do alvo da cabeça em `low_front`, que precisa ser um parâmetro, não
  um acidente de enquadramento.

#### 2.3.9 Detalhes artísticos

- Os corações, o suor e as linhas de velocidade são **símbolos gráficos de
  estado**, não física: aparecem e somem por trecho, nunca por quadro isolado.
  Replicar "corações" na ROSE seria um elemento de UI/efeito, não de rig.
- O laço azul e o cabelo volumoso funcionam como **superfícies de acúmulo do
  fluido** no clímax — o fluido é legível porque contrasta com o azul/laranja.

#### 2.3.10 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V3-C1 | Alinhamento | Eixo boca–peça mantido durante a aproximação; desvio lateral pequeno | Série do alvo da cabeça vs. eixo da peça; tolerância a definir por medição |
| V3-C2 | Profundidade | Aproximação máxima sem interpenetração visível cabeça–peça; profundidade varia por ciclo, boca não solta a peça | Inspeção S25 quadro a quadro |
| V3-C3 | Dois modos de contato | Oral e peça-entre-os-seios com mãos pressionando alternam por cortes duros; a troca de modo é explícita, não gradual | Teste de estado: forçar cada modo e assertar o contato |
| V3-C4 | Olhos como canal | Olhos fecham com a profundidade do contato e abrem quando a cabeça se afasta (correlação inversa) | Teste headless: profundidade × estado dos olhos; captura S25 |
| V3-C5 | Retorno lento | Reaproximação da cabeça à peça após pausa leva ~1–2 s, com a boca aberta antes do contato | **[ESTIMATIVA]**; medir na sonda |
| V3-C6 | Clímax | 4 pulsos de jato da peça até rosto/cabelo (74,80–81,30 s; ~2,8 s de jato), depois acúmulo persistente (sem escorrimento), depois retomada da oral sem limpeza — inclusive entre os pulsos tardios | Teste de estado: jato → acúmulo → retomada; fluido não some entre quadros |
| V3-C7 | Tronco | Gesto de apresentação = inclinação para a frente a partir do ereto, reversível | Pitch do tronco: ereto → inclinado → ereto |

### 2.4 V4 — Prone na cama (ALVO de prone), entrada traseira

**Arquivo:** `9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4`
· **Duração:** 27,4 s · **Resolução:** 800×590 @ 20 fps · **Sem áudio** ·
**Cenário:** cama branca, lençol; gorro de Papai Noel ao lado da cabeça.
**É a mesma cena da `prone-reference.jpg`** (confirmado visualmente: mesma
personagem, mesma cama, mesmo gorro, mesma composição).

#### 2.4.1 Postura — o alvo visual canônico

- **[FATO]** Uma personagem, cabelo castanho curto, **deitada de bruços sobre
  a cama**, em todos os quadros. Corpo **horizontal**: tronco estendido, rosto
  virado de lado (olhando para a câmera/esquerda), **braços estendidos para a
  frente junto à cabeça**, mãos espalmadas no lençol; **coxas descendo em
  ângulo acentuado do quadril até os joelhos apoiados na cama, canelas
  estendidas para trás sobre a cama a partir dos joelhos**, pés fora do
  enquadramento ou na borda.
- **[FATO] Quadril como ponto mais alto do corpo**; peito apoiado na cama;
  nádegas elevadas em relação ao peito. Não há enrolamento ou dobra de quadril
  em nenhum quadro.
- **[FATO]** A peça entra por trás, em eixo aproximadamente horizontal,
  alinhada ao quadril. Movimento rítmico de pequena amplitude: o quadril
  oscila verticalmente de forma sutil; o tronco permanece apoiado; a cabeça
  permanece virada de lado, com expressão variando (olhos abertos →
  semicerrados, boca entreaberta).
- **[FATO]** A câmera é **fixa, lateral-traseira, levemente elevada**, sem
  corte e sem movimento durante os 27,4 s. Não há entrada na pose nem saída
  dela no vídeo.
- **[INTERPRETAÇÃO]** Este é o **alvo visual canônico de prone** para a Fase
  2.2: confirma a `prone-reference.jpg` como quadro representativo (não um
  instante atípico), porque a pose se mantém por toda a duração.
- **[FATO]** O apoio é **nos joelhos e no peito**: joelhos na cama sustentando
  o quadril, peito apoiado, mãos ancorando o lençol. As coxas descem em ângulo
  acentuado do quadril até os joelhos — é isso que mantém o quadril elevado
  com o tronco horizontal, sem que o corpo role ou dobre. Abdômen e coxas não
  estão planos na cama: se estivessem, o quadril estaria na altura do peito.
- **Articulações ativas:** lombar (flexão/extensão sutil que produz a
  oscilação do quadril); quadril flexionado (coxas em ângulo acentuado em
  relação ao tronco, joelhos na cama sustentando a pelve); joelhos flexionados;
  ombros em flexão à frente (~180°, braços
  estendidos); cervical com rotação lateral mantida (rosto de lado).
- **Pose ROSE:** `prone` — o alvo da D1. Contraste direto com o estado
  medido no diagnóstico: pelve 0,446–0,459 m nas transições
  (`chest_close→prone`, `low_front→prone`) com o corpo dobrado, vs. pelve
  0,177 m na prone direta (dentro da faixa do teste, mas sem demonstrar o
  elevado). O vídeo mostra **quadril elevado + tronco horizontal + corpo
  estendido** simultaneamente — os três juntos, não um de cada vez.

> **Correção (2026-12-04, revisão dos quadros a pedido do usuário).**
> A primeira versão desta especificação descrevia V4 como apoio distribuído
> com pernas estendidas — estava errado. Releitura dos quadros (2 s, 10 s,
> 14 s, 22 s): o quadril está nitidamente elevado acima da linha do peito
> com o peito apoiado, o que só é possível com as coxas em ângulo acentuado
> até os joelhos na cama; as canelas estendem-se para trás sobre a cama a
> partir dos joelhos. **V4 CONFIRMA D1 (joelhos); não há divergência.** A R2
> segue D1, e a suíte da BUBUROSTO deve medir a configuração real (joelhos
> como apoio, pelve acima do peito, tronco horizontal). A altura do quadril
> em relação ao peito (diferença vertical peito↔quadril) não é extraível de
> V4 sem escala; medir no projeto com a BUBUROSTO como referência de
> proporção (usar `leg` como unidade, como o diagnóstico faz).

#### 2.4.2 Linha do tempo de estados

| Estado | Tempo aprox. | Fato observável | Gatilho |
|---|---|---|---|
| E0 — pré-contato | 0–~1 s | Prone já estabelecida; peça fora de contato (visível à direita do quadro, aproximando-se); mãos do parceiro ainda não visíveis; rosto: olhos abertos, boca quase fechada, rubor leve | Início do vídeo (pose já estabelecida) |
| E1 — contato contínuo | ~1–~23 s | Peça em contato traseiro com oscilação de entrada/saída parcial (nunca retirada por completo); mãos do parceiro segurando o quadril o tempo todo; rosto progride (ver §2.4.5) | Aproximação da peça |
| E2 — retirada | 22,95–23,00 s | Peça totalmente fora do corpo, ereta, separada por vão visível; **fluido branco na ponta NÃO confirmável** (pixelização — o fluido visível está no sulco dela); mãos saem junto com a peça (~23,4–23,8 s), não em E3; rosto: olhos bem fechados, boca aberta, língua visível | Retirada (evento de estado) |
| E3 — pós-contato | ~24–27,4 s | Peça e mãos do parceiro **fora do quadro**; filete de fluido branco escorrendo entre as nádegas até o lençol; corpo permanece em prone, sem mudança de pose; rosto mantém olhos fechados/semicerrados e boca aberta; vídeo termina assim, sem recuperação postural | Saída do parceiro do quadro |

Não há entrada na pose nem saída dela no vídeo: começa e termina em prone.
As transições `chest_close→prone` e `low_front→prone` continuam sendo o
problema medido (pelve 0,446–0,459 m, corpo dobrado) e este vídeo não as cobre.

#### 2.4.3 Respiração

- **[FATO]** Tórax apoiado na cama e fora do campo de observação útil (o
  enquadramento lateral-traseiro mostra costas, quadril e rosto). A 1 fps não
  há expansão torácica visível; o tronco parece estático entre quadros
  consecutivos, e a única oscilação corporal visível é a do quadril
  (vertical, pequena, acoplada ao ciclo da peça).
- **[FATO]** Proxies observáveis: a boca abre progressivamente ao longo de E1
  (fechada → entreaberta → aberta com língua em E2/E3) e o rubor das bochechas
  intensifica-se — ambos acompanham a progressão, não um ciclo respiratório.
- **[INTERPRETAÇÃO]** A respiração, se animada, está abaixo do limiar de
  detecção desta amostragem; o vídeo não a usa como sinal de estado.
- **[NÃO OBSERVÁVEL]** Se a ROSE precisa de respiração visível em prone ou
  se boca/rubor bastam como canal de estado (o vídeo sugere que bastam).
  **Método:** na sonda, série do pitch/volume do tórax da BUBUROSTO em prone
  a ≥10 fps durante o loop, comparando repouso vs. intensidade máxima.

#### 2.4.4 Toque

- **[FATO, novo — não documentado na análise existente] Mãos do parceiro:**
  duas mãos de pele mais escura que a da personagem seguram o quadril/
  nádegas dela de forma contínua de ~1 s a ~24 s (quadros f002–f024). Dedos
  espalmados sobre as nádegas/quadril, polegares para dentro; posição
  praticamente fixa, com microajustes que acompanham a oscilação do quadril.
  Não há aperto visível progressivo, nem soltura, nem reposicionamento: é uma
  **pegada de fixação** — as mãos viajam com o quadril, não ficam fixas no
  mundo. Somem do quadro junto com a peça em E3 (o parceiro se afasta).
- **[FATO] Peça:** entra por trás em eixo aproximadamente horizontal. Em E1 a
  oscilação é de **entrada/saída parcial**: o comprimento visível fora do
  corpo varia entre quadros, mas a peça nunca sai por completo até E2. Não há
  perda de contato no meio de E1 nem reaproximação — o contato é contínuo por
  ~22 s.
- **[FATO] Mãos dela:** braço esquerdo flexionado, punho fechado segurando o
  lençol junto à cabeça; braço direito estendido para a frente, mão espalmada
  no lençol. Ambas **não se movem** durante todo o vídeo: são apoio/
  ancoragem, não toque ativo.
- **[FATO]** Pernas/pés: coxas em ângulo acentuado do quadril até os joelhos na cama; canelas estendidas para trás sobre a cama a partir dos joelhos, pés fora do enquadramento parcial; sem movimento observável.
- **[NÃO OBSERVÁVEL]** A peça é **pixelizada (mosaico de censura)**. A
  profundidade exata de inserção e o ponto exato de contato não são
  resolvíveis; só o comprimento visível fora do corpo e a posição do quadril.
- **[HIPÓTESE]** O par "mãos que fixam o quadril + peça que oscila" é um
  requisito de contato duplo: (i) pegada contínua que acompanha a pelve
  (mesmo padrão de "ponto de contato que acompanha" já registrado para V9);
  (ii) peça com ciclo parcial sem perda de contato. Na ROSE, isso implica que
  a saída completa da peça é um **evento de estado** (E1→E2), não um instante
  do ciclo.
- **[NÃO OBSERVÁVEL]** Se a pegada do parceiro exerce força (estabiliza o
  quadril) ou é só visual — decide se o quadril em prone precisa de um segundo
  ponto de apoio além da cama. Não decidível pelos quadros.

#### 2.4.5 Reações (o canal é quase exclusivamente facial)

Progressão facial ao longo de E1 **[FATO]**, lida quadro a quadro:

| Fase | Olhos | Boca | Rubor |
|---|---|---|---|
| ~0–5 s | abertos, olhando para a câmera | fechada / levemente entreaberta | leve, só nas bochechas |
| ~6–15 s | semicerrados | entreaberta, depois aberta | moderado, espalha-se |
| ~16–23 s | semicerrados a bem fechados | aberta, língua visível em alguns quadros | forte |
| E2–E3 | bem fechados / apertados | aberta, língua para fora | forte, mantido |

- **[FATO]** Cada mudança acompanha a continuidade do contato, não um evento
  discreto — não há um quadro de "estímulo súbito" com reação súbita. A
  reação é uma **rampa**, não um salto.
- **[FATO]** Corpo: nenhuma reação corporal além da face e da oscilação do
  quadril: braços, pernas e tronco não mudam de posição em nenhum momento. A
  cabeça permanece virada de lado, olhando para a câmera, durante todo o
  vídeo.
- **[INTERPRETAÇÃO]** O canal de reação da cena é quase exclusivamente facial
  (olhos/boca/rubor); o corpo é mantido pela pose.

#### 2.4.6 Progressão e clímax

- **[FATO]** Progressão: rampa única e contínua — sem patamares, sem
  interrupção, sem segundo ciclo. Intensidade lida apenas pela face
  (olhos/boca/rubor) e pela amplitude aparente da oscilação do quadril.
- **[FATO] Marcador de transição para o clímax — tempos cravados a 20 fps
  (2026-12-04):** o fluido branco junto ao ponto de contato **já está
  presente a 20,50 s** (borrão branco no sulco acima do mosaico + gotícula
  abaixo) — o "aparecimento ~21–22 s" da análise a 1 fps era artefato de
  amostragem; o início real é anterior a 20,5 s e não foi medido. Há um
  **flash branco em ~20,0–20,4 s** (luminância +17%, pico ~20,05–20,10 s,
  duração ~0,35 s) — pulso editorial sem mudança de pose ou de contato; o
  fluido aparece logo após o flash (~20,2 s). A retirada completa ocorre
  entre **22,95 e 23,00 s** (≤0,05 s — 1 quadro a 20 fps, sem quadros
  intermediários de saída parcial); a peça retirada permanece visível à
  direita até ~23,75 s e sai do quadro entre 23,80 e 23,95 s, **junto com
  as mãos do parceiro**. Em ~24–27 s o fluido escorre entre as nádegas
  (E3): o filete toca o lençol entre **23,75 e 24,00 s** e forma uma poça;
  a poça cresce levemente até ~24,5 s e fica estática de 25,0 a 27,1 s. O
  vídeo começa a escurecer (fade) a ~27,15 s, não em corte seco a 27,4 s.
- **[FATO]** Durante: não há espasmo, contração ou mudança postural visível
  da personagem no momento da retirada — o corpo permanece em prone, a face
  atinge o máximo de olhos fechados/boca aberta em E2.
- **[FATO]** Depois: E3 é estático — só o fluido escorre; não há relaxamento
  postural, suspiro visível ou saída da pose. O vídeo escurece a ~27,15 s
  ainda em E3.
- **[FATO, adendo 2026-12-04 — medição em fps nativo]** Frequência do ciclo:
  **~1,5 Hz** (FFT 1,50–1,55 Hz em três séries independentes a 20 fps —
  contagem de pixels escuros da peça, extremo direito da peça, centroide y
  da pele do quadril; contagem de picos 1,3–1,45 Hz, subestimada por ciclos
  rasos). Sem aceleração em 1–23 s. **O quadril é quase estático
  verticalmente** (centroide y da pele das nádegas com desvio-padrão de 0,79
  px em quadro de 236 px, ~±3–4 px em resolução original): a oscilação é
  carregada quase integralmente pela peça (entra/sai), não pelo corpo — o
  oposto de V1-R1 e V2. Para a ROSE: em `prone`, o ciclo deve ser da peça,
  com o quadril quase parado; oscilar o quadril como em `stand_lean`/`rear`
  quebraria a pose. As mãos do parceiro **indentam levemente a pele** (pontas
  dos dedos afundam nas nádegas) e viajam com o quadril, sem soltura de ~1 s
  a ~23,4 s — a pegada é o segundo ponto de fixação da pelve, além dos
  joelhos e do peito (se a ROSE não tiver a pegada, o quadril em `prone`
  precisará de outra estabilização). **[NÃO OBSERVÁVEL]** profundidade de
  inserção e ponto exato de contato (mosaico); se o filete que escorre é o
  mesmo fluido do contato ou fluido interno expelido na retirada; mancha
  oval cinzenta transitória na nádega esquerda a ~23,6–23,8 s (método:
  quadros a 20 fps em 23,2–24,0 s).
- **[NÃO OBSERVÁVEL]** Áudio: V4 não tem trilha de áudio. Qualquer
  vocalização é desconhecida.

#### 2.4.7 Interação entre as personagens

- **[FATO] Quem conduz:** o POV (parceiro) conduz tudo — ele entra, segura o
  quadril, oscila a peça, retira-se. A personagem **não inicia nenhuma ação**:
  não toca o parceiro, não se move em direção a ele, não muda de pose. A
  única "resposta" dela é facial e passiva.
- **[FATO] Sincronia:** a oscilação do quadril dela acompanha o ciclo da peça
  (o quadril é movido pelo contato, não por ação própria — as mãos do
  parceiro fixando o quadril reforçam essa leitura). Não há assincronia
  observável: não há momento em que ela se mova contra o ciclo do parceiro.
- **[FATO] Contato mútuo:** assimétrico — parceiro toca ela (mãos + peça);
  ela não toca o parceiro em nenhum quadro (as mãos dela estão no lençol).
- **[HIPÓTESE]** Em prone, o modelo de interação da ROSE pode ser "parceiro
  ativo / personagem receptiva com reação facial", sem necessidade de IK de
  resposta das mãos dela — mas a pegada do parceiro no quadril precisa existir
  como contato visível, ou o quadril parecerá mover-se sozinho.

#### 2.4.8 Câmera

- **[FATO]** Fixa, lateral-traseira, levemente elevada, sem corte e sem
  movimento durante os 27,4 s. É o ângulo de validação da R2: captura no S25
  em ângulo equivalente a V4 (lateral-traseira, levemente elevada) para
  comparar o mesmo corpo.

#### 2.4.9 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V4-C1 | Tronco | Horizontal (±10° do plano da cama) ao longo de toda a pose | Sonda headless: pitch do tronco físico vs. referência |
| V4-C2 | Quadril | Ponto mais alto do corpo; pelve acima do peito (diferença a quantificar em `leg`) | Pelve y − peito y na sonda; faixas medidas na BUBUROSTO (D1), nunca copiadas da Rosé |
| V4-C3 | Extensão / apoio (D1) | Joelhos como apoio (D1): joelhos em contato com a superfície, coxas sustentando a pelve, pernas dobradas a partir dos joelhos; tronco horizontal; peito apoiado | Suíte da BUBUROSTO (R2): contato joelhos↔superfície + orientação real do tronco (`pelve_up`/`peito_up`); a suíte deve reprovar o corpo dobrado da foto do S25 |
| V4-C4 | Braços | Estendidos para a frente, mãos no lençol, sem flutuação | Contato mãos↔superfície na captura S25 |
| V4-C5 | Rolamento | Sem rotação lateral do tronco durante a oscilação | Roll do tronco na série por quadro |
| V4-C6 | Contato peça | Eixo horizontal traseiro; sem penetração visível peça↔quadril; sem teletransporte; ciclo parcial sem perda de contato por ~22 s a ~1,5 Hz; retirada completa como evento de estado em ≤0,05 s (22,95–23,00 s) | Inspeção S25 quadro a quadro; teste de estado E1→E2 |
| V4-C7 | Pegada no quadril | Pegada contínua que acompanha a pelve (mãos viajam com o quadril) | Ponto de contato = segmento pelve; sem fixação no mundo |
| V4-C8 | Deriva | Sem deslocamento líquido do corpo em 27 s | Posição média da pelve inicial vs. final |
| V4-C9 | Reações | Rampa facial (olhos/boca/rubor) por estágios, sem salto; corpo imóvel fora a face e o quadril | Estágios discretos; captura S25 comparada à tabela §2.4.5 |
| V4-C10 | Quadril quase estático + pegada | Em `prone`, o ciclo é da peça: pelve com amplitude vertical próxima de zero; pegada do parceiro fixa a pelve (viaja com o quadril, indenta a pele levemente) | Série da pelve y na sonda, repouso vs. ciclo; contato mãos↔pelve sem fixação no mundo |
| V4-C11 | Retirada + escorrimento | Retirada em ≤0,05 s; filete desce pelo sulco e toca a superfície em <1 s; poça estabiliza ~1,5 s depois; fade ~27,15 s | Teste de estado E1→E2→E3; fluido não some entre quadros |

### 2.5 V5 — De óculos, curvada em quatro apoios, POV traseiro

**Arquivo:** `e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4`
· **Duração:** 100,3 s · **Resolução:** 2200×2200 @ 30 fps · **Autoria visível:**
PeachyPop34 · **Cenário:** laboratório (bancadas, frascos ao fundo).

#### 2.5.1 Postura

- **[FATO]** Uma personagem, cabelo castanho volumoso, óculos, brincos de
  cereja, camisa branca. **POV traseiro em primeira pessoa, câmera
  praticamente fixa**, enquadrando as costas/quadril da personagem e o rosto
  dela virado por cima do ombro para a câmera.
- **[FATO]** Postura: **curvada sobre quatro apoios** — joelhos apoiados,
  tronco inclinado para a frente (~45° da vertical, **[ESTIMATIVA]**),
  quadril elevado e projetado para trás em direção ao POV; cabeça virada ~180°
  por cima do ombro, olhando para a câmera durante quase todo o vídeo.
- **[FATO]** A peça aparece em POV por trás, alinhada ao quadril. O quadril
  oscila ritmicamente (avanço/recuo em relação ao POV); o tronco acompanha;
  a cabeça permanece virada para trás, com expressões variando (olhos
  semicerrados, boca entreaberta, rubor crescente).
- **[NÃO OBSERVÁVEL]** Posição dos braços/mãos no loop traseiro (dobrados à
  frente do tronco, fora de quadro — não é possível determinar se apoiam o
  peso). Se as mãos não têm apoio, o tronco é sustentado só por joelhos +
  quadril, o que muda o equilíbrio; registrar como incerteza de projeto
  (N6), não como fato.
- **Pose ROSE:** `rear` (curvada, quadril para trás, POV traseiro). A torção
  cervical (cabeça ~180° virada) é um **gesto sobreposto** que exige pescoço
  com alcance de rotação suficiente. **[FATO, R0]** O yaw cervical máximo
  medido cabeça-vs-peito é +51,05° (limite 40° no perfil), cadeia total ~128°
  contra ~180° necessários — o rosto **não** fica visível em `rear` por torção
  cervical sozinha. O gesto de V5 exige fallback (N2: face-cam/espelho ou
  corte) — ver §5.

#### 2.5.2 Linha do tempo de estados

O vídeo alterna dois regimes por **corte** (não por transição corporal): o loop
traseiro (contato) e o insert frontal da régua (sem contato). As transições
largo→close no loop traseiro são feitas por **wipe diagonal** (o quadro é
dividido em dois enquadramentos), não por corte.

| Estado | Tempo aprox. | Fato observável | Gatilho |
|---|---|---|---|
| R0 — insert da régua (1ª vez) | 0–~3 s | Plano frontal: ela de frente para a câmera, segurando uma régua vertical junto à peça do POV (que está ereta, fora de contato); outra mão junto à ponta da peça; olhos bem abertos, boca em "o", rubor leve | Início do vídeo |
| T1 — loop traseiro, contato seco | ~3–~18 s | POV traseiro; curvada, cabeça virada por cima do ombro olhando para a câmera; quadril oscila (avanço/recuo); peça em contato; face: olhos abertos → semicerrados, boca pequena aberta, rubor crescente; sem fluido visível | Corte |
| T2 — loop traseiro, fluido presente | ~18–~28 s | Mesma pose; filetes brancos de fluido aparecem sobre as nádegas e escorrem; câmera faz push-in para close do quadril (~23–28 s, via wipe diagonal); face: boca mais aberta, língua visível em alguns quadros | Fluido aparece; push-in |
| R1 — insert da régua (2ª vez) | ~29–~31 s | Plano frontal idêntico a R0, régua agora inclinada/diagonal na mão dela; coraçõezinhos rosa flutuando junto à cabeça; boca em "o" | Corte |
| T3 — loop traseiro, intensidade alta | ~31–~55 s | Retorno ao POV traseiro, enquadramento largo; fluido presente nas nádegas; face: olhos cada vez mais semicerrados, boca aberta, língua para fora com frequência; corações rosa aparecem junto à cabeça (~33 s em diante) | Corte |
| T4 — close do quadril, fluido pesado | ~55–~64 s | Push-in/wipe diagonal para close do quadril; fluido abundante escorrendo pelas nádegas e pela peça; face no topo do quadro: olhos fechados/apertados, boca aberta | Wipe diagonal |
| R2 — insert da régua (3ª vez) | ~64–~67 s | Plano frontal; régua vertical; **gotas de suor** visíveis junto ao rosto/cabelo pela primeira vez; olhos semicerrados, boca pequena aberta; tórax visível (seios) | Corte |
| T5 — loop traseiro, exaustão | ~68–~78 s | POV traseiro largo; fluido agora **reduzido/ausente** nas nádegas; suor visível no rosto; face: olhos semicerrados, boca aberta, língua para fora; pequenas nuvens brancas ("sopro"/suspiro) junto à cabeça (~70 s em diante); fundo ainda de laboratório | Corte |
| T6 — loop traseiro, grade rosa + fluido de volta | ~78–~100 s | **O fundo muda gradualmente para rosa/magenta** (grade de cor, sem corte) a partir de ~78 s; nádegas **limpas em 84,0–87,6 s**; fluido branco volta **abrupto em ~87,6–88,0 s, começando pela peça** (correntes espessas na haste e nas coxas do POV) e só depois nas nádegas (88,2 s+); close via wipe diagonal (~85–100 s); face: olhos bem fechados/semicerrados, boca bem aberta, língua para fora, suor, rubor forte; **o vídeo termina em contato** (último quadro: close, peça engajada, fluido presente) — sem retirada, sem recuperação | Grade de cor; wipe |

**[FATO, correção à análise existente]** O insert da régua ocorre **três
vezes** (0–3 s, 29–31 s, 64–67 s) e a primeira ocorre **no início** do vídeo,
não no meio; e o vídeo **não** tem plano de recuperação — termina em contato,
não em repouso.

#### 2.5.3 Respiração (escada de marcadores, não ciclo torácico)

- **[FATO]** O tórax só é visível nos inserts da régua (R0/R1/R2, ~8 s no
  total). A 1 fps não há ciclo respiratório resolvível nem no tórax nem nas
  costas: no loop traseiro, o movimento das costas é dominado pela oscilação
  do quadril e não se separa dela.
- **[FATO] Proxies observáveis (progressão ao longo do vídeo):** 1. boca: "o"
  pequeno → aberta → aberta com língua para fora (a partir de ~31 s,
  frequente em T3–T6); 2. rubor: leve → moderado → forte (bochechas e nariz);
  3. suor: entrada em 55–63 s (não medida) → gotas visíveis no rosto/cabelo de ~63 s até o
  fim; 4. corações rosa flutuantes: ausentes até ~31 s → presentes de ~33 s em
  diante, junto à cabeça; 5. nuvens brancas de "sopro": só em T5–T6 (~70 s em
  diante), junto à cabeça — marcador gráfico de respiração ofegante/exaustão.
- **[INTERPRETAÇÃO]** A cena usa uma **escada de marcadores gráficos**
  (rubor → língua → corações → suor → sopro) em vez de respiração corporal
  visível; cada marcador entra numa faixa de tempo distinta e não sai mais. É
  um sistema de estados por acúmulo, não por ciclo.
- **[HIPÓTESE]** Para a ROSE, o equivalente implementável é um canal
  expressão↔intensidade com **estágios cumulativos** (rubor → boca/língua →
  suor → sopro) acoplados à intensidade acumulada do contato, e não à fase
  instantânea do ciclo. O "sopro" pode ser implementado como partícula/efeito,
  não como animação torácica.
- **[NÃO OBSERVÁVEL]** Se o suor e o sopro são estados da personagem (canal
  de expressão) ou efeitos de cena — decide se entram no rig da BUBUROSTO ou
  como overlay. Áudio (respiração audível) não avaliável: a trilha AAC existe,
  mas não foi ouvida.

#### 2.5.4 Toque

- **[FATO] Peça (POV):** em contato contínuo durante todo o loop traseiro
  (T1–T6, ~97 s de contato com interrupções só pelos inserts). A oscilação é
  de avanço/recuo do quadril em relação ao POV: o comprimento visível da peça
  varia, mas ela nunca sai por completo até o fim do vídeo (não há retirada).
  Não há perda de contato no meio do loop nem reaproximação — o contato é
  contínuo por trechos de ~15–35 s entre inserts.
- **[FATO] Perda de contato:** o contato só é interrompido pelos **cortes
  para o insert da régua** (R0/R1/R2): nesses ~3 s a peça está fora do corpo,
  ereta, sendo medida. A volta ao contato é por corte (não se vê a
  reaproximação). Ou seja: a perda/retomada de contato é **edição**, não
  física — o corpo não reage à perda (a face no insert é de
  surpresa/curiosidade, não de interrupção).
- **[FATO] Mãos dela:** no loop traseiro, **invisíveis** (dobradas à frente do
  tronco, fora de quadro — não é possível determinar se apoiam o peso). Nos
  inserts, a mão direita segura a régua (pegada firme, régua vertical e depois
  inclinada) e a mão esquerda toca a ponta da peça. A régua é o único objeto
  que ela manipula ativamente no vídeo inteiro.
- **[FATO] Mãos do POV:** nenhuma mão do POV é visível em nenhum quadro — o
  parceiro é só a câmera e a peça.
- **[FATO] Fluido como estado de superfície:** o fluido branco aparece em
  ~18 s, cobre as nádegas em T2/T4, **some quase por completo em T5**
  (~68–87,6 s) e **volta em T6** (~87,6 s em diante, abrupta, pela peça).
  Não é monotônico: há um
  ciclo de aparecimento → desaparecimento → reaparecimento, sincronizado com
  os push-ins de câmera (o close mostra mais fluido porque o enquadramento
  fecha no quadril). **[INTERPRETAÇÃO]** O fluido é um overlay de estado
  ligado ao loop de animação (cada "volta" do loop o redesenha), não um
  acúmulo físico contínuo.
- **[HIPÓTESE]** Na ROSE, fluido como estado de superfície deve ter
  **aparecimento, persistência e limpeza** como transições explícitas (não
  basta "ligar" o fluido no clímax): o vídeo mostra que ele pode sumir entre
  ciclos sem que o contato pare.
- **[NÃO OBSERVÁVEL]** A frequência/amplitude da oscilação do quadril ao
  longo de T1→T6 (aumenta? estabiliza?) — não extraível a 1 fps; medir por
  análise quadro a quadro da posição da pelve (o vídeo é 2200×2200 @ 30 fps,
  tem resolução para isso).

#### 2.5.5 Reações (dois regimes faciais estáveis + escada cumulativa)

Progressão facial **[FATO]**, lida quadro a quadro:

| Fase | Olhos | Boca | Marcadores |
|---|---|---|---|
| R0 (~0–3 s) | bem abertos, olhando a câmera | "o" pequeno | rubor leve |
| T1 (~3–18 s) | abertos → semicerrados | pequena aberta | rubor crescente |
| T2–T3 (~18–55 s) | semicerrados | aberta, língua fora às vezes | corações rosa (~33 s+) |
| T4–R2 (~55–67 s) | fechados/apertados | aberta | suor (a partir de ~64 s) |
| T5–T6 (~68–100 s) | semicerrados, olhar cansado | aberta, língua fora frequente | suor + nuvens de sopro; grade rosa do fundo (~78 s+) |

- **[FATO]** Cabeça: virada por cima do ombro durante **todo** o loop
  traseiro, olhando para a câmera — o olhar não acompanha a oscilação do
  quadril (desacoplamento cabeça↔tronco já registrado na análise existente).
  Nos inserts, a cabeça está de frente, sem torção.
- **[FATO]** Gatilhos: não há estímulo discreto que dispare uma reação
  discreta; todas as reações são rampas cumulativas ligadas ao tempo de
  contato. A única "reação súbita" é a de **surpresa** no insert R0 (olhos bem
  abertos, boca em "o" ao ver a peça com a régua) — e ela se repete igual em
  R1 e R2, ou seja, é um **gag fixo**, não uma reação ao estado.
- **[INTERPRETAÇÃO]** A personagem tem dois regimes faciais distintos e
  estáveis — "olhar por cima do ombro" (loop) e "surpresa com a régua"
  (insert) — e dentro do loop a face progride por estágios cumulativos. Não
  há expressão de dor, desconforto ou recusa em nenhum quadro.

#### 2.5.6 Progressão e clímax (sem clímax delimitável)

- **[FATO] Progressão:** rampa longa (~100 s) em estágios marcados por
  **entrada de marcadores** (fluido ~18,7 s → corações ~33 s → suor ~63 s →
  sopro ~70 s → grade rosa ~78 s). Cada marcador é um degrau de intensidade
  que não regride (exceto o fluido, que some em T5 e volta em T6).
- **[FATO] Clímax (ejaculação do POV):** **não há um único evento
  delimitável.** O fluido aparece pela primeira vez em ~18,7 s e
  persiste/recorre por todo o resto do vídeo, sem um jato, uma retirada ou
  uma mudança corporal que marque "o" momento. Não há quadro de ejaculação
  em jato nem de retirada pós-clímax. **[INTERPRETAÇÃO]** O vídeo é um loop
  de intensidade crescente sem clímax narrativo — o fluido é um estado do
  loop, não um evento. (Contrastar com V4, onde há retirada + escorrimento
  delimitados, e com V6-E, onde há jato facial delimitado.)
- **[FATO, adendo 2026-12-04 — medição em fps nativo]** Ciclo completo do
  fluido: seco (≤18,6 s) → aparece **~18,7 s** (último quadro limpo 18,6 s, primeiro filete 18,7 s, 10 fps, 2026-12-05 — corrige o (15–18 s] da leitura a 1 fps) → fino e crescente (18–28 s) →
  pesado e estável (55–64 s) → **limpo (70–87,6 s)** → retorno abrupto pela
  peça (87,6–88,0 s) → pesado (88,2 s até o fim). A fase limpa dura ~17 s
  ou mais — muito mais longa do que a 1 fps sugeria — e o contato continua
  normalmente durante a limpeza (o vaivém não para nem desacelera). Suor e
  sopro persistem durante a limpeza — a limpeza atinge **só o fluido**, não
  os outros marcadores. **Nunca há jato em V5**: os três eventos são
  acúmulo/escorrimento sobre superfícies (nádegas, peça, topo das coxas;
  nada no rosto/cabelo/tronco no evento 1; filetes no cabelo em 55–64 s —
  [NÃO OBSERVÁVEL] se é fluido ou suor/brilho desenhado). O retorno em
  87,6 s é súbito (de zero a correntes espessas em ≤0,4 s), incompatível com
  escorrimento gradual — **[HIPÓTESE]** o fluido é um overlay de estado com
  três níveis (ausente/fino/pesado) e transições discretas. Ritmo do quadril
  por trecho **[FATO, série por quadro, G16 2026-12-05]**: T1 repetição
  ~1,03 s, impulsos ~0,60 s; T3 repetição ~1,37 s, impulsos ~0,63 s;
  T4-close período 0,50 s; T2 quadril parado; T5/T6 deriva lenta sem ciclo —
  **não há ~1,0 Hz constante do quadril**. **[CORREÇÃO 2026-12-05]** A
  **língua NÃO pulsa a ~1,0 Hz em T1**: está continuamente para fora (fração
  rosa mediana 0,047, 3–18 s; sem pico de FFT a 1,05 Hz). A progressão é de
  comprimento da língua (T3: 0,06–0,086) e de duty de boca aberta, não de
  pulso; o "duty cycle facial ~20% → ~60% → ~90%" não se confirma para a
  língua em T1 (~100% dos quadros amostrados com a língua visível) —
  re-medir o duty por trecho com o critério "língua estendida além dos
  lábios" antes de manter os números. Acoplamento quadril↔peça **total e em fase**
  (quadril para trás = profundo = ponta oculta; quadril para frente =
  retirada = ponta visível), sem atraso visível a 5 fps (<0,2 s); a cabeça
  fica fora de fase por desenho (fixa na câmera). **Nenhuma saliva visível
  em V5**; a "lubrificação" visível é o próprio fluido branco do ciclo.
  **[FATO, G24 2026-12-05]** deformação das nádegas: largura aparente varia
  ~12,8% em 35–45 s (G24); indentação local ≤ ~7% da largura local; divisão
  entre perspectiva e espalhamento lateral [NÃO OBSERVÁVEL] numa única vista
  2D. Início exato do fluido em T2: **~18,7 s** (G22, 2026-12-05).
- **[FATO] Depois:** não há "depois" — o vídeo termina em T6, em contato, no
  auge dos marcadores (suor + sopro + grade rosa + fluido).
- **[NÃO OBSERVÁVEL]** Áudio: não avaliável por quadros (trilha AAC presente,
  não ouvida). Se há mudança vocal no clímax, é desconhecida.

#### 2.5.7 Interação entre as personagens

- **[FATO] Quem conduz:** o POV conduz o ritmo (a peça oscila; a câmera faz
  os push-ins). A personagem **conduz o olhar**: ela escolhe manter a cabeça
  virada para a câmera durante todo o loop — é a única ação contínua dela.
  Nos inserts, ela conduz a ação (mede a peça com a régua, toca a ponta
  dela).
- **[FATO] Sincronia:** o quadril dela oscila em fase com a peça (avanço/
  recuo acoplados); a cabeça fica **fora de fase por desenho** (fixa na
  câmera enquanto o corpo oscila). Não há assincronia acidental: nenhum quadro
  mostra a cabeça "atrasada" ou o olhar perdido.
- **[FATO] Contato mútuo:** assimétrico no loop (só a peça toca ela); mútuo
  nos inserts (ela segura a régua junto à peça e toca a ponta dela com a mão).
  O insert é o único momento do vídeo em que ela toca o parceiro.
- **[FATO] Papel da câmera:** o POV é o parceiro; os push-ins e wipes
  diagonais são **ações do parceiro** (aproximar-se), não da personagem. Na
  ROSE, isso corresponde a: a câmera de `rear` pode ter estados de aproximação
  (largo → close) acoplados à intensidade, sem que a pose mude.
- **[HIPÓTESE]** `rear` com cabeça virada exige três canais independentes:
  (i) oscilação do quadril (contato); (ii) cabeça/olhar fixo na câmera
  (desacoplado); (iii) expressão em estágios cumulativos. Se qualquer um dos
  três for acoplado aos outros dois, a cena quebra (é o que a análise
  existente já aponta para o yaw cervical — aqui acrescenta-se o
  desacoplamento da expressão).

#### 2.5.8 Câmera

- **[FATO]** POV traseiro fixo a altura do quadril, com push-ins via wipe
  diagonal (~23–28 s, ~55–64 s, ~85–100 s) e cortes para os inserts frontais
  (0–3 s, 29–31 s, 64–67 s). A grade de cor rosa do fundo muda gradualmente
  a partir de ~78 s, sem corte. O insert da régua é um gag de medição, não
  uma mudança de pose: nos quadros seguintes o POV traseiro retorna com a
  mesma postura.

#### 2.5.9 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V5-C1 | Tronco | Inclinado ~45° da vertical, estável; quadril como ponto mais alto | **[ESTIMATIVA]**; pitch do tronco na sonda |
| V5-C2 | Cabeça virada | Yaw ~180° (rosto para trás) mantido durante a oscilação do quadril | **Bloqueado por medição R0:** yaw máximo +51,05°, cadeia ~128° vs ~180° — fallback N2 necessário; não prometer por torção cervical |
| V5-C3 | Quadril | Oscilação periódica avanço/recuo sem deriva líquida em 100 s | Pelve z: amplitude e média inicial vs. final |
| V5-C4 | Apoios | Joelhos em contato contínuo com a superfície; mãos — **[NÃO OBSERVÁVEL]** (convenção N6) | Contato joelhos↔chão na captura S25 |
| V5-C5 | Contato peça | Eixo horizontal traseiro; sem penetração; sem perda de alinhamento quando o quadril recua; contínuo por trechos de ~15–35 s | Inspeção S25 |
| V5-C6 | Escada de marcadores | Rubor → língua → corações (~33 s) → suor (~64 s) → sopro (~70 s) → grade rosa (~78 s); cada marcador entra e não sai (exceto o fluido, que some em T5 (~68–87,6 s) e volta em T6 (~87,6 s, abrupto, pela peça)) | Estágios cumulativos; captura S25 comparada aos tempos |
| V5-C7 | Sem clímax delimitável | Fluido como estado do loop, sem jato, retirada ou mudança corporal marcando "o" momento; vídeo termina em contato | Teste de estado: fluido aparece/persiste/limpa/reaparece sem evento único |
| V5-C9 | Ritmo por trecho, não constante | T1: repetição ~1,0 s, impulsos ~0,6 s, amp. 31 px mediana (7,0%); T2: quadril parado; T3: repetição ~1,4 s, impulsos ~0,6 s, amp. 80 px mediana (18,2%); T4-close: período 0,50 s; T5/T6: deriva lenta sem ciclo (~105 px em ~10 s). A progressão é de duty cycle facial + marcadores, não de velocidade do quadril — e o quadril nem sempre oscila | Série pelve por trecho (G16, 2026-12-05); V5-C9 anterior ("~1,0 Hz constante") refutado para o quadril — o ~1,0 Hz é da língua/ponta da peça |

Série temporal da pelve em `rear` (alvo medido, G16 2026-12-05): trem de impulsos irregulares, não senoide única — espaçamento entre impulsos 0,5–1,4 s conforme o trecho; amplitude vertical aparente 13–30% da altura do quadro por ciclo (V5 T1 12,7%, T3 21,1%; V8 27–30%); largura aparente 7–20%; regimes de pausa (quadril parado, V5 T2) e de deriva lenta (~10 s por excursão, V5 T5/T6; V8 pausa sem periodicidade). O "driver da oscilação lenta do rear" não tem correspondente periódico lento nos vídeos.
| V5-C10 | Acoplamento quadril↔peça | Quadril avança/recua em fase com o comprimento visível da peça; cabeça fora de fase por desenho (fixa na câmera) | Série pelve z × comprimento visível da peça; atraso <0,2 s |
| V5-C8 | Câmera como ação do parceiro | Push-ins/wipe acoplados à intensidade, sem mudança de pose | Teste de câmera: push-in no loop, pose idêntica |

### 2.6 V6 — Compilação (457,5 s): professora loira + supina de pernas para cima + oral

**Arquivo:** `69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4`
· **Duração:** 457,5 s · **Resolução:** 360×360 @ 50 fps · **Autoria visível:**
PeachyPop34 · **Cenário:** sala de aula (quadro-negro), depois praia (fundo
claro), depois interior escuro. **É uma compilação de cenas distintas** — os
segmentos abaixo são separados por cortes, não por transições corporais.

#### 2.6.0 Segmentação corrigida (detecção por variação de cor + leitura direta)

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

**[FATO, correções à análise existente]** (1) A termina em ~155 s, não ~150 s,
e contém uma **intro narrativa com diálogo** (~0–19 s) que a análise anterior
não registrava; (2) **B foi reclassificado**: não são "planos traseiros
aproximados do quadril" — B é uma cena reclinada de pernas elevadas, vista
frontal/lateral, com legendas; (3) D começa em ~337 s (não ~330 s) e E em
~396 s (não ~390 s), com cartela de passagem de tempo ("the next day..")
entre elas; (4) E termina com cartela de Patreon e logotipo CapCut — o vídeo é
uma compilação editada, não uma sequência contínua.
**[FATO]** Cada segmento é uma cena independente: a compilação reutiliza a
mesma personagem (professora) em poses distintas sem mostrar nenhuma transição
entre elas. O valor de referência é o **catálogo de poses**, não a
continuidade.

#### 2.6.1 Segmento A — Professora loira, frontal POV (~0–155 s)

**Postura.** **[FATO]** Sala de aula; ela em pé junto ao quadro-negro, suéter
vermelho, mão na cintura (A0); depois POV frontal: tronco apresentado, peça
entre os seios; mãos dela segurando as laterais do tronco; cabeça se
aproxima/afasta; olhos semicerrados, boca aberta. A personagem está
sentada/ajoelhada atrás de uma mesa (o cenário sugere mesa, mas o móvel não é
distinguível no enquadramento) — **[NÃO OBSERVÁVEL]** se sentada ou ajoelhada.
**Pose ROSE:** A = `low_front` + `chest_close` (igual a V3).

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável | Gatilho |
|---|---|---|---|
| A0 — intro / diálogo | ~0–~13 s | Sala de aula; cartela "After Class with Miss Bigbun"; ela em pé junto ao quadro-negro, suéter vermelho, mão na cintura, expressão contrariada; legenda "Are you doodling in class again?!"; quadro escuro de transição em ~4 s | Início; diálogo (legendas) |
| A1 — surpresa | ~14–~19 s | Corte (quadro preto em ~14 s) para close do rosto: olhos bem abertos, rubor, gotas de suor; balões de fala "!!!?" / "IS THAT.." — ela vê a peça do POV | Visão da peça |
| A2 — aproximação / flerte | ~20–~30 s | Close do rosto: um olho piscando/fechado, sorriso leve, rubor; ainda vestida; sem peça visível no quadro | Flerte |
| A3 — apresentação do tronco + oral | ~31–~65 s | POV frontal: tronco apresentado, peça entre os seios; mãos dela segurando as laterais do tronco; cabeça se aproxima/afasta; olhos semicerrados, boca aberta; corte para close extremo do tronco em ~66 s | Apresentação |
| A4 — loop frontal | ~66–~148 s | Alternância de planos: close do tronco com a peça entre os seios ↔ close do rosto (olhos semicerrados, boca aberta, língua para fora às vezes, suor); mãos seguem nas laterais do tronco; rubor forte | Cortes de plano |
| A5 — fluido / fim de A | ~149–~155 s | **[CORREÇÃO 2026-12-05, 10 fps]** nenhum depósito de fluido aparece em 145,0–155,2 s: as marcas brancas no cabelo são sparkles estáticos (presentes desde ≤145,0 s, inalterados); nenhum jato em voo. O "fluido depositado" da leitura a 1 fps não se confirma — **[NÃO OBSERVÁVEL]** a 360p. Peça entre os seios; olhos semicerrados, boca entreaberta; fade para preto começa em ~154,8 s, quadros pretos em 155,4–155,6 s, B começa em ~155,7 s | — |

**Respiração.** **[FATO]** Tórax visível em A3–A5, mas a 1 fps não há ciclo
respiratório resolvível: o movimento do tronco é dominado pela
aproximação/afastamento da cabeça e pela apresentação do tronco. Proxies: boca
(fechada → aberta → língua para fora), rubor (leve → forte) e suor (presente
de A1 em diante, em rajadas). O peito apresentado **não** pulsa visivelmente
com a respiração — é um gesto de pose mantido, não um movimento respiratório.

**Toque.** **[FATO]** A peça (POV) alterna entre dois pontos — **entre os
seios** e **na altura da boca** — sem que se consiga resolver, a 1 fps, se há
contato boca↔peça sustentado ou só aproximação: os quadros mostram a peça
junto à boca/chin, nunca claramente dentro da boca. As mãos dela seguram as
laterais do tronco durante todo A3–A5 (pegada de apresentação: dedos
espalmados, sem soltura, acompanhando o tronco quando ele se inclina). Não há
perda de contato seguida de reaproximação: o contato tronco↔peça é contínuo de
~31 s a ~155 s; o que muda é o **plano** (close do tronco ↔ close do rosto),
por corte. **[NÃO OBSERVÁVEL]** A trajetória exata boca↔peça em A3–A4 —
exigir amostragem de 5–10 fps nos trechos ~35–60 s, pois a 1 fps não se
distingue "peça na boca" de "peça junto à boca".

**Reações.** **[FATO]** Progressão em estágios nítidos, cada um com um gatilho
de cena: contrariedade (A0, diálogo) → surpresa (A1, visão da peça) → flerte
(A2, sorriso/piscadela) → envolvimento (A3–A4, olhos semicerrados, boca
aberta) → saturação (A5, fluido no rosto, olhos semicerrados). É o único
segmento de V6 com **arco emocional completo** (ela muda de atitude em relação
ao POV). Os olhos são o marcador principal: bem abertos (A1) → piscando (A2)
→ semicerrados (A3–A5). O rubor cresce monotonicamente de A1 a A5.

**Progressão e clímax.** **[FATO, correção 2026-12-05, 10 fps]** Nenhum fluido é visível em A5 em
145,0–155,2 s: não há jato em curso, nem retirada, nem depósito — as
marcas brancas são sparkles/brilho estáticos do desenho. O "fluido
depositado" da leitura a 1 fps **não se confirma**; A5 é **[NÃO
OBSERVÁVEL]** a 360p. O segmento termina em fade para preto (~154,8 s).

**Interação.** **[FATO]** Em A0–A2 **ela** conduz (repreende, reage, flerta — o
POV é passivo, só olha). Em A3–A5 o POV conduz (a peça é o agente) e ela
responde com o tronco e a face. A inversão de condução no meio do segmento
(de "ela repreende" para "ela se apresenta") é o arco de A.
**[HIPÓTESE]** `low_front` + `chest_close` precisam de um estado pré-contato
de **atitude** (contrariedade → surpresa → flerte) se a ROSE quiser reproduzir
este arco; sem ele, a cena começa já no contato, como V3.

**Câmera.** Cortes duros entre planos (close do tronco ↔ close do rosto);
cartela de título e balões de fala como marcadores de estado narrativo.

**Critérios (A).** Arco de atitude em 5 estágios (contrariedade → surpresa →
flerte → envolvimento → saturação), cada um com gatilho de cena; contato
tronco↔peça contínuo ~31–155 s com pegada de apresentação sem soltura;
olhos como marcador principal (abertos → piscando → semicerrados); fluido
depositado em A5 sem jato visível em curso.

**Adendo 2026-12-04 — medição em fps nativo (A):** o contato oral existe e
é **raso** — a cabeça desce e a ponta da peça encontra a boca, mas a boca
não engole a ponta; a ponta permanece visível contra os lábios. Isso
**resolve** o [NÃO OBSERVÁVEL] dos documentos ("peça na boca vs. peça junto
à boca") como **junto à boca / ponta nos lábios**, não inserção. Frequência
**~0,7 Hz ±0,15** (picos de cabeça embaixo em ~40,6 / 42,1 / 43,5 / 48,6 /
49,6 s) — o segmento mais lento de V6. Seios pressionados juntos pelas mãos
dela o trecho inteiro (pegada de apresentação, sem tocar a peça); no close
(44,4–47,4 s) a haste fica presa entre os seios e eles se abaúlam nas
laterais da haste. Olhos acoplados à fase: **abertos quando a cabeça está em
cima, fechados/semicerrados quando está embaixo** (em contato). Fluido em
A5: **[CORREÇÃO 2026-12-05, 10 fps]** nenhum depósito aparece em
145,0–155,2 s — os pontinhos brancos no cabelo são sparkles estáticos desde
≤145,0 s; nenhum jato em voo, nenhum escorrimento em curso. Confirmado a 10
fps em 145,0–155,2 s (2026-12-05): os pontinhos são estáticos desde ≤145,0 s;
nenhum depósito novo aparece em momento algum; onset [NÃO OBSERVÁVEL].
Fade para preto começa em **~154,8 s** (não ~156–157 s). **[NÃO OBSERVÁVEL]**
saliva a 360p (método: zoom da boca a 50 fps, 40–45 s).

#### 2.6.2 Segmento B — Reclinada de pernas elevadas, com legendas (~158–231 s)

**Postura.** **[FATO]** Corte do preto; ela reclinada (sobre a mesa da sala),
pernas elevadas e afastadas, vista frontal/lateral; legenda em inglês na parte
inferior ("That thing might bring your grades up…"); rosto sorrindo para a
câmera. **Pose ROSE:** reclinada de pernas elevadas — mesma família postural
de D (supina/reclinada de pernas elevadas), filmada em outro cenário e com
outra gramática (legendas + tela dividida), não uma pose distinta
**[INTERPRETAÇÃO]**.

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável | Gatilho |
|---|---|---|---|
| B0 — entrada | ~158–~162 s | Corte do preto; ela reclinada, pernas elevadas e afastadas, vista frontal/lateral; legenda em inglês; rosto sorrindo para a câmera | Corte |
| B1 — loop reclinado | ~163–~205 s | Alternância de planos médios (ela reclinada, pernas para cima, peça entrando pela lateral) e closes extremos do contato; mãos dela apoiadas nas próprias coxas/quadril; face: olhos semicerrados, boca aberta, sorriso frequente | Alternância de planos |
| B2 — fluido | ~206–~223 s | Filetes brancos de fluido sobre o ventre/pernas e junto ao contato; a peça segue engajada; face: olhos bem fechados, boca aberta | Fluido |
| B3 — tela dividida | ~224–~231 s | Quadro dividido verticalmente: à esquerda close do contato/peça, à direita o rosto dela sorrindo (olhos semicerrados, rubor); os dois planos simultâneos; corte para C em ~232 s | Tela dividida |

**Respiração.** **[FATO]** Tórax visível nos planos médios, mas sem ciclo
resolvível a 1 fps; o movimento visível é o das pernas (que sobem/descem
levemente com o ciclo) e do ventre. Proxies: sorriso (presente em B0–B1, some
em B2), olhos (semicerrados → bem fechados em B2), boca (aberta em B1–B2).
Não há suor visível em B.

**Toque.** **[FATO]** A peça entra pela lateral/baixo, em eixo aproximadamente
horizontal, com ciclo de entrada/saída parcial contínuo em B1–B2 (nunca
retirada por completo até o fim do segmento). As mãos dela repousam nas
próprias coxas/quadril — **apoio, não manipulação**: não seguram a peça nem o
parceiro; acompanham a perna quando ela se move. As pernas: uma estendida
para cima, a outra flexionada com o pé próximo ao quadril, variando entre
planos — a configuração exata das pernas muda por corte (não é uma transição
corporal contínua).

**Reações.** **[FATO]** O sorriso é o marcador de B: ela sorri para a câmera
em B0–B1 (inclusive durante o contato) e só perde o sorriso em B2, quando os
olhos se fecham. Não há rubor crescente marcado nem suor — B é o segmento de
V6 com a face **mais estável**. O olhar é dirigido à câmera em todos os planos
médios.

**Progressão e clímax.** **[FATO]** Fluido em B2 (~206–223 s), sem jato visível
nem retirada; a tela dividida (B3) funciona como **plano de reação simultâneo**
ao contato — o rosto e o contato são mostrados ao mesmo tempo, em vez de
alternados por corte. Depois: corte para C, sem recuperação.

**Interação.** **[FATO]** Ela conduz o olhar e o sorriso; o POV conduz o
contato. As legendas em inglês indicam diálogo contínuo (**não avaliável por
quadros** — texto legível só em parte: "That thing might bring your grades
up…" em ~158–162 s; o restante das legendas não foi lido nesta amostragem).
**[NÃO OBSERVÁVEL]** Transcrição das legendas de B — ler quadros a 5–10 fps
em ~158–230 s; o texto pode conter a condução narrativa do segmento.

**Câmera.** Alternância de planos médios ↔ closes extremos do contato; tela
dividida vertical (contato | rosto) em B3 — o único momento do conjunto em que
rosto e contato são simultâneos sem espelho.

**Critérios (B).** Pernas elevadas com apoio nas próprias coxas/quadril (mãos
como apoio, não manipulação); ciclo parcial contínuo sem retirada; sorriso
como marcador estável (some só em B2, com olhos bem fechados); tela dividida
como gramática de câmera (rosto + contato simultâneos).

**Adendo 2026-12-04 — medição em fps nativo (B):** fluido em B3 (225–231 s)
é **só resíduo** — gotículas/pontos brancos estáticos sobre a haste e na
pele ao redor, sem jato nem escorrimento em curso; o evento fresco é B2
(~206–223 s). Escurecimento começa em **~229,8 s** (o corte para C é
precedido de fade). Ritmo **~3,0 Hz** (picos de engajamento a cada
~0,33 s), medido a 50 fps em 2026-12-05 — a estimativa a 5 fps estava aliased (3,0 Hz → aparente 2,0 Hz). Profundidade parcial e contínua,
sem separação; nos closes a pele ao redor do ponto de entrada **indenta
levemente** no engajamento e relaxa na retirada. **Acoplamento ausente:**
pernas elevadas, pelve e tronco imóveis; só a peça entra/sai — o oposto de
V5. **Face desacoplada do ciclo rápido:** a face é uma rampa lenta (~5 s)
enquanto a peça alterna em ~0,5 s; ela não reage a cada ciclo, reage ao
estado acumulado. Mãos em apoio (uma na própria coxa/quadril, outra na
superfície ao lado), sem tocar peça ou cabeça.

#### 2.6.3 Segmento C — Curvada de costas, saia, rosto virado e aceno (~232–336 s)

**Postura.** **[FATO]** Sala de aula; ela curvada de costas, suéter vermelho,
saia levantada; a câmera alterna por corte entre close traseiro do quadril
(peça atrás) e plano de três-quartos em que ela vira o rosto por cima do
ombro, **sorri e acena com uma das mãos** (palma aberta para a câmera); olhos
abertos, rubor moderado. **Pose ROSE:** `rear` / `stand_lean` (igual a V5),
com sorriso.

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável | Gatilho |
|---|---|---|---|
| C0 — entrada e aceno | ~232–~277 s | Sala de aula; ela curvada de costas, suéter vermelho, saia levantada; alternância close traseiro do quadril ↔ rosto virado sorrindo/acenando; olhos abertos, rubor moderado | Corte |
| C1 — primeiro fluido | ~278–~290 s | Filetes brancos de fluido sobre a saia/nádegas e um filete em arco junto à mão levantada/rosto; ela **mantém o sorriso e o aceno** durante o fluido; olhos abertos → semicerrados | Fluido |
| C2 — loop limpo | ~291–~324 s | Fluido some (quadros limpos); retorno à alternância close traseiro ↔ rosto virado sorrindo/acenando; peça segue engajada; face estável | Limpeza do fluido |
| C3 — segundo fluido | ~325–~336 s | Fluido branco reaparece sobre nádegas/saia; olhos fechados/semicerrados, boca aberta; corte para D em ~337 s | Fluido reaparece |

**Respiração.** **[FATO]** Costas visíveis no plano traseiro; sem ciclo
resolvível a 1 fps — o movimento é a oscilação do quadril. Proxies: sorriso
(constante em C0–C2), olhos (abertos → semicerrados em C1/C3), rubor
(moderado, estável). Não há suor nem marcadores gráficos em C.

**Toque.** **[FATO]** Peça traseira em contato contínuo durante todo o
segmento (ciclo de oscilação do quadril; nunca retirada). A mão que acena é o
único toque/gesto ativo dela: uma das mãos se levanta repetidamente em aceno
para a câmera enquanto a outra permanece fora de quadro (provavelmente
apoiada). O aceno **não** acompanha o ciclo da peça — é um gesto social
repetido, independente do contato. O fluido em C1 e C3 aparece e some entre
ciclos (mesmo padrão de overlay de V5/T5): em C2 o corpo está limpo sem que o
contato tenha parado. **[HIPÓTESE]** O aceno é um gesto de mão com estado
próprio (saudar) sobreposto ao loop de contato — na ROSE, equivale a um gesto
da mão livre independente do ciclo, como o dedo levantado de V9.

**Reações.** **[FATO]** A mais estável de V6: sorriso + aceno + olhar por cima
do ombro durante ~100 s, com apenas o fechamento dos olhos em C1/C3.
**Fato notável:** durante o fluido (C1) ela **não interrompe** o sorriso nem o
aceno — a reação ao clímax é a continuidade, não uma mudança.
**[INTERPRETAÇÃO]** C é um loop de "apresentação consentida" em que a face é
um estado fixo (sorriso), não uma rampa.

**Progressão e clímax.** **[FATO]** Dois eventos de fluido (C1 ~278–290 s; C3
~325–336 s), ambos sem jato visível nem retirada, ambos seguidos de retorno ao
loop (C2 limpo entre eles). **[INTERPRETAÇÃO]** O loop de C contém **dois
clímax** do POV (ou um clímax e sua repetição no loop), com limpeza do fluido
entre eles — o mesmo padrão de V5 (fluido some em T5 e volta em T6).

**Interação.** **[FATO]** Ela conduz o contato social (sorriso + aceno para a
câmera); o POV conduz o contato físico. É o segmento com maior simetria de
iniciativa: ela "cumprimenta" o observador enquanto o contato acontece. O
olhar por cima do ombro é o mesmo gesto de V5, aqui com sorriso em vez de
ofego.

**Câmera.** Alternância por corte entre close traseiro do quadril e plano de
três-quartos com o rosto virado — a mesma gramática de V1 (corte traseira↔
frontal), aqui com o aceno como marcador do plano frontal.

**Critérios (C).** Sorriso + aceno + olhar por cima do ombro mantidos ~100 s
como estado fixo; fluido em dois eventos com limpeza no meio (C2 limpo sem
parada do contato); aceno independente do ciclo da peça; olhos fecham só em
C1/C3.

**Adendo 2026-12-04 — medição em fps nativo (C):** fluido em C1 já presente
em 278,0 s, com um **filamento fino em arco no ar**, do contato subindo até
junto da mão levantada/rosto (278,0–279,2 s, persistindo como filamento
esticado até ~283 s) — não é jato em voo livre (sem gotas projetadas), e sim
filamento esticado ligando o contato à altura da mão. **A limpeza de C1
completa-se em ~288–290 s** (não ~291 s, início de C2): os filetes diminuem
em 286,2–288,0 s e as nádegas estão praticamente limpas em 288,0–289,8 s,
com o contato continuando. Ritmo **~1,6 Hz ±0,2** (picos de haste longa a cada
~0,6 s), medido a 50 fps em 2026-12-05 — sem aliasing (1,6 Hz < Nyquist 2,5 Hz); energia de oscilação do quadril até ~2,0 Hz na FFT por pixel, ver g21.md §2.3.
**[CORREÇÃO]** O "aceno" **não é um movimento repetido de levantar/abaixar**:
a mão fica **levantada e parada** (palma aberta, dedos espalhados) durante
toda a janela 240–250 s e também 278–290 s — é uma **pose de mão
sustentada**, sem frequência própria, desacoplada do ciclo da peça (~2 Hz).
A reação dela ao fluido é a continuidade: sorriso mantido, olhos abertos,
aceno mantido — nem o piscar nem a boca mudam nos 60 quadros de C1.

#### 2.6.4 Segmento D — Supina de pernas para cima, praia (~337–392 s)

**Postura.** **[FATO]** Corte para a praia (fundo claro, céu); ela supina,
pernas elevadas na vertical e afastadas, pés no ar nos cantos superiores do
quadro; rosto visível **entre as pernas, invertido** em relação à câmera,
olhando para ela; peça do POV central, vertical, entre as pernas.
**Pose ROSE:** **não existe** — supina de pernas para cima. Não é `surface`
(que é de bruços/lateral e está depreciada) nem `prone`. **[DECISÃO PENDENTE
N1]** requisito da Fase 2.2 ou backlog? Se entrar na 2.2, é trabalho de porte
parecido com o do prone, no sentido inverso (sustentar pernas no ar).

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável | Gatilho |
|---|---|---|---|
| D0 — entrada | ~337–~350 s | Corte para a praia; ela supina, pernas elevadas na vertical e afastadas, pés no ar nos cantos superiores; rosto visível entre as pernas, invertido, olhando para a câmera; peça do POV central, vertical, entre as pernas | Corte |
| D1 — loop supino | ~351–~363 s | Peça em ciclo de entrada/saída parcial (comprimento visível varia); pernas mantidas elevadas e afastadas, sem apoio visível; face: sorriso, olhos semicerrados, boca aberta, rubor | Loop |
| D2 — fluido | ~364–~370 s | Jatos/filetes brancos de fluido em arco a partir do contato, sobre ventre/coxas; pequeno coração branco junto à cabeça num quadro; face: olhos bem fechados, boca aberta | Fluido em arco |
| D3 — loop limpo | ~371–~388 s | Fluido some; retorno ao loop (peça engajada, pernas elevadas, rosto sorrindo entre as pernas) | Limpeza |
| D4 — fluido de novo | ~389–~392 s | Filetes brancos reaparecem junto ao contato; corte para preto em ~393 s | Fluido reaparece |

**Respiração.** **[FATO]** Tórax oculto atrás da peça/pernas; rosto é o único
canal visível. Proxies: boca (aberta, sorriso) e olhos (semicerrados → bem
fechados em D2). Não há suor visível. A 1 fps não há movimento respiratório
resolvível.

**Toque.** **[FATO]** Peça vertical (eixo do POV para baixo), ciclo parcial
contínuo em D1–D4, nunca retirada por completo. Pernas elevadas sem nenhum
apoio visível: **as mãos dela não aparecem no enquadramento** — não é possível
confirmar se seguram as pernas/tornozelos ou se estão fora de quadro;
registrar como não observável (a análise existente já registra "sustentadas
por esforço muscular" como inferência, não fato). Os pés, nos cantos
superiores, flexionam/apontam levemente entre quadros — o único movimento das
pernas além da oscilação acoplada ao ciclo.
**[HIPÓTESE]** D é o caso de teste mais exigente para a pose supina nova:
pernas elevadas sem apoio visível + peça vertical + rosto invertido entre as
pernas. Se a ROSE implementar D, o olhar invertido (cabeça supina olhando para
a câmera por entre as pernas) é um requisito de câmera, não de pose.

**Reações.** **[FATO]** Sorriso quase contínuo; o fechamento dos olhos marca
D2 e D4. O coração branco junto à cabeça em D2 é o único marcador gráfico do
segmento.

**Progressão e clímax.** **[FATO]** Dois eventos de fluido (D2 **~358,6–364,7 s**
— corrigido em 2026-12-04, não ~364–370 s; D4 ~389–392 s), com limpeza entre
eles (D3) — mesmo padrão de C (dois eventos, loop limpo no meio). O fluido de
D2 escorre da região genital sobre as coxas internas com a peça fora de
quadro em 360,8–364,0 s (ver adendo em §2.6.4). **[INTERPRETAÇÃO]** D é um
loop com clímax recorrente, não uma cena com arco único — o segundo evento
(D4) é o loop recomeçando, cortado pelo fim do segmento.

**Interação.** **[FATO]** Ela conduz o olhar (rosto entre as pernas, olhando a
câmera); o POV conduz o contato. Não há toque das mãos dela em ninguém — as
mãos não são visíveis. Assimetria total no toque, simetria no olhar.

**Câmera.** Vista frontal por entre as pernas, com o rosto invertido no centro
inferior do quadro — o enquadramento é o requisito: a câmera olha por entre
as pernas para o rosto.

**Critérios (D, se N1 disser 2.2).** Pelve apoiada na superfície, sem deriva;
pernas com ângulos estáveis (quadril flexionado ~90°+, joelhos flexionados),
pés no ar sem queda progressiva; tronco supino; cabeça visível entre as
pernas, olhar para a câmera; peça vertical com ciclo parcial; dois eventos de
fluido com limpeza no meio. Exigência de rig: torque de quadril mantido contra
a gravidade, sem apoio externo — o inverso do problema de prone.

**Adendo 2026-12-04 — medição em fps nativo (D) — CORREÇÃO IMPORTANTE:** o
evento de fluido **NÃO começa em ~364 s. Começa em ~358,6 s** e dura
**~6,1 s (até ~364,7 s)**. Sequência completa (5 fps): ~357,6 s **flash
branco** → ~358,6 s fluido aparece (filetes sobre as coxas internas, peça
ainda ciclando) → 359,8–360,6 s peça desce longa até o rosto, correntes
brancas se espalham das coxas internas → **360,8–364,0 s: a peça sai de
quadro por completo** (ausente em todos os quadros) **enquanto o fluido
continua escorrendo** — filetes descendo da região genital sobre as coxas
internas, genitália visível (lábios rosados) → 364,0–364,6 s fluido ainda
presente; **flash branco em ~364,4–364,6 s** → **364,8 s: fluido some** e a
ponta da peça reaparece; 365,0 s em diante o vaivém recomeça e o fluido
**não volta** até 369,8 s. **Não há jato da peça**: o fluido é escorrimento
a partir da região de contato/genital, para baixo — e continua por ~3,2 s
com a peça fora de quadro. **[HIPÓTESE]** A gramática do evento é **flash →
fluido → flash → retomada**; os flashes marcam as transições de estado.
**[NÃO OBSERVÁVEL]** a origem do fluido (dela vs. resíduo da peça) — nenhum
quadro mostra um jato com origem visível (método: 358–361 s a 50 fps,
primeiro quadro do fluido). Ritmo **~2,78 Hz ±0,15** (período 0,36 s; 9 picos em 2,96 s no trecho limpo 351,0–354,5 s), medido a 50 fps em 2026-12-05 — a estimativa a 5 fps estava aliased (2,78 Hz → aparente 2,22 Hz). **Olhos acoplados à fase do
ciclo — novo:** olhos **fechados na fase longa/profunda** e **abertos na
fase curta/retirada** (ex.: 365,4/366,4/367,4 fechados; 365,2/366,2/367,2
abertos e sorrindo) — igual em estrutura ao de A. Pernas **não se movem**
durante todo o evento; **nenhuma mão visível** em D. Coração branco pequeno
junto à cabeça em ~362,4–363,0 s.

#### 2.6.5 Segmento E — Cabelo escuro, oral em POV, duas peças (~396–447 s)

**Postura.** **[FATO]** Corte (após cartela "the next day.."); nova personagem:
cabelo escuro, óculos, top azul escuro; POV frontal; **duas peças em quadro**:
uma clara (do POV, central, na boca) e uma escura (segurada pela mão direita
dela, à lateral); face: sobrancelhas franzidas, olhos semicerrados,
concentração. **Pose ROSE:** `low_front` oral (igual a V3/V7), com duas peças
— **fora do escopo de peça única da ROSE** (N4: backlog explícito).

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável | Gatilho |
|---|---|---|---|
| E0 — entrada | ~396–~405 s | Corte; nova personagem: cabelo escuro, óculos, top azul escuro; POV frontal; **duas peças em quadro**; face: sobrancelhas franzidas, olhos semicerrados, concentração | Corte + cartela |
| E1 — loop oral duplo | ~406–~442 s | A peça clara move-se junto à boca (aproximação/afastamento, língua para fora em muitos quadros, lambendo); a mão esquerda dela segura a peça clara pela base em alguns quadros; a mão direita segura a peça escura continuamente (dedos com unhas vermelhas, pegada firme); formas rosadas nas bordas superiores do quadro, compatíveis com dedos/mãos do POV segurando a cabeça dela (identidade não resolvível); face: sobrancelhas franzidas, olhos semicerrados/desviados, boca ocupada, rubor | Loop |
| E2 — fluido facial | **~440–~447 s** | Fluido branco sobre o rosto, os óculos e o cabelo; **onset ~440,2 s ±0,1 s** (primeiro filete fino em arco no ar sobre o cabelo; filetes finos em voo em 440,2–440,9 s; depósito denso estabelecido em ~441,0 s); olhos bem fechados, boca aberta, língua para fora; **as duas mãos seguem segurando as duas peças**; coraçõezinhos rosa junto à cabeça; corte para a cartela de Patreon em ~448 s | Fluido |

**Respiração.** **[FATO]** Tórax visível (top azul, decote) em E1–E2, sem ciclo
resolvível a 1 fps. Proxies: sobrancelhas franzidas (esforço/concentração —
único segmento de V6 com essa expressão), língua para fora (frequente,
lambendo a peça clara), olhos semicerrados. Não há suor visível.

**Toque — o mais complexo de V6 [FATO]:**
- **Mão esquerda dela → peça clara:** pegada na base, acompanha o movimento
  da cabeça (a mão viaja com a peça/cabeça, não fica fixa). Em alguns quadros
  a mão solta e volta — a única soltura/retomada de pegada observável em
  V4–V6.
- **Mão direita dela → peça escura:** pegada contínua durante todo E1–E2,
  sem soltura. A peça escura é segurada, não engajada: não há ciclo de
  movimento visível nela — ela é **objeto segurado**, não agente de contato.
- **Peça clara → boca:** ciclo de aproximação/afastamento da cabeça ao longo
  do eixo da peça (a cabeça move-se, como em V3/V7/V9).
- **Formas rosadas nas bordas superiores:** em muitos quadros de E1 há formas
  rosadas arredondadas nos cantos superiores, junto ao cabelo dela,
  compatíveis com pontas de dedos/mãos do POV segurando a cabeça — mas a
  resolução (360×360) não permite distinguir dedos de pontas de peças.
  **Registrado como incerto**, não como fato.
- **[HIPÓTESE]** E é o único segmento com **três pontos de contato
  simultâneos da personagem** (boca↔peça clara, mão esquerda↔peça clara, mão
  direita↔peça escura) + um possível quarto (mãos do POV↔cabeça). Fora do
  escopo de peça única da ROSE; se um dia entrar no escopo, o requisito é a
  coordenação mão–boca com duas pegadas independentes.

**Reações.** **[FATO]** Esforço/concentração (sobrancelhas franzidas) é o
estado base de E1 — diferente do prazer relaxado de B/C/D e do ofego de V5. A
língua para fora é funcional (lamber), não só expressão. Em E2 a expressão
vira olhos fechados + boca aberta + língua para fora, com corações rosa — a
única entrada de marcadores gráficos do segmento.

**Progressão e clímax.** **[FATO]** Fluido facial em E2 (~443–447 s) — o evento
de ejaculação mais delimitado de V6: fluido depositado sobre rosto/óculos/
cabelo, com a personagem de olhos fechados e as mãos ainda segurando as
peças. Depois: cartela de Patreon (~448–455 s), sem recuperação corporal.

**Interação.** **[FATO]** Ela conduz com as mãos (segura as duas peças,
controla a peça clara junto à boca); o POV conduz a peça clara e (se
confirmado) segura a cabeça dela. É o segmento de V6 com maior iniciativa
dela no toque — inverso de V4 (iniciativa zero). A sincronia é mão–boca: a mão
esquerda acompanha a cabeça; quando a cabeça recua, a mão recua junto
(coordenação já registrada para V7).

**Câmera.** POV frontal fixo; cartela "the next day.." como marcador de
passagem de tempo entre D e E; cartela de Patreon como encerramento.

**Critérios (E, backlog).** Três pontos de contato simultâneos com duas
pegadas independentes (mão esquerda↔peça clara com solturas; mão direita↔peça
escura contínua, sem ciclo); coordenação mão–boca; esforço/concentração como
estado base (sobrancelhas franzidas); fluido facial delimitado com as mãos
ainda segurando as peças.

**Adendo 2026-12-04 — medição em fps nativo (E):** fluido em E2: **onset medido ~440,2 s ±0,1 s a 10 fps (2026-12-05)** —
primeiro filete fino em arco no ar sobre o cabelo em 440,2 s; filetes
finos em voo multiplicando-se em 440,2–440,9 s; depósito denso e estático
(respingo branco sobre rosto, óculos e cabelo; respingos na peça clara e
no peito/top) estabelecido em ~441,0 s e persistindo sem mudança em
443–447 s. **Há jato em voo, fino** (filetes em arco no ar) — não jato
espesso como V3. Filete fino na boca em 439,7–439,9 s: **[NÃO RESOLVÍVEL]**
saliva vs. fluido. Mudança abrupta de enquadramento entre 440,9 e 441,0 s
(cabeça maior e centrada, peça fora da boca) — **[HIPÓTESE]** corte/
punch-in. As duas peças ficam **estáticas**
em 443–447 s, seguradas pelas mãos dela — não há ciclo oral nesta janela.
Olhos bem fechados (apertados) o tempo todo; boca bem aberta com a **língua
estendida para baixo** em 443,0–446,0 s, retraindo em ~446,2 s. **Não há
vaivém em E** — o regime é de **lambidas em blocos** (~4 s) separados por
pausas de ~1,4 s (410–420 s); a ponta da peça clara fica junto à
boca/língua, sem inserção. **[RESOLVIDO]** As "formas rosadas" dos cantos
superiores são **dedos com unhas vermelhas segurando a cabeça/cabelo dela**
— a 5 fps em close distinguem-se dedos curvados, unhas vermelhas e
articulações agarrando o cabelo nos dois cantos, estáticos; **[HIPÓTESE]**
são as mãos do POV (as duas mãos dela estão ocupadas com as peças) — a
autoria continua inferência, mas a **natureza (dedos, não pontas de
peças)** está resolvida. Coordenação: mão esquerda + língua + peça clara
movem-se juntas no balanço lento (~0,5 Hz, fraca); mão direita e peça escura
estáticas; mãos de cima estáticas (fixação). É o segmento de V6 com maior
iniciativa dela no toque.

### 2.7 V7 — Cabelo roxo escuro, oral em POV, mão segurando

**Arquivo:** `23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4`
· **Duração:** 66,9 s · **Resolução:** 720×720 @ 30 fps · **Áudio:** AAC
estéreo 44,1 kHz — presente, **não avaliável por quadros** · **Autoria
visível:** PeachyPop34 (logo de pêssego "34" no canto superior esquerdo em
todos os quadros; marca d'água "Patreon.com/PeachyPop34" no canto inferior
direito).

#### 2.7.1 Postura

- **[FATO]** Uma personagem, cabelo roxo escuro preso em coque, mechas
  vermelhas, olhos verdes, top roxo, unhas roxas, pequena pinta na bochecha
  esquerda (visível nos closes).
- **[FATO, correção à análise existente]** **Há cenário legível em s 0 —
  teclado e mouse sobre uma mesa**; a cena se passa **embaixo de uma mesa**.
  A mesa some do enquadramento a partir de s 1 (a câmera fecha no rosto);
  nenhum outro elemento de cenário aparece depois.
- **[FATO]** Postura: de frente para a câmera, tronco inclinado para a frente
  sobre a peça; **uma das mãos segura a peça** (dedos fechados, unha roxa)
  durante quase todo o vídeo; a outra mão não aparece (fora de quadro ou
  apoiada — **[NÃO OBSERVÁVEL]**).
- **[FATO]** A cabeça se move ritmicamente ao longo do eixo da peça
  (aproximação/afastamento); o tronco acompanha com leve inclinação; os olhos
  olham para a câmera ou se fecham; expressões variam com a intensidade.
- **Pose ROSE:** `low_front` oral frontal (igual a V3), com a diferença central
  de que **a mão da personagem é um contato ativo e contínuo na peça**.

#### 2.7.2 Linha do tempo de estados (tempos aproximados, ±1 s)

| Trecho | Estado | Gatilho |
|---|---|---|
| s 0 | Abertura sob a mesa: teclado e mouse visíveis no topo do quadro; rosto espiando por baixo da mesa; peça vertical ao centro; boca em "o" pequeno; olhos de lado para a câmera | Início |
| s 1–12 | Loop facial sem a mão: cabeça oscila ao longo do eixo da peça; boca abre/fecha em torno da ponta ("o" ↔ lábios fechados); olhos abertos ↔ semicerrados; olhar alterna câmera ↔ de lado | Loop |
| s 6–7 | Aproximação profunda: só o topo da cabeça é visível (quadro s 6) | Profundidade máxima do ciclo |
| s 13 | **Entrada da mão:** a mão direita passa a segurar a haste da peça abaixo da boca (unhas roxas, dedos enrolados). A partir daqui a pegada é contínua até o fim | Entrada da mão |
| s 24–26 | Close do tronco nº 1 (3 s): seio preenche o quadro; ponta da peça no topo; mão segurando a haste; lábios visíveis na borda superior. Corte de câmera, pose inalterada | Corte |
| s 27–35 | Rosto novamente, mão visível; cabeça inclinada de lado; olhos de lado | Corte de volta |
| s 36 | Close do tronco nº 2 (1 s) | Corte |
| s 37–41 | Fase de olhos fechados: olhos totalmente fechados/semicerrados, cabeça inclinada, boca em torno da peça, rubor forte | Estágio de expressão |
| s 42–43 | Close do tronco nº 3 (2 s), mão na haste | Corte |
| s 44–47 | Close do rosto: olhos bem abertos para a câmera, boca em "o", mão segurando | Corte |
| s 48–53 | Cabeça inclinada longe para o lado (quase perfil), olhos semicerrados, boca em torno da peça | Inclinação lateral |
| s 54 | **Batida pré-clímax:** boca FORA da peça, cabeça inclinada, olhos apertados e fechados, lábios fechados em linha reta, gotícula de saliva no canto da boca; peça fora do quadro. Contato boca↔peça interrompido neste segundo amostrado | Pausa (hipótese §1.5) |
| s 55 | **Início do fluido:** estrias brancas no cabelo/testa, no rosto e no peito; fio ligando a boca à ponta da peça; boca em "o" em torno da ponta; olhos bem abertos para a câmera; mão continua segurando | Fluido |
| s 55–66 | Pós-fluido: fluido permanece visível no cabelo/rosto/peito (sem aumento visível após s 56–57); boca em "o"; olhos abertos/de lado; mão segurando; pequena oscilação da cabeça continua. Sem plano de recuperação; o vídeo termina em s 66 com o fluido ainda visível | Resíduo persistente |

#### 2.7.3 Respiração

- **[FATO]** Em nenhum trecho há um ciclo respiratório separável do movimento
  principal. Nos três closes do tronco (s 24–26, s 36, s 42–43) o peito
  aparece praticamente estático entre quadros consecutivos de 1 s: a posição
  e o tamanho do seio no quadro não mudam de forma legível. Nos planos de
  rosto, ombros e parte superior do tronco sobem e descem junto com a
  oscilação da cabeça — o movimento do tronco está acoplado ao ciclo de
  aproximação/afastamento da cabeça, sem fase própria visível.
- **[INTERPRETAÇÃO]** A respiração, se existe como camada animada, está
  subordinada à oscilação da cabeça (mesma frequência, mesma fase) ou tem
  amplitude abaixo do que 1 fps resolve. Não há "inspiração profunda" ou
  "respiração ofegante" distinguível como estado próprio em nenhum trecho —
  inclusive no pós-fluido (s 55–66), onde não se observa aumento de amplitude
  do tronco.
- **[NÃO OBSERVÁVEL]** Se há oscilação periódica independente da oscilação da
  cabeça e se a amplitude cresce em direção ao clímax (s 37–54). **Método:**
  extrair os trechos de close do tronco a 30 fps e rastrear a coordenada
  vertical do ápice do seio e da linha dos ombros quadro a quadro.

#### 2.7.4 Toque (três pontos simultâneos)

- **[FATO] Contatos presentes:** três — (i) boca↔peça (eixo); (ii) mão↔peça
  (pegada); (iii) tronco↔câmera (apresentação nos closes).
- **[FATO] Mão↔peça:** ausente em s 0–12 (quadro de s 12 lido individualmente:
  sem mão visível; peça diagonal sobre o rosto). Entra em s 13 (quadro lido:
  mão direita segurando a haste logo abaixo da boca, dedos enrolados, unhas
  roxas, polegar não visível) e **não solta mais**: está presente em todos os
  quadros amostrados de s 13 a s 66, incluindo os closes do tronco e os
  quadros de fluido. O ponto de pegada na haste parece fixo ao longo dos
  quadros amostrados (sem deslizamento visível): a mão acompanha a oscilação
  vertical da cabeça, mantendo a mesma posição relativa à peça. Não há
  deformação visível da peça sob os dedos (estilização do desenho).
- **[FATO] Boca↔peça:** contato intermitente por desenho do ciclo
  (aproximação/afastamento), com **uma interrupção marcada em s 54** (batida
  pré-clímax): a boca sai da peça por pelo menos um segundo amostrado e volta
  em s 55 já com o fluido. Fora isso, a boca retorna à ponta a cada ciclo;
  não há trecho longo sem contato boca↔peça antes de s 54.
- **[FATO] Perda e retorno de contato:** a única perda total observada é a de
  s 54, e o retorno é imediato (s 55) e coincide com o fluido. Não há perda
  da pegada da mão em nenhum momento após s 13.
- **[FATO]** Segunda mão: nunca visível em nenhum quadro (fora de quadro ou
  apoiada — não observável).
- **[HIPÓTESE]** A mão funciona como **referência estável** (ela fixa a peça
  enquanto a cabeça se move) e como **marcador de continuidade**: quando a
  boca sai (s 54), a mão segurando é o único contato que permanece e sinaliza
  que a interação não terminou. Na ROSE, isso sugere que a pegada da mão deve
  ser um estado com persistência própria, independente do ciclo boca↔peça — se
  a mão soltar junto com a boca, o quadro de s 54 não é reproduzível.

#### 2.7.5 Reações (4 estados discretos)

- **[FATO] Estados de expressão observáveis:**
  - (a) **Olhos bem abertos + boca em "o"**, olhar para a câmera: s 1–5,
    s 13–23, s 44–47, s 55–66. É o estado dominante e também o estado do
    clímax/pós-clímax.
  - (b) **Olhos semicerrados/de lado + lábios fechados**, cabeça inclinada:
    s 6–11, s 27–35, s 48–53. O olhar desvia da câmera; a boca fecha em torno
    da peça sem o "o" aberto.
  - (c) **Olhos fechados + cabeça inclinada**, boca em torno da peça:
    janelas medidas a 30 fps (2026-12-05): 14,9–15,3 / 24,7–26,0 / 30,0–31,3 /
    34,2–36,1 / 40,5–43,0 / 50,2–52,7 / 59,3–60,7 s — o trecho 37–41 s da
    leitura a 1 fps é a janela mais longa (40,5–43,0 s), não a única.
    Transições (c)→(a) e (d)→(a) em **1 quadro** (snap).
  - (d) **Olhos apertados e fechados + boca fora da peça**, lábios em linha
    reta: s 54 (um segundo amostrado). Único estado com a boca
    voluntariamente fora da peça e os lábios fechados.
- **[FATO] Rubor:** presente desde s 0 nas bochechas; **observa-se
  aprofundamento progressivo** ao longo da cena (mais intenso e extenso de
  s 37 em diante, máximo em s 55–66). Qualitativo — não medido por cor.
- **[FATO] Saliva:** gotícula visível no canto da boca em s 12 e em s 54. Não
  há fios de saliva persistentes como em V9.
- **[FATO] Olhar:** alterna câmera ↔ de lado em (a) e (b); ausente em (c) e
  (d). Não há um momento em que o olhar se fixe na peça.
- **[INTERPRETAÇÃO]** As trocas de expressão não seguem um arco único
  crescente — (a) e (b) se alternam durante toda a cena; (c) e (d) são estados
  terminais que antecedem o fluido (s 37–41 e s 54). A leitura mais
  parcimoniosa é que (a)/(b) são fases do ciclo de oscilação e (c)/(d) são
  marcadores de aproximação do clímax, não reações a estímulos distintos e
  identificáveis.
- **[FATO, 2026-12-05, G15]** A alternância (a)↔(b) **está travada em lag zero**
  com a oscilação da cabeça: linha dos olhos × abertura dos olhos r = −0,79
  em lag 0,0 ± 0,2 s (n=330, 1–12 s) — olhos abertos no topo da excursão da
  cabeça, semicerrados embaixo, fora de quadro na profundidade máxima; como
  função contínua (rampas de ~1 s), não como chaveamento numa fase fixa.

#### 2.7.6 Progressão e clímax

- **[FATO] Progressão:** a intensidade não cresce por mudança de pose ou de
  velocidade visível a 1 fps — cresce por **acúmulo de marcadores**: entrada
  da mão (s 13), closes do tronco (s 24–26, s 36, s 42–43), fase de olhos
  fechados (s 37–41), cabeça inclinada para o lado (s 48–53), batida de boca
  fora da peça com olhos fechados (s 54). Não há aceleração mensurável da
  oscilação da cabeça nos quadros amostrados.
- **[FATO] Transição para o clímax — tempos cravados a 30 fps (2026-12-04):**
  a batida é de **~1,8 s (53,2–55,0 s)**, não ~1 s: último quadro com os
  lábios fechados sobre a haste 53,13 s; primeiro quadro sem a haste sob os
  lábios 53,20 s; retorno em **55,03–55,07 s**. Durante a batida **um olho
  está aberto, olhando de lado para a câmera, e o outro fechado**
  (assimetria tipo piscadela) — não ambos apertados e fechados; lábios
  fechados em linha reta, cabeça inclinada e **praticamente estática**. A mão
  **não é visível em nenhum quadro da batida** (53,2–55,0 s): o enquadramento
  fecha no rosto — **[NÃO OBSERVÁVEL]** se a pegada se mantém durante a
  batida (a afirmação de que a pegada é visível "em todos os quadros de s 13
  a s 66" não se sustenta a 30 fps). A gotícula de saliva no canto da boca
  registrada a 1 fps para s 54 **não é confirmável** a 30 fps (nenhum filete
  ou gota distinto nos quadros em resolução plena). A saída e o retorno são
  abruptos (1 quadro): entre 55,03 e 55,07 s a cabeça recua/afasta-se da
  câmera e a boca abre-se sobre a ponta — movimento brusco, sem corte.
- **[FATO] Durante — fluido a 30 fps:** primeiro quadro com fluido **55,07 s**
  (último limpo 55,03 s) — o fluido é **simultâneo ao retorno da boca à
  ponta**. Aparece primeiro como pequenas gotas nas estrias do
  cabelo/testa e na bochecha + um fio branco fino e curto ligando a ponta da
  peça ao lábio superior. Fios brancos finos **aéreos** (1–3 px) arqueando da
  ponta para cima/esquerda surgem entre 55,07 e 55,20 s e permanecem visíveis
  até ~56,7 s. **Pulsos discretos não contáveis**: os fios persistem como
  1–2 linhas contínuas estilizadas; um único jato contínuo e 2–3 pulsos são
  indistinguíveis nesta renderização. **Não há jatos em arco balístico
  espesso como em V3.** A quantidade de fluido visível não cresce após
  ~55,8 s: as estrias/gotas no cabelo ficam **inalteradas** até o fim
  (66,83 s). Não há escorrimento por gravidade visível.
- **[FATO] Reação da peça:** **nenhuma reação observável.** Glande e haste em
  resolução plena em 55,07 / 55,20 / 55,30 / 55,47 / 55,80 / 56,30 / 56,70 s:
  contorno da glande, largura da haste e posição da ponta **constantes** —
  sem pulsação, latejo, contração, espessamento, alongamento ou
  deslocamento. A mão **não** se move com pulsos (não há pulsos para
  acompanhar): desliza ao longo da haste em ciclos lentos e suaves, período
  **~1,8 s (±0,2 s)**, da região logo abaixo da glande até o meio-baixo da
  haste visível, sem sincronia com nenhum evento de fluido.
- **[FATO] Depois:** s 55–66 mantém o mesmo estado (boca em "o", olhos
  abertos/de lado, mão segurando, fluido visível, pequena oscilação da cabeça).
  **Não há relaxamento, afastamento, nem retorno a neutro** — o vídeo termina
  dentro do estado pós-fluido. **[FATO, novo]** Duas **aberturas amplas
  breves** da boca (escancarada, língua visível, ponta no lábio inferior):
  ~56,3 s e ~60,9–61,2 s (~0,3–0,4 s cada) — a de ~61,0 s **não é um segundo
  evento de fluido** (mesmo fio branco fino, sem jato novo). A boca alterna
  "o" sobre a ponta com **pequenas separações** (ex.: 56,70 s, lábios
  franzidos em "o" pequeno com intervalo visível até a ponta, unidos só pelo
  fio branco). Último quadro (66,83 s): boca em "o" pequeno **logo acima da
  ponta, sem tocá-la**, olhos bem abertos para a câmera, mão no meio da
  haste.
- **[NÃO OBSERVÁVEL]** Áudio: não avaliável por quadros (a trilha existe; nada
  sobre vocalização pode ser afirmado).

#### 2.7.7 Interação entre as personagens

- **[FATO] POV/peça:** a peça permanece praticamente fixa no centro do quadro
  durante toda a cena; a câmera é fixa. A única variação de ângulo da peça
  (diagonal em s 6–11) acompanha a inclinação da cabeça dela — ou seja,
  **ela move a peça indiretamente com a cabeça**, o POV não a move. O POV não
  inicia nenhum movimento visível: não há avanço/recuo da peça, nem
  entrada/saída de mão do POV.
- **[INTERPRETAÇÃO] Quem conduz:** ela conduz todos os momentos — oscilação
  da cabeça, entrada da mão (s 13), closes de tronco (que são cortes de
  câmera, não ações dela), fases de expressão e a batida de s 54. O POV é um
  ponto de vista estático com a peça como referência fixa.
- **[FATO] Sincronia:** mão e boca movem-se em coordenação: a mão entra quando
  a oscilação já está estabelecida (s 13) e depois acompanha cada ciclo sem
  soltar; a boca e a mão nunca se movem em oposição (a mão não puxa a peça
  para longe da boca nem a empurra para dentro). Não há assincronia
  observável — nem momento em que a mão e a boca discordem.
- **[FATO] Segunda personagem como presença:** além da peça, o POV só se
  manifesta pelo tecido marrom com rebites que emoldura a base do quadro em
  toda a cena (vestimenta do POV, interpretação) e pela camisa branca visível
  na base do quadro de s 0. Nenhum outro membro do POV aparece.

#### 2.7.8 Câmera

- **[FATO]** POV frontal fixo, com três cortes para close do tronco (s 24–26,
  s 36, s 42–43) que não alteram pose nem fase — são o mesmo recurso de
  "apresentação do tronco" de V3, aqui como corte e não como gesto.
- **[FATO]** Além da peça, o POV só se manifesta pelo tecido marrom com
  rebites que emoldura a base do quadro em toda a cena e pela camisa branca
  visível na base do quadro de s 0.

#### 2.7.9 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V7-C1 | Mão | Pegada contínua na peça de s 13 a s 66, com deslizamento lento ao longo da haste em ciclos de ~1,8 s (não ponto fixo); mão fora de quadro durante a batida (53,2–55,0 s) — continuidade da pegada nesse intervalo é [NÃO OBSERVÁVEL] | Captura S25 quadro a quadro; N5 decide se a mão ativa entra em R5 |
| V7-C2 | Boca | Alinhamento com o eixo da peça durante aproximação/afastamento; interrupção única em 53,2–55,0 s (batida ~1,8 s, um olho aberto de lado + outro fechado) com retorno em 55,03–55,07 s | Alvo da cabeça vs. eixo da peça |
| V7-C3 | Tronco | Inclinação para a frente estável, com oscilação acoplada à cabeça; closes do tronco não alteram pose nem fase | Pitch do tronco na série; teste de troca de câmera |
| V7-C4 | Expressão | 4 estados discretos (a)–(d); (a)/(b) alternam como fases do ciclo; (c)/(d) são terminais antes do fluido | Teste de estado: assertar o estado por trecho |
| V7-C5 | Clímax | Sequência 53,2–55,07 s: boca fora (~1,8 s) → retorno com fluido simultâneo (primeiro quadro 55,07 s); fios aéreos finos persistentes (sem pulsos contáveis, sem jato em arco espesso); peça sem reação observável; resíduo persistente até o fim (s 66,83) | Teste de estado pausa → fluido → resíduo (R4-S1/R4-S2) |
| V7-C7 | Peça sem reação no clímax | Durante o fluido, glande/haste/ponta constantes (sem pulsação, latejo, contração ou deslocamento); a mão desliza em ciclos lentos (~1,8 s), sem sincronia com o fluido | Inspeção quadro a quadro em resolução plena; não afirmar pulsação |
| V7-C6 | Condução | Ela conduz todos os momentos; POV estático com a peça como referência fixa | Revisão por pose (R4-S5) |

### 2.8 V8 — Cabelo roxo, live no celular, curvada traseira com espelho

**Arquivo:** `25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4`
· **Duração:** 52,5 s · **Resolução:** 732×720 @ 24 fps · **Áudio:** AAC
estéreo 48 kHz — presente, **não avaliável por quadros** · **Cenário:**
quarto, cama com lençol branco, espelho/painel à direita; texto de interface
sobreposto ("LIVE P.M 5:00" no celular; "REFRESH A.M 3:00 For 1Q35" nos
quadros traseiros).

#### 2.8.1 Postura

- **[FATO]** Quadros 1–2: **celular segurado por uma mão**, tela mostrando a
  personagem de frente (cabelo roxo-azulado, roupa xadrez verde/vermelha,
  apontando para a câmera). Quadros 3–12: **vista traseira** da personagem
  curvada sobre a cama, com um **espelho/painel à direita mostrando o rosto e
  o tronco dela de frente**, simultaneamente.
- **[FATO]** Postura (quadros 3–12): tronco inclinado para a frente sobre a
  cama, quadril elevado e projetado para trás, pernas estendidas para trás com
  meias longas escuras; braços estendidos à frente (não visíveis em detalhe —
  presumivelmente apoiados na cama). A cabeça aparece **no espelho**, de
  frente, com expressões variando (boca aberta, olhos semicerrados).
- **[FATO]** Movimento: oscilação rítmica do quadril (avanço/recuo + leve
  variação vertical); o tronco acompanha; o reflexo no espelho acompanha as
  expressões. Quadro 7 (s 20): close traseiro com motion blur do quadril
  (movimento rápido). Quadros finais: sem plano de recuperação.
- **Pose ROSE:** `rear` (curvada sobre a cama, quadril para trás) — variante
  com apoio na cama em vez de joelhos no chão; ou `stand_lean` com apoio
  frontal na cama. A distinção joelhos-no-chão vs. corpo-apoiado-na-cama não
  é resolvível pelos quadros (pernas estendidas para trás, joelhos não
  visíveis com clareza) — **[NÃO OBSERVÁVEL]**, convenção N6.
- **[FATO]** O espelho é a **solução de enquadramento** para mostrar o rosto
  enquanto o corpo está de costas — a mesma necessidade que V5 resolve com a
  cabeça virada. Aqui a cabeça fica alinhada ao tronco (sem torção) e o rosto
  é visto por reflexão. Na ROSE, o equivalente funcional é uma **segunda
  câmera (face-cam) ou um espelho renderizado** mostrando o rosto durante
  `rear` — **[DECISÃO PENDENTE N2]**.

#### 2.8.2 Linha do tempo de estados (tempos aproximados, ±1 s)

| Trecho | Estado | Gatilho |
|---|---|---|
| s 0–6 | Moldura do celular: mão segura um celular; na tela, a personagem (saia xadrez verde/vermelha, jaqueta preta com dourado, babado branco) aponta para a câmera, sorrindo, boca aberta; texto "LIVE P.M 5:00". A mão do celular é estática | Início; moldura de live |
| s 7 | **Corte duro** para a vista traseira + espelho; o texto muda para "REFRESH A.M 3:00 For 1Q35" (permanece até o fim) | Corte; texto de interface muda de estado junto |
| s 7–8 | Traseira: quadril grande em quadro, peça ainda não visível; no espelho, rosto de frente, boca aberta | Corte |
| s 9–14 | Peça visível entre as coxas (haste descendo até a base do quadro); quadril próximo da câmera; no espelho, boca bem aberta, olhos semicerrados | Peça visível |
| s 15–17 | Peça oculta; quadril mais afastado (mais costas/torso visível, nádegas menores no quadro); no espelho, olhos fechados, boca fechada em leve sorriso | Peça oculta |
| s 18 | **Batida da mão:** uma mão aparece por ~1 s amostrado, **só no espelho** — levantada ao lado do rosto refletido, palma para o espectador, dedos espalmados. Não toca o quadril. Some em s 19 | Gesto breve |
| s 19 | Mão ausente; no espelho, boca em "o" | Gesto termina |
| s 20 | **Blur de impulso:** a nádega direita fortemente borrada e deslocada em direção à câmera — impulso rápido do quadril para a câmera; no espelho, boca em "o", olhos fechados | Pico de velocidade |
| s 21–23 | Quadril de volta à posição de repouso; no espelho, boca aberta, olhos semicerrados | Retorno |
| s 24–27 | Peça visível novamente; no espelho, boca bem aberta | Peça visível |
| s 28–29 | Peça oculta (s 28) / visível (s 29) — alternância rápida | Alternância |
| s 30–33 | Peça visível; no espelho, olhos fechados, boca em "o" | Peça visível |
| s 34–35 | Peça oculta | Peça oculta |
| s 36–40 | Peça oculta; quadril mantido; no espelho, boca em "o", olhos semicerrados | Pausa (5 s) |
| s 41 | **Início do fluido:** pequena quantidade de fluido branco visível na borda inferior do quadro, entre as coxas/sobre a cama; peça ausente; no espelho, olhos abertos, boca fechada, leve sorriso | Fluido |
| s 42 | **Jato:** fluido branco escorrendo entre as coxas sobre a cama; peça ausente; quadril próximo da câmera; no espelho, olhos abertos para a câmera, boca em "o" pequeno | Jato/escorrimento |
| s 43–50 | Pós-fluido: o escorrimento cessa (ausente já em s 43); quadril permanece elevado/próximo; no espelho, boca bem aberta e olhos bem abertos, sustentados por ~8 s | Resíduo; estado (g) sustentado |
| s 51–52 | Fade para preto (quadro de s 51 escurecido; s 52 preto). Sem plano de recuperação | Fade |

#### 2.8.3 Respiração

- **[FATO]** O peito é visível apenas no espelho, pequeno no quadro (canto
  superior direito). Não há ciclo respiratório separável a 1 fps: o tamanho e
  a posição do tronco refletido não variam de forma legível entre os quadros
  amostrados. O movimento dominante do corpo é a oscilação do quadril
  (aproximação/afastamento da câmera), e o tronco refletido acompanha essa
  oscilação sem fase própria.
- **[INTERPRETAÇÃO]** Como em V7, a respiração não existe como camada visível
  independente neste vídeo — o espelho é pequeno demais e o quadril domina o
  movimento. Qualquer "respiração" da ROSE em `rear` teria de ser canal
  próprio.
- **[NÃO OBSERVÁVEL]** Se o tronco refletido oscila em fase com o quadril.
  **Método:** rastrear a altura do tronco refletido no espelho a 24 fps
  (região do espelho isolada) e testar correlação com a largura do quadril no
  quadro (proxy da distância quadril↔câmera).

#### 2.8.4 Toque

- **[FATO] Peça↔corpo:** a visibilidade da peça **alterna em fase com a
  distância do quadril**: visível em s 9–14, s 24–27, s 30–33 (quadril próximo
  da câmera, haste visível descendo entre as coxas até a base do quadro);
  oculta em s 15–17, s 34–35, s 36–40 (quadril mais afastado, mais torso
  visível). Quadros individuais lidos: s 9 (peça visível, quadril grande) e
  s 15 (peça oculta, quadril menor, mais costas visíveis).
- **[NÃO OBSERVÁVEL] Mecanismo:** não dá para distinguir se a peça se retira,
  se fica oculta atrás das nádegas quando o quadril recua, ou se a haste sai
  do enquadramento por baixo. O que é observável é a alternância, não a causa.
  **Método:** classificar visibilidade da peça quadro a quadro a 24 fps junto
  com a largura do quadril em px; se a visibilidade for função determinística
  da largura do quadril, é oclusão por geometria (o quadril cobre a peça
  quando recua); se houver visibilidade independente da largura, é retirada
  real.
- **[FATO, correção à análise existente] Mão:** a análise existente descreve
  a mão do quadro 5 da sheet como "uma mão toca o quadril/nádega". O quadro
  de **s 18 lido em resolução integral mostra outra coisa**: a mão está
  levantada ao lado do rosto **no espelho**, palma para o espectador, dedos
  espalmados, sobrepondo a borda direita do espelho — **não toca o quadril
  nem as nádegas**. Ela aparece em um único segundo amostrado (ausente em
  s 17 e em s 19, quadros individuais lidos), ou seja, um gesto breve de < 2 s.
  A pele tem o mesmo tom da personagem e a mão se alinha ao ombro refletido —
  **[INTERPRETAÇÃO]** é a própria mão dela, vista no espelho (a mão real
  estaria fora do quadro, à direita). Não é demonstrável: pode ser a mão de
  outra pessoa diante do espelho. O que fica corrigido é a localização
  (espelho, junto ao rosto) e a ausência de contato com o quadril.
- **[FATO] Quadril↔cama:** coxas/pernas com meias escuras longas apoiam-se na
  cama (lençol branco visível na base do quadro em toda a cena traseira); os
  joelhos não são distinguíveis. Nenhuma perda de contato quadril↔cama é
  observável — o corpo não se levanta da cama em nenhum quadro.
- **[FATO]** Pressão/direção: não há deformação visível do corpo sob a mão (o
  gesto é breve e só existe no reflexo); a direção do contato peça↔corpo é o
  eixo horizontal traseiro já documentado na análise existente. Nada aqui
  permite estimar força.

#### 2.8.5 Reações (o espelho como único canal de rosto)

- **[FATO]** O rosto real nunca é visto diretamente na cena traseira; tudo o
  que se sabe da expressão vem do reflexo no canto superior direito (rosto +
  tronco de frente, com o mesmo figurino da tela do celular: jaqueta preta com
  dourado, babado branco). O reflexo acompanha a cena sem atraso visível a
  1 fps — boca e olhos mudam nos mesmos segundos em que o quadril muda de
  fase.
- **[FATO] Estados de expressão no espelho:**
  - (a) **Boca bem aberta, olhos semicerrados:** 7,2–14,96 s, s 24–27 — coincide
    com os trechos de peça visível.
  - (b) **Olhos fechados, boca fechada (leve sorriso):** 15,08–18,96 s — coincide
    com peça oculta / quadril afastado.
  - (c) **Boca em "o", olhos fechados:** 19,00–33,96 s (medido a 24 fps,
    2026-12-05 — inclui o blur de impulso; às 30–33,9 s a boca está em "o",
    não "pequena").
  - (d) **Olhos fechados, boca pequena:** 34,00–~41,29 s (medido a 24 fps,
    2026-12-05).
  - (e) **Olhos abertos, boca fechada, leve sorriso:** 41,42–43,12 s — durante
    **todo** o fluxo a boca está fechada com leve sorriso; os olhos abrem-se
    **antes** do fluido (~41,4 s), não no momento dele.
  - (f) **Boca em "o" pequeno, olhos abertos para a câmera:** **[NÃO
    EXISTE]** — a boca está fechada em 42,04 s e em 42,96–43,00 s; a transição
    é direta de (e) para (g) entre os quadros 43,125 s (fechada) e 43,167 s
    (aberta), 1 quadro a 24 fps (2026-12-05). Um "o" transitório de 1–2
    quadros dentro de 43,00–43,13 s não pode ser excluído, mas não há estado
    (f) observável.
  - (g) **Boca bem aberta, olhos bem abertos:** primeiro quadro confirmado
    **43,17 s**; sustentado até ~51,2 s — o estado pós-clímax mais longo dos
    três vídeos (V7–V9).
- **[INTERPRETAÇÃO] Correlação expressão↔fase do quadril:** (a) acompanha peça
  visível/quadril próximo; (b) acompanha peça oculta/quadril afastado. **[FATO,
  2026-12-05, G15]** Sem travamento: a boca segura cada estado por 4–15 s
  enquanto o quadril oscila a ~1 Hz; as 5 transições caem em fases mistas do
  quadril (perto, longe, patamar-perto, longe): nenhuma fase preferencial.
- **[FATO]** Rubor: presente nas bochechas do reflexo em toda a cena; não é
  mensurável se aprofunda (o reflexo é pequeno e a iluminação do espelho é
  estável).
- **[FATO]** A personagem no celular (s 0–6) como reação: na tela, ela aponta
  para a câmera, sorri, boca aberta — um estado de saudação/convocação,
  distinto de todos os estados do espelho. É o único momento dos três vídeos
  (V7–V9) em que a personagem se dirige ao espectador com gesto (apontar)
  antes da cena.

#### 2.8.6 Progressão e clímax

- **[FATO] Progressão:** a cena traseira é um loop de oscilação do quadril
  com alternância peça visível/oculta (s 7–40), pontuado por dois eventos
  singulares: a batida da mão no espelho (s 18) e o blur de impulso (s 20). O
  blur é o único indicador de pico de velocidade da cena — a nádega direita
  borrada indica que o impulso para a câmera foi mais rápido que o resto do
  ciclo.
- **[FATO] Transição para o clímax — tempos cravados a 24 fps (2026-12-04):**
  o trecho 36–41,7 s é uma **pausa de peça oculta** (~5 s) antes do fluido —
  o equivalente, neste vídeo, da batida de boca fora da peça de V7 e do recuo
  de V9: um intervalo sem contato visível imediatamente antes do fluido.
  **[CORREÇÃO 2026-12-05, série por quadro a 24 fps]** Não há oscilação
  periódica na pausa: a largura aparente das nádegas é patamar em ~0,93
  (36,92–38,79 s) e recua para a base ~0,86 às 39,00 s, com excursões breves
  de 0,08–0,33 s (FFT: sem pico; a estimativa de "período ~2 s" era
  amostragem esparsa). Não há ciclo lento na pausa; "quadril mantido" só é
  verdade na resolução de 1 fps. No espelho, durante 36,0–40,0 s: olhos
  semicerrados, boca em "o" pequeno, expressão estável. **A peça não é
  visível em nenhum quadro de 36 a 52 s** (verificado a 0,5 s, a 0,125 s e em
  quadros individuais em resolução plena).
- **[FATO] Durante:** primeira gota entre **41,67 e 41,79 s** (último quadro
  limpo 41,67 s; primeira gota branca na base da fenda entre as nádegas
  41,79 s). O fluido emerge **de entre as nádegas** (origem oclusa — a peça
  nunca aparece) e escorre **reto para baixo, por gravidade**, sobre o
  lençol: filete contínuo, opaco, branco, de ~40 px de largura no auge.
  Sequência: primeira gota 41,7–41,8 s → filete espesso contínuo 41,9–42,5 s
  (auge ~42,0–42,2 s) → afinamento 42,6–42,9 s → última gota ~43,08 s →
  ausente a partir de 43,13 s (só resíduo branco mínimo na base da fenda).
  Duração do fluxo visível **~1,3 s (41,75–43,08 s)**. **Um único filete
  contínuo, sem pulsos, sem jatos aéreos, sem arco** — a largura do filete é
  estável no auge e depois diminui monotonicamente. O fluido forma poça/
  estrias brancas no lençol abaixo, visíveis a partir de ~42,0 s. A forma
  rosada arredondada visível no centro da fenda em 42,75–42,96 s é **tecido
  da fenda, não a ponta da peça** (correção). Não há projeção para a câmera.
- **[FATO] Depois:** em 43,13 s o escorrimento já cessou; o quadril permanece
  elevado/próximo (sem colapso, sem afastamento), com leve recuo lento (~5%
  de redução da largura aparente entre 43,17 e 44,29 s); o reflexo muda para
  o estado (g) — boca e olhos bem abertos — e o sustenta até ~50 s. Fade
  para preto em s 51–52. **Não há retorno a neutro nem saída da pose.**
- **[NÃO OBSERVÁVEL]** Áudio: não avaliável por quadros (a trilha existe; nada
  sobre vocalização pode ser afirmado).

#### 2.8.7 Interação entre as personagens

- **[FATO] Quem conduz:** ela conduz o movimento do quadril (a oscilação é
  dela; a peça/POV não se move no quadro — a peça só aparece e some conforme
  o quadril se aproxima e se afasta). O POV é estático atrás dela, como em V7.
  A batida da mão (s 18) é dela — gesto próprio, visível só no espelho.
- **[INTERPRETAÇÃO] O espelho como segunda "personagem":** funcionalmente, o
  espelho é o canal de resposta: é por ele que o espectador vê o rosto reagir
  ao que o corpo faz de costas. Não há segunda personagem corporal em cena —
  o "outro" é o POV/peça (estático) e o espelho (reflexo). A sincronia
  observável é entre **quadril (corpo real) e rosto (reflexo)**: os dois mudam
  de estado nos mesmos segundos amostrados, sem atraso visível.
- **[FATO] Assincronia de enquadramento, não de corpo:** o rosto no espelho
  reage (boca aberta/fechada) enquanto o corpo de costas executa o mesmo
  ciclo — o espectador vê a reação e a ação simultaneamente, em dois planos.
  É o mesmo problema que V5 resolve com a cabeça virada; aqui a solução é o
  espelho (já registrado na análise existente como requisito de face-cam).
- **[FATO] A moldura da live:** a personagem da tela do celular (s 0–6)
  interage com o espectador (aponta, sorri) e depois a cena corta para a
  traseira sem ela se dirigir mais à câmera — a "live" é moldura, e o texto
  muda de "LIVE P.M 5:00" para "REFRESH A.M 3:00 For 1Q35" no corte (s 7).
  Ou seja, a interface diegética muda de estado junto com o corte.

#### 2.8.8 Câmera

- **[FATO]** Moldura de celular (s 0–6) → corte duro (s 7) para vista traseira
  + espelho. Texto de interface como marcador de estado: "LIVE P.M 5:00"
  (celular) → "REFRESH A.M 3:00 For 1Q35" (traseira). A troca de texto
  coincide com o corte s 6→s 7 — é um marcador editorial de mudança de
  registro (ao vivo → replay/atualização), não um elemento do mundo.
- **[FATO]** Cenário: garrafa rosa à esquerda (visível de s 9 em diante, sobre
  a cama/chão); lençol branco; painel/espelho à direita. Iluminação
  rosa-escura estável.
- **[FATO]** Continuidade de figurino: a roupa da tela do celular (saia xadrez
  verde/vermelha, jaqueta preta com detalhes dourados, babado branco) é a
  mesma do reflexo no espelho (jaqueta preta com dourado, babado branco no
  pescoço); de costas, vê-se a jaqueta preta com laço dourado nas costas e
  tecido xadrez à esquerda do quadro (saia amontoada ou cortina — não
  distinguível).

#### 2.8.9 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V8-C1 | Quadril | Oscilação periódica sem deriva; pico de velocidade sem perda de contato (blur em s 20 como marcador de pico) | Pelve: amplitude, velocidade máx., posição média; sonda de contato em pico de velocidade (R5) |
| V8-C2 | Espelho/face-cam | Rosto visível e sincronizado com a pose durante `rear` (se adotado — N2) | Captura S25: rosto no inset/reflexo acompanha a expressão sem atraso legível |
| V8-C3 | Mão transitória | Contato breve no espelho junto ao rosto (< 2 s), sem tocar o quadril, sem deslocar a pose | Inspeção S25 quadro a quadro |
| V8-C4 | Tronco | Inclinado, estável, sem rolamento lateral | Pitch/roll do tronco na série |
| V8-C5 | Expressão no espelho | 6 estados confirmados (a)–(e) + (g); (f) NÃO confirmado como estado sustentado — transição direta (e)→(g) entre 43,00 e 43,13 s; (g) inicia ~43,1 s | Correlação estado × largura do quadril a 24 fps (verificação pendente) |
| V8-C6 | Clímax | Pausa de peça oculta (36–41,7 s, ~5 s; patamar perto 36,92–38,79 s + recuo para a base às 39,00 s, sem periodicidade — G16 2026-12-05) → primeira gota 41,7–41,8 s → filete único contínuo por gravidade ~1,3 s (41,75–43,08 s, sem pulsos, sem jato aéreo) → cessa 43,13 s → estado (g) de 43,17 s até ~51,2 s; peça nunca visível em 36–52 s | Teste de estado pausa → fluido → resíduo (R4-S1/R4-S2) |
| V8-C7 | Apoios | Tronco apoiado na cama (mãos/antebraços à frente — hipótese); pernas estendidas atrás — **[NÃO OBSERVÁVEL]** (convenção N6) | Decisão registrada por pose |

### 2.9 V9 — Cabelo verde, pixel-art, oral de perfil, mão na cabeça

**Arquivo:** `c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4`
· **Duração:** 49,7 s · **Resolução:** 720×720 @ 25 fps · **Áudio:** AAC
estéreo 48 kHz — presente, **não avaliável por quadros** · **Cenário:**
fundo escuro com nuvens cinzentas; parceiro visível só como massa escura à
esquerda + mão escura sobre a cabeça dela. Renderização em pixel-art
(pixels visíveis, paleta limitada).

#### 2.9.1 Postura

- **[FATO]** Uma personagem, cabelo verde longo, **vista de perfil** durante
  quase todo o vídeo (quadros 1–9). Corpo ereto/ajoelhado de lado para a
  câmera; cabeça inclinada para trás (pescoço estendido, queixo elevado);
  tronco ereto.
- **[FATO] Uma mão escura (do parceiro) repousa sobre o topo da cabeça dela**
  em todos os quadros de perfil — contato contínuo, sem movimento visível da
  mão.
- **[FATO]** A mão dela: quadros 1–4, **dedo indicador levantado** (gesto);
  quadros 5–8, mão abaixada ao lado do corpo; quadro 9, mão não visível.
- **[FATO]** A cabeça se move ritmicamente (avanço/recuo em perfil) ao longo
  do eixo horizontal da peça; o tronco acompanha com leve balanço; olhos
  semicerrados/fechados; expressões variam.
- **Pose ROSE:** `low_front` oral em **perfil** (a pose é a mesma de V3/V7; o
  que muda é a câmera: perfil lateral em vez de POV frontal). Prova de que
  `low_front` oral precisa funcionar em **pelo menos dois enquadramentos**
  (frontal e perfil) sem mudar a pose.
- **[NÃO OBSERVÁVEL]** Postura inferior (ajoelhada? sentada?) — o
  enquadramento corta abaixo do tronco na maior parte dos quadros.

#### 2.9.2 Linha do tempo de estados (tempos aproximados, ±1 s)

| Trecho | Estado | Gatilho |
|---|---|---|
| s 0–8 | Perfil, **dedo levantado**: mão direita erguida, indicador estendido para cima junto ao peito; cabeça inclinada para trás (queixo elevado, pescoço estendido); boca na peça; fios de saliva da boca à peça desde s 0; mão escura do parceiro sobre o topo da cabeça; olhos semicerrados olhando para cima | Início; gesto |
| s 9,4–9,7 | **Flash preto:** fade para preto (~0,4 s totalmente preto; medido a 10 fps). Não é corte: a mesma pose recomeça | Flash editorial |
| s 10–29 | Perfil, **dedo abaixado**: mão baixada, braço ao lado do corpo, mão junto ao quadril; resto idêntico (cabeça inclinada para trás, boca na peça, saliva, mão do parceiro na cabeça, olhos semicerrados). A cabeça varia a profundidade ao longo do eixo da peça | Flash esconde a transição |
| s 18–23 | Cabeça recuada em alguns quadros amostrados; fios de saliva alongados entre boca e peça | Recuo |
| s 28–29 | Cabeça recuada, boca aberta afastada da peça, saliva pingando do queixo | Recuo |
| s 30–33 | **Batida pré-clímax:** cabeça recuada, boca aberta e fora da peça, fio de saliva pendendo do queixo (termina no ar, sem tocar a peça) — contato boca↔peça interrompido por ~4 s amostrados | Pausa (estado medido, §1.5) |
| s 34 | **Início do fluido (perfil):** fluido branco cobre a ponta da peça e respinga ao redor da boca; fios pingando; cabeça ainda em perfil, olhos semicerrados; mão do parceiro continua na cabeça | Fluido |
| s 35–37 | Perfil com fluido: fluido ao redor da boca/peça, fios escorrendo; posição da cabeça estável | Resíduo |
| s 38 | **Dissolve perfil→frontal** (quadro de s 38 em dupla exposição: fantasma do perfil sobre o rosto frontal); corações rosas aparecem ao redor da cabeça | Dissolve |
| s 39–46 | Close frontal: rosto de frente, olhos semicerrados olhando para baixo/para a câmera, boca aberta em torno da ponta da peça (peça agora vertical ao centro), fluido por todo o rosto e peito, corações persistentes, rubor forte. Quantidade de fluido estável (sem aumento visível após s 39 — evento único, resíduo persistente) | Corte/dissolve |
| s 47–48 | Fade para escuro (quadro de s 47 roxo-escuro; s 48 escuro) | Fade |
| s 49 | **Reinício do loop:** quadro em perfil idêntico à abertura (dedo levantado, boca na peça) — o último segundo do arquivo é o primeiro quadro do ciclo seguinte | Loop fechado |

#### 2.9.3 Respiração

- **[FATO]** Em perfil, o peito move-se junto com a oscilação da cabeça
  (aproximação/afastamento ao longo do eixo da peça); não há ciclo
  respiratório independente separável a 1 fps. O perfil é o melhor ângulo do
  conjunto para ver o peito, e mesmo assim a expansão/contração do tórax não
  se distingue do balanço da cabeça.
- **[INTERPRETAÇÃO]** Como em V7 e V8, não há respiração como camada própria
  neste vídeo. O movimento do tronco é o balanço acoplado à cabeça.
- **[NÃO OBSERVÁVEL]** Se o peito tem componente periódica fora de fase com
  a cabeça. **Método:** rastrear a 25 fps a coordenada vertical do ápice do
  seio em perfil e a coordenada horizontal da cabeça; testar se o peito tem
  componente periódica fora de fase com a cabeça. Se não houver, a respiração
  da ROSE em `low_front` oral precisa ser canal próprio (a referência não
  fornece uma).

#### 2.9.4 Toque

- **[FATO] Mão do parceiro na cabeça:** contato **contínuo de s 0 a s 37**:
  mão escura sobre o topo da cabeça, dedos espalmados sobre o cabelo, visível
  em todos os quadros de perfil amostrados. A mão acompanha o movimento da
  cabeça (viaja com ela — nunca fica fixa no mundo enquanto a cabeça oscila).
  Não há mudança visível de pressão ou de posição dos dedos; a mão não
  empurra — repousa. Após o corte frontal (s 39+), a mão não é visível no
  enquadramento (fora de quadro — **não** é possível afirmar que soltou).
- **[FATO] Boca↔peça:** contato contínuo em s 0–29, com variação de
  profundidade (a cabeça avança e recua ao longo do eixo horizontal da peça).
  **Interrupção em s 30–33** (batida pré-clímax): boca aberta e afastada da
  peça por ~4 s amostrados; o contato visual é mantido pelos **fios de
  saliva** que ligam a boca à peça durante o afastamento. Retorno em s 34, já
  com fluido.
- **[FATO] Saliva como estado de contato:** fios finos de saliva ligando
  boca↔peça/queixo estão presentes **desde s 0** e persistem durante toda a
  cena; alongam-se quando a cabeça recua (s 18–23, s 28–33) e encurtam quando
  ela avança. É o único dos três vídeos (V7–V9) com um marcador de fluido
  contínuo antes do clímax.
- **[FATO] Mão livre dela — gesto do dedo:** indicador direito levantado em
  s 0–~s 8; abaixado a partir de s 10 (quadros individuais lidos: s 10 e
  s 11 com a mão ao lado do corpo; s 8 com o dedo levantado, pela prancha).
  **A transição cai dentro do flash preto de s 9,4–9,7** — o movimento de
  abaixar não é observável; o flash o esconde. É a única troca de estado da
  mão livre na cena: gesto (dedo levantado) → repouso (braço ao lado).
- **[HIPÓTESE]** A saliva desenhada como fio persistente funciona como
  **sinal de continuidade de contato durante separações breves** — o
  equivalente, na ROSE, a manter um indício visual de contato (fio,
  deformação, marca) quando a boca se afasta da peça por um instante, em vez
  de um corte seco de contato. E a mão na cabeça é o caso mais limpo do padrão
  "ponto de contato que acompanha o segmento": o alvo da mão é a cabeça, não
  um ponto no mundo.

#### 2.9.5 Reações

- **[FATO] Expressão em perfil:** olhos **semicerrados durante todo o perfil**
  (s 0–37) — nunca bem abertos em perfil; olhar dirigido para cima/esquerda.
  Boca: fechada em torno da peça ↔ aberta quando a cabeça recua. Rubor
  presente nas bochechas desde s 0.
- **[FATO] Cabelo como indicador secundário:** o cabelo verde longo balança
  levemente com o movimento da cabeça; a mecha única no topo (ahoge)
  acompanha a inclinação. Movimento secundário, não estado próprio.
- **[FATO] Frontal pós-clímax:** olhos semicerrados olhando para baixo/para a
  câmera, boca aberta em torno da ponta da peça, rubor forte, **corações
  rosas flutuando ao redor da cabeça** (primeira aparição no dissolve de
  s 38; persistem até s 46). Os corações são um marcador gráfico de estado —
  não um estado corporal — e só existem no trecho frontal.
- **[INTERPRETAÇÃO]** O dedo levantado (s 0–8) é um gesto de comunicação da
  personagem (não parte da pose), e seu fim marca a primeira troca de estado
  da cena — antes mesmo de qualquer mudança no contato boca↔peça. A partir de
  s 10, a personagem não tem mais gestos próprios: só o ciclo da cabeça, a
  saliva e a expressão.
- **[NÃO OBSERVÁVEL]** O dedo levantado tem duração fixa (~8 s) ou varia? Um
  único vídeo não permite generalizar — registrar como gesto com início e fim
  definidos, não como pose.

#### 2.9.6 Progressão e clímax

- **[FATO] Progressão:** três marcadores em sequência — fim do gesto do dedo
  (s ~9, escondido pelo flash), recuos da cabeça com saliva alongada (s 18–23,
  s 28–29), batida de boca fora da peça (s 30–33). Não há mudança de pose, de
  velocidade mensurável, nem de enquadramento antes de s 38.
- **[FATO] Transição para o clímax — tempos cravados a 25 fps (2026-12-04):**
  a batida de s 30–33 (boca aberta, fora da peça) é a marca — idêntica em
  função à de V7. **[CORREÇÃO]** A saliva **não** forma um fio contínuo
  boca↔peça: o que se vê é uma **massa branca rendilhada nos lábios + um fio
  pendurado no queixo, terminando em gota no ar** (~30–50 px de comprimento,
  sem tocar a peça). O fio **não se rompe** durante a batida — está presente
  em todas as células de 29,0 a 34,04 s, variando só de comprimento (mais
  longo no início da batida, ~até o peito em ~30,6 s; mais curto depois). A
  "ligação visual" dos documentos é por proximidade/direção, não por um fio
  contínuo. A mão escura do parceiro sobre o topo da cabeça está presente em
  todas as células de 29,0–36,0 s, **estática em relação à cabeça**.
- **[FATO] Durante — fluido a 25 fps:** primeiro quadro com fluido **34,08 s**
  (último limpo 34,04 s) — transição em 1 quadro (40 ms). O fluido surge
  como uma **massa branca rendilhada que aparece de repente no ponto de
  contato boca↔ponta** (cobrindo a ponta e estendendo-se para a esquerda
  como respingo), **sem trajetória aérea, sem arco, sem jato visível em
  perfil**. A cabeça não se move entre 34,04 e 34,08 s — a única mudança no
  quadro é o aparecimento da massa branca. **Um único evento; nenhum pulso
  adicional.** A massa não cresce após 34,08 s; sua forma fica estática de
  34,08 a ~37,9 s. O que muda após o início é só o **gotejamento por
  gravidade**: fios finos pendem da massa e alongam-se lentamente (fio mais
  longo ~40 px a 34,96 s → ~90 px, até o meio do peito, a 35,96 s). Após o
  fluido, a boca fecha-se sobre a ponta e permanece assim no perfil até o
  dissolve de s 38. **Nenhuma mudança de expressão no início do fluido:**
  olhos semicerrados antes, durante e depois; sem arregalamento, fechamento
  súbito, sobressalto ou sacudida da cabeça no quadro de transição. A única
  mudança facial é a boca: aberta (batida) → fechada sobre a ponta. s 38
  dissolve; s 39–46 em frontal (fluido por todo o rosto e peito, boca aberta
  em torno da ponta, corações). **Um único evento de fluido** — a quantidade
  não aumenta após s 39; o que muda é o enquadramento.
- **[NÃO OBSERVÁVEL]** Pulsação, contração ou mudança de tamanho/posição da
  peça: a peça é uma massa escura sobre fundo escuro e sua ponta fica
  **coberta pela massa branca de fluido** a partir de 34,08 s; antes, o
  contorno escuro visível da ponta é constante em 33,6–34,04 s. O limite é
  do estilo: pixel-art com pixels grandes e paleta escura impede resolver
  pulsação mesmo em princípio — não é ausência do fenômeno, é limite de
  leitura.
- **[FATO] Depois:** não há relaxamento, afastamento nem retorno a neutro: o
  frontal mantém a boca na peça até s 46; fade em s 47–48; **o vídeo reinicia
  o loop em s 49** (quadro de perfil igual à abertura). O estado pós-clímax é
  o próprio fim do arquivo.
- **[NÃO OBSERVÁVEL]** Áudio: não avaliável por quadros (a trilha existe; nada
  sobre vocalização pode ser afirmado).

#### 2.9.7 Interação entre as personagens

- **[FATO] Parceiro:** o parceiro é só uma massa escura à esquerda e uma mão
  sobre a cabeça dela. A mão **nunca empurra visivelmente** — repousa e
  acompanha. Não há outro gesto do parceiro em nenhum quadro.
- **[INTERPRETAÇÃO] Quem conduz:** ela conduz o ritmo (oscilação da cabeça,
  recuos, batida pré-clímax, gesto do dedo); o parceiro conduz a
  **estabilidade** (a mão na cabeça é o único contato contínuo que não
  depende do ciclo dela — é o referencial fixo da cena). É uma divisão
  assimétrica: ela move, ele ancora.
- **[FATO] Sincronia:** a mão na cabeça move-se com a cabeça sem atraso
  visível a 1 fps — não há quadro em que a mão esteja deslocada da cabeça. A
  saliva alonga/encurta em fase com o recuo/avanço da cabeça. Não há
  assincronia observável entre os dois corpos.
- **[FATO] O corte frontal como ato editorial:** o dissolve de s 38 e os
  corações são decisões de câmera/edição, não ações de nenhuma personagem: o
  corpo não muda de pose no corte (a boca continua na peça; só o ângulo muda).
  É o mesmo padrão "câmera ≠ pose", aqui com dissolve em vez de corte seco.

#### 2.9.8 Câmera e encenação

- **[FATO] Flash preto medido:** a 10 fps entre s 8 e s 11, a luminância média
  do quadro é ~100 (normal) até s 9,3; cai para 79 em s 9,3; fica em **23,0
  (preto) de s 9,4 a s 9,7**; volta a 64 em s 9,8 e a ~100 em s 9,9. Ou seja,
  um **fade para preto de ~0,4 s totalmente preto** (com fades de ~0,1 s em
  cada lado), centrado em ~s 9,5. É um "piscar"/batida editorial — e esconde
  exatamente a troca de estado do dedo levantado. **[NOVO]** A análise
  existente não registra este flash (a sheet de 12 quadros não o capturou).
- **[FATO] Estrutura de loop:** fade para escuro em s 47–48 e reinício do ciclo
  em s 49 (perfil com dedo levantado, idêntico à abertura). O vídeo é um loop
  fechado com duas batidas editoriais (flash em s 9,5; fade+restart em
  s 48–49).
- **[FATO]** Pixel-art como limite de leitura: a renderização em pixels
  grandes limita a leitura de microexpressões (olhos e boca têm poucos pixels);
  os estados faciais aqui são discretos (semicerrado/aberto), não contínuos.
- **[FATO]** Saliva desenhada: os fios são linhas brancas finas e persistentes
  — um elemento gráfico contínuo, não um efeito de um quadro só. É o marcador
  de contato mais legível dos três vídeos (V7–V9).

#### 2.9.9 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V9-C1 | Eixo | Cabeça move-se ao longo do eixo horizontal da peça, sem desvio vertical sistemático | Trajetória da cabeça em perfil (análise quadro a quadro); o perfil é o enquadramento de validação do alinhamento (o POV frontal esconde desvios de eixo) |
| V9-C2 | Pescoço | Extensão mantida (queixo elevado) durante todo o ciclo | Pitch cervical na série |
| V9-C3 | Mão na cabeça | Contato contínuo no topo da cabeça (s 0–37), acompanhando o movimento, sem penetração no cabelo/crânio | Captura S25 quadro a quadro; N5 decide se a mão ativa entra em R5 |
| V9-C4 | Saliva como fio | Massa rendilhada nos lábios + fio pendurado no queixo, terminando em gota no ar (sem tocar a peça); presente durante toda a pausa s 30–33 sem se romper; varia de comprimento (mais longo no início da batida) | Indício visual de proximidade durante separações breves (não corte seco) — não é fio contínuo boca↔peça |
| V9-C5 | Perfil ↔ frontal | Mesma pose nos dois enquadramentos; só a câmera muda (dissolve s 38) | Teste de troca de câmera no loop |
| V9-C6 | Gesto do dedo | Indicador levantado s 0–~8, abaixado a partir de s 10; a transição é escondida pelo flash de s 9,4–9,7 | Gesto com início e fim definidos; duração fixa não generalizável (um só vídeo) |
| V9-C7 | Clímax | Batida s 30–33 → fluido em 34,08 s (massa estática única, sem jato aéreo; gotejamento 40→90 px) → frontal com resíduo até s 46 → fade → reinício do loop em s 49; peça [NÃO OBSERVÁVEL] (pixel-art) | Teste de estado pausa → fluido → resíduo; loop fechado |

---

## 3. Máquinas de estado transversais (forma de especificação)

Esta seção transforma os padrões do §1 em especificações implementáveis. Cada
máquina lista estados, transições, gatilhos e critérios. Nenhuma escolhe
implementação — só comportamento observável.

### 3.1 Expressão — estados discretos em estágios cumulativos

**Estados.** Por vídeo, os estados observados são os das tabelas do §2
(V1: F1→F2→F3; V3: olhos por profundidade; V5: rubor → língua → corações →
suor → sopro → grade rosa; V7: 4 estados (a)–(d); V8: 7 estados (a)–(g) no
espelho; V9: 2 em perfil + 1 frontal; V4: rampa olhos/boca/rubor; V6-A: 5
atitudes; V6-B: sorriso estável; V6-C: sorriso fixo; V6-D: sorriso contínuo;
V6-E: esforço/concentração).

**Regras de transição [FATO]:**
1. Os estágios são cumulativos: entram e não saem durante a progressão
   (exceto o fluido, que tem ciclo próprio — §3.2).
2. As trocas são abruptas entre quadros amostrados; nenhuma transição gradual
   é visível a 1 fps. **Refinado a fps cheio (2026-12-05):** snap de 1–3
   quadros (≤0,03–0,10 s) com a cabeça parada; rampa de 0,6–1,0 s para a
   abertura dos olhos acoplada à profundidade da cabeça (V3 O3 fechar #1:
   0,63 s; V7 (a)↔(b): 0,8–1,0 s).
3. Os olhos são o canal principal: grau de abertura correlacionado com a
   profundidade/intensidade do contato (V3) ou com a fase do ciclo (V7).
4. O rubor é o marcador cromático de intensidade; o suor, os corações, as
   linhas de velocidade e as nuvens de sopro são marcadores gráficos de
   estado, separáveis do rig corporal.
5. A expressão é desacoplada do rig corporal: a pose não muda quando a
   expressão muda (V1: a pose não muda, o rosto muda).

**Critérios (R4-S3).** Estágios discretos que só avançam, sem retorno, durante
a progressão; troca abrupta, não interpolação contínua acoplada à intensidade.
**[FATO, 2026-12-05]** As trocas são **snaps de keyframe de 1–3 quadros
(≤0,03–0,10 s)** quando a cabeça está parada: V3 O3 (1 q), V3 P1/P3 (2–7 q),
V7 (c)→(a) e (d)→(a) (1 q), V8 (b)→(c), (c)→(d), (e)→(g) (1 q a 24 fps).
**Rampa contínua de 0,6–1,0 s** para a abertura dos olhos acoplada à
profundidade da cabeça: V3 O3 fechar #1 (0,63 s), V7 (a)↔(b) (0,8–1,0 s).
**Latência do aperto dos olhos no jato de V3: ~0,33 s após o início do jato
(P1), duração 0,10–0,23 s.** Velocidade real das transições **medida a fps
cheio (G12, 2026-12-05)** — o [NÃO OBSERVÁVEL] anterior está resolvido.
Verificação: fixar a intensidade e assertar o estágio (headless); captura no
S25 comparada aos estágios de V5.

### 3.2 Fluido — aparecer → persistir → limpar → reaparecer

**Estados.** `ausente` → `aparecendo` → `presente` → `limpando` → `ausente`
(ciclo) ou `presente` → `resíduo` (evento único).

**Transições observadas [FATO]:**
- V5: aparece ~18,7 s → persiste → some ~68–87,6 s → volta ~87,6–88,0 s,
  abrupto, pela peça (ciclo completo, sem parada do contato; nunca há jato).
- V6-C: dois eventos (C1 ~278–290 s, limpeza completa ~288–290 s; C3
  ~325–336 s) com limpeza no meio (C2 limpo, contato contínuo).
- V6-D: dois eventos (D2 **~358,6–364,7 s**, com retirada total da peça
  360,8–364,0 s durante o escorrimento e flashes em ~357,6 s e ~364,4 s;
  D4 ~389–392 s) com limpeza no meio (D3).
- V4: evento único → retirada (22,95–23,00 s) → escorrimento (filete toca o
  lençol 23,75–24,00 s; poça estabiliza ~24,5 s).
- V3: **4 pulsos de jato** (74,80–81,30 s; ~2,8 s de jato) → acúmulo
  persistente (sem escorrimento) → retomada sem limpeza, inclusive entre os
  pulsos tardios.
- V7: evento único (primeiro quadro 55,07 s; fios aéreos finos persistentes,
  sem pulsos contáveis) → resíduo persistente até s 66,83.
- V8: primeira gota 41,7–41,8 s → filete único contínuo por gravidade ~1,3 s
  (41,75–43,08 s) → cessa 43,13 s → estado (g) sustentado até ~50 s.
- V9: evento único (34,08 s, massa estática, sem jato aéreo) → gotejamento
  lento (40→90 px) → resíduo persistente até s 46 → fade → reinício do
  loop.
- V1: clímax elidido — só o estado posterior (fluido já presente em 108,7 s,
  mantido ~17 s).
- V6-A: **[NÃO OBSERVÁVEL]** — nenhum depósito em A5 em 145,0–155,2 s a
  10 fps; marcas brancas são sparkles estáticos; sem jato em voo.
- V6-B: fluido em B2 (~206–223 s), sem jato nem retirada.
- V6-E: fluido facial em E2 (**~440–447 s; onset ~440,2 s**, filetes finos
  em voo, depósito denso em ~441,0 s), o mais delimitado de V6.

**Regras [FATO]:**
1. A limpeza entre ciclos não exige parada do contato (V6-C).
2. O resíduo persiste após o evento; em V3 há retomada imediata da oral sem
   limpeza (79–85 s).
3. Saliva ≠ fluido de clímax: a saliva desce da boca por gravidade e é
   contínua pré-clímax (V3 a partir de ~37 s; V9 desde s 0); os jatos sobem
   em arco a partir da peça (V3, 75–78 s).

**Critérios (R4-S2).** Transições explícitas aparecer → persistir → limpar →
reaparecer; resíduo visível após o evento; limpeza entre ciclos sem parada do
contato (V6-C). Verificação: teste de estado (SceneTree) forçando cada
transição e assertando o estado; captura no S25 quadro a quadro.

### 3.3 Clímax — pausa → fluido → resíduo

**Estados.** `loop` → `pausa` → `fluido` → `resíduo` → (pós-clímax, decisão
de produto — §5).

**Transições [FATO]:**
- V7: pausa 53,2–55,0 s (~1,8 s, um olho aberto) → fluido 55,07 s → resíduo
  s 55–66,83.
- V9: pausa s 30–33 (~4 s) → fluido 34,08 s → resíduo s 34–46.
- V8: pausa 36–41,7 s (~5 s, peça oculta, oscilação lenta residual do
  quadril) → primeira gota 41,7–41,8 s → filete único ~1,3 s → resíduo/
  estado (g) 43,13–~50 s.
- V3: pausa P1 (63–71 s, 8 s) → reaproximação O4 (71–75 s) → **4 pulsos de
  jato 74,80–81,30 s** → retomada O5 (79–85 s) sem limpeza, com contato oral
  **entre** P3 e P4.
- V4: filetes já presentes a 20,50 s (início anterior, não medido); flash
  ~20,0–20,4 s → retirada E2 (22,95–23,00 s) → escorrimento E3 (~24–27 s).
- V1: **sem pausa** — E1 contínuo até o fade; clímax elidido.
- V1: elidido — fade → estado posterior com fluido já presente.
- V5: sem evento delimitável — fluido como estado do loop.
- V6-C/D: dois eventos com limpeza no meio (loop com clímax recorrente).

**Regras [FATO, medido 2026-12-04]:** a pausa é um estado próprio entre o
loop e o fluido, com durações medidas (V7 ~1,8 s; V9 ~4 s; V8 ~5 s; V3 P1
8 s) e contato secundário contínuo (mão na peça/cabeça, saliva) ou oscilação
lenta residual do quadril sustentando a continuidade. A pausa não é
confundida com as separações do loop: duração sustentada (>1 s) antes do
fluido, e o fluido aparece **no quadro seguinte** ao fim da pausa nos três
vídeos. **Ressalva restante:** a comparação sistemática da duração da pausa
com as separações normais do loop ainda não foi feita (método no §6, G13
parcialmente resolvido). **V1 não tem pausa** — a pausa não é universal.

**Critérios (R4-S1).** Separação boca↔peça sustentada (>1 s) antes do fluido,
com contato secundário contínuo ou quadril mantido elevado. Verificação: sonda
headless (duração da separação vs. separações do loop). Durações medidas nos
vídeos a fps cheio (V7 ~1,8 s; V9 ~4 s; V8 ~5 s); V1 é o contra-exemplo sem
pausa. Novo critério R4-S8 (§4/critérios consolidados): a peça **não reage**
no clímax — sem pulsação, latejo, contração ou deslocamento observável
(V3/V7 medidos; V8/V9 não observáveis por enquadramento/estilo).

### 3.4 Contato — regimes distintos (não um estado único)

**Regimes observados [FATO]:**
1. **Pulsado com oclusão cíclica** (V1-R, ~1,5 Hz **[ESTIMATIVA]**): a peça
   some/reaparece por oclusão sem afastamento; ritmo legível por contagem de
   picos.
2. **Contínuo com deformação por pressão** (V2, 28,8 s sem interrupção):
   nádegas achatam/retornam por ciclo; mãos sem soltar o encosto; sem
   progressão nem clímax.
3. **Mantido com profundidade variável** (V3 oral ~0,5 Hz **[ESTIMATIVA]**;
   V7; V9): cabeça oscila; profundidade varia; olhos inversamente
   correlacionados com a profundidade (V3).
4. **Mediado pelas mãos** (V3 tronco: peça entre os seios, mãos pressionando;
   V6-E: duas mãos, duas peças): alterna com o oral por cortes duros (V3:
   18,0 s e 61,1 s).
5. **Contínuo com ciclo parcial sem perda** (V4 ~22 s; V5 ~97 s entre
   inserts; V6-B/C/D): a peça nunca sai por completo até a retirada (V4) ou
   o fim do vídeo (V5).

**Perda de contato por regime [FATO]:**
- Oclusão cíclica sem afastamento (V1-R).
- Nunca (V2).
- Afastamento real com reaproximação lenta de 1–2 s (V3, transições entre
  modos).
- Só por corte/edição (V5 inserts; V6 entre segmentos).
- Retirada como evento de estado (V4, E1→E2).

**Regras de implementação (D2/D3 decididas):** a correção age **na peça** (o
corpo mantém a autonomia; o puxar-o-corpo é removido); arquitetura **(c)
sistema compartilhado com parâmetros por personagem + (d) CCD/subpassos**.
Cada regime tem resposta própria da peça (manter, segurar, reaproximar).
**Critérios (R5-C1/C2).** Sonda de contato por regime: penetração máxima,
deformação, oclusão; sem vibração nem teletransporte em nenhum regime; arraste
rápido sem tunelamento (CCD/subpassos).

### 3.5 Retirada — transição de estado explícita

**Estados.** `contato` → `retirada` → `pós-contato` (escorrimento/resíduo).

**Especificação [FATO, V4 como caso de teste]:** a retirada completa é
transição de estado (peça + mãos do parceiro somem juntas, ~23–24 s), com
estado posterior próprio (escorrimento/resíduo, ~24–27 s), não um instante do
ciclo. **Critérios (R4-S4).** Teste de estado: retirada total a partir do loop
assertando a transição e o estado seguinte.

### 3.6 Condução por pose

**Tabela de condução [FATO]:**

| Cena | Quem conduz o contato | Quem conduz o olhar/expressão | Observação |
|---|---|---|---|
| V1 F/R | Peça (agente traseiro, sem corpo visível) | A reage (rosto) | Assimetria estável; B observa |
| V1 E1 | B (abraço, mãos no quadril) | A recebe passivamente | B conduz, A não toca B |
| V2 | Parceiro (pernas/peça) | Ela (olhar por cima do ombro) | Ela reativa e contida |
| V3 | Ela (cabeça produz o ritmo) | Ela (olhar câmera/baixo por profundidade) | Personagem-atuadora; POV fixo |
| V4 | POV/parceiro (entra, segura, oscila, retira) | Ela reage (face, rampa) | Iniciativa zero dela |
| V5 | POV (peça oscila; câmera faz push-ins) | Ela (cabeça virada fixa na câmera) | Nos inserts, ela conduz a ação |
| V6-A | A0–A2: ela (repreende/flerta); A3–A5: POV | Ela (atitudes) | Inversão de condução no meio |
| V6-B | POV (contato) | Ela (olhar e sorriso) | Legendas indicam diálogo |
| V6-C | POV (contato físico) | Ela (sorriso + aceno social) | Maior simetria de iniciativa |
| V6-D | POV (contato) | Ela (olhar invertido entre as pernas) | Assimetria total no toque |
| V6-E | Ela (mãos seguram as duas peças) | Ela (esforço/concentração) | Maior iniciativa dela no toque |
| V7 | Ela (cabeça, mão, batida) | Ela (4 estados) | POV estático, peça fixa |
| V8 | Ela (oscilação do quadril) | Ela (rosto no espelho) | POV estático atrás dela |
| V9 | Ela (ritmo, recuos, batida, gesto) | Ela (olhos semicerrados) | Parceiro ancora (mão na cabeça) |

**Critérios (R4-S5).** Cada pose declara quem conduz o quê (POV, personagem,
mão); o modo de condução não muda sem transição de pose. Verificação: revisão
por pose na suíte de estados; roteiro S25 por pose.

### 3.7 Mão livre — gesto com estado próprio por pose

**Gestos observados [FATO]:** mãos entrelaçadas entre os joelhos (V1);
pegada no encosto (V2); pressionar os seios (V3); punho no lençol + mão
espalmada (V4); régua (V5, 3×); segurar o tronco (V6-A); apoio nas coxas
(V6-B); aceno (V6-C); segurar a peça escura (V6-E); pegada contínua na peça
(V7); mão no espelho junto ao rosto (V8, < 2 s); dedo levantado → repouso
(V9); mão do parceiro na cabeça (V9, s 0–37).
**Regra:** nenhum gesto segue o ciclo do contato; cada um tem lógica própria
(social, medição, apresentação, apoio, fixação). **Critérios (R4-S6).** O gesto
da mão livre tem estado independente do ciclo de contato e não o segue.
Verificação: fixar o ciclo e variar o gesto; assertar independência.
**[DECISÃO PENDENTE N5]** Inclusão da mão ativa em R5 (IK com alvo móvel +
coordenação mão–cabeça) ou deferir.

### 3.8 Câmera — gramática como marcador de estado

**Elementos observados [FATO]:** cortes duros (V1, V3, V5, V6, V7, V9);
fades para preto (V1, V9); wipe diagonal (V5); tela dividida (V6-B); cartelas
de diálogo e de passagem de tempo (V6-A/E); grade de cor rosa (V5-T6);
push-in (V5, V6); flash preto medido (V9, ~0,4 s totalmente preto, s 9,4–9,7);
dissolve perfil→frontal (V9, s 38); espelho (V8); moldura de live/celular
(V8, s 0–6); texto de interface que muda de estado com o corte (V8:
"LIVE P.M 5:00" → "REFRESH A.M 3:00 For 1Q35").
**Regras:**
1. Câmera ≠ pose: nenhuma troca de enquadramento altera pose, apoios ou fase
   (critério R3).
2. Cada elemento de câmera marca uma transição de estado sem que o corpo mude
   de pose.
3. O close do tronco (V3, V7) pode mudar também o modo de contato (V3:
   oral → tronco) — especificar por cena, não como regra geral.
4. A altura da câmera define a altura da cabeça em `low_front` (V3) e o
   enquadramento do quadril em `rear` (V5: câmera traseira mira o quadril,
   não o centro do corpo).

---

## 4. Índice de correspondência cena → fase de implementação

| Cena / comportamento | Fase | Sistemas (roadmap §7) | Dependência de decisão |
|---|---|---|---|
| V4 — prone (tronco horizontal, quadril alto, corpo estendido, apoio nos joelhos D1) | R2 | `gameplay.gd` (tick/fit_floor_reference), `active_body.gd` (joelho de chão), `postural_memory.gd`, `full_body_pose.gd` (IK de perna), suíte nova da BUBUROSTO | D1 decidida (joelhos); faixas medidas na BUBUROSTO |
| V4 — retirada como evento; pegada no quadril | R4/R5 | `adult_interaction.gd` (estados), contato (R5) | — |
| V1 — `stand_lean` mantida; corte traseira↔frontal sem mudar a pose | R3 | `gameplay.gd` (saída do chão), `camera_overlay.gd`, `attach_to` | — |
| V2 — chair inclinada; deriva zero (caso de teste mínimo) | R3 (deriva) / R6 (pose) | `support_response.gd`, `postural_memory.gd`; `sex_positions.gd` (registro) | N3 (pose nova ou variante) |
| V5/V8 — `rear` sem deriva; cabeça virada / espelho | R3 (deriva) / R6 (rosto) | `support_response.gd`, `postural_memory.gd`; câmera (`want()`, `camera_overlay.gd`) | N2 (cabeça virada / face-cam / corte); N7 respondida (fallback necessário) |
| V3/V7/V9 — oral: alinhamento boca↔peça, profundidade, olhos como canal | R4 | `adult_interaction.gd` (`_presenting`, `present_kind`, `manual_override`, `oral_feed`), `hip_contact.gd` | D4 decidida (oral) |
| V3 — dois modos de contato (oral ↔ tronco) | R4 | `adult_interaction.gd` (modos de contato), `sex_positions.gd` | — |
| V6-A — arco de atitude (contrariedade → surpresa → flerte) | R4 | Estados de interação; `chest_close` como gesto | — |
| V6-B/C/D — reclinada, curvada com aceno, supina pernas para cima | R6 | `sex_positions.gd` (registro), `active_body.gd` (torque de quadril) | N1 (supina: 2.2 ou backlog) |
| V6-E — duas peças simultâneas | Backlog (N4) | Duas instâncias de contato | N4 (backlog explícito) |
| V7 — pegada mão↔peça contínua; V9 — mão↔cabeça | R5 (se N5 incluir) | `procedural_hands.gd`, contato (R5) | N5 (incluir em R5 ou deferir) |
| V1/V2/V4/V5/V8 — ponto de contato que acompanha o segmento | R5 | Contato compartilhado (c) + CCD (d) | D2/D3 decididas (peça; (c)+(d)) |
| V3/V7/V9 — pausa pré-clímax → fluido → resíduo | R4 | Estados de interação (pausa, fluido, resíduo) | Validar a hipótese da pausa a fps cheio |
| V5 — escada de marcadores (rubor → língua → corações → suor → sopro) | R4 | Canal de expressão (estágios cumulativos) | — |
| V1/V3/V5/V6/V7/V9 — câmera como marcador de estado | R3 (câmera ≠ pose) / R6 | `camera_overlay.gd`, `attach_to` | — |
| V9 — perfil como enquadramento de validação do alinhamento | R4 (testes) | Plano de testes §6 | — |
| Todas — respiração como canal próprio | R4/R5 | `buburosto_vitality.gd` (canal a medir) | Decisão de canal (R5-C4) |
| Todas — pós-clímax | **[DECISÃO PENDENTE]** | — | §5 (sem referência nos vídeos) |

**Ordem de execução (roadmap §4):** R0 → R1 (concluídas) → **R2 (em andamento)**
→ R3 → R4 → R5 → R6 (só com decisão de produto) → R7. O contato é por último
(R5), com R2–R4 estáveis primeiro — não misturar causas.

---

## 5. Decisões de produto que só o usuário pode tomar

| # | Decisão | Opções | Bloqueia | Contexto nos vídeos |
|---|---|---|---|---|
| P-1 | Pós-clímax: o que acontece depois do clímax? | Retorno a neutro / permanência no estado pós-clímax / fade e reinício do loop / outra | R4 (estados) | **Nenhum vídeo mostra recuperação.** V7 termina dentro do estado pós-fluido; V8 sustenta o estado (g) até o fade; V9 reinicia o loop; V1/V3 cortam para cartão; V4 termina em E3 estático; V5 termina em contato; V6 corta para o próximo segmento |
| N1 | Supina de pernas para cima (V6-D): requisito da Fase 2.2 ou backlog? | 2.2 / backlog | R6 | Única pose inteiramente nova do conjunto. Se entrar na 2.2, é trabalho de porte parecido com o do prone, no sentido inverso (sustentar pernas no ar) |
| N2 | Rosto visível durante `rear`: cabeça virada, espelho/face-cam ou corte para close frontal? | Cabeça virada (V5/V6-C) / face-cam ou espelho (V8) / corte (V1/V7) | R6 | Cabeça virada depende do yaw cervical medido (R0) — **não alcança** (~128° vs ~180°). Face-cam custa uma segunda câmera no S25. Corte é o mais barato e já existe como linguagem (V1/V7) |
| N3 | Variante chair inclinada sobre encosto (V2): pose nova ou variante de `chair`? | Pose nova / variante de `chair` / fora de escopo | R6 | Afeta menu e transições. O encosto como corpo estático é requisito em qualquer variante. **Nota:** a pose corrigida é ajoelhada/sentada de frente para o encosto, não "inclinada com pernas estendidas" |
| N4 | Duas peças simultâneas (V6-E): entra em algum momento? | Backlog explícito / fora de escopo | Nada na 2.2 | Registrado como backlog; exigiria duas instâncias de contato com alvos distintos |
| N5 | Mão ativa na peça (V7) e na cabeça (V9): escopo da 2.2? | Incluir em R5 (IK com alvo móvel + coordenação mão–cabeça) / visual apenas / deferir | R5/R6 | A mão é contato da personagem, não da peça. Sem decisão, a mão continua visual e o movimento da cabeça parecerá desconectado da peça |
| N6 | Convenções de apoio por pose onde os vídeos não mostram os apoios | Decisão registrada por pose / material complementar | R2/R6 | V2 pés; V3 postura inferior; V5 braços; V8 joelhos/mãos; V9 postura inferior; V6-D mãos (seguram as pernas?) |
| P-2 | Respiração: canal torácico, facial/gráfico, ou sem respiração visível? | Torácico / facial-gráfico / ausente | R4/R5 | Nenhum vídeo isola um ciclo respiratório; a decisão é de produto, informada pela sonda (R5-C4) |
| P-3 | Clímax feminino: existe como estado distinto na ROSE? | Sim (com marcador) / não (só ejaculação do POV) | R4 | Nenhuma reação corporal feminina distinta de clímax é resolvível a 1 fps em nenhum vídeo; todos os "clímax" documentados são ejaculação do POV |
| P-4 | Jato visível vs. elidido (V1 mostra só o estado posterior) | Mostrar o jato / elidir por fade-corte | R4 | V1 elide; V3 mostra arcos; V8 escorre sem projeção. A escolha muda a máquina de estados do clímax |
| P-5 | Marcadores gráficos (corações, suor desenhado, linhas de velocidade, nuvens de sopro, grade de cor): entram como UI/efeito na ROSE? | Sim (efeito) / não / parcial | R4 | São camadas de apresentação separáveis do rig; V3 e V5 os usam como marcadores de estado |
| P-6 | Apoio de prone | — (decidida e confirmada) | R2 | **Resolvido em 2026-12-04:** a primeira versão registrava divergência (V4 como apoio distribuído), mas a revisão dos quadros mostrou que V4 confirma D1 — joelhos na cama, quadril elevado. Sem divergência; R2 segue D1. |
| P-7 | Função do pano branco de B (V1); marca circular no abdômen de A (~93 s) | Convenção / descartar como detalhe de cena | Nada | Marca abdominal resolvida (2026-12-05, G7): anel oval estático, desenho deliberado, não fluido; espiral vs. anel [NÃO OBSERVÁVEL]; pano branco segue decisão de produto |

**Decisões já tomadas (não re-decidir):** D1 (joelhos), D2 (peça), D3 ((c)+(d)),
D4 (oral), D5 (botão desabilitado como "depreciada"). Ver
`phase-2-2/DECISIONS_D1_D5.md`.

---

## 6. Lacunas explícitas — o que os vídeos não resolvem, e como resolver

| # | Questão | Por que os vídeos não resolvem | Método proposto |
|---|---|---|---|
| G1 | Qualquer conteúdo de áudio (vocalizações, falas, música, sincronia som↔movimento) | Trilhas AAC existem em 8 dos 9 vídeos e não foram ouvidas (V4 não tem áudio — fato) | Análise da trilha separada: onsets vocais alinhados às linhas do tempo visuais deste documento. **Maior lacuna restante** |
| G2 | Frequências e amplitudes de respiração e de ciclo de contato | Amostragem de 1–5 fps alisa os ciclos; respiração sobreposta ao contato | Tracking por quadro em fps nativo + FFT (V5 tem 2200×2200 @ 30 fps, resolução suficiente; V4 @ 20 fps, V6 @ 50 fps, V9 @ 25 fps) |
| G3 | Clímax feminino (espasmo/contração) | **Parcialmente resolvido (2026-12-04):** a fps nativo, nenhum espasmo, contração ou tremor corporal é visível nos trechos de fluido de V3 (74–85 s), V4 (20,5–27,1 s), V7 (55–66 s), V8 (41–50 s) e V9 (34–38 s), nem em V5/V6-C/D/E — só a face reage (e, em V3, a cabeça recua/desce). Nenhum vídeo mostra clímax feminino distinto; todos os "clímax" são ejaculação do POV | Registrar como inexistente nestes vídeos, salvo medição de micro-movimento <1–2 px (fora do alcance das resoluções) |
| G4 | Apoios fora de quadro | Braços de V5, pernas de V4, mãos de V6-D, postura inferior de V3/V9, pés de V2, joelhos/mãos de V8 | Decisão de produto/convenção por pose (N6), não medição |
| G5 | Contato boca↔peça em V6-A ("na boca" vs. "junto à boca") | **Resolvido (2026-12-04):** a 5 fps, o contato é **raso — ponta nos lábios**, não inserção; a boca não engole a ponta | — |
| G6 | Mãos do POV na cabeça em V6-E | **Resolvido quanto à natureza (2026-12-04):** a 5 fps em close, as "formas rosadas" são **dedos com unhas vermelhas segurando a cabeça/cabelo**; a autoria (mãos do POV) segue [HIPÓTESE] — as duas mãos dela estão ocupadas com as peças | — |
| G7 | Autoria do contato traseiro em V1-R; função do pano branco de B; marca no abdômen de A (~93 s) | B não é visível nos quadros traseiros; resolução insuficiente | Decisão de produto (P-7); **resolvido quanto à marca abdominal (2026-12-05):** [FATO] a marca é um **anel oval estático** — contorno rosa-pálido (~53×47 px, centro ~(255,425) no quadro 546×720), presente e inalterado de ~95 s a ~107 s (até o fade para preto a 107,6 s): bbox do componente 51–55 × 52–54 px, área 1097–1211 px (±5%), centroide (253±3, 425±3) px, luminância média da ROI ~208–209, em 95/96/100/102/104/106 s; não se move, não cresce, não escorre, não muda de forma — **desenho deliberado, não fluido**. Ausente a 90 s; visível a partir de ~93 s (parcial, com o abraço ainda se assentando) e estável a partir de ~95 s. **Espiral vs. anel simples: [NÃO OBSERVÁVEL]** — o contorno é um oval fechado; um pequeno segmento mais escuro na borda inferior-direita é compatível com a extremidade interna de uma espiral, mas a resolução pixel-art não resolve a estrutura interna. [HIPÓTESE] o anel é o umbigo estilizado (nenhum outro umbigo visível no abdômen em 90–107 s). Autoria do contato traseiro em V1-R e função do pano branco seguem em aberto (decisão de produto). Detalhes em sweep-2026-12-05/g23g7.md |
| G8 | Duração/número de pulsos dos jatos (V3 75–79 s; V6-A/C/D) | **Resolvido para V3 (2026-12-04): 4 pulsos** (74,80–75,75; 76,67–77,08; 79,03–79,97; 80,80–81,30 s; ~2,8 s de jato em 6,5 s). V6-A/C/D: nenhum jato em voo capturado nas janelas medidas — eventos são resíduo/escorrimento; onsets em A5/E2 seguem abertos (G18) | V6: amostragem densa em torno de ~149 s e ~443 s (ver G18) |
| G9 | Pós-clímax | Nenhum vídeo mostra recuperação | Decisão de produto registrada (P-1), não medição |
| G10 | Frequência do ciclo de deformação (V2) | **Resolvido (2026-12-04): ~1,0 Hz** (FFT 1,043 Hz, 0–28,8 s a 30 fps; quadril e pernas do parceiro no mesmo pico) | — |
| G11 | Picos de diferença entre quadros em V1 (40,6 s e 94,0 s) | Sem mudança de enquadramento visível na amostragem | Verificar faixa de 60 fps ao redor dos instantes (flash? micro-movimento?) |
| G12 | Velocidade das transições de expressão | **Resolvido (2026-12-05):** dois regimes medidos a fps cheio. **Snap de keyframe: 1–3 quadros (≤0,03–0,10 s)** para trocas de estado com a cabeça parada — V3 O3 (1 q), V3 P1/P3 (2–7 q), V7 (c)→(a) e (d)→(a) (1 q), V8 (b)→(c), (c)→(d), (e)→(g) (1 q a 24 fps). **Rampa contínua: 0,6–1,0 s** para a abertura dos olhos acoplada à profundidade da cabeça — V3 O3 fechar #1 (0,63 s), V7 (a)↔(b) (0,8–1,0 s). Aperto dos olhos no jato de V3: latência ~0,33 s após o início do jato (P1), duração 0,10–0,23 s. Transições escondidas (cabeça fora de quadro ou corte): V3 P1→O4 (≤0,8 s), V7 (b)→(c), V5 T1→T3 (≤0,8 s) — [NÃO OBSERVÁVEL] em detalhe. Em V5 a língua é contínua em T1, sem pulso a 1 Hz. Detalhes em sweep-2026-12-05/g12g15.md | — |
| G13 | Batida pré-clímax como estado próprio (hipótese §1.5) | **Resolvido quanto às durações (2026-12-04):** V7 ~1,8 s (53,2–55,0 s); V9 ~4 s (s 30–33); V8 ~5 s (36–41,7 s); fluido no quadro seguinte ao fim da pausa nos três; V1 é o contra-exemplo sem pausa. Resta a comparação sistemática com as separações normais do loop | Comparar a duração da pausa com as separações do loop quadro a quadro (V7/V9/V8) |
| G14 | Mecanismo da alternância peça visível/oculta (V8) | **Parcialmente resolvido (2026-12-04):** a peça **nunca é visível em nenhum quadro de 36–52 s**; a forma rosada em 42,75–42,96 s é tecido da fenda, não a peça; a pausa tem oscilação lenta residual do quadril. O mecanismo fora da janela 36–52 s segue aberto | Classificar visibilidade da peça a 24 fps fora da janela 36–52 s |
| G15 | Fase exata entre expressão no espelho e posição do quadril (V8); fase entre expressão (a)/(b) e posição da cabeça (V7) | **Resolvido (2026-12-05). V8: sem travamento.** A boca segura cada estado por 4–15 s — (a) 7,2–14,96 s; (b) 15,08–18,96 s; (c) 19,00–33,96 s; (d) 34,00–~41,29 s; (e) 41,42–43,12 s; (g) 43,17–~51,2 s — enquanto o quadril oscila a ~1 Hz (excursões breves e irregulares, base 0,862–0,863, perto 0,88–0,95). As 5 transições caem em fases mistas do quadril (perto, longe, patamar-perto, longe): nenhuma fase preferencial. O estado (f) **não existe**: (e)→(g) direto entre os quadros 43,125 s (fechada) e 43,167 s (aberta); (g) inicia às **43,17 s**. Limite do material: V8 tem só 498/1080 quadros distintos (~11,2 desenhos/s). A pausa 36–41,7 s é patamar perto (36,92–38,79 s) + recuo para a base às 39,00 s, não oscilação de ~2 s. **V7: travamento em lag zero.** Linha dos olhos × abertura dos olhos r = −0,79 em lag 0,0 ± 0,2 s (n=330, 1–12 s): olhos abertos no topo da excursão da cabeça, semicerrados embaixo, fora de quadro na profundidade máxima — como função contínua (rampas de ~1 s), não como chaveamento numa fase fixa. O mesmo acoplamento vale em V3 (r = −0,58 a −0,61, lag 0±0,2 s). Detalhes em sweep-2026-12-05/g12g15.md | — |
| G16 | Período/amplitude da oscilação do quadril (V5 T1→T6; V8); velocidade de pico no blur de V8 (s 20) | **Resolvido para período/amplitude (2026-12-05, sweep G16):** V5 — T1 repetição ~1,03 s, impulsos ~0,60 s, amp. mediana 31 px (7,0% da altura); T2 quadril quase estático (±2 px, largo e close); T3 repetição ~1,37 s, impulsos ~0,63 s, amp. mediana 80 px (18,2%), holds em afastado até ~0,6 s; T4-close período 0,50 s, amp. mediana 47 px (10,7%); T5/T6 deriva lenta sem ciclo (excursão ~105 px em ~10 s); T6 85–100 s sem medição (dois push-ins parciais). V8 — loop inicial ciclo ~0,96 s, amp. mediana 187 px (26,0% da altura); loop tardio impulsos ~0,54 s, amp. mediana 151 px (21,0%); pausa sem oscilação periódica (uma excursão de ~27 px a ~37,1 s + deriva de ~14 px); pós-fluido estático (9 px). A velocidade de pico de V8 s 20 segue **[NÃO OBSERVÁVEL]** em px/s: blur confirmado 20,46–20,62 s (Laplaciano −19–24%, borrão de ~60–80 px na nádega direita), deslocamento do rastreador no evento −20 px (topo) / −31 px (centroide) em 0,12 s como limite inferior; estimativa via borrão ~1.400–1.900 px/s se o borrão for 1 quadro de movimento (hipótese não verificável). Detalhes em sweep-2026-12-05/g16.md | — |
| G17 | Legendas de V6-B (condução narrativa) | Só o início foi lido ("That thing might bring your grades up…") | Transcrever as legendas a 5–10 fps em ~158–230 s |
| G18 | Contato boca↔peça em V6-A: duração exata do jato em A5 | **Parcialmente resolvido (2026-12-04):** o evento de D foi corrigido — começa **~358,6 s** (não ~364 s), dura ~6,1 s, com retirada total da peça 360,8–364,0 s; C1 limpa em ~288–290 s. **Resolvido quanto ao onset de E2 (2026-12-05, 10 fps): ~440,2 s ±0,1 s**, filetes finos em voo (não jato espesso), depósito denso em ~441,0 s. **A5 segue [NÃO OBSERVÁVEL]:** nenhum depósito em 145,0–155,2 s a 10 fps (ver G22) | Amostragem densa (A: 145–150 s; E: 440–443 s, a 10 fps) |
| G19 | Se a mão de V8 (s 18) é dela (reflexo) ou de outra pessoa | O quadro não resolve; a posição favorece reflexo próprio, sem prova | Inspeção do quadro ampliado + quadros vizinhos a 24 fps (o gesto dura < 2 s) |
| G20 | Se o rubor é animado por intensidade ou é um estado fixo com variação de enquadramento (V7) | Não medido por cor | Medição de cor por região ao longo do tempo |
| G21 | Frequências exatas do vaivém rápido de V6-B/C/D | **Resolvido (2026-12-05):** tracking da ponta da peça a 50 fps nativos + FFT/contagem de picos — **B ~3,0 Hz, C ~1,6 Hz, D ~2,78 Hz** (não um único ~2 Hz). B e D estavam aliased a 5 fps (3,0 Hz → aparente 2,0 Hz; 2,78 Hz → aparente 2,22 Hz); C não estava aliased (1,6 Hz < Nyquist 2,5 Hz), só impreciso. Detalhes em sweep-2026-12-05/g21.md | — |
| G22 | Início do fluido em V5-T2 e em V6-A5/E2 (há jato?) | **Resolvido (2026-12-05, 10 fps): V5-T2 onset ~18,7 s ±0,1 s** (último quadro limpo 18,6 s; primeiro filete fino depositado na nádega esquerda em 18,7 s; sem jato em voo; espalha-se em filetes/gotas em 18,8–19,1 s) — corrige o intervalo (15–18 s] da leitura a 1 fps. **V6-E2 onset ~440,2 s ±0,1 s** (último quadro limpo 440,1 s; primeiro filete fino em arco no ar sobre o cabelo em 440,2 s; filetes finos em voo multiplicando-se quadro a quadro em 440,2–440,9 s; depósito denso estabelecido em ~441,0 s; persiste até ~447 s) — corrige o "~443–447 s". **V6-A5: [NÃO OBSERVÁVEL]** — nenhum depósito aparece em 145,0–155,2 s a 10 fps; as únicas marcas brancas (pontinhos no cabelo, brilho nos seios, highlight da peça) são elementos estáticos do desenho, presentes e inalterados desde ≤145,0 s; nenhum jato em voo; o evento, se existe, está abaixo do limiar de 360p. Detalhes em sweep-2026-12-05/g22.md | — |
| G23 | Reação da peça na ejaculação (pulsar/latejar/contrair) | **Resolvido para V3 (2026-12-05):** ponta medida em resolução original a 30 fps, 74–85 s (330 quadros): largura aparente (maior corrida rosa saturada, R−G>95, S>90, fecho 9×9) — pré-P1 (74,00–74,77 s) média 105,4 px (n=15, DP 3,4, mediana 106); I2 (77,08–79,03 s) média 93,0 px (n=44, DP 1,8, mediana 92); pós-P4 (81,30–84,00 s) média 93,4 px (n=36, mediana 92). Variação máxima entre janelas limpas: **−11,8% (105,4 → 93,0 px)**, acima da tolerância de 5% — mas é um **degrau único** através de P1 (o instante exato não é observável: ponta ocluída pelo jato em P1 e coberta de fluido em I1), **sem oscilação em fase com os jatos**: I2→pós-P4 +0,5%; o desenho da ponta é pixel-idêntico entre I2 e pós-P4 (diferença média 7,3 px na região da ponta, com P3/P4 entre elas) e estável dentro de I2 (DP 1,8 px). Durante os jatos P1–P4 a ponta é ocluída pelo jato branco — [NÃO OBSERVÁVEL]; em I1 (75,75–76,67 s) e I3 (79,97–80,80 s, boca na ponta) a largura precisa também não é mensurável — [NÃO OBSERVÁVEL]. Altura da ponta acompanha o degrau (~114–120 px pré-P1 → ~98–110 px I2). Escala de referência (distância inter-areolar) constante ~261 px (±1%) de I1 ao pós-clímax; escala da cabeça constante — o degrau não é zoom. **Não há pulsação, latejo ou contração rítmica.** V7 — nenhuma reação observável (glande/haste constantes em 7+ quadros); V8 — peça nunca visível 36–52 s; V9 — pixel-art impede resolver. Não afirmar pulsação; o que existe é o fluido e o movimento da mão (só V7). Detalhes em sweep-2026-12-05/g23g7.md | V3: resolvido (ver status). V9: sem método por vídeo (limite do estilo) |
| G24 | Deformação por pressão (nádegas V5/V6-C; ponto de contato V6-B; fenda V1-R1) | **Parcialmente resolvido (2026-12-05, sweep G24):** largura aparente varia ciclicamente ~11–13% da largura local (V5 35–45 s: 12,8% p5–p95 a ~0,8 Hz; V1-R1 10–20 s: 10,8% a 1,41 Hz); deformação local de silhueta no ponto de contato ≤ ~7% da largura local (V5, notch 0–7%, mediana ~5%); V6-C 14–15% mas acompanha deriva lenta de pose (~0,5 Hz), sem componente no ritmo de contato; V6-B [NÃO OBSERVÁVEL] (close extremo sem borda nem referência). A divisão entre escala (perspectiva) e espalhamento lateral segue [NÃO OBSERVÁVEL] numa única vista 2D. Sem escala em mm no vídeo. Cross-check do dent da R5 (cap 21 mm ≈ 19% da largura da nádega da BUBUROSTO, ~110 mm): compatível em ordem de grandeza com a variação cíclica total, mas sem confirmação de indentação localizada dessa profundidade — o dent segue como escolha de implementação, não valor medido. Detalhes em sweep-2026-12-05/g24.md | — |
| G25 | Saliva em V6-A/C/E; filetes no cabelo/face em V5 (55–64 s) — fluido ou suor/brilho? | Abaixo do limiar de 360p (V6) ou de traço semelhante (V5) | V6: zoom da boca a 50 fps (A 40–45 s, E 410–415 s); V5: quadro individual em resolução original ~57–58 s, comparar cor/traço com os filetes das nádegas |
| G26 | Origem do fluido de V6-D (dela vs. resíduo da peça); flash isolado em V6-D ~354,6 s; faixa escura na base da peça em V1-R1; mancha cinzenta transitória na nádega em V4 ~23,6–23,8 s | Nenhum quadro medido mostra a origem; eventos de 1 quadro | V6-D: 358–361 s a 50 fps (primeiro quadro do fluido) + série de luminância a 50 fps em 350–365 s; V1: quadro individual 12–14 s com zoom; V4: quadros a 20 fps em 23,2–24,0 s |

**Nota sobre G2/G12/G13/G15/G16:** estas lacunas não bloqueiam a especificação
— os critérios do §2 usam os valores estimados como alvos iniciais com
tolerância declarada, e a medição a fps cheio é trabalho de confirmação, não de
descoberta do comportamento.

---

## 7. Correções consolidadas às análises anteriores

### 7.1 Correções à `video-analysis.md` (consolidado das duas análises)

1. **V2, pose:** não "inclinada sobre o encosto, pernas estendidas para trás"
   — ajoelhada/sentada de frente para o encosto, joelhos bem flexionados
   sobre o assento, tronco debruçado, antebraços no topo do encosto; as
   "pernas estendidas" são as do parceiro em POV.
2. **V1, mãos de A:** entrelaçadas entre os joelhos, não uma em cada coxa.
3. **V1, clímax:** elidido — nenhum jato mostrado; o fluido já está no
   rosto/peito no primeiro quadro visível após o preto (108,7 s).
4. **V3, modos de contato:** dois modos que se alternam — oral e peça entre os
   seios com as mãos pressionando (18–20 s, ~33–36 s, 61–63 s) — não só oral;
   os closes do tronco são cortes duros (18,0 s e 61,1 s).
5. **V5, régua:** o insert ocorre três vezes (0–3, 29–31, 64–67 s), não uma só
   no meio; a primeira é no início do vídeo.
6. **V6, segmentação:** B reclassificado — não são planos traseiros do
   quadril; é a professora reclinada de pernas elevadas, vista
   frontal/lateral, com legendas em inglês, terminando em tela dividida
   (~224–231 s). Limites corrigidos: A ~0–155 s, B ~158–231 s, C ~232–336 s,
   D ~337–392 s, E ~396–447 s; intro narrativa de A ("After Class with Miss
   Bigbun", surpresa ~0–19 s) não registrada antes; cartela "the next day.."
   (~393–395 s), cartela Patreon (~448–455 s) e logotipo CapCut (~456–457 s).
7. **V7, cenário:** há cenário legível em s 0 — teclado e mouse sobre uma
   mesa; a cena se passa embaixo de uma mesa.
8. **V8, mão de s 18:** não toca o quadril — é uma mão levantada junto ao
   rosto só no espelho, por ~1 s; a atribuição (mão dela, em reflexo) segue
   como interpretação provável.
9. **V9, flash preto:** medido (~0,4 s totalmente preto, s 9,4–9,7, fades de
   ~0,1 s), associado à troca de estado do dedo levantado.
10. **V9, fim:** reinício do loop em s 49 (perfil igual à abertura), após fade
    em s 47–48.
11. **V5, fim:** termina em contato (close, peça engajada, fluido presente,
    ~100 s); não há retirada nem plano de recuperação.
12. **V6-E:** as duas mãos seguram peças (esquerda → peça clara, com
    solturas; direita → peça escura, contínua); possíveis mãos do POV na
    cabeça dela — **incerto** (resolução insuficiente).
13. **V4, apoio:** não "apoio distribuído com pernas estendidas" — os
    quadros revistos em 2026-12-04 (2 s, 10 s, 14 s, 22 s) mostram os
    joelhos na cama sustentando o quadril elevado, com as coxas em ângulo
    acentuado e as canelas estendidas para trás a partir dos joelhos. V4
    **confirma** D1 (joelhos); a "divergência V4 vs. D1" da primeira versão
    desta especificação estava errada e foi removida.
14. **V3, clímax (2026-12-04, 30 fps):** não "vários filetes de 75 a ~78 s",
    "início entre 74,5 e 75,5 s" nem "duração ~3–4 s" — são **4 pulsos**
    (74,80–75,75; 76,67–77,08; 79,03–79,97; 80,80–81,30 s), ~2,8 s de jato
    em 6,5 s de evento; a oral é retomada **entre** os pulsos 3 e 4
    (80,0–80,8 s), não só depois dos jatos; o acúmulo não escorre nem
    desvanece entre 79 e 85,4 s.
15. **V3, mãos (2026-12-04):** as pontas dos dedos pressionando os seios
    estão visíveis também durante a oral O3 (43,8 s) e o clímax K (74,8 s),
    não só no modo B; a compressão dos seios é contínua, não pulsada.
16. **V1, R1 ≠ R2 (2026-12-04, 60 fps):** R2 não é o mesmo loop de R1 — é
    inserção profunda mantida, quase estática (energia de movimento ~5×
    menor), sem ciclo mensurável; a frequência de R1 é **~1,3 Hz** (FFT),
    não ~1,5 Hz. **Não há pausa pré-clímax em V1** (E1 estacionário até o
    fade). C1: peça **pixelizada** sobre o rosto; olho visível
    **semicerrado** (não fechado); filete do queixo **cresce** durante C1;
    C1 termina em **125,4 s**.
17. **V2, frequência (2026-12-04, 30 fps): ~1,0 Hz** (FFT 1,043 Hz) —
    resolve a questão aberta nº 7; o quadril é movido pelo impulso do
    parceiro (deformação por pressão), não por extensão ativa.
18. **V4, tempos e retirada (2026-12-04, 20 fps):** fluido já presente a
    20,50 s (início anterior, não medido); **flash branco ~20,0–20,4 s**
    (+17% de luminância); retirada entre **22,95 e 23,00 s** (≤0,05 s);
    mãos saem **junto com a peça** (~23,4–23,8 s), não em E3; filete toca o
    lençol entre 23,75 e 24,00 s; poça estabiliza ~24,5 s; fade ~27,2 s.
    **"Fluido branco na ponta" da peça retirada não é confirmável**
    (pixelização) — o fluido visível está no sulco dela. Frequência
    **~1,5 Hz**; quadril quase estático verticalmente (o ciclo é da peça).
19. **V5, fluido (2026-12-04, 30 fps):** a fase limpa dura **~68–87,6 s** e
    o retorno é **abrupto em ~87,6 s, começando pela peça** — não "volta
    ~84 s". **Nunca há jato em V5.** Ritmo ~1,0 Hz constante; a progressão
    é de duty cycle facial (língua ~20% → ~60% → ~90%) e marcadores; a
    **língua pulsa a ~1,0 Hz em fase com o ciclo**.
20. **V6-D (2026-12-04, 50 fps):** o evento de fluido começa em **~358,6 s,
    não ~364 s**, dura ~6,1 s, com a peça **fora de quadro de 360,8 a
    364,0 s** durante o escorrimento e flashes em ~357,6 s e ~364,4 s.
    C1 limpa em **~288–290 s** (não ~291 s). **V6-A:** contato oral **raso
    (ponta nos lábios)** — resolve o [NÃO OBSERVÁVEL]. **V6-C:** o "aceno"
    é uma **mão levantada sustentada**, não movimento repetido. **V6-E:**
    as "formas rosadas" são **dedos com unhas vermelhas segurando a
    cabeça/cabelo** (autoria POV segue hipótese). Fades: A ~154,8 s; B
    ~229,8 s.
21. **V7, batida e fluido (2026-12-04, 30 fps):** batida de **~1,8 s
    (53,2–55,0 s)**, não ~1 s; **um olho aberto de lado + outro fechado**;
    mão **fora de quadro durante a batida** (continuidade da pegada não
    observável); primeiro quadro com fluido **55,07 s**; fios aéreos finos
    persistentes, **pulsos discretos não contáveis**; **nenhuma reação da
    peça** (glande/haste constantes); mão em deslizamento lento **~1,8 s**;
    gapes de boca escancarada em ~56,3 s e ~60,9–61,2 s sem jato novo;
    último quadro com a boca em "o" **fora** da ponta.
22. **V8, fluido e estados (2026-12-04, 24 fps):** primeira gota
    **41,7–41,8 s**; filete único contínuo por gravidade **~1,3 s**
    (41,75–43,08 s), sem pulsos; **peça nunca visível em 36–52 s**; estado
    **(f) não confirmado** como estado sustentado (transição direta
    (e)→(g) em 43,00–43,13 s); (g) inicia **~43,1 s**; oscilação lenta
    residual do quadril continua durante a pausa.
23. **V9, saliva e fluido (2026-12-04, 25 fps):** a saliva **não** forma fio
    contínuo boca↔peça — fio **pendendo do queixo, terminando no ar**,
    presente durante toda a batida sem se romper; primeiro quadro com fluido
    **34,08 s**; massa branca estática única, sem jato aéreo; gotejamento
    alonga-se por gravidade (40 px a 34,96 s → 90 px a 35,96 s); **nenhuma
    mudança de expressão no início do fluido**; reação da peça
    **[NÃO OBSERVÁVEL]** (pixel-art).
24. **Reação da peça na ejaculação (2026-12-04):** em nenhum dos 9 vídeos a
    peça pulsa, lateja, contrai ou muda de tamanho/posição durante a
    ejaculação de forma observável — V3/V7 permitem observar diretamente e
    não há mudança; V8 a peça nunca é visível; V9 a renderização impede
    resolver. A "reação da peça" como comportamento observável **não
    existe nestas referências**; o que existe é o fluido (jatos/filete/
    massa) e o movimento da mão (só V7). Não afirmar pulsação da peça.
25. **V6-B/C/D, frequências (2026-12-05, 50 fps, G21):** B **~3,0 Hz**
    (picos a cada ~0,33 s), C **~1,6 Hz** (picos a cada ~0,6 s), D
    **~2,78 Hz** (período 0,36 s) — não há um único "~2 Hz": B e D estavam
    aliased a 5 fps (3,0 Hz → aparente 2,0 Hz; 2,78 Hz → aparente 2,22 Hz).
    R4-S9 atualizado: regimes de vaivém rápido são B ~3,0 / C ~1,6 /
    D ~2,78 Hz.
26. **V5, ritmo do quadril (2026-12-05, 30 fps, G16):** não há "~1,0 Hz
    constante" do quadril — T1 repetição ~1,03 s (impulsos ~0,60 s), T2
    quadril parado, T3 repetição ~1,37 s (impulsos ~0,63 s), T4-close período
    0,50 s, T5/T6 deriva lenta sem ciclo. O ~1,0 Hz é da língua/ponta da
    peça, não do quadril. **A língua NÃO pulsa a ~1,0 Hz em T1** — está
    continuamente para fora (fração rosa mediana 0,047, 3–18 s; sem pico de
    FFT a 1,05 Hz); o "duty cycle facial ~20% → ~60% → ~90%" não se confirma
    para a língua em T1 (~100% dos quadros amostrados com a língua visível)
    — re-medir o duty por trecho com o critério "língua estendida além dos
    lábios".
27. **V8, pausa (2026-12-05, 24 fps, G16):** não há oscilação periódica na
    pausa 36–41,7 s — patamar perto (36,92–38,79 s) + recuo para a base às
    39,00 s, excursões breves de 0,08–0,33 s, FFT sem pico. A estimativa de
    "período ~2 s" era amostragem esparsa. Não há ciclo lento na pausa.
28. **V5-T2 / V6-A5 / V6-E2, inícios de fluido (2026-12-05, 10 fps,
    G22/G18):** V5-T2 onset **~18,7 s** (último quadro limpo 18,6 s, primeiro
    filete 18,7 s) — corrige o (15–18 s] da leitura a 1 fps. V6-E2 onset
    **~440,2 s ±0,1 s**, filetes finos em voo (arcos no ar) — a única
    gramática aérea de V6; depósito denso em ~441,0 s. V6-A5: **nenhum
    depósito em 145,0–155,2 s** — as marcas brancas são sparkles estáticos;
    [NÃO OBSERVÁVEL] a 360p.
29. **Expressão, dois regimes (2026-12-05, G12):** snap de keyframe de 1–3
    quadros (≤0,03–0,10 s) com a cabeça parada; rampa contínua de 0,6–1,0 s
    para a abertura dos olhos acoplada à profundidade da cabeça; latência do
    aperto dos olhos no jato de V3 ~0,33 s após o início do jato (P1),
    duração 0,10–0,23 s. R4-S3 atualizado com os números medidos.
30. **Fase expressão↔quadril (2026-12-05, G15):** V8 — **sem travamento**
    (a boca segura cada estado 4–15 s enquanto o quadril oscila a ~1 Hz;
    5 transições em fases mistas); estado (f) **não existe** — (e)→(g)
    direto entre os quadros 43,125 s e 43,167 s; (g) inicia **43,17 s**.
    V7 — **travamento em lag zero** (r = −0,79, lag 0,0 ± 0,2 s): olhos
    abertos no topo da excursão da cabeça, semicerrados embaixo. V3 O3:
    fechamento **cíclico** com o vaivém (~2 s), não progressivo monotônico —
    "quase sempre fechados a 48–60 s" não se confirma (48–50 s semicerrados).
31. **Deformação por pressão (2026-12-05, G24):** largura aparente varia
    ~12,8% (V5, 35–45 s), ~11,5% (V6-C), ~11,1% (V6-B), ~12,9% (V1-R1);
    indentação local ≤ ~7% da largura local. Divisão entre perspectiva e
    espalhamento lateral [NÃO OBSERVÁVEL] numa única vista 2D. Ordem de
    grandeza compatível com o dent da R5 (cap 21 mm na BUBUROSTO) — sem
    conversão para mm no vídeo.
32. **V3, ponta da peça no clímax (2026-12-05, 30 fps, G23):** largura
    aparente da ponta (maior corrida rosa saturada) — pré-P1 média 105,4 px
    (n=15, DP 3,4); I2 média 93,0 px (n=44, DP 1,8); pós-P4 média 93,4 px
    (n=36). **Degrau único de −11,8% (105,4 → 93,0 px) através de P1** —
    instante exato não observável (ponta ocluída pelo jato em P1, coberta de
    fluido em I1); **sem oscilação em fase com os jatos** (I2→pós-P4 +0,5%;
    desenho held, diferença 7,3 px, com P3/P4 entre elas). Altura acompanha
    o degrau (~114–120 → ~98–110 px); escala inter-areolar constante ~261 px
    (±1%) — não é zoom. [HIPÓTESE] redesenho em ~0,89× com o recuo da cabeça
    e o reenquadramento em P1. **Não há pulsação rítmica.** G23 fecha como
    [NÃO OBSERVÁVEL] definitivo quanto a reação da peça.
33. **V1, marca abdominal (2026-12-05, G7):** **anel oval estático** —
    contorno rosa-pálido (~53×47 px, centro ~(255,425)), bbox 51–55 × 52–54
    px, área 1097–1211 px (±5%), centroide (253±3, 425±3) px, em
    95/96/100/102/104/106 s; não se move, não cresce, não escorre, não muda
    de forma até o fade a 107,6 s — **desenho deliberado, não fluido**.
    [NÃO OBSERVÁVEL] espiral vs. anel simples (pixel-art não resolve a
    estrutura interna); [HIPÓTESE] umbigo estilizado em anel. Para a ROSE,
    decalque estático em forma de anel, não estado do fluido.

### 7.2 O que este documento acrescenta face às duas análises

1. **Linhas do tempo de estados com durações e gatilhos por cena** — as
   análises anteriores listavam estados; esta especificação diz quando cada
   um começa, quanto dura e o que o dispara.
2. **Máquinas de estado transversais (§3)** em forma implementável
   (expressão, fluido, clímax, contato, retirada, condução, mão livre,
   câmera) — as análises anteriores as descreviam; aqui elas têm estados,
   transições e critérios.
3. **Critérios verificáveis por cena (§2, tabelas C)** com tolerâncias quando
   mensuráveis — as análises propunham critérios por vídeo; aqui cada
   comportamento tem critério próprio.
4. **Índice cena → fase (§4)** — ligação direta entre cada cena e R2–R6.
5. **Decisões de produto pendentes (§5)** — incluindo P-1 (pós-clímax), P-2
   (respiração), P-3 (clímax feminino), P-4 (jato vs. elidido), P-5
   (marcadores gráficos), que não estavam
   registradas como decisões. P-6 (apoio de prone) foi resolvida: V4 confirma
   D1 (joelhos).
6. **Lacunas explícitas com método (§6, G1–G26)** — consolidado das lacunas
   das duas análises, com o método de resolução de cada uma; G5, G6, G8
   (V3), G10 e G13 resolvidos pela medição em fps nativo de 2026-12-04;
   G3, G7, G14, G15 e G18 parcialmente resolvidos; G21–G26 novas.

---

## Apêndice — fontes e arquivos

- **Vídeos originais:** `~/workspace/user/media_library/video/` — V1 `49/…mp4`
  (136,9 s, 546×720@60); V2 `77/…mp4` (28,8 s, 868×720@30); V3 `c0/…mp4`
  (93,6 s, 720×720@30); V4 `9d/…mp4` (27,4 s, 800×590@20, sem áudio); V5
  `e6/…mp4` (100,3 s, 2200×2200@30); V6 `69/…mp4` (457,5 s, 360×360@50); V7
  `23/…mp4` (66,9 s, 720×720@30); V8 `25/…mp4` (52,5 s, 732×720@24); V9
  `c8/…mp4` (49,7 s, 720×720@25). Áudio AAC estéreo em 8 dos 9 vídeos
  (exceto V4); **conteúdo de áudio não ouvido, não avaliado** (lacuna G1).
- **Pranchas de 12 quadros:** `phase-2-2/video-refs/v1-sheet.jpg …
  v9-sheet.jpg`.
- **Quadros de trabalho (descartáveis, fora do workspace):** `/tmp/vrefs/`
  (V1/V6/V4, análise existente); `/tmp/vstate/` (V1–V6, análise de estados);
  `/tmp/v789/` (V7–V9, análise de estados, incluindo 10 fps de V9 s 8–11).
  Varredura em fps nativo (2026-12-04): `/tmp/v3climax/` (V3 74–79 s a
  30 fps), `/tmp/v3p30/` (79–82 s), `/tmp/v3post/` (79–85,5 s a 10 fps),
  `/tmp/v1post/` (V1 109–137 s a 5 fps), `/tmp/v4out/` (V4 20,5–27,4 s a
  20 fps), `/tmp/v7climax/` (V7 50–66,83 s a 30 fps), `/tmp/v8climax/` (V8
  36–52,46 s a 24 fps), `/tmp/v9climax/` (V9 28–39,96 s a 25 fps),
  `/tmp/p2v1/`–`/tmp/p2v4/` (varredura P2 a 5 fps + FFT), `/tmp/sheets/`
  (pranchas de leitura V7–V9).
- **Documentos que esta especificação consolida:** `phase-2-2/video-analysis.md`
  (943 linhas), `phase-2-2/video-state-analysis.md` (2.240 linhas),
  `docs/roadmap/ROSE_1_4_10_VIDEO_REFERENCE_ROADMAP.md`,
  `phase-2-2/DIAGNOSIS_2_2.md`, `phase-2-2/DECISIONS_D1_D5.md`,
  `phase-2-2/R0_INSTRUMENTATION.md` (yaw cervical, ganho do arrasto),
  `phase-2-2/PRONE_REFERENCE.md` + `prone-reference.jpg` (V4 é a mesma cena
  em movimento).
- **Estado do trabalho em 2026-12-04:** R0 e R1 concluídas; R2 em andamento
  (prone com apoio nos joelhos + suíte postural da BUBUROSTO); R3–R5
  aguardam R2; nenhum ZIP gerado; nada validado no Galaxy S25.
