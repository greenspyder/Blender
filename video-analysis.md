# Análise de vídeos de referência — ROSE 1.4.10, Fase 2.2

**Data:** 2026-12-04 · **Baseline:** `5802b16a` · **Personagem prioritária:** BUBUROSTO
**Natureza:** análise APENAS. Nada foi implementado, nenhuma branch criada, nenhum
commit feito, nenhum arquivo do repositório tocado.

## Método e limites (ler antes de usar os números)

- **Fonte primária:** contact sheets de 12 quadros em
  `phase-2-2/video-refs/v1-sheet.jpg … v9-sheet.jpg` (todas lidas).
- **Confirmação de mapeamento:** `ffprobe` em cada `.mp4` original em
  `~/workspace/user/media_library/video/`. Durações medidas: V1 136,9 s; V2 28,8 s;
  V3 93,6 s; V4 27,4 s; V5 100,3 s; V6 457,5 s; V7 66,9 s; V8 52,5 s; V9 49,7 s —
  todas compatíveis com as esperadas (137/29/94/27/100/458/67/53/50 s).
  Resoluções: V1 546×720@60 fps; V2 868×720@30; V3 720×720@30; V4 800×590@20
  (sem trilha de áudio); V5 2200×2200@30; V6 360×360@50; V7 720×720@30;
  V8 732×720@24; V9 720×720@25.
- **Quadros extras:** para V1 (1 quadro/15 s, 9 quadros) e V6 (1 quadro/30 s,
  15 quadros) extraí grades adicionais em `/tmp/vrefs/` (descartáveis, fora do
  workspace) porque a sheet de 12 quadros era esparsa demais para segmentar
  V6 e para ver as trocas de ângulo de V1. V4 também teve quadros extras
  extraídos, mas a sheet já era conclusiva e eles não acrescentaram informação.
- **O que NÃO foi medido:** nenhum ângulo, altura ou distância abaixo foi medido
  por fotogrametria. Os valores qualitativos ("tronco próximo da horizontal",
  "quadril como ponto mais alto") são estimativas visuais a partir de quadros
  2D, sem calibração de escala. Onde um critério verificável é proposto, ele vem
  com a incerteza e o método de medição no projeto (sonda headless, captura no
  S25, comparação quadro a quadro). **Não tratar nenhuma estimativa desta
  análise como especificação fechada.**
- **Convenção de linguagem:** (a) **fatos observáveis** = o que os quadros
  mostram; (b) **interpretações prováveis** = leitura plausível do que os
  quadros sugerem; (c) **hipóteses técnicas** = propostas de implementação a
  validar; (d) **confirmações necessárias** = o que falta decidir ou medir.
- **Poses ROSE citadas:** `chair`, `surface`, `prone`, `chest_close`,
  `low_front`, `stand_lean`, `rear` — conforme o diagnóstico da Fase 2.2
  (`DIAGNOSIS_2_2.md`). "Oral" é tratado aqui como **zona de interação**,
  não como pose: ela ocorre sobre `low_front` (frontal) ou sobre `rear`/
  `prone` conforme o enquadramento.
- **Tom:** descrição técnica e mecânica (postura, movimento, suporte, contato).
  Sem detalhamento erótico além do necessário para especificar pose e contato.

---

## V1 — Duas personagens, em pé curvada + interação frontal com o tronco

**Arquivo:** `49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4`
· **Duração:** 136,9 s · **Resolução:** 546×720 @ 60 fps · **Autoria visível:**
`@Hothot841` / シュナイダー (Fanbox/Pixiv/X no quadro final) · **Cenário:** beco
urbano noturno, caixas/ar-condicionado ao fundo.

### (a) Fatos observáveis

- Duas personagens em cena durante todo o vídeo. Personagem A (foco): cabelo
  longo castanho-avermelhado, capuz preto com orelhas de gato, meias longas
  listradas, faixa na coxa. Personagem B (menor, cabelo curto escuro): em pé
  atrás/ao lado de A.
- A permanece **em pé, curvada para a frente**, durante toda a duração. Tronco
  inclinado ~45–70° em relação à vertical (estimativa visual); joelhos
  levemente flexionados; **mãos apoiadas nas próprias coxas/joelhos**; pés
  plantados no chão, afastamento próximo à largura dos ombros.
- A câmera **alterna por corte** entre vista traseira (tronco curvado, quadril
  como ponto mais alto do corpo) e vista frontal de três-quartos (tronco
  exposto, rosto visível, olhos semicerrados, boca entreaberta). Não há
  travelling contínuo entre os ângulos: são cortes.
- Na segunda metade, B se posiciona **à frente de A**, com as mãos no quadril/
  abdômen de A e o rosto próximo ao tronco de A. A mantém a curvatura e as
  mãos nas coxas; não se endireita.
- Quadro final (~120 s): close do rosto de A, olhos fechados, mão em gesto
  próximo ao rosto; em seguida tela de créditos. Não há plano de recuperação
  (A não volta à postura ereta em cena).

### (b) Interpretações prováveis

- A curvatura é uma **pose mantida**, não um movimento: a oscilação visível é
  pequena e rítmica, centrada no quadril, com o tronco como massa que acompanha.
- O contato de B (mãos no quadril/abdômen, rosto no tronco) é o agente que
  produz as reações faciais de A; A não inicia contato com as mãos.
- A troca traseira↔frontal é **decisão de câmera**, não transição corporal:
  o corpo não muda de pose entre os cortes.

### (c) Hipóteses técnicas

- **Pose-base:** `stand_lean` (em pé curvada, mãos nas coxas) vista por trás +
  `chest_close` (tronco frontal próximo) como **dois enquadramentos da mesma
  pose**, não duas poses. Se a ROSE trocar de pose para trocar de câmera, o
  desenho está errado: o que muda é a câmera, o corpo fica.
- **Apoios:** pés no chão (único apoio de peso) + mãos nas próprias coxas
  (apoio secundário, descarrega parte do tronco). Joelho com flexão leve
  constante (~15–30° estimados) — o joelho não é o atuador do movimento.
- **Atuador do movimento:** quadril (flexão/extensão rítmica de pequena
  amplitude) + coluna torácica acompanhando. Ombros e cabeça quase fixos em
  relação ao tronco; a cabeça vira para a câmera nos planos frontais.
- **Segunda personagem:** fora do escopo de personagem única da ROSE. O
  equivalente jogável é a **peça interativa** ocupando o papel de B (contato
  no quadril/abdômen/tronco) — o que exige que a peça tenha um ponto de
  contato móvel que acompanhe a oscilação do quadril sem atravessar o corpo.
- **Reação facial:** olhos semicerrados, boca entreaberta, rubor — camada de
  expressão acoplada à intensidade do contato, não à pose. Exige canal
  expressão↔intensidade separado do rig corporal.

### (d) Informações que precisam de confirmação

- O ângulo exato tronco/quadril de `stand_lean` na ROSE hoje vs. o do vídeo
  (medir na sonda: pitch do tronco da referência vs. físico).
- Se as mãos nas coxas são apoio com transferência de peso ou apenas repouso
  visual (decide se o IK das mãos precisa de alvo com força ou só de pose).
- Como a peça deve se comportar quando o "parceiro" é a câmera frontal
  (`chest_close`): a peça continua ativa por trás enquanto a câmera mostra a
  frente? Decisão de produto (D2 — contato age na peça, no corpo ou em ambos).

### Critérios verificáveis (propostos)

