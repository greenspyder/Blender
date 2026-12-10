# Análise de estados — V4, V5 e V6 (respiração, toque, reações, clímax, interação)

**Data:** 2026-12-04 · **Baseline:** `5802b16a` · **Natureza:** análise APENAS.
Nada implementado, nenhuma branch, commit, build ou ZIP.
**Complemento de:** `video-analysis.md` (postura, transição, contato, arquitetura).
Este documento cobre o que lá **não** foi documentado sistematicamente:
máquina de estados por vídeo, respiração, evolução do toque, reações,
progressão/clímax e interação entre as personagens.

## Método e limites

- **Quadros:** 1 quadro/s extraído com ffmpeg de cada vídeo
  (`/tmp/vstate/`, descartável): V4 = 27 quadros; V5 = 100 quadros;
  V6 = 457 quadros. Pranchas por trecho lidas na íntegra; quadros
  individuais lidos em resolução plena nos momentos-chave
  (transições de estado, fluidos, fins de segmento).
- **V6 — detecção de cortes:** além das pranchas, variação de cor média
  entre quadros consecutivos de 1 fps (distância euclidiana RGB).
  Cortes duros e quadros pretos foram confirmados por leitura direta.
  Os limites de segmento abaixo **corrigem** os de `video-analysis.md`
  (que usava amostragem de 30 s, incerteza ±30 s). Ver § "Correções à
  análise existente".
- **Áudio (ffprobe):** V4 — **sem trilha de áudio** (só stream de vídeo).
  V5 — trilha AAC presente. V6 — trilha AAC presente. **Nenhum áudio foi
  ouvido** (não há capacidade de audição nesta análise): vocalizações,
  gemidos, ritmo sonoro e qualquer som são registrados como
  **"não avaliável por quadros"**, nunca descritos.
- **Convenção:** (a) **fato observável** = o que os quadros mostram;
  (b) **interpretação provável** = leitura plausível; (c) **hipótese
  técnica** = proposta a validar no projeto; (d) **confirmação
  necessária** = o que falta medir/decidir. Nenhum ângulo, altura,
  frequência ou distância abaixo foi medido por fotogrametria: os tempos
  são aproximados (±1 s na amostragem de 1 fps; ±2–3 s nos limites de
  segmento de V6) e as amplitudes são qualitativas.
- **Respiração — limite geral:** a 1 fps nenhum ciclo respiratório é
  resolvível em nenhum dos três vídeos (o ciclo respiratório é mais
  rápido que a amostragem e, nos enquadramentos traseiros/prone, o tórax
  está oculto ou apoiado). O que se documenta por vídeo são os
  **proxies observáveis** (boca, rubor, suor, partículas) e o que
  **não** se consegue observar — com a proposta de medição no projeto.
- **Clímax — definição operacional usada aqui:** evento de ejaculação
  do POV, marcado por fluido branco visível nos quadros. Nenhuma reação
  corporal feminina distinta de clímax (espasmo, contração, tremor) é
  resolvível a 1 fps em nenhum dos três vídeos — ver § final.
- **Tom:** técnico e clínico, como na análise existente.

---

## V4 — Prone na cama (27,4 s · 800×590 @ 20 fps · SEM áudio)

**Arquivo:** `9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4`

### Linha do tempo de estados

| Estado | Tempo aprox. | Fato observável |
|---|---|---|
| E0 — pré-contato | 0–~1 s | Prone já estabelecida; peça fora de contato (visível à direita do quadro, aproximando-se); mãos do parceiro ainda não visíveis; rosto: olhos abertos, boca quase fechada, rubor leve |
| E1 — contato contínuo | ~1–~23 s | Peça em contato traseiro com oscilação de entrada/saída parcial (nunca retirada por completo); mãos do parceiro segurando o quadril o tempo todo; rosto progride (ver § Reações) |
| E2 — retirada | ~23–~24 s | Peça totalmente fora do corpo, ereta, com fluido branco na ponta; mãos do parceiro ainda segurando o quadril; rosto: olhos bem fechados, boca aberta, língua visível |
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
- **Pernas/pés:** estendidas para trás, fora do enquadramento parcial;
  sem movimento observável.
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
  precisa de um segundo ponto de apoio além da cama. Não decidível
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
| T6 — loop traseiro, grade rosa + fluido de volta | ~78–~100 s | **O fundo muda gradualmente para rosa/magenta** (grade de cor, sem corte) a partir de ~78 s; fluido branco volta com força sobre nádegas e peça (~84 s em diante); close via wipe diagonal (~85–100 s); face: olhos bem fechados/semicerrados, boca bem aberta, língua para fora, suor, rubor forte; **o vídeo termina em contato** (último quadro: close, peça engajada, fluido presente) — sem retirada, sem recuperação |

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
  (~68–78 s) e **volta em T6** (~84 s em diante). Não é monotônico:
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
| A5 — fluido / fim de A | ~149–~155 s | Gotas/filetes brancos de fluido sobre o rosto, o cabelo e o tronco; peça entre os seios; olhos semicerrados, boca entreaberta; em ~156–157 s quadros pretos cortam para B |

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
semicerrados, boca aberta) → saturação (A5, fluido no rosto, olhos
semicerrados). É o único segmento de V6 com **arco emocional
completo** (ela muda de atitude em relação ao POV). Os olhos são o
marcador principal: bem abertos (A1) → piscando (A2) → semicerrados
(A3–A5). O rubor cresce monotonicamente de A1 a A5.