| Critério | Alvo proposto | Como medir |
|---|---|---|
| Tronco em `stand_lean` | pitch ~45–70° da vertical, estável ±5° durante a oscilação | sonda headless: pitch tronco referência vs. físico |
| Quadril | ponto mais alto do corpo; altura da pelve estável ±3 cm durante o loop | série por quadro da pelve y |
| Mãos | contato contínuo com as coxas, sem deslizamento visível nem flutuação | captura S25 + inspeção quadro a quadro |
| Oscilação | movimento periódico centrado no quadril; tronco e cabeça acompanham sem atraso visível | amplitude/frequência da pelve e do tronco na série |
| Corte de câmera | trocar traseira↔frontal não altera pose, apoios nem fase da oscilação | teste: trocar câmera no meio do loop, pose idêntica |

### Mapeamento ROSE

- **Existe:** `stand_lean` (pose-base) + `chest_close` (enquadramento frontal).
- **Não existe:** segunda personagem interativa; gesto de mão no rosto no
  quadro final (detalhe de expressão, não pose).
- **Exige do contato:** peça com ponto de contato móvel no quadril/abdômen que
  acompanhe a oscilação; contato tronco–rosto (B) sem análogo direto na peça.
- **Exige de transição:** nenhuma transição corporal — apenas corte de câmera.

---

## V2 — Inclinada sobre cadeira, vista traseira, loop curto

**Arquivo:** `77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4`
· **Duração:** 28,8 s · **Resolução:** 868×720 @ 30 fps · **Cenário:** interior
escuro, pouco legível; cadeira de encosto alto em primeiro plano.

### (a) Fatos observáveis

- Uma personagem, cabelo preto preso com laço rosa, camisa clara, meias
  longas pretas. **Uma única tomada, câmera fixa**, vista traseira de
  três-quartos, durante os 28,8 s inteiros — os 12 quadros da sheet são
  praticamente idênticos.
- Postura: tronco inclinado para a frente, **mãos segurando o topo do encosto
  da cadeira** (dedos visíveis sobre o encosto), tronco próximo da horizontal,
  quadril elevado, pernas estendidas para trás com joelhos levemente
  flexionados; pés fora do enquadramento (não se vê se tocam o chão).
- Movimento: oscilação rítmica de pequena amplitude centrada no quadril; o
  tronco acompanha; as mãos **não soltam o encosto**; a cabeça permanece
  virada de lado, rosto parcialmente visível, expressão estável.
- Não há entrada na pose, saída dela, troca de câmera ou segundo personagem
  visível no enquadramento (o parceiro/peça aparece apenas como massa clara
  na borda esquerda do quadro, sem forma legível).

### (b) Interpretações prováveis

- É um **loop de pose mantida**, não uma cena com arco: 29 s de um único ciclo
  repetido. O valor de referência é a estabilidade da pose, não a narrativa.
- O encosto da cadeira é o **apoio principal do tronco** (braços estendidos,
  mãos agarradas), não um assento: o peso está distribuído entre mãos/encosto
  e pernas — as pernas parecem descarregadas (joelhos flexionados, pés fora de
  quadro sugerem pouco peso nelas).

### (c) Hipóteses técnicas

- **Pose-base:** variante de `chair` que **não existe** na ROSE: `chair` hoje é
  sentada (assento sob pelve/coxas, cf. diagnóstico: "palmas+coxas: assento").
  Aqui a cadeira é usada como **apoio frontal para o tronco inclinado**
  (mãos no encosto, tronco horizontal, pelve sem assento). É uma pose nova ou
  uma variante de apoio de `chair`/`stand_lean` — decidir na especificação.
- **Apoios:** mãos no encosto (apoio de peso, com pegada — dedos fechados sobre
  o topo) + pernas em extensão parcial atrás. O encosto precisa ser um corpo
  estático com altura e posição conhecidas para o IK das mãos ter alvo.
- **Atuador:** quadril, oscilação de pequena amplitude; braços em extensão
  quase isométrica (seguram, não empurram ritmicamente); coluna lombar com
  leve flexão/extensão acompanhando o quadril.
- **Contato:** a peça entra por trás; o quadril oscila em torno do ponto de
  contato. Exige que o ponto de contato da peça **acompanhe a pelve** (não
  fique fixo no mundo) e que a pelve não derive — o diagnóstico já registra
  deriva de `rear` (5,0 cm em x e 5,1 cm em z em 600 quadros); este vídeo é o
  caso de teste mais simples para travar essa deriva, porque a câmera é fixa
  e a pose é única.

### (d) Informações que precisam de confirmação

- Os pés tocam o chão ou estão suspensos? Não visível em nenhum quadro —
  decide se as pernas são apoio ou massa pendurada (muda o rig: pernas com
  ou sem alvo de chão).
- Altura do encosto em relação à pelve e distância horizontal tronco–encosto
  (não extraível da imagem 2D sem referência de escala).
- Se a variante "inclinada sobre encosto" entra como pose nova ou como
  variante de `chair` (decisão de produto; afeta menu e transições).

### Critérios verificáveis (propostos)

| Critério | Alvo proposto | Como medir |
|---|---|---|
| Tronco | próximo da horizontal (±10°), estável durante o loop | pitch do tronco na sonda |
| Mãos | pegada contínua no topo do encosto, sem deslizamento | captura S25 quadro a quadro |
| Quadril | oscilação periódica de pequena amplitude, sem deriva líquida em 30 s | pelve x/z: amplitude e posição média inicial vs. final |
| Pernas | joelhos com flexão leve constante; pés — a confirmar | inspeção visual + decisão registrada |

### Mapeamento ROSE

- **Existe (parcial):** `chair` — mas só como sentada; a variante de apoio
  frontal **não existe**.
- **Não existe:** pose "inclinada sobre encosto com tronco horizontal".
- **Exige do contato:** ponto de contato da peça acompanhando a pelve em
  oscilação; trava de deriva da pelve (caso de teste mínimo).
- **Exige de transição:** nenhuma visível (o vídeo começa e termina na pose).

---

## V3 — Ruiva, POV frontal, oral + apresentação do tronco

**Arquivo:** `c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4`
· **Duração:** 93,6 s · **Resolução:** 720×720 @ 30 fps · **Autoria visível:**
PeachyPop34 (Patreon) · **Cenário:** quarto rosa, porta ao fundo.

### (a) Fatos observáveis

- Uma personagem, ruiva, laço azul grande, sardas, olhos azuis. **POV em
  primeira pessoa, câmera fixa frontal**, do início ao fim.
- Quadro 1: apenas a peça em POV contra o quarto vazio — a personagem ainda
  não entrou em quadro. A partir do quadro 2 ela está presente, **de frente
  para a câmera, tronco ereto ou levemente inclinado para a frente**, com o
  tronco apresentado em direção à câmera (próximo à lente nos quadros 3–4).
- A cabeça se aproxima e se afasta da câmera em movimento rítmico; as mãos
  aparecem junto à peça em alguns quadros (quadro 2). Os olhos olham para a
  câmera na maior parte do tempo; boca entreaberta; expressões variam
  (olhos abertos → semicerrados → fechados).
- O enquadramento corta o corpo na altura do tronco/quadril: **nada abaixo do
  tronco é visível** em nenhum quadro. Pernas, joelhos, apoios e chão não
  aparecem.
- Quadros finais: close do rosto, olhos fechados; último quadro é tela de
  Patreon. Não há plano da personagem se afastando ou se levantando.

### (b) Interpretações prováveis

- A personagem está ajoelhada ou sentada de frente para o POV, mas a postura
  inferior é **inferência, não fato** — o vídeo não a mostra.
- A apresentação do tronco em direção à câmera é um gesto ativo (ela empurra
  o tronco para a lente), não apenas proximidade de câmera: o tronco muda de
  tamanho relativo ao quadro entre os planos.
- A variação de expressão (olhos, boca) está sincronizada com a intensidade do
  contato, funcionando como o principal indicador de estado da cena.

### (c) Hipóteses técnicas

- **Pose-base:** `low_front` frontal (ajoelhada de frente para o POV) com
  **zona oral ativa**. O tronco apresentado é `chest_close` como gesto
  sobreposto (inclinação do tronco para a câmera), não uma troca de pose.
- **Apoios:** desconhecidos (fora de quadro). Hipótese de trabalho: joelhos no
  chão + tronco ereto; mas sem evidência visual, a especificação não pode
  fixar os apoios — registrar como parâmetro livre.
- **Contato:** peça em POV com eixo aproximadamente horizontal em direção ao
  rosto; a cabeça se move ao longo do eixo da peça (aproximação/afastamento),
  não a peça em direção à cabeça. Exige: (i) alinhamento contínuo
  boca↔eixo da peça; (ii) limite de profundidade de aproximação (a cabeça não
  atravessa a peça nem a engole além do visível); (iii) mãos da personagem
  como contato secundário na peça (quadro 2), com pegada que acompanha o
  movimento da cabeça.
- **Câmera:** POV fixo a altura do rosto ajoelhado. A altura da câmera define
  a altura da cabeça — na ROSE, isso é a altura do alvo da cabeça em
  `low_front`, que precisa ser um parâmetro, não um acidente de enquadramento.

### (d) Informações que precisam de confirmação

- Postura inferior (ajoelhada? sentada? em pé curvada?) — **não observável**;
  decidir por convenção de produto, não por este vídeo.
- Profundidade e velocidade da aproximação da cabeça — estimar por análise
  quadro a quadro do tamanho relativo da cabeça (não feito; registrar como
  medição pendente).
- Se a apresentação do tronco é gesto do jogador (controle) ou autônoma
  (reação à intensidade) — decisão de produto.

### Critérios verificáveis (propostos)

| Critério | Alvo proposto | Como medir |
|---|---|---|
| Alinhamento | eixo boca–peça mantido durante a aproximação; desvio lateral < tolerância a definir | série do alvo da cabeça vs. eixo da peça |
| Profundidade | aproximação máxima sem interpenetração visível cabeça–peça | inspeção S25 quadro a quadro |
| Tronco | gesto de apresentação = inclinação para a frente a partir do ereto, reversível | pitch do tronco: ereto → inclinado → ereto |
| Expressão | olhos/boca variam com a intensidade do contato | canal expressão↔intensidade (especificação separada) |

### Mapeamento ROSE

- **Existe:** `low_front` (frontal) + zona oral; `chest_close` como gesto
  sobreposto.
- **Não existe:** nada de pose — mas os **apoios inferiores não são
  especificáveis** por este vídeo.
- **Exige do contato:** alinhamento boca–eixo da peça; limite de profundidade;
  mão secundária na peça.
- **Exige de transição:** entrada da personagem em quadro (ela surge entre o
  quadro 1 e o 2 — corte, não transição corporal visível).

---

## V4 — Prone na cama (ALVO de prone), entrada traseira

**Arquivo:** `9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4`
· **Duração:** 27,4 s · **Resolução:** 800×590 @ 20 fps · **Sem áudio** ·
**Cenário:** cama branca, lençol; gorro de Papai Noel ao lado da cabeça.
**É a mesma cena da `prone-reference.jpg`** (confirmado visualmente: mesma
personagem, mesma cama, mesmo gorro, mesma composição).

### (a) Fatos observáveis

- Uma personagem, cabelo castanho curto, **deitada de bruços sobre a cama**,
  em todos os 12 quadros. Corpo **horizontal e estendido**: rosto virado de
  lado (olhando para a câmera/esquerda), **braços estendidos para a frente
  junto à cabeça**, mãos espalmadas no lençol; **coxas descendo em ângulo acentuado do quadril
  até os joelhos apoiados na cama, canelas estendidas para trás sobre a cama
  a partir dos joelhos**, pés fora do enquadramento ou na borda.
- **Quadril como ponto mais alto do corpo**; peito apoiado na cama; nádegas
  elevadas em relação ao peito. Não há enrolamento, dobra de quadril ou pernas
  recolhidas em nenhum quadro.
- A peça entra por trás, em eixo aproximadamente horizontal, alinhada ao
  quadril. Movimento rítmico de pequena amplitude: o quadril oscila
  verticalmente de forma sutil; o tronco permanece apoiado; a cabeça
  permanece virada de lado, com expressão variando (olhos abertos →
  semicerrados, boca entreaberta).
- A câmera é **fixa, lateral-traseira, levemente elevada**, sem corte e sem
  movimento durante os 27,4 s. Não há entrada na pose nem saída dela no vídeo.

### (b) Interpretações prováveis

- Este é o **alvo visual canônico de prone** para a Fase 2.2: confirma a
  `prone-reference.jpg` como quadro representativo (não um instante atípico),
  porque a pose se mantém por toda a duração.
- O apoio é **nos joelhos e no peito** (joelhos na cama sustentando o quadril,
  peito apoiado, mãos ancorando o lençol): as coxas descem em ângulo acentuado
  do quadril até os joelhos — é isso que mantém o quadril elevado com o tronco
  horizontal, sem que o corpo role ou dobre. Abdômen e coxas não estão planos
  na cama: se estivessem, o quadril estaria na altura do peito.
- A oscilação do quadril é **pequena e vertical**, não um vaivém horizontal
  grande: o movimento é absorvido pela flexão lombar e pela deformação do
  lençol, não por deslocamento do corpo inteiro.

### (c) Hipóteses técnicas

- **Pose-base:** `prone` — o alvo da D1. Contraste direto com o estado atual
  medido no diagnóstico: pelve 0,446–0,459 m nas transições
  (`chest_close→prone`, `low_front→prone`) com o corpo dobrado, vs. pelve
  0,177 m na prone direta (dentro da faixa do teste, mas sem demonstrar o
  elevado). O vídeo mostra **quadril elevado + tronco horizontal + corpo
  estendido** simultaneamente — os três juntos, não um de cada vez.
- **Apoios (o ponto central):** joelhos apoiados na superfície sustentando
  o quadril, peito apoiado; braços estendidos para a frente com as mãos no
  lençol (apoio secundário, estabiliza o ombro e impede rolamento lateral);
  canelas estendidas para trás a partir dos joelhos. Sem os joelhos como
  apoio, o alvo elevado é inalcançável só por referência (diagnóstico H-P0-2)
  — este vídeo é a evidência visual de que o apoio nos joelhos é parte da
  pose, não um detalhe.
- **Articulações ativas:** lombar (flexão/extensão sutil que produz a
  oscilação do quadril); quadril flexionado (coxas em ângulo acentuado em
  relação ao tronco, joelhos na cama sustentando a pelve); joelhos flexionados;
  ombros em flexão à frente (~180°, braços estendidos); cervical com rotação
  lateral mantida (rosto de lado).