**Clímax:** fluido branco visível sobre rosto/cabelo/tronco em
~149–155 s (A5), seguido de corte para preto. Não há jato visível em
curso nem retirada: o fluido já está depositado nos quadros de A5.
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

**Clímax:** dois eventos de fluido (D2 ~364–370 s; D4 ~389–392 s),
com limpeza entre eles (D3) — mesmo padrão de C (dois eventos, loop
limpo no meio). O fluido de D2 é o mais "em arco" de V6: filetes
visíveis no ar sobre o ventre/coxas.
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
| E2 — fluido facial | ~443–~447 s | Fluido branco espirrado sobre o rosto, os óculos e o cabelo; olhos bem fechados, boca aberta, língua para fora; **as duas mãos seguem segurando as duas peças**; coraçõezinhos rosa junto à cabeça; corte para a cartela de Patreon em ~448 s |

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

**Clímax:** fluido facial em E2 (~443–447 s) — o evento de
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
   permitem rastreamento grosseiro).
3. **Respiração corporal:** nenhum ciclo respiratório foi observável.
   Para confirmar se existe: amostragem de 5–10 fps com rastreamento
   do tórax nos trechos em que ele é visível (V5-R2, V6-A3/A4, V6-B1,
   V6-E1). Hipótese de trabalho: não existe como sinal — os vídeos
   usam face + marcadores gráficos.
4. **Contato boca↔peça em V6-A:** a 1 fps não se distingue "peça na
   boca" de "peça junto à boca" (~31–148 s). Para confirmar:
   amostragem de 5–10 fps em ~35–60 s.
5. **Apoios não visíveis:** braços/mãos de V5 no loop traseiro
   (dobrados à frente — apoio ou não?); pernas/pés de V4 (tocam o
   chão?); mãos de V6-D (seguram as pernas?); segunda mão de V6-E
   fora dos momentos de pegada. Não confirmáveis por estes vídeos —
   decisão de produto/convenção, não medição.
6. **Mãos do POV na cabeça em V6-E:** as formas rosadas nos cantos
   superiores (~406–442 s) são compatíveis com dedos segurando a
   cabeça, mas a resolução 360×360 não permite distinguir de pontas
   de peças. Para confirmar: upscaling + leitura de quadros
   individuais em ~410–440 s, ou aceitar como incerto.
7. **Legendas de V6-B:** só o início ("That thing might bring your
   grades up…", ~158–162 s) foi lido. Para confirmar a condução
   narrativa de B: transcrever as legendas a 5–10 fps em ~158–230 s.
8. **Clímax feminino:** nenhuma reação corporal feminina distinta de
   clímax (espasmo, contração, tremor) é resolvível a 1 fps em V4, V5
   ou V6. Todos os eventos de "clímax" documentados aqui são
   ejaculação do POV. Para confirmar se há um marcador feminino:
   amostragem de 10–30 fps nos trechos de fluido (V4 ~21–24 s,
   V5 ~18–28 s e ~84–90 s, V6-C ~278–290 s, V6-D ~364–370 s,
   V6-E ~443–447 s) procurando espasmo/contração — ou registrar
   como inexistente nestes vídeos.
9. **Instante exato do jato em V6-A (A5) e V6-C/D:** o fluido já está
   depositado nos quadros de 1 fps; o jato em curso não foi capturado.
   Para confirmar: amostragem densa (±2 s em torno de ~149 s,
   ~278 s, ~364 s).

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

*Fim do rascunho de trabalho. Documento final consolidado a montar pelo
coordenador a partir deste arquivo + `video-analysis.md`.*