- **Contato:** peça em eixo horizontal traseiro, alinhada ao quadril elevado;
  o ponto de contato acompanha a oscilação vertical do quadril. Regiões de
  colisão críticas: nádegas/quadril ↔ peça; joelhos ↔ cama; peito ↔ cama.
  Deformação: lençol sob o corpo (visual; na ROSE, o equivalente é não
  haver penetração visível corpo↔superfície).
- **Estabilidade:** o corpo não deriva lateralmente nem gira sobre o eixo
  longitudinal — a cabeça virada de lado e os braços estendidos funcionam
  como estabilizadores anti-rolamento.

### (d) Informações que precisam de confirmação

- **D1 restante:** o que sustenta fisicamente o quadril elevado (corpo de
  apoio novo, cunha, travesseiro) e os valores-alvo de altura da pelve e
  orientação do tronco. O vídeo mostra *que* o quadril está elevado, não
  *quanto* em metros nem *sobre o quê*.
- Altura do quadril em relação ao peito (diferença vertical peito↔quadril)
  — não extraível sem escala; medir no projeto com a BUBUROSTO como
  referência de proporção (usar `leg` como unidade, como o diagnóstico faz).
- Como a personagem **chega** a prone (não mostrado) e como **sai** (não
  mostrado): as transições `chest_close→prone` e `low_front→prone` continuam
  sendo o problema medido (pelve 0,446–0,459 m, corpo dobrado) e este vídeo
  não as cobre.

### Critérios verificáveis (propostos)

| Critério | Alvo proposto | Como medir |
|---|---|---|
| Tronco | horizontal (±10° do plano da cama) ao longo de toda a pose | pitch do tronco físico vs. referência |
| Quadril | ponto mais alto do corpo; pelve acima do peito (diferença a quantificar em `leg`) | pelve y − peito y na sonda |
| Extensão | pernas alinhadas ao tronco (joelho ~0–10° de flexão); sem enrolamento | ângulo do joelho + ângulo quadril–tronco |
| Braços | estendidos para a frente, mãos no lençol, sem flutuação | contato mãos↔superfície na captura S25 |
| Rolamento | sem rotação lateral do tronco durante a oscilação | roll do tronco na série por quadro |
| Contato peça | eixo horizontal traseiro; sem penetração visível peça↔quadril; sem teletransporte | inspeção S25 quadro a quadro |
| Deriva | sem deslocamento líquido do corpo em 27 s | posição média da pelve inicial vs. final |

### Mapeamento ROSE

- **Existe:** `prone` (posição) — mas o **alvo visual não é atingido** hoje
  (corpo dobrado/enrolado nas transições; prone direta "passa" no teste da
  Rosé sem ser prone — diagnóstico §1–2).
- **Não existe:** corpo de apoio sob peito/quadril; transição de entrada
  que preserve a extensão (P0 da Fase 2.2).
- **Exige do contato:** ponto de contato da peça acompanhando a oscilação
  vertical do quadril; colisão quadril↔peça sem penetração; apoio
  nos joelhos e no peito (joelhos↔cama, peito↔cama).
- **Exige de transição:** entrada em prone (não coberta pelo vídeo) e saída
  (`prone→stand_lean`, que hoje se recupera após assentar).

---

## V5 — De óculos, curvada em quatro apoios, POV traseiro

**Arquivo:** `e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4`
· **Duração:** 100,3 s · **Resolução:** 2200×2200 @ 30 fps · **Autoria visível:**
PeachyPop34 · **Cenário:** laboratório (bancadas, frascos ao fundo).

### (a) Fatos observáveis

- Uma personagem, cabelo castanho volumoso, óculos, brincos de cereja, camisa
  branca. **POV traseiro em primeira pessoa, câmera praticamente fixa**,
  enquadrando as costas/quadril da personagem e o rosto dela virado por cima
  do ombro para a câmera.
- Postura: **curvada sobre quatro apoios** — joelhos apoiados, tronco
  inclinado para a frente (~45° da vertical, estimativa), quadril elevado e
  projetado para trás em direção ao POV; cabeça virada ~180° por cima do
  ombro, olhando para a câmera durante quase todo o vídeo.
- A peça aparece em POV por trás, alinhada ao quadril. O quadril oscila
  ritmicamente (avanço/recuo em relação ao POV); o tronco acompanha; a
  cabeça permanece virada para trás, com expressões variando (olhos
  semicerrados, boca entreaberta, rubor crescente).
- Quadro 4 (topo, à direita): **corte para um plano frontal** — a personagem
  de frente, segurando uma régua junto à peça (gag de medição). É um insert
  cômico, não uma mudança de pose: nos quadros seguintes o POV traseiro
  retorna com a mesma postura.
- Quadros finais: close traseiro do quadril, rosto ainda virado para a
  câmera; sem plano de recuperação.

### (b) Interpretações prováveis

- A cabeça virada por cima do ombro é o **elemento definidor** desta cena:
  o rosto reage visível enquanto o corpo está de costas — a mesma função que
  o espelho cumpre em V8, resolvida aqui por torção cervical.
- O insert da régua indica que a cena tem **quebras de tom** (humor) — não é
  um requisito de pose, mas sinaliza que inserts frontais curtos são parte
  da linguagem destes vídeos.
- Os braços não são visíveis no POV traseiro: estão dobrados à frente do
  tronco (apoiando o peso) ou estendidos — **não é possível determinar**.

### (c) Hipóteses técnicas

- **Pose-base:** `rear` (curvada, quadril para trás, POV traseiro). A
  torção cervical (cabeça ~180° virada) é um **gesto sobreposto** que exige
  pescoço com alcance de rotação suficiente e que não quebre o alinhamento
  do tronco — na ROSE, verificar o limite de yaw cervical da BUBUROSTO antes
  de prometer esse gesto.
- **Apoios:** joelhos no chão/superfície + mãos/antebraços à frente
  (hipótese — não visível). Se as mãos não têm apoio, o tronco é sustentado
  só por joelhos + quadril, o que muda o equilíbrio; registrar como incerteza
  de projeto, não como fato.
- **Atuador:** quadril (avanço/recuo rítmico em relação ao POV) + lombar.
  A cabeça é estabilizada em contra-rotação: enquanto o quadril oscila, o
  rosto permanece apontado para a câmera — exige desacoplamento
  cabeça↔tronco (o olhar não acompanha a oscilação).
- **Contato:** peça em POV traseiro, eixo horizontal, alinhada ao quadril;
  o ponto de contato acompanha o avanço/recuo do quadril. Sem deriva
  líquida do quadril em relação ao POV (a distância POV–quadril oscila em
  torno de uma média estável).
- **Câmera:** POV traseiro fixo a altura do quadril. A altura da câmera é o
  parâmetro que define o enquadramento — na ROSE, câmera traseira de `rear`
  deve mirar o quadril, não o centro do corpo.

### (d) Informações que precisam de confirmação

- Posição dos braços/mãos (apoio à frente? dobrados? fora de quadro?) —
  **não observável** no POV traseiro; decidir por convenção.
- Amplitude do avanço/recuo do quadril e se há deriva líquida em 100 s.
- Alcance de rotação cervical da BUBUROSTO (a cabeça virada por cima do ombro
  pode exceder o rig atual).

### Critérios verificáveis (propostos)

| Critério | Alvo proposto | Como medir |
|---|---|---|
| Tronco | inclinado ~45° da vertical, estável; quadril como ponto mais alto | pitch do tronco na sonda |
| Cabeça | yaw ~180° (rosto para trás) mantido durante a oscilação do quadril | yaw cervical: valor e estabilidade |
| Quadril | oscilação periódica avanço/recuo sem deriva líquida em 100 s | pelve z: amplitude e média inicial vs. final |
| Apoios | joelhos em contato contínuo com a superfície; mãos — a confirmar | contato joelhos↔chão na captura S25 |
| Contato peça | eixo horizontal traseiro; sem penetração; sem perda de alinhamento quando o quadril recua | inspeção S25 |

### Mapeamento ROSE

- **Existe:** `rear` (pose-base) + gesto de cabeça virada (a validar no rig).
- **Não existe:** insert frontal (régua) — é linguagem de câmera, não pose;
  nada de pose nova.
- **Exige do contato:** ponto de contato acompanhando o avanço/recuo do
  quadril; alinhamento peça–quadril estável.
- **Exige de transição:** nenhuma visível; insert frontal é corte de câmera.

---

## V6 — Compilação (458 s): professora loira + supina de pernas para cima + oral

**Arquivo:** `69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4`
· **Duração:** 457,5 s · **Resolução:** 360×360 @ 50 fps · **Autoria visível:**
PeachyPop34 · **Cenário:** sala de aula (quadro-negro), depois praia (fundo
claro), depois interior escuro. **É uma compilação de cenas distintas** — os
segmentos abaixo são separados por cortes, não por transições corporais.

### Segmentação (a partir da grade extra de 1 quadro/30 s + sheet)

| Seg. | Tempo aprox. | Conteúdo |
|---|---|---|
| A | ~0–150 s | Professora loira de óculos, suéter vermelho: frontal POV, apresentação do tronco + oral; expressões de surpresa → envolvimento |
| B | ~150–240 s | Mesma personagem, planos traseiros aproximados do quadril (curvada); alguns quadros pretos = cortes |
| C | ~240–330 s | Mesma personagem curvada de costas (saia), virando o rosto para a câmera, sorrindo; gesto de mão |
| D | ~330–390 s | Mesma personagem **supina, deitada de costas, pernas para cima** (joelhos flexionados, pés no ar), frontal |
| E | ~390–458 s | Personagem de cabelo escuro, óculos, oral em POV (duas peças em quadro em alguns momentos; mão segurando) |

Limites de segmento com incerteza de **±30 s** (amostragem de 30 s). Os tempos
exatos de corte exigem detecção de mudança de cena por histograma (não feita).

### (a) Fatos observáveis

- **A:** câmera frontal, POV. Tronco apresentado para a câmera, mãos próximas
  ao tronco; cabeça se aproxima/afasta da peça; expressões marcadas (olhos
  arregalados, boca aberta, rubor). A personagem está sentada/ajoelhada atrás
  de uma mesa (o cenário de sala de aula sugere mesa, mas o móvel não é
  distinguível no enquadramento).
- **B:** planos traseiros fechados no quadril curvado; pouca informação de
  pose (o corpo fora do quadril não aparece). Movimento rítmico traseiro.
- **C:** curvada de costas com saia, tronco inclinado, quadril projetado
  para trás; ela **vira o rosto por cima do ombro** e sorri para a câmera;
  uma das mãos aparece em gesto próximo ao quadril. É o mesmo gesto de cabeça
  de V5, aqui com sorriso.
- **D:** deitada de costas sobre superfície clara (praia), **pernas elevadas
  e abertas, joelhos flexionados, pés no ar**; tronco visível frontalmente;
  a peça aparece em POV central. A personagem olha para a câmera por entre
  as pernas. Não há apoio sob as pernas — elas são sustentadas no ar.
- **E:** personagem de cabelo escuro, óculos, oral em POV frontal; **duas
  peças em quadro** em alguns momentos (uma central, uma lateral); uma mão
  segura uma das peças; expressões de esforço/concentração (olhos
  semicerrados, sobrancelhas franzidas).

### (b) Interpretações prováveis

- A compilação reutiliza a mesma personagem (professora) em poses distintas
  sem mostrar nenhuma transição entre elas: cada segmento é uma cena
  independente. O valor de referência é o **catálogo de poses**, não a
  continuidade.
- O segmento D é o único vídeo do conjunto que mostra uma pose **supina com
  pernas elevadas** — e o faz sem nenhum apoio visível sob as pernas,
  sustentadas por esforço muscular (na animação, por desenho).
- O segmento E é o único com **duas peças simultâneas** em quadro — fora do
  escopo de peça única da ROSE.

### (c) Hipóteses técnicas

- **Poses:** A = `low_front` + `chest_close` (igual a V3); B/C = `rear` /
  `stand_lean` (igual a V5/V1); **D = pose nova — supina de pernas para cima**,
  sem equivalente na ROSE (não é `surface`, que é de bruços/lateral e está
  depreciada; não é `prone`); E = `low_front` oral.
- **D (supina pernas para cima) — exigências:** pelve apoiada na superfície,
  tronco supino, quadril flexionado ~90°+, joelhos flexionados, pés no ar
  sem apoio; o peso do tronco está na superfície, o peso das pernas é
  sustentado pela musculatura do quadril/abdômen — no Active Body, isso exige
  torque de quadril mantido contra a gravidade, sem apoio externo. É o
  inverso do problema de prone: aqui o desafio é **sustentar membros no ar**,
  não apoiar o tronco.
- **C:** cabeça virada por cima do ombro com sorriso — mesmo requisito
  cervical de V5, somado a expressão (sorriso como estado, não reação).
- **E:** duas peças simultâneas — se for levado a sério, exige duas instâncias
  de contato com alvos distintos (boca + mão). Hipótese: fora de escopo da
  Fase 2.2; registrar como requisito futuro, não como meta atual.

### (d) Informações que precisam de confirmação

- Tempos exatos de corte entre segmentos (medição pendente: detecção de cena).
- Segmento A: a personagem está sentada ou ajoelhada atrás da mesa? (não
  visível — igual a V3).
- Segmento D: ângulo de flexão do quadril e dos joelhos; se os pés se apoiam
  em algo fora de quadro (não parece — fundo de praia aberto).
- Se a pose supina de pernas para cima é requisito da Fase 2.2 ou backlog
  (decisão de produto — não há menção a ela no diagnóstico).

### Critérios verificáveis (propostos)

| Critério | Alvo proposto | Como medir |
|---|---|---|
| D — pelve | apoiada na superfície, sem deriva | pelve y estável; contato pelve↔chão |
| D — pernas | quadril flexionado, joelhos flexionados, pés no ar sem apoio e sem queda progressiva | ângulos quadril/joelho estáveis ao longo do segmento |
| D — tronco | supino, cabeça visível entre as pernas, olhar para a câmera | pitch/roll do tronco ≈ supino |
| A/C/E | mesmos critérios de V3/V5 (alinhamento boca–peça; cabeça virada) | idem |

### Mapeamento ROSE

- **Existe:** `low_front`, `chest_close`, `rear`, `stand_lean`.
- **Não existe:** **supina de pernas para cima** (pose nova, segmento D);
  cena com duas peças simultâneas (segmento E).
- **Exige do contato:** D — contato peça↔quadril supino com pernas elevadas
  (alinhamento muda com a flexão do quadril); E — dois pontos de contato
  simultâneos (futuro).
- **Exige de transição:** nenhuma entre segmentos (cortes de compilação).

---

## V7 — Cabelo roxo escuro, oral em POV, mão segurando

**Arquivo:** `23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4`
· **Duração:** 66,9 s · **Resolução:** 720×720 @ 30 fps · **Autoria visível:**
PeachyPop34 · **Cenário:** fundo escuro, sem cenário legível.

### (a) Fatos observáveis

- Uma personagem, cabelo roxo escuro preso, olhos verdes, top roxo.
  **POV frontal, câmera fixa**, do início ao fim.
- Postura: de frente para a câmera, tronco inclinado para a frente sobre a
  peça; **uma das mãos segura a peça** (dedos fechados, unha roxa) durante
  quase todo o vídeo; a outra mão não aparece (fora de quadro ou apoiada).
- A cabeça se move ritmicamente ao longo do eixo da peça (aproximação/
  afastamento); o tronco acompanha com leve inclinação; os olhos olham para
  a câmera ou se fecham; expressões variam com a intensidade.
- Quadro 6 (meio): **close do tronco** — o enquadramento corta para o peito
  em primeiro plano, sem o rosto. É um corte de câmera, não mudança de pose.
- Quadros finais: rosto em close, olhos fechados; sem plano de recuperação.

### (b) Interpretações prováveis

- A mão segurando a peça é o **controle de profundidade**: ela fixa a peça
  enquanto a cabeça se move — o movimento relativo cabeça↔peça é produzido
  pela cabeça, com a mão como referência estável.
- O close do tronco (quadro 6) tem a mesma função do gesto de apresentação
  de V3: mostrar o tronco próximo à câmera como plano de reação.

### (c) Hipóteses técnicas

- **Pose-base:** `low_front` oral frontal (igual a V3), com a diferença
  central de que **a mão da personagem é um contato ativo e contínuo na peça**.
  Exige: IK da mão com alvo na peça + pegada que se mantém durante o
  movimento da cabeça (a mão não solta quando a cabeça recua).
- **Contato:** três pontos simultâneos — boca↔peça (eixo), mão↔peça (pegada),
  tronco↔câmera (apresentação). A mão e a boca movem-se em coordenação: a
  mão guia, a boca segue. Se a mão for implementada como pose estática, o
  movimento da cabeça vai parecer desconectado da peça.
- **Câmera:** POV fixo; close do tronco é corte de câmera (troca de
  enquadramento sem troca de pose — igual a V1).

### (d) Informações que precisam de confirmação

- Onde está a segunda mão (apoio? fora de quadro?) — não observável.
- A mão segura a peça o tempo todo ou solta em algum momento? (nos 12
  quadros, segura em todos os que a mostram).
- Velocidade/frequência do movimento da cabeça — medir por análise quadro a
  quadro (não feito).

### Critérios verificáveis (propostos)

| Critério | Alvo proposto | Como medir |
|---|---|---|
| Mão | pegada contínua na peça, sem deslizamento nem soltura durante o ciclo | captura S25 quadro a quadro |
| Boca | alinhamento com o eixo da peça durante aproximação/afastamento | alvo da cabeça vs. eixo da peça |
| Tronco | inclinação para a frente estável, com oscilação acoplada à cabeça | pitch do tronco na série |
| Corte de câmera | close do tronco não altera pose nem fase do movimento | teste de troca de câmera no loop |

### Mapeamento ROSE

- **Existe:** `low_front` + zona oral.
- **Não existe:** nada de pose — mas a **mão ativa na peça** é um requisito
  de contato que a ROSE precisa explicitar (D2/D3: a mão é contato da
  personagem, não da peça).
- **Exige do contato:** pegada mão↔peça com alvo móvel; alinhamento
  boca↔peça; coordenação mão–cabeça.
- **Exige de transição:** nenhuma.

---

## V8 — Cabelo roxo, live no celular, curvada traseira com espelho

**Arquivo:** `25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4`
· **Duração:** 52,5 s · **Resolução:** 732×720 @ 24 fps · **Cenário:** quarto,
cama, espelho/painel ao fundo; enquadramento de "live" (celular no início,
texto "LIVE P.M 5:00" / "REFRESH A.M 3:00 For 1Q35" sobreposto).

### (a) Fatos observáveis

- Quadros 1–2: **celular segurado por uma mão**, tela mostrando a personagem
  de frente (cabelo roxo-azulado, roupa xadrez verde/vermelha, apontando para
  a câmera). Quadros 3–12: **vista traseira** da personagem curvada sobre a
  cama, com um **espelho/painel à direita mostrando o rosto e o tronco dela
  de frente**, simultaneamente.
- Postura (quadros 3–12): tronco inclinado para a frente sobre a cama,
  quadril elevado e projetado para trás, pernas estendidas para trás com
  meias longas escuras; braços estendidos à frente (não visíveis em detalhe —
  presumivelmente apoiados na cama). A cabeça aparece **no espelho**, de
  frente, com expressões variando (boca aberta, olhos semicerrados).
- Quadro 5 (meio): **uma mão toca o quadril/nádega** por um instante (mão
  de outro agente, entrando pela esquerda do quadro). Nos demais quadros a
  mão não aparece.
- Movimento: oscilação rítmica do quadril (avanço/recuo + leve variação
  vertical); o tronco acompanha; o reflexo no espelho acompanha as
  expressões. Quadro 7: close traseiro com motion blur do quadril (movimento
  rápido). Quadros finais: sem plano de recuperação.

### (b) Interpretações prováveis

- O espelho é a **solução de enquadramento** para mostrar o rosto enquanto o
  corpo está de costas — a mesma necessidade que V5 resolve com a cabeça
  virada. Aqui a cabeça fica alinhada ao tronco (sem torção) e o rosto é
  visto por reflexão.
- O celular do início é moldura narrativa ("live"): a cena é apresentada
  como transmissão. O texto sobreposto sugere interface de live, não
  elemento do mundo.
- A mão do quadro 5 é contato de outro agente (equivalente ao papel de B em
  V1): breve, pontual, no quadril.

### (c) Hipóteses técnicas

- **Pose-base:** `rear` (curvada sobre a cama, quadril para trás) — variante
  com apoio na cama em vez de joelhos no chão; ou `stand_lean` com apoio
  frontal na cama. A distinção joelhos-no-chão vs. corpo-apoiado-na-cama não
  é resolvível pelos quadros (pernas estendidas para trás, joelhos não
  visíveis com clareza).
- **Espelho:** na ROSE, o equivalente funcional é uma **segunda câmera
  (face-cam) ou um espelho renderizado** mostrando o rosto durante `rear`.
  Hipótese de implementação: câmera secundária com enquadramento frontal do
  rosto, exibida como inset ou como reflexão — decisão de produto e de
  custo (duas câmeras no S25). Alternativa mais barata: o gesto de cabeça
  virada de V5/V6-C, que usa uma só câmera.
- **Apoios:** tronco apoiado na cama (mãos/antebraços à frente — hipótese);
  pernas estendidas atrás, pés na cama ou fora dela (não confirmado).
- **Contato:** mão externa breve no quadril (quadro 5) + peça por trás
  (visível nos quadros 8–9, eixo horizontal traseiro). A mão externa exige
  um ponto de contato **transitório** (entra, toca, sai) — diferente do
  contato contínuo da peça.
- **Movimento rápido:** o blur do quadro 7 indica pico de velocidade da
  oscilação do quadril — o sistema de contato precisa acompanhar sem
  vibrar nem perder o alinhamento em picos de velocidade (relacionado à
  proibição de "teletransporte/vibração" do adendo da Fase 2.2).

### (d) Informações que precisam de confirmação

- Apoios exatos (joelhos? tronco na cama? mãos onde?) — **não resolvível**
  pelos quadros; a sheet mostra o quadril e o espelho, não os apoios.
- Se o espelho é requisito (face-cam) ou se a cabeça virada (V5) é aceita
  como substituto — decisão de produto com custo de performance no S25.
- A mão do quadro 5 é de outro personagem ou da própria personagem
  (alcançando para trás)? Não distinguível — muda o requisito (contato
  externo vs. IK do próprio braço).

### Critérios verificáveis (propostos)

| Critério | Alvo proposto | Como medir |
|---|---|---|
| Quadril | oscilação periódica sem deriva; pico de velocidade sem perda de contato | pelve: amplitude, velocidade máx., posição média |
| Espelho/face-cam | rosto visível e sincronizado com a pose durante `rear` (se adotado) | captura S25: rosto no inset/reflexo acompanha a expressão |
| Mão transitória | contato breve no quadril sem penetração e sem deslocar a pose | inspeção S25 quadro a quadro |
| Tronco | inclinado, estável, sem rolamento lateral | pitch/roll do tronco na série |

### Mapeamento ROSE

- **Existe:** `rear` (pose-base).
- **Não existe:** espelho/face-cam simultânea ao `rear`; contato transitório
  de mão externa no quadril.
- **Exige do contato:** ponto de contato da peça acompanhando oscilação com
  pico de velocidade; contato transitório de mão.
- **Exige de transição:** nenhuma (o vídeo começa na pose; o celular inicial
  é moldura, não transição corporal).

---

## V9 — Cabelo verde, pixel-art, oral de perfil, mão na cabeça

**Arquivo:** `c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4`
· **Duração:** 49,7 s · **Resolução:** 720×720 @ 25 fps · **Cenário:** fundo
escuro com nuvens; parceiro visível apenas como massa escura à esquerda.

### (a) Fatos observáveis

- Uma personagem, cabelo verde longo, **vista de perfil** durante quase todo
  o vídeo (quadros 1–9). Corpo ereto/ajoelhado de lado para a câmera; cabeça
  inclinada para trás (pescoço estendido, queixo elevado); tronco ereto.
- **Uma mão escura (do parceiro) repousa sobre o topo da cabeça dela** em
  todos os quadros de perfil — contato contínuo, sem movimento visível da mão.
- A mão dela: quadros 1–4, **dedo indicador levantado** (gesto); quadros
  5–8, mão abaixada ao lado do corpo; quadro 9, mão não visível.
- A cabeça se move ritmicamente (avanço/recuo em perfil) ao longo do eixo
  horizontal da peça; o tronco acompanha com leve balanço; olhos
  semicerrados/fechados; expressões variam.
- Quadros 10–11: **corte para close frontal** do rosto (olhos fechados,
  corações ao redor, expressão de reação). Quadro 12: tela escura (fim).
  Não há plano de recuperação corporal.

### (b) Interpretações prováveis

- O perfil é o enquadramento que **mostra a geometria do contato** (eixo
  horizontal, cabeça inclinada para trás, mão na cabeça) com mais clareza
  que qualquer POV frontal: é o melhor vídeo do conjunto para especificar
  alinhamento.
- A mão na cabeça é **guia/estabilizador**, não força: ela repousa, não
  empurra visivelmente — a cabeça se move por conta própria sob a mão.
- O dedo levantado é gesto de personagem (comunicação), não parte da pose —
  mas mostra que a mão livre tem gestos próprios durante o contato.

### (c) Hipóteses técnicas

- **Pose-base:** `low_front` oral em **perfil** (a pose é a mesma de V3/V7;
  o que muda é a câmera: perfil lateral em vez de POV frontal). Prova de que
  `low_front` oral precisa funcionar em **pelo menos dois enquadramentos**
  (frontal e perfil) sem mudar a pose.
- **Cabeça:** extensão cervical mantida (queixo elevado, rosto para cima) +
  movimento rítmico ao longo do eixo da peça. Exige pescoço com extensão
  suficiente e alvo de cabeça que se mova ao longo do eixo sem perder a
  extensão.
- **Contato mão–cabeça:** ponto de contato contínuo no topo da cabeça, com a
  mão acompanhando o movimento da cabeça (a mão não fica fixa no mundo
  enquanto a cabeça oscila — ela viaja com a cabeça). É o mesmo padrão de
  "ponto de contato que acompanha" exigido para a peça no quadril em V1/V2/
  V5 — aqui aplicado à cabeça. Generalização: **todo contato mantido deve
  acompanhar o segmento que toca**.
- **Mão livre:** gesto (dedo levantado) e depois repouso — a mão livre tem
  estados próprios (gesto → repouso) independentes do ciclo de contato.
- **Câmera:** perfil fixo + corte para close frontal no final (igual a V1/V7:
  corte de câmera, não transição corporal).

### (d) Informações que precisam de confirmação

- Postura inferior (ajoelhada? sentada?) — **não visível** (o enquadramento
  corta abaixo do tronco na maior parte dos quadros).
- A mão na cabeça pertence ao parceiro ou é um elemento de cena? (forma
  escura, sem detalhe — assume-se parceiro).
- Amplitude do movimento da cabeça em perfil — medir por análise quadro a
  quadro (não feito; o perfil é o melhor ângulo para medi-la).

### Critérios verificáveis (propostos)

| Critério | Alvo proposto | Como medir |
|---|---|---|
| Eixo | cabeça move-se ao longo do eixo horizontal da peça, sem desvio vertical sistemático | trajetória da cabeça em perfil (análise quadro a quadro) |
| Pescoço | extensão mantida (queixo elevado) durante todo o ciclo | pitch cervical na série |
| Mão na cabeça | contato contínuo no topo da cabeça, acompanhando o movimento, sem penetração no cabelo/crânio | captura S25 quadro a quadro |
| Perfil ↔ frontal | mesma pose nos dois enquadramentos; só a câmera muda | teste de troca de câmera no loop |

### Mapeamento ROSE

- **Existe:** `low_front` + zona oral.
- **Não existe:** nada de pose — mas o **perfil como enquadramento de
  referência** para validar alinhamento é um requisito de teste (o POV
  frontal esconde desvios de eixo que o perfil revela).
- **Exige do contato:** ponto de contato mão↔cabeça que acompanha a cabeça;
  alinhamento boca↔peça em eixo horizontal; mão livre com gestos próprios.
- **Exige de transição:** nenhuma.

---

## Tabela-resumo final

Legenda: **E** = pose existe na ROSE · **V** = variante nova de pose existente ·
**N** = pose não existe · **C** = exigência de contato · **T** = exigência de transição.

| Vídeo | Poses (mapeamento) | Exigências de contato | Exigências de transição |
|---|---|---|---|
| V1 (137 s) | `stand_lean` E + `chest_close` E (dois enquadramentos da mesma pose) | Peça com ponto móvel no quadril/abdômen acompanhando a oscilação; contato tronco–rosto do parceiro sem análogo na peça | Nenhuma corporal; só corte de câmera traseira↔frontal |
| V2 (29 s) | `chair` V — inclinada sobre o encosto, tronco horizontal (não é a sentada atual) | Ponto da peça acompanhando a pelve; trava de deriva da pelve (caso de teste mínimo) | Nenhuma visível |
| V3 (94 s) | `low_front` E (oral frontal) + `chest_close` E como gesto sobreposto | Alinhamento boca↔eixo da peça; limite de profundidade; mão secundária na peça | Entrada em quadro por corte (não transição) |
| V4 (27 s) | `prone` E — **alvo D1** (não atingido hoje) | Peça em eixo horizontal acompanhando oscilação vertical do quadril; apoio nos joelhos (D1); sem penetração quadril↔peça | Entrada em prone **não coberta**; saída `prone→stand_lean` também não |
| V5 (100 s) | `rear` E + cabeça virada por cima do ombro (gesto a validar no rig) | Peça acompanhando avanço/recuo do quadril; cabeça desacoplada do tronco (olhar fixo na câmera) | Nenhuma; insert frontal é corte |
| V6 (458 s) | A: `low_front`+`chest_close` E · B/C: `rear`/`stand_lean` E · **D: supina pernas para cima N** · E: `low_front` E | D: peça↔quadril supino com pernas elevadas; E: duas peças simultâneas (futuro) | Nenhuma entre segmentos (cortes de compilação) |
| V7 (67 s) | `low_front` E (oral frontal) | **Pegada mão↔peça contínua** com alvo móvel; coordenação mão–cabeça; alinhamento boca↔peça | Nenhuma |
| V8 (53 s) | `rear` E (curvada sobre cama; apoios não resolvidos) | Peça acompanhando oscilação com pico de velocidade; contato transitório de mão externa no quadril | Nenhuma corporal; celular inicial é moldura |
| V9 (50 s) | `low_front` E (oral em perfil — mesmo pose, outra câmera) | Ponto mão↔cabeça acompanhando a cabeça; alinhamento boca↔peça em eixo horizontal; mão livre com gestos | Nenhuma; corte perfil→frontal no final |

## Conclusões transversais

1. **Nenhum vídeo mostra uma transição corporal completa.** Todos começam na
   pose, ou cortam entre poses/ângulos. As transições que a Fase 2.2 precisa
   corrigir (`chest_close→prone`, `low_front→prone`, `prone→stand_lean`) **não
   têm referência nestes vídeos** — a especificação de transição terá de vir
   de outro material ou de decisão de produto, não daqui.
2. **O padrão de contato dominante é um só:** ponto de contato que acompanha
   o segmento que toca (peça↔quadril em V1/V2/V4/V5/V8; mão↔peça em V7;
   mão↔cabeça em V9). A falha a evitar é o ponto fixo no mundo enquanto o
   corpo oscila — que produz penetração, perda de contato ou vibração.
3. **Câmera ≠ pose.** Em V1, V3, V5, V6, V7 e V9, trocas de enquadramento
   (traseira↔frontal, POV↔close, perfil↔frontal) acontecem sem nenhuma
   mudança corporal. A ROSE deve trocar de câmera sem tocar na pose — e o
   teste correspondente é trocar a câmera no meio de um loop e verificar que
   nada no corpo muda.
4. **O rosto precisa ser visível durante `rear`.** Três soluções aparecem nos
   vídeos: cabeça virada por cima do ombro (V5, V6-C), espelho (V8) e corte
   para close frontal (V1, V7). A escolha entre elas é decisão de produto
   com custo (rig cervical vs. segunda câmera vs. corte) — não há uma única
   resposta certa nos vídeos.
5. **Poses novas ou variantes identificadas:** (i) `chair` inclinada sobre o
   encosto (V2); (ii) **supina de pernas para cima** (V6-D) — a única pose
   inteiramente nova do conjunto, com o problema inverso ao de prone
   (sustentar pernas no ar em vez de apoiar o tronco); (iii) espelho/face-cam
   durante `rear` (V8); (iv) duas peças simultâneas (V6-E, futuro).
6. **V4 é o alvo de prone, confirmado como cena inteira** (não só um quadro):
   tronco horizontal, quadril como ponto mais alto, corpo estendido, braços
   à frente, apoio nos joelhos. Ele confirma D1 (joelhos); faltam os valores-alvo e as transições de entrada.
7. **Apoios são o ponto mais fraco da evidência.** Em V2 (pés), V3 (tudo
   abaixo do tronco), V5 (braços), V8 (joelhos/mãos) os apoios não são
   visíveis. Nenhuma especificação de apoio pode ser fechada só com estes
   vídeos — cada caso precisa de decisão registrada (convenção de produto)
   ou de material complementar.

## Incertezas principais (resumo)

1. **Apoios invisíveis** — V2 (pés), V3 (postura inferior), V5 (braços/mãos),
   V8 (joelhos/mãos), V9 (postura inferior). Impacto: alto (define rig e
   equilíbrio). Como resolver: decisão de produto registrada por pose, ou
   material complementar com os apoios visíveis.
2. **Medidas quantitativas** — nenhum ângulo, altura, amplitude ou velocidade
   foi medido; tudo é estimativa visual 2D sem escala. Impacto: alto (os
   critérios propostos são alvos a quantificar, não especificação). Como
   resolver: análise quadro a quadro com a BUBUROSTO como escala (`leg`),
   sonda headless por série, captura S25.
3. **D1 restante (prone)** — o que sustenta o quadril elevado e os
   valores-alvo de altura/orientação. V4 mostra o *que*, não o *quanto* nem
   o *sobre o quê*. Impacto: P0 da Fase 2.2. Como resolver: decisão D1 do
   usuário + desenho de apoio.
4. **Segmentação de V6** — limites de segmento com ±30 s; tempos exatos de
   corte não determinados. Impacto: baixo (não afeta poses). Como resolver:
   detecção de mudança de cena por histograma.
5. **Cabeça virada por cima do ombro (V5, V6-C)** — alcance de yaw cervical
   da BUBUROSTO desconhecido; pode exceder o rig. Impacto: médio. Como
   resolver: medir o limite de yaw cervical no rig atual.
6. **Espelho/face-cam (V8)** — requisito ou substituível pela cabeça virada?
   Impacto: médio (custo de duas câmeras no S25). Como resolver: decisão de
   produto.
7. **Supina de pernas para cima (V6-D)** — requisito da Fase 2.2 ou backlog?
   Impacto: médio (pose nova com sustentação de membros no ar). Como
   resolver: decisão de produto.
8. **Duas peças simultâneas (V6-E)** — fora de escopo provável, mas registrado.
   Impacto: baixo para a Fase 2.2. Como resolver: backlog explícito.
9. **Mão do quadro 5 de V8** — externa ou da própria personagem? Impacto:
   baixo. Como resolver: inspeção de quadro ampliado (o original é 732×720;
   ampliação pode não resolver — registrar como ambíguo).

## Arquivos de referência

- Sheets: `phase-2-2/video-refs/v1-sheet.jpg … v9-sheet.jpg`
- Originais: `~/workspace/user/media_library/video/{49,77,c0,9d,e6,69,23,25,c8}/…mp4`
  (mapeamento V1–V9 confirmado por `ffprobe`; durações na seção Método)
- Quadros extras (descartáveis, fora do workspace): `/tmp/vrefs/v1-*.jpg`,
  `/tmp/vrefs/v6-*.jpg`, `/tmp/vrefs/v4-*.jpg`
- Alvo de prone: `phase-2-2/prone-reference.jpg` (+ `PRONE_REFERENCE.md`);
  V4 é a mesma cena em movimento.
- Diagnóstico que esta análise complementa: `phase-2-2/DIAGNOSIS_2_2.md`
