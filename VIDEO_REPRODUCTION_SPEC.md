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
- **2026-12-06 — V11 (primeira passada, 60 fps).** Pijama, mãos flutuantes,
  titjob e cum (41,6 s, 518×720 @ 60 fps, pixel-art, sem áudio). Achados
  incorporados em §2.11 e §1.4.1: **roupa em dois tempos** (desabotoar
  parcial ~0,6–1,0 s → fecha ~1,1–1,25 s → total ~1,3–1,5 s, por duas mãos
  flutuantes; sutiã rosa desliza para baixo com blur e some em ~0,2 s,
  4,3–4,5 s, com uma mão flutuante pressionando o abdômen); **modo POV
  canônico** (nenhum corpo do parceiro visível — só mãos e peça flutuantes);
  **titjob ~1,15 Hz (período ~0,85 s)**, excursão da glande ~140 px, peça
  entre os seios de ~7,0 a ~31,75 s; **pegada fixa por lado** (mãos
  flutuantes nas laterais externas dos seios, ~12,4–31,75 s, sem abrir/fechar
  com o ciclo); **clímax ~28,5 s** (fios já depositados sobre rosto/pescoço/
  peito, sem jato aéreo visível; 3 flashes brancos ~27,80 / ~28,50 /
  ~29,62 s); **reação única e fixa** (olhos fechados, mesma expressão do
  início ao fim — confirmação mais forte de "não há reação ao fluido");
  **saída por corte** (peça + mãos somem juntas ~31,75 s), resíduo congelado
  ~31,8–38,8 s, dissolve pontilhado + azul sólido + reinício (pijama
  abotoado) ~40,9–41,6 s. Terceira zona de contato em §1.4.1 (seios/rosto):
  aéreo só em oral; depósito em traseira E em seios/rosto.
- **2026-12-06 — V10 (primeira passada, 24 fps).** Enfermeira, oral em perfil,
  "testing" (128,7 s, 1280×720 @ 24 fps, sem áudio avaliado). Achados
  incorporados em §2.10 e §1.4.1: **diferença de tamanho no oral** (o achado
  principal — haste ~74 px → ~122 px no passo 1, ~144 px no passo 2, a
  x=880; glande ~60×50 px → ~100×95 px; comprimento [NÃO OBSERVÁVEL] como
  razão limpa; passo 1 marcado pelos cartões "NOT YET..." / "WE'RE JUST
  GETTING STARTED ♥" + flash 45,83–46,17 s; passo 2 ~62 s sem marcador);
  **escada por tamanho no oral** (peça pequena: ritmo ~0,63 Hz, blush leve,
  sem lágrima; peça grande: ritmo ~1,3 Hz, fio de saliva ~52 s, lágrima
  ~78 s, filete ~90 s — paralelo oral da escada do V5); **cartões de
  diálogo como máquina de estados** (abertura impaciente → meio → "TESTING
  COMPLETE." / "RESULTS ARE... INCONCLUSIVE." → "...FURTHER TESTING
  REQUIRED ♥" / "I'LL SEE YOU TOMORROW" — sessão de teste com resultado
  inconclusivo e continuação marcada); **clímax ~96,9 s** (flash 96,42–96,54 s
  → respingo/depósito sobre haste/base e boca, sem jato aéreo, sem pulsos;
  18º evento com onset; retirada simultânea ao onset, sem pausa prévia —
  quarto padrão de saída do achado 4; peça volta a engajar com resíduo
  s 106–112 em grade mais escura); **brilho branco não-alvo** (na peça e no
  olho em 45,83–46,17 s — floreio de desenho, categoria P-7); **oral sem
  mão** (nenhuma mão em nenhum quadro; peça ancorada no suporte). Achado 2
  atualizado: aéreo em 3 de 5 eventos orais (exceções V9 e V10).
- **2026-12-06 — V12 (primeira passada, 30 fps).** Onesie de Eevee,
  auto-despir (3,9 s, 1080×1424 @ 30 fps, retrato, AAC presente não ouvido,
  @smug blue fawn — outro estilo, não PeachyPop34). Achados incorporados em
  §2.12: **zíper em um puxão contínuo lento-rápido-lento** (cursor y≈0,35 →
  0,90 por grounding; ~0,53/s no início, ~1,4/s no meio 0,50–0,83 s, parado
  ~1,00 s; sem pausas; animação limitada em passos de 2–5 quadros);
  **abertura com atraso** (a largura da pele segue crescendo depois que o
  cursor para, até ~1,9 s — o tecido cede e os seios empurram); **auto-despir:
  a mão esquerda dela** pinça o cursor (polegar + indicador, unhas
  azul/vermelho), a direita fica parada ao lado do corpo; **revelação gradual
  com "pop"** (primeira pele ~0,33 s, primeiras aréolas ~0,67 s, exposição
  total ~1,60–1,67 s; "pop" 1,50–1,57 s + "squash" 1,60–1,63 s); **rosto em
  3 estágios** (semicerrado → fechado → olhos bem abertos na câmera em 1,67 s,
  chaveado à revelação); **estado final aberto e parado** (2,10–3,90 s, só um
  balanço suave); arquivo termina aberto, reinício por corte seco. Sem peça,
  sem fluido, sem parceiro — nada a acrescentar a §1.4.1. **Dois modos de
  abertura de roupa** (por ela mesma, V12, vs. pelo parceiro, V11) e **regra de
  produto** (remoção total → a roupa some, como o sutiã do V11; abertura →
  permanece vestida no estado aberto, como o onesie do V12) no contraste
  §2.12.4.

- **2026-12-07 — V8 segunda passada: o tapa (24 fps, 1260 quadros).** A primeira passada NÃO documentou o tapa (grep "tapa" = 0); a segunda passada mede-o quadro a quadro e corrige a leitura da mão: **dois tapas** na nádega do lado direito do quadro (contatos 18,25–18,29 s e 19,71–19,75 s; mão do parceiro em POV, tom mais escuro que a pele dela, palma espalmada, dedos juntos apontando para cima-esquerda); **blur de impacto** de 1–2 quadros ~0,71–0,75 s após cada contato (19,00 s e 20,46–20,50 s); **marca vermelha em forma de impressão da mão** a partir de 19,04 s, unilateral, que persiste até o fade (~51 s) sem desaparecer; **reação no mesmo quadro do primeiro impacto** (rosto (b)→(c), boca em "o", + dois corações rosas flanqueando o rosto no espelho a partir de 19,00 s, persistindo até o fade); **ritmo acelera após os tapas** (intervalos ~0,9 s antes → ~0,55 s em 25–30 s → ~0,45 s em 30–36 s); **um único flash branco** (33,71–33,83 s, pico 33,75 s), o único do vídeo, precedendo a transição (c)→(d) em 34,00 s; não há terceiro tapa em 33–34 s (a marca parecer mais forte ali é fase do ciclo). Correções: a transição telefone→traseira é dissolve de ~2 quadros (6,92–6,96 s), não corte duro; o texto é "For In35" (não "For 1Q35"); o telefone traz "🔥 LIVE P.M 5:00". Achados incorporados em §2.8 (nova §2.8.10 + critérios V8-C8–C10) e nota de controle positivo do achado 3 em §1.4.1 (o rosto reage ao tapa no mesmo quadro, mas não ao onset do fluido).

- **2026-12-07 — V13 + V14 (primeiras passadas).** Dois vídeos novos enviados pelo dono. **Correção à tarefa:** o arquivo `da/…` (V13) **não é** o vídeo dos peitos balançando — é uma traseira em close (720×1028 @ 30 fps, 23,85 s); o vídeo dos peitos balançando é o `32/…` (V14, 1920×1080 @ 60 fps, 42,19 s). Os dois **não são o mesmo clipe** (enquadramentos opostos, durações e proporções diferentes, nenhum quadro em comum). **V13 (§2.13):** traseira em close, peça engajada, retirada ~18–20 s, **filetes brancos na haste retirada ~20,5 s** (percentil 99 do R salta ~156–161 → ~187–196), sem jato aéreo — terceiro caso traseiro que confirma "traseira: nunca aéreo, sempre depositado" (§1.4.1, linha nova na tabela); sem ritmo estacionário mensurável (rampa lenta → parada); balanço conjunto das nádegas (correlação +0,46); **símbolo rosa que infla no evento** (fração rosa ~0,21 → ~0,47 — segundo marcador gráfico no evento de fluido, após os corações do V8); sem rosto no quadro (reação [NÃO OBSERVÁVEL]); arquivo termina parado, não é um loop. **V14 (§2.14) — a referência de física de roupas pedida pelo dono:** peito com blusa vinho de decote em V + laço + gargantilha com lua crescente; **balanço ~1,75 Hz** (período ~0,57 s, todos os sinais concordam) — jiggle, não respiração; **tecido justo segue o corpo com lag zero** (ponto do V ↔ centroide do peito, correlação +0,95, lag 0 a 60 fps); **o decote estica** (largura em y=0,40 anti-correlacionada −0,74, em y=0,50 +0,84 — o V abre/fecha); laço cavalga o tecido; pingente é o único elemento solto (pêndulo — medida limitada pela máscara); boca em sorriso leve estático; sem peça, sem fluido, sem parceiro — nada a acrescentar a §1.4.1. A regra de roupa não muda (nenhuma roupa é removida ou aberta nos dois vídeos); o V14 é a referência de comportamento para o trabalho de interação com roupa (follow-up do S2i), não uma mudança no cloth da ROSE.

- **2026-12-07 — V15 (primeira passada).** Vídeo novo enviado pelo dono (WutBoi, Twitter.com/Wutboi1, Patreon.com/WutBoi). **V15 (§2.15):** traseira em POV, 1280×720 @ 30 fps, 57,68 s, toon feito em Blender (cel-shading, cores planas) — referência de workflow/estilo para a etapa do toon (a ROSE é baseada em Blender). **Olhar para trás em 4 janelas** (~0–5, ~20–23, ~40–47, ~53–57 s): giro de cabeça + torção de tronco, rosto em 3/4, yaw cabeça-vs-pelve ~120–150° (central ~135°) — na faixa do limite R0 (~128°), ao contrário do ~180° do V5 (V5-C2, bloqueado); achado para N2 (o corte frontal continua valendo até o dono revisitá-lo). **Vaivém ~1,2 Hz** (período ~0,83 s) no trecho estacionário, ~1,35–1,4 Hz no início e no fim; nádegas juntas (correlação +0,979 na seção estacionária); amplitude do centroide p10–p90 ~0,13 da altura do quadro. **Fluido ~52 s, depositado** (filetes brancos sobre a haste exposta, sem jato aéreo; haste mais exposta 0,18 → 0,39 — retirada parcial) — **quarto caso traseiro** que confirma "traseira: nunca aéreo, sempre depositado" (§1.4.1, linha nova na tabela); o vaivém continua após o fluido (ao contrário do V13, que para). **Proporções confirmam P-1** (cada nádega 0,46–0,51 da largura das nádegas; t=2 s: 0,51/0,49 — §2.5.10). **Quarto vivido** (prateleira com pôsteres, violão, sofá, luminária, pôster "JUST LISTEN") — a primeira referência de cenário totalmente legível do conjunto; câmera fixa, POV baixo traseiro, sem loop (|f1−f1730| = 42,45).
- **2026-12-08 — V16 + V17 (primeiras passadas).** Dois vídeos novos enviados pelo dono (mesma personagem — cabelo verde curto, uniforme escolar — e mesmo cenário — cama, lençol branco — frontal em POV, câmera fixa, sem cortes, 2D anime, ~7 s cada, 360×640 @ 60 fps). **V16 (§2.16):** janela raio-X do canal vaginal desde o quadro 0 (slot vertical vermelho na virilha, canal em corte, haste dentro, filetes brancos ao redor da haste) **e a transição sutil de deitar na cama ~1,75–2,5 s (~0,75 s)** — sentada ereta → deitada de costas, movimento contínuo, sem corte e sem fade, engajamento não pausa. **V17 (§2.17):** sentada ereta o clipe inteiro (sem recline); **vaivém ~3,0 Hz na abertura (0–2 s)** — o ciclo mais rápido do conjunto; janela raio-X surge ~3,0–3,5 s (fade-in ~0,5 s). Nenhum dos dois é loop; nenhum tem evento de ejaculação. **Correção de atribuição:** a transição de deitar está no V16, não no V17 (o dono disse "em um deles" sem especificar). A qualidade anatômica / visão raio-X e a qualidade da transição sutil viraram decisões do dono (futuro, fase de features).
- **2026-12-08 — V18 (primeira passada).** Terceiro exemplo de raio-X (traseira de quatro na cama, vista lateral de perfil, 640×438 @ 30 fps, 6,97 s): **parceiro masculino VISÍVEL de corpo inteiro** (ajoelhado atrás dela, primeiro do conjunto), janela raio-X oval inclinada sobre o quadril/nádega mostrando o canal em corte de perfil (o comprimento do canal e o caminho da haste dentro dele), desde o quadro 0, estável, sem fluido branco visível. Ciclo ~1,0 Hz estável (mesma faixa de V15/V11). Rosto intensifica com a intensidade acumulada, sem "reação ao fluido". **Achado para o futuro:** a ROSE não tem pose de quatro (mãos e joelhos) — o V18 é referência de pose para uma futura pose de quatro.
- **2026-12-08 — V19–V22 (primeiras passadas).** Quatro clipes curtos enviados pelo dono (mesma personagem — cabelo preto, óculos, olhos azuis — e mesmo cenário — quarto roxo escuro — toon 3D, 640×362 @ 60 fps, ~6,9 s cada, sem áudio, animados a 12 fps). **V19 (§2.19):** oral supina, braços atrás da cabeça, mão do parceiro na cabeça dela, **fluido onset ~4,7 s em filetes** ligando a boca à peça retirada (sem jato aéreo) — sexto caso oral, terceiro oral depositado (§1.4.1: 3 de 6 orais com componente aérea). **V20 (§2.20):** dois segmentos com corte em t=4,95 s — traseira com o jeans puxado para baixo pelas próprias mãos (~0,9–1,3 s) + em pé tirando a jaqueta; a roupa desce mas não some. **V21 (§2.21):** de bruços, pernas levantadas, **a mão dela segurando a peça junto à boca** (punho frouxo, mantido — a referência de pegada oral); pose mantida, sem vaivém; virada de cabeça ~6,6 s. **V22 (§2.22):** vaginal supina, braços atrás da cabeça, **avanço lento sem vaivém periódico** (inserção profunda ~2,1 s, mantida, retirada parcial ~6,2 s). Nenhum dos quatro é recorte do V6 (comparação quadro a quadro: melhor MAD 37–60, sem correspondência) nem do V7 (outra personagem/estilo); nenhum é loop; nenhum tem janela raio-X.
- **2026-12-08 — V23–V25 (primeiras passadas).** Três clipes curtos enviados pelo dono (~6,8 s cada, sem áudio). **V23 (§2.23)** e **V25 (§2.25)** são dois recortes da mesma fonte (mesma personagem — cabelo branco, rosa azul — e mesmo cenário — interior quente — toon 3D, 640×362 @ 24 fps): **V23** é o vaivém traseiro em **loop exato de 15 quadros (1,6 Hz**, dois pulsos por ciclo) com olhar para trás (olhos abertos → fechados em ~0,6–0,9 s); **V25** é a sequência de inserção em três partes (plano aberto sem peça → **close-up da abertura vaginal** → plano aberto com a peça engajada) — a abertura é uma fenda (~30–35 px) que se abre (~45–47 px, ~1,5×) antes do contato, se estica ao redor da glande (~60+ px, ~2×) e se conforma à haste (~40 px). **V24 (§2.24):** oral em perfil, 2D anime (cabelo castanho, roupa natalina, 640×360 @ 30 fps), **a bochecha afunda na sucção** (cheia quando funda, afundada quando recuada) e **ciclo oral lento ~0,48 Hz** (recuo lento ~1 s, empurrão rápido ~0,35 s); legenda "Yeah yeah" a partir de t=1,77 s. Nenhum dos três tem evento de fluido (o V24 tem saliva, não fluido de clímax) — §1.4.1 inalterada (3 de 6 orais com componente aérea). Nenhum é recorte de V1–V22 (melhor MAD 40–77); V23 e V25 são a mesma fonte (MAD 1,0–2,5). V23/V25 são candidatos a ser do artista amplected (autor dos 8 arquivos .blend recebidos) — mapeamento a confirmar.
- **2026-12-08 — V26–V28 (primeiras passadas).** Três clipes curtos enviados pelo dono (~6,8 s cada, sem áudio, toon 3D, 24 fps cheios). **V26 (§2.26):** oral (@Code_Arct — mesmo artista do V27), ciclo oral que **desacelera de ~1,4 Hz para ~1,0 Hz** e **cabeça para em f96-97 (t≈4,0 s) antes do fluido**; fluido cresce gradualmente durante a parada (fração de branco 0,021→0,181), sem jato aéreo — sétimo caso oral, quarto depositado (§1.4.1: 3 de 8 orais com componente aérea); **a haste NÃO pulsa** (largura constante 74-76 px de f96 a f166). **V27 (§2.27):** traseira (@Code_Arct), **vaivém 0,6 Hz em loop de 40 quadros** com **os testículos visíveis balançando junto ao ciclo** (borda inferior desce ~31 px na retirada, sobe na inserção; sem contração própria, sem evento de fluido — segundo vídeo sem fluido, após o V2); legendas em espanhol ("Esta silla tiene un bulto enorme." de f78; "Es imposible sentarme en ti así." de f158). **V28 (§2.28):** oral no carro (loira de chifres e boné rosa — o preview da tarefa atribuía este vídeo ao V27, corrigido), **fluido em três ondas** (f57-80, f102-108, f140-147, cada onda somando mais; os filetes engrossam em vez de alongar depois de chegarem ao peito) — oitavo caso oral, quinto depositado; a peça não é visível. **Achado negativo do foco do dono (pulso + contração no clímax): nenhum dos três mostra um pulso visível da haste nem uma contração distinta das bolas no momento da ejaculação** — o que existe é o balanço das bolas travado ao vaivém (V27) e o crescimento do fluido em ondas/crescimento gradual (V26, V28). **Verificação no Blender 4.0.2 (2026-12-08):** o rig da peça tem o osso dedicado `balls.bone` (a contração das bolas É facilitada — as bolas fazem parte da malha do pênis com vertex group `balls.bone`); o pulso NÃO é facilitado diretamente (sem shape key de pulso nem osso de pulso; o modificador WAVE não transfere para o Godot — o pulso teria de ser animação dos 3 ossos DEF ou código). Nenhum dos três é recorte de V1–V25 (melhor MAD 40,9–54,1); V26/V27 compartilham a marca @Code_Arct (mesmo artista, personagens/cenários diferentes).

## 0. Como ler este documento — e o que "reproduzir" significa aqui

### 0.1 Objetivo

Este documento existe para que uma IA (ou uma pessoa) consiga reproduzir as
cenas dos 28 vídeos apenas lendo ele — sem voltar aos vídeos. Para cada cena ele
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

### 1.4.1 Ejaculação penetrada vs. fora — a comparação (2026-12-06)

**[FATO, transversal — onsets medidos a fps nativo]** A tabela mapeia cada
evento de fluido dos vídeos pelo estado da peça no onset. "ENGAJADA" = a
peça está no contato (na boca, no corpo) no quadro do onset; "FORA" = a peça
está fora do contato (retirada, ou fora da boca) no quadro do onset. V2 não
tem evento de fluido (loop estacionário único, sem clímax). V27 não tem evento
de fluido (vaivém traseiro estacionário o clipe inteiro, sem onset — §2.27).
V6-A5 não tem evento (correção 2026-12-05: as marcas brancas são sparkles estáticos).

| Evento | Onset do fluido | Peça no onset | Retirada→fluido | Gramática | Reação dela | Depois |
|---|---|---|---|---|---|---|
| V3 P1 | 74,80 s | FORA (boca fora, ponta no decote) | Pausa P1 ~8 s (63–71 s) + reaproximação 71–75 s | Arcos balísticos espessos da ponta até rosto/cabelo/laço | Olhos bem abertos pré-jato → apertados/fechados durante; boca "o" → aberta; cabeça recua para cima/trás no início do jato | Intervalo 1 (~0,9 s; olhos bem abertos para cima, boca aberta, língua sobre a ponta em 76,6 s) → P2 |
| V3 P2 | 76,67 s | FORA (boca fora, ponta abaixo da boca, língua para fora) | 0,9 s após o fim de P1 | Mesmos arcos; depósito de P1 já presente | Olhos bem abertos, boca aberta, sem recuo adicional | Intervalo 2 (~1,95 s; cabeça desce em reaproximação, olhos semicerrados, chega à peça ~79,0 s) → P3 |
| V3 P3 | 79,03 s | ENGAJADA (boca na ponta) | ~0 s após o recontato (~79,0 s) | Mesmos arcos; jato passa por cima/ao lado da boca aberta; 2–3 filetes simultâneos | Olhos bem abertos para cima; boca aberta ao redor do jato | Intervalo 3 (~0,8 s, contato oral continua) → P4 |
| V3 P4 | 80,80 s | ENGAJADA (boca na ponta) | 0,8 s após o fim de P3 | Mesmos arcos (desvia para a direita) | Olhos bem abertos para cima; boca aberta ao redor do jato; após 81,3 s olhos semicerram, leve sorriso | Acúmulo persiste sem escorrimento (79–85,4 s); sem limpeza; oral continua; corte para a cartela do Patreon em 89 s |
| V4 E2→E3 | Retirada 22,95–23,00 s; 1º filete ~23,3–23,4 s | FORA (retirada total, ≤0,05 s) | ~0,3–0,45 s | Filete único escorrendo entre as nádegas até o lençol (gravidade, sem pulsos, sem aéreo); fluido na ponta [NÃO CONFIRMÁVEL] (pixelização — o fluido visível está no sulco dela) | Olhos bem fechados, boca aberta, língua visível; E3 mantém olhos fechados/semicerrados e boca aberta | Peça e mãos fora do quadro; corpo permanece em prone, sem mudança de pose; vídeo termina em E3 (~27,4 s), sem recuperação postural |
| V5 T2 | ~18,7 s (18,5 limpo → 19,0 filete) | ENGAJADA (ponta no contato) | — (sem retirada; contato contínuo) | Fio fino depositado sobre a nádega até a ponta; sem componente aérea; nunca há jato em V5 | Boca mais aberta, língua visível em alguns quadros (degrau na escada de marcadores) | Fluido persiste em T2; push-in para close do quadril (~23–28 s); T3 corações; T4 fluido pesado; T5 exaustão; T6 fluido volta abrupto ~87,6 s; vídeo termina em contato |
| V5 T6 (retorno) | ~87,6–88,0 s | ENGAJADA | — | Correntes espessas na haste e nas coxas do POV primeiro, depois nas nádegas; retorno abrupto; sem jato | (T6: grade rosa, fluido de volta) | Vídeo termina em contato |
| V6-B2 | ~208,1 s (207,9 limpo → 208,2 filetes) | ENGAJADA (peça entrando entre as nádegas) | — | Filetes brancos sobre ventre/pernas junto ao contato e sobre as nádegas; sem jato, sem aéreo | Olhos bem fechados, boca aberta | B3 tela dividida (225–229,5 s, fluido como resíduo, sem jato novo); fade para C a partir de ~229,4 s |
| V6-C1 | ~272 s (271 limpo → 272,0 filetes) | ENGAJADA (contato traseiro contínuo, nunca retirada) | — | Filetes sobre nádegas/saia + filamento esticado em arco junto à mão levantada/rosto (não é jato em voo livre — sem gotas projetadas); persiste esticado até ~283 s | Continuidade: sorriso mantido, olhos abertos, aceno mantido — nem o piscar nem a boca mudam nos 60 quadros de C1 | Limpeza completa ~288–290 s (filetes diminuem 286,2–288,0 s); C2 loop limpo ~291–324 s, peça segue engajada |
| V6-C3 | ~324,0 s (323,8 limpo → 324,0 1º filamento) | ENGAJADA | — | Mesma gramática de C1 | Olhos fechados/semicerrados, boca aberta; sorriso mantido | Fade para D a partir de ~335,3 s |
| V6-D2 | ~358,6 s (flash ~357,6 s) | ENGAJADA (peça ainda ciclando) | Onset→retirada: 2,2 s (peça fora 360,8–364,0 s, 3,2 s) | Escorrimento da região genital sobre as coxas internas, para baixo; NÃO há jato da peça; continua ~3,2 s com a peça fora de quadro; flash ~364,4–364,6 s | Olhos acoplados à fase do ciclo (fechados na fase longa/profunda, abertos na fase curta/retirada); sorriso; coração branco junto à cabeça ~362,4–363,0 s | Flash → fluido some + ponta reaparece 364,8 s; vaivém recomeça 365,0 s; fluido não volta até 369,8 s; D3 loop limpo ~371–388 s |
| V6-D4 | ~387,5 s (387,0 limpo → 387,5 1ºs filetes; flash ~383,0 s) | ENGAJADA (ponta no centro, ciclando) | Onset→retirada: ~1,9 s (peça fora ~389,4 s) | Mesma gramática de D2: correntes da região genital sobre as coxas internas; continua com a peça fora; coração branco junto à cabeça ~391,2–391,8 s | Olhos fechados, boca aberta, sorriso | Corte para preto ~393 s (segmento termina durante o evento) |
| V6-E2 | ~440,2 s (filete na boca 439,7–439,9 s [NÃO RESOLVÍVEL] saliva vs. fluido) | FORA (ponta junto à boca/língua, SEM inserção — regime de lambidas; peça fora da boca em 441,0 s, sem punch-in — enquadramento idêntico em 440,8/441,1 s, ver §2.6.5) | — (sem pausa pré-fluido; lambidas em blocos de ~4 s separados por pausas de ~1,4 s) | Filetes finos em voo em arco sobre o cabelo/rosto (440,2–440,9 s); depósito denso estabelecido ~441,0 s, persiste sem mudança 443–447 s; NÃO é jato espesso como V3 | Olhos bem fechados (apertados) o tempo todo; boca bem aberta, língua estendida para baixo (443,0–446,0 s, retrai ~446,2 s); as duas mãos seguem segurando as duas peças; corações rosa junto à cabeça | Depósito persiste; corte para a cartela do Patreon ~448 s; sem recuperação corporal |
| V7 | 55,07 s (último limpo 55,03 s) | FORA na pausa (53,2–55,0 s, ~1,8 s) → fluido SIMULTÂNEO ao retorno da boca à ponta (boca em "o" ao redor da ponta no quadro do onset) | Pausa 1,8 s → fluido no recontato (0 s após o retorno) | Fios aéreos finos (1–3 px) em arco da ponta para cima/esquerda (55,07–55,20 s, visíveis até ~56,7 s) + gotas nas estrias do cabelo/testa/bochecha + fio fino ligando a ponta ao lábio superior; NÃO há jatos em arco balístico espesso como V3; pulsos discretos não contáveis (1–2 linhas contínuas estilizadas) | Olhos bem abertos para a câmera; boca em "o" ao redor da ponta; mão continua segurando; SEM mudança de expressão no onset | Quantidade não cresce após ~55,8 s; resíduo persiste inalterado até o fim (66,83 s); duas aberturas amplas breves da boca (~56,3 s e ~60,9–61,2 s — NÃO são segundo evento); vídeo termina dentro do estado pós-fluido (sem relaxamento, afastamento ou retorno a neutro) |
| V8 | 1ª gota 41,67–41,79 s | [NÃO OBSERVÁVEL] (peça oculta, nunca visível em 36–52 s) — pausa de peça oculta ~5 s (36–41,7 s) | Pausa ~5 s → 1ª gota (fluido emerge de entre as nádegas, origem oclusa) | Filete único contínuo por gravidade, ~1,3 s (41,75–43,08 s), sem pulsos, sem jatos aéreos, sem arco; largura estável no auge, depois diminui monotonicamente; poça/estrias no lençol a partir de ~42,0 s | Espelho: olhos abertos, boca fechada, leve sorriso em 41,42–43,12 s (estado (e), começa ANTES do fluido, ~41,4 s); depois estado (g) — boca e olhos bem abertos — de ~43,17 s até ~50 s | Escorrimento cessa 43,13 s; quadril permanece elevado/próximo (sem colapso, sem afastamento); fade para preto 51–52 s; sem retorno a neutro nem saída da pose |
| V13 | ~20,5 s (percentil 99 do R na caixa da haste salta ~156–161 → ~187–196 em 20,5 s; haste limpa em 20 s, com filetes em 22 s) | FORA (retirada ~18–20 s; a haste visível alonga de 18 s para 20 s) | Retirada ~18–20 s → filetes ~20,5 s (~0,5–2,5 s) | Filetes brancos ramificados já depositados sobre a haste retirada, sem jato, sem arco, sem gotas em voo, sem pulsos; persistem até o fim do arquivo (23,85 s) | [NÃO OBSERVÁVEL] (sem rosto no quadro — só o coque; a única "reação" legível é a parada do movimento ~19 s e o crescimento do símbolo rosa, §2.13.6) | Parada pós-fluido (energia de movimento 0,37–0,63 por s até o fim); símbolo rosa ~2× maior; arquivo termina parado, sem fade, sem retorno a neutro nem saída da pose |
| V15 | ~52 s (primeiro visível no quadro de 52 s; sinal branco na haste 0,0009 → 0,0044 em 54–56 s) | ENGAJADA (parcial — haste exposta a partir de ~52 s; ponta entre as nádegas, não retirada total como V13) | Retirada parcial ~52 s → fluido ~52 s (~0 s) | Filetes brancos depositados sobre a haste exposta e as nádegas, gotejando por gravidade; sem jato, sem arco, sem gotas em voo, sem pulsos; persiste até o fim (57,68 s) | NENHUMA mudança de expressão no onset (ela está de costas no onset; olha para trás em ~53 s com o mesmo sorriso das janelas anteriores — o olhar é janela recorrente, não gatilho do fluido) | Vaivém continua após o fluido (FFT 40–58 s 1,36 Hz); arquivo termina no meio da ação, com ela olhando para trás e o fluido presente; sem fade, sem retorno a neutro nem saída da pose |
| V9 | 34,08 s (último limpo 34,04 s) | FORA (boca aberta, fora da peça na pausa s 30–33, ~4 s) → boca fecha-se sobre a ponta DEPOIS do fluido | Pausa ~4 s → fluido (recontato depois) | Massa branca rendilhada que aparece de repente no ponto de contato (cobre a ponta, estende-se para a esquerda como respingo); SEM trajetória aérea, SEM arco, SEM jato visível em perfil; evento único, sem pulsos adicionais; massa estática 34,08–~37,9 s; só o gotejamento por gravidade muda depois (fio ~40 px a 34,96 s → ~90 px, até o meio do peito, a 35,96 s) | NENHUMA mudança de expressão no onset (olhos semicerrados antes, durante e depois; sem arregalamento, fechamento súbito, sobressalto ou sacudida); única mudança facial é a boca: aberta (pausa) → fechada sobre a ponta | Boca permanece fechada sobre a ponta no perfil até o dissolve de s 38; frontal s 39–46 (fluido por todo o rosto e peito, boca aberta ao redor da ponta, corações); fade s 47–48; vídeo reinicia o loop em s 49 |
| V1 | (nenhum jato em nenhum quadro) | — (clímax elidido) | — | ELIDIDO (terceira gramática): nenhum jato, filete ou gotejamento mostrado; o clímax acontece fora de quadro/no fade; C1 mostra o resultado (fluido já presente no primeiro quadro visível; peça atravessada sobre o rosto, pixelizada, estática; gesto "V" mantido; língua para fora) | C1: ~16 s no mesmo estado posterior (fluido presente, peça estática sobre o rosto, gesto "V" mantido sem variação, língua para fora), sem se levantar, sem limpar o fluido | P-1 (b) permanência — a evidência mais limpa |
| V11 | ~28,5 s (primeiro fio fino ~28,4 s; flash branco 2 em 28,50 s) | ENGAJADA (peça entre os seios, em contato, ciclando; peça baixa no onset) | — (sem retirada; o titjob continua durante o fluido até ~31,75 s) | Fios brancos finos já depositados sobre rosto/pescoço/peito (sem jato aéreo visível, sem trajetória em voo, sem origem visível — nenhum quadro mostra gotas no ar ou um jato saindo da peça); 3 flashes brancos (~27,80 / ~28,50 / ~29,62 s) marcam o evento e os dois engrossamentos; evento único, sem pulsos contáveis | NENHUMA mudança de expressão no onset — e em nenhum estágio: olhos fechados, sobrancelhas e boca idênticos de t=0 ao fim (a única expressão do vídeo) | Titjob continua até ~31,7 s; peça + as duas mãos flutuantes somem juntas por corte (~31,75 s); resíduo congelado ~31,8–38,8 s (fios no rosto/peito, quadro estático); dissolve pontilhado ~39,5–39,9 s; azul sólido ~39,9–40,85 s; reinício (pijama abotoado) ~40,9–41,6 s |
| V10 | ~96,9 s (último limpo 96,83 s; primeiro com fluido 96,92 s; flash branco de quadro inteiro 96,42–96,54 s) | ENGAJADA (boca na peça no quadro do onset; a boca sai em ~0,1 s — em 97,0 s a peça já está fora) | Retirada simultânea ao onset (~0 s; sem pausa prévia — boca engajada até o flash) | Respingo/depósito branco sobre a haste e a base e junto à boca; SEM jato aéreo, SEM arcos, SEM fios em voo; evento único, sem pulsos contáveis (não cresce após ~98 s); sem escorrimento por gravidade | NENHUMA mudança de expressão no onset (olhos fechados + lágrima antes, durante e depois; a lágrima precede o fluido em ~19 s) | Fluido persiste ~96,9–102 s; fade para preto 102,33–104,88 s; peça volta a engajar com resíduo (textura hachurada sobre cabelo/rosto/peça) s 106–112, em grade mais escura; fade ~112–113,25 s; cartões de encerramento |
| V19 | ~4,7 s (fração de branco na caixa boca/queixo ~0,001 até 4,6 s → 0,0044 em 4,7 s → 0,0154 em 5,0 s; primeiro quadro acima de 0,01 é o quadro 301, t=5,02 s) | FORA (peça retirada antes do onset; em t=5,0 s já está fora da boca) | Retirada ~0–0,3 s antes do onset (a peça sai entre 4,7 e 5,0 s) | Fios/filetes brancos ligando a boca à peça retirada + fios ondulados sobre queixo/pescoço; SEM jato aéreo, SEM arcos, SEM gotas em voo, SEM pulsos; persiste e cresce até o fim (fração 0,032 em 6,5–7,0 s) | NENHUMA mudança de expressão no onset (olhos abertos antes, durante e depois; boca aberta antes — ocupada — e depois — língua para fora) | Fluido persiste até o fim do arquivo (6,89 s); sem limpeza, sem fade, sem retorno a neutro |
| V26 | ~4,2 s (crescimento mensurável a partir de f100, t≈4,17 s; primeiro filete fino visível ~f120-130, t≈5,0-5,4 s; jorro grosso f160-166) | ENGAJADA (boca na peça, cabeça parada) | — (sem retirada; a cabeça para em f96-97, t≈4,0 s, ANTES do fluido) | Correntes/filetes brancos que escorrem da boca pelo peito, crescendo gradualmente e monotonicamente (fração de branco 0,021→0,181, ~8,5×); SEM jato aéreo, SEM arcos, SEM gotas em voo, SEM pulsos | NENHUMA mudança de expressão no onset (olhos abertos, leve sorriso antes, durante e depois) | Fluido persiste e cresce até o fim do arquivo (6,92 s); sem limpeza, sem fade, sem retorno a neutro |
| V28 | ~2,4 s (primeiro crescimento em f57, t≈2,38 s) | ENGAJADA (por contexto — os filetes saem da boca em oral; a peça não é visível no quadro) | — (sem retirada visível; a peça não aparece) | Filetes/correntes brancas que escorrem da boca pelo peito em TRÊS ONDAS (f57-80 pico 0,0205 → recesso ~0,0136 → f102-108 pico 0,0323 → platô → f140-147 pico 0,0389 → platô ~0,036); os filetes engrossam em vez de alongar depois de chegarem ao peito (~y220); SEM jato aéreo, SEM arcos, SEM gotas em voo | NENHUMA mudança de expressão no onset (olhos abertos/semicerrados, leve sorriso antes, durante e depois) | Fluido persiste até o fim do arquivo (6,83 s); sem limpeza, sem fade, sem retorno a neutro |

**Correções de onset medidas nesta passada (2026-12-06, a fps nativo):**
V6-B2 ~208,1 s (não ~206 s — quadros de 207,9 s limpos e 208,2 s com
filetes); V6-C1 ~272 s (não ~278 s — quadros de 271 s limpos e 272,0 s com
filetes; C0 passa a ~231–~272 s); V6-C3 ~324,0 s (não ~325 s — 323,8 limpo,
324,0 primeiro filamento); V6-D4 ~387,5 s (não ~389 s — 387,0 limpo, 387,5
primeiros filetes; a peça sai ~389,4 s). A linha D2 da tabela de §2.6.4 dizia
"~364–~370 s, jatos/filetes em arco" — o adendo de §2.6.4 já a corrigia para
~358,6–364,7 s e "não há jato da peça"; a linha foi corrigida para o
escorrimento medido. As linhas B2/C0/C1/C3/D2/D4 foram corrigidas em §2.6.

**[FATO] O estado da peça no onset NÃO determina a gramática do fluido.** Os
dois estados produzem as duas gramáticas: FORA + aéreo (V3 P1/P2 — arcos
espessos; V7 — fios finos; V6-E2 — fios finos) e FORA + depositado (V9 —
massa estática; V4 — filete por gravidade; V8 — filete único por gravidade);
ENGAJADA + depositado (V5 T2/T6, V6-B2, V6-C1/C3, V6-D2/D4 — filetes/
correntes sobre o corpo, sem jato) e ENGAJADA + aéreo (V3 P3/P4 — os mesmos
arcos espessos de P1/P2, com a boca na peça). O jato de V3 não muda de
gramática quando a boca volta à peça: o que muda é só a posição da cabeça
(recuo em P1/P2, reaproximação em P3/P4).

**[FATO] O que separa as gramáticas é a zona de contato (oral vs. traseira),
não o estado da peça.** Nos vídeos orais (V3, V7, V9, V6-E, V10, V19, V26, V28), o fluido aparece
no ponto boca↔ponta; em 3 de 8 há componente aérea (arcos espessos em V3,
fios finos em V7 e V6-E2) — as exceções são V9 (massa estática, sem trajetória
aérea, sem arco, sem jato visível em perfil), V10 (respingo/depósito sobre a
haste e a base, sem trajetória aérea, sem arco), V19 (filetes ligando a boca
à peça retirada, sem trajetória aérea, sem arco), V26 (correntes/filetes
escorrendo da boca pelo peito, crescimento gradual, sem trajetória aérea, sem
arco) e V28 (filetes/correntes em três ondas, sem trajetória aérea, sem arco). Nos vídeos traseiros (V4, V5,
V6-B/C/D, V8, V13, V15), NUNCA há jato aéreo: o fluido é sempre depositado/escorrido
(fio sobre a nádega em V5, filetes sobre o corpo em V6-B/C, correntes da
região genital em V6-D, filete único por gravidade em V4 e V8, filetes sobre a
haste retirada em V13, filetes/gotas sobre a haste exposta e as nádegas em V15) — mesmo quando
a peça é retirada (V4: o filete escorre do sulco dela, não da ponta; o fluido
na ponta é [NÃO CONFIRMÁVEL]; V13: os filetes aparecem na haste já retirada,
~0,5–2,5 s depois da retirada; V15: os filetes aparecem sobre a haste exposta na retirada parcial ~52 s, com a ponta entre as nádegas) e mesmo quando a peça sai durante o evento
(V6-D2/D4: o fluido continua escorrendo da região genital com a peça fora de
quadro).

**[FATO] A reação dela NÃO difere sistematicamente entre dentro e fora.** Não
há "reação ao fluido" como evento próprio em nenhum vídeo: o onset do fluido
não produz mudança de expressão em V7, V9, V6-C1 e V10 (a expressão é a mesma
antes, durante e depois); em V3, o único gesto acoplado ao fluido é o recuo
da cabeça no início de P1 (o primeiro jato) — P2/P3/P4 não têm recuo; em V6-D,
os olhos são acoplados à FASE do ciclo (fechados na fase longa/profunda,
abertos na fase curta/retirada), não ao fluido; em V5, a reação em T2 é um
degrau na escada de marcadores (boca mais aberta, língua) — a mesma escada
que progride com a intensidade acumulada e a magnitude do estímulo, não com o
fluido. As reações que existem vêm DEPOIS do fluido, não nele: V8 estado (g)
(boca e olhos bem abertos de ~43,17 s até ~50 s, após o fim do escorrimento);
V7 duas aberturas amplas breves da boca (~56,3 s e ~60,9–61,2 s, após o
fluido, sem jato novo). **[INTERPRETAÇÃO]** O canal de expressão não deve ser
chaveado pelo evento de fluido; ele é chaveado pela intensidade acumulada
(escada de marcadores de V5), pela fase do ciclo (olhos de V6-D) e pelo regime
de expressão do vídeo (sorriso fixo de V6-C, olhos bem abertos de V3) — o
o fluido é um estado próprio que não dirige o rosto.

**[FATO, segunda passada 2026-12-07 — o tapa do V8 como controle positivo do achado 3]** O rosto **reage** a um estímulo corporal quando ele existe: no V8, o primeiro tapa (contato 18,25 s) produz mudança de expressão **no mesmo quadro do impacto** (blur 19,00 s): boca passa a "o" (estado (b)→(c)) e dois corações rosas surgem no espelho — e a marca do tapa persiste até o fade. O mesmo rosto **não reage** ao onset do fluido (41,67–41,79 s): o estado (e) começa em 41,42 s, antes do fluido, e nenhuma mudança ocorre no onset. O contraste é o controle positivo do achado 3: a ausência de reação ao fluido não é insensibilidade do rosto — é que o fluido não é o gatilho; o tapa é. O tapa **não muda a gramática** do evento do V8 (§1.4.1, tabela): o fluido continua depositado, sem jato aéreo, com a peça oculta — o tapa é um canal de impulso (golpe + resposta do tecido + reação), não um canal de fluido. Detalhes em §2.8.10.

**[FATO] A retirada pode acontecer DURANTE o evento, não só antes dele.**
V6-D2: onset 358,6 s com a peça engajada → peça fora de quadro 360,8–364,0 s
(3,2 s) → flash → fluido some e a ponta reaparece 364,8 s. V6-D4: onset
~387,5 s engajada → peça fora ~389,4 s → corte para preto ~393 s (o evento
é interrompido pelo fim do segmento). Em ambos, o fluido continua escorrendo
da região genital com a peça fora — a origem do fluido é a região de
contato/genital, não a peça ([NÃO OBSERVÁVEL] se é dela ou resíduo da peça —
nenhum quadro mostra um jato com origem visível).

**[FATO, 2026-12-08 — a peça no clímax: pulso e contração das bolas
(V26–V28)]** A hipótese de que a ejaculação tem um pulso visível da haste e
uma contração distinta das bolas **não se confirma nos vídeos**. O que é
medível: **(a)** a haste **não pulsa** — em V26 a largura da haste é
constante 74-76 px durante todo o evento de fluido (f96-166); em V27 as
medidas de diâmetro variam só com a fase do vaivém, sem espessamento
rítmico independente; **(b)** as bolas **balançam com o vaivém** — em V27
(único vídeo com as bolas visíveis) a borda inferior delas desce ~31 px na
retirada e sobe na inserção, travada ao ciclo de 0,6 Hz, sem evento distinto
de subida/aperto e sem encolhimento mensurável; **(c)** em V26 e V28 as bolas
não são visíveis e o pulso é [NÃO OBSERVÁVEL] (V28: a peça nem aparece).
Isto atualiza o changelog de 2026-12-04 ("reação da peça: não observável em
nenhum vídeo"): a reação da peça **é observável agora** (V26/V27) — e o
observável é a **ausência** de pulso e de contração de clímax. Para a ROSE,
isto define: **o pulso da haste e a contração das bolas no clímax NÃO são
comportamentos de referência** — não há um evento de "pulsar + contrair"
para animar; o que há para animar é o **balanço das bolas travado ao
vaivém** (V27) e o **crescimento do fluido** (V26 gradual, V28 em ondas).
O rig da peça recebido (Blender 4.0.2, 2026-12-08) **facilita a contração
das bolas** (osso dedicado `balls.bone`, com vertex group `balls.bone` e
`tight` na malha) — isto é suporte para o balanço/aperto das bolas no
vaivém, não evidência de que as bolas contraem no clímax; e o **pulso não
é facilitado diretamente** (sem shape key de pulso nem osso de pulso; o
modificador WAVE não transfere para o Godot — ver §2.27.6).

**[FATO] Um mesmo evento atravessa os dois estados.** V3: P1/P2 fora (boca
fora, cabeça recuada) → P3/P4 engajada (boca na ponta) — o mesmo evento de
6,5 s, com a mesma gramática de arcos, muda de estado no meio (a boca chega à
peça ~79,0 s, entre P2 e P3). V7: fora na pausa (53,2–55,0 s) → engajada no
quadro do onset (55,07 s, boca em "o" ao redor da ponta, fluido simultâneo ao
recontato). V9: fora no onset (34,08 s, boca aberta fora da peça) → engajada
depois (a boca fecha-se sobre a ponta após o fluido). O estado da peça é,
portanto, uma variável que muda DENTRO do evento — não um atributo do evento.

**[INTERPRETAÇÃO] A máquina de estados do clímax tem dois caminhos de
entrada, não um.** (i) **Caminho fora (pausa → fluido → resíduo):** pausa de
contato interrompido (V7 ~1,8 s; V9 ~4 s; V8 ~5 s; V3 ~8 s em forma longa) →
fluido (aéreo em oral, filete por gravidade em traseira) → resíduo
persistente. (ii) **Caminho dentro (fluido como estado do loop):** o fluido
aparece, persiste, limpa e reaparece sem pausa, sem retirada e sem parar o
contato (V5 — o fluido é estado do loop, sem clímax delimitável; V6-B2,
V6-C1/C3 — limpeza sem parada do contato; V6-D2/D4 — com a retirada no meio
do evento e o retorno marcado por flash). V6-E2 é o caso sem pausa no caminho
fora: o fluido aparece durante o regime de lambidas (ponta junto à boca, sem
inserção), sem pausa pré-fluido — a pausa não é universal nem no caminho
fora. V1 é a terceira gramática: **elidido** — o clímax acontece fora de
quadro/no fade e o fluido aparece como estado já presente no close
pós-clímax (C1), sem onset mostrado.

**[FATO] O V11 acrescenta uma terceira zona de contato e confirma os achados
(2026-12-06, §2.11).** A zona do V11 é **seios/rosto (titjob)** — nem oral
nem traseira: ENGAJADA + depositado (fios já sobre a pele, sem jato aéreo,
sem trajetória visível). Isso **estende o achado 2**: a componente aérea só
existe na zona oral (3 de 5 eventos orais); a zona traseira nunca tem aéreo;
a zona de seios/rosto também nunca tem aéreo — depósito em traseira E em
seios/rosto. O achado 3 fica **confirmado na forma mais forte**: no V11 não
é só o onset que não muda o rosto — nada muda o rosto em nenhum estágio (uma
única expressão fixa do início ao fim). O achado 4 ganha um **terceiro padrão
de saída**: sem retirada antes nem durante o evento — a peça segue engajada e
cicando ~3,3 s após o onset, e a peça + as mãos saem juntas por corte
depois (~31,75 s), sem fade. O achado 5 não muda (o V11 não atravessa
estados — a peça fica engajada o evento inteiro). Dispositivo novo: o
**flash branco como marcador de clímax** — 3 flashes (~27,80 / ~28,50 /
~29,62 s) marcando o onset e os dois engrossamentos do fluido, sem mudança de
ritmo, de expressão ou de enquadramento (em V6-D o flash marcava o retorno
da peça; aqui os flashes marcam o onset e os engrossamentos). O V11 é um
caso do **caminho dentro** (fluido como estado do loop, contato contínuo),
com a saída por corte após o fluido em vez de flash de retorno.

**[FATO] O V10 é o 18º evento com onset (19ª linha da tabela, contando o
elidido V1) e confirma os achados (2026-12-06, §2.10).** É oral, ENGAJADA no
onset (a boca sai em ~0,1 s) + depositado (respingo sobre a haste e a base,
sem aéreo) — o segundo caso oral sem componente aérea (junto com V9), o que
move o achado 2 de "3 de 4" para "3 de 5" eventos orais com aéreo. O achado 3
fica confirmado: nenhuma mudança de expressão no onset (olhos fechados +
lágrima antes, durante e depois — a lágrima precede o fluido em ~19 s). O
achado 4 ganha um **quarto padrão de saída**: retirada **simultânea ao onset**
(~0 s, sem pausa prévia) — nem antes, após pausa (V7/V9/V8/V4), nem ~2 s
depois do onset (V6-D2/D4), nem ausente (V11). O achado 5 fica confirmado: o
evento atravessa os dois estados (engajada no onset → fora durante o fluido
→ engajada de novo com resíduo em ~106–112 s). O V10 é um caso do **caminho
fora sem pausa** (como V6-E2, mas com retirada em vez de lambidas): flash →
fluido simultâneo à saída → resíduo → reengaje. Dispositivos novos: os
**cartões de diálogo como máquina de estados** ("sessão de teste" com
resultado inconclusivo e continuação marcada) e a **escada por tamanho no
oral** (peça pequena → peça grande, com o ritmo dobrando de ~0,63 Hz para
~1,3 Hz e a lágrima aparecendo só na peça grande) — o paralelo oral da
escada do V5. O brilho branco no instante da alteração de tamanho é
**não-alvo** (floreio de desenho, categoria P-7 — ver §2.10.6 e V10-C9).

**Implicações para a implementação — P-4 e peça no clímax:**
- **[FATO]** A P-4 (mostrar o jato, referência os arcos da V3) é a gramática
  de FORA-oral — e só ela: arcos balísticos espessos, 4 pulsos (P1/P3 fortes
  ~0,95 s; P2/P4 curtos ~0,4–0,5 s), ~2,8 s de jato efetivo em 6,5 s de
  evento, origem na ponta abaixo do quadro, alcance até rosto/cabelo/laço,
  intervalos sem jato de ~0,8–1,95 s entre pulsos, acúmulo persistente sem
  escorrimento depois.
- **[FATO]** A gramática de DENTRO (V5/V6-B/C/D) é outra implementação, sem
  jato: o fluido aparece sobre o corpo como filetes/correntes depositadas
  (fio fino sobre a nádega em V5-T2; filetes sobre ventre/pernas/nádegas em
  V6-B2/C1/C3; correntes da região genital sobre as coxas internas em
  V6-D2/D4), com ciclo próprio aparecer → persistir → limpar → reaparecer,
  sem parar o contato; em V6-D2/D4, a peça sai durante o evento e volta após
  um flash.
- **[HIPÓTESE]** O jato (P-4) e a peça no clímax são decisões independentes:
  V3 P3/P4 mostram os arcos continuando com a boca na peça — o jato não
  exige a peça fora. O que cada opção da peça no clímax precisaria reproduzir:
  - **Retirar:** pausa de contato interrompido (1,8–5 s; ~8 s em forma
    longa) + fluido aéreo em oral (arcos espessos V3 / fios finos V7, V6-E2)
    ou filete por gravidade em traseira (V4: retirada total ≤0,05 s → filete
    0,3–0,45 s depois; V8: pausa de peça oculta ~5 s → filete único ~1,3 s)
    + resíduo persistente sem limpeza imediata. Referências: V3 P1/P2, V7,
    V9, V8, V4, V6-E2.
  - **Manter engajada:** fluido como estado do loop (aparecer/persistir/
    limpar/reaparecer sem parar o contato) + gramática depositada em traseira
    (sem jato) + arcos que continuam em oral mesmo com a boca na peça (V3
    P3/P4) + retirada no meio do evento com retorno marcado por flash
    (V6-D2/D4). Referências: V5, V6-B2, V6-C1/C3, V6-D2/D4, V3 P3/P4.
  - **Elidir (terceira opção):** fade/corte no clímax e fluido já presente
    como estado no plano seguinte, sem onset mostrado (V1 C1) — coerente com
    o corte N2 e com o uso de fade/corte como dispositivo de transição
    (V1-C7).
- **[FATO]** A gramática do V11 (titjob) é um **terceiro depósito**, distinto
  da P-4 e do depósito traseiro: fios já sobre a pele (rosto/pescoço/peito),
  sem jato aéreo, sem trajetória visível, com 3 flashes brancos marcando o
  onset e os engrossamentos; o contato continua ~3,3 s após o onset e a peça
  + as mãos saem juntas por corte; o resíduo fica congelado ~7 s. Não é
  P-4 (não há jato) e não é o depósito traseiro (a zona é seios/rosto).
- **[FATO]** A gramática do V10 (oral) é um **quarto depósito**, distinto da
  P-4, do depósito traseiro e do depósito do V11: respingo branco sobre a
  haste e a base e junto à boca, sem jato aéreo, sem arco, sem trajetória em
  voo, evento único sem pulsos contáveis; a boca sai no onset (~0,1 s), o
  fluido persiste ~5 s, fade, e a peça volta a engajar com resíduo (textura
  hachurada) em grade mais escura. Não é P-4 (não há jato) e não é o depósito
  traseiro (a zona é oral).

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
V7/V8/V9 (e, em forma longa, de V3 — P1, 63–71 s). **V10 também não tem
pausa** (2026-12-06, §2.10): boca engajada até o flash ~96,4 s, fluido
~96,9 s simultâneo à saída da boca — como V6-E2, é um caso sem pausa do
caminho fora.
**[FATO]** Durante a pausa, um contato secundário contínuo mantém a
continuidade da cena: a pegada da mão na peça (V7 — com a ressalva de que a
mão está **fora de quadro durante a batida** 53,2–55,0 s, de modo que a
continuidade da pegada nesse intervalo é [NÃO OBSERVÁVEL]), a mão do
parceiro na cabeça + saliva (V9); em V8, sem mão **na pausa**, a oscilação lenta residual
do quadril cumpre esse papel (o "quadril mantido" de 1 fps é, a 24 fps, uma
oscilação lenta que continua) — os tapas do V8 são em 18–20 s, fora da pausa (§2.8.10).

### 1.6 Retirada como evento de estado

**[FATO]** A retirada completa da peça é uma transição de estado explícita,
não um instante do ciclo. V4 (**22,95–23,00 s**, ≤0,05 s — 1 quadro a 20 fps):
peça + mãos do parceiro somem juntas (as mãos saem durante a retirada,
~23,4–23,8 s, não em E3); estado posterior próprio (escorrimento/resíduo,
~24–27 s). Em V5, a perda de contato só ocorre por corte para o insert da
régua (edição, não física). Em V6, há **uma** retirada total dentro de um
segmento: V6-D, peça fora de quadro **360,8–364,0 s** durante o escorrimento
do fluido, com retorno imediato ao ciclo em ~364,8 s (sem reaproximação
lenta). Em V10, a retirada é **simultânea ao onset** (~96,9 s, sem pausa
prévia): a boca sai da peça no quadro em que o fluido aparece, e a peça
volta a engajar ~9 s depois (~106 s), com resíduo — a única retirada com
retorno após o fluido fora de V6-D. **Nenhum vídeo mostra a personagem reagindo à perda de contato** (não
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
nenhum dos 9 vídeos originais. Em V1/V2, a respiração está sobreposta ao ciclo de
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

**[FATO, segunda passada 2026-12-06 — a transição prone→chair NÃO está neste
vídeo.]** Não há **nenhuma pose prone** e **nenhuma cadeira** em V1, em nenhum
quadro dos 136,9 s (varredura completa a cada 3 s + verificação quadro a
quadro a 60 fps nas fronteiras). A está em pé curvada (`stand_lean`) em F/R
(0–58 s), em pé ereta no abraço (E1, 60–107,6 s) e reclinada no close (C1,
109–125,4 s). As únicas mudanças de pose são escondidas por fades para preto
e acontecem **inteiras dentro do preto** — nenhum movimento corporal, nenhuma
transferência de peso e nenhum engajamento de peça é visível durante elas:
(a) T5, fade-out a partir de ~58,2 s, preto total 58,9–59,3 s, fade-in até
~59,9 s: `stand_lean` (tronco ~45–70°, mãos entrelaçadas entre os joelhos) →
abraço frontal (A ereta, encostada, braços ao lado, mãos abertas e relaxadas;
B passa de trás de A para a frente dela; o pano some); (b) T6, fade-out a
partir de ~107,1 s, preto total 107,6–108,6 s, fade-in até ~109,2 s: abraço →
close reclinado (A com o tronco inclinado para trás, cabeça para trás, peça
atravessada sobre o rosto, fluido já presente). Os cortes duros (9,2 / 31,2 /
45,6 / 54,3 s) mudam só o enquadramento (frontal↔traseira), não a pose. A
origem provável do rótulo "prone→chair": as vistas traseiras (R1/R2, close
das nádegas) lidas como "prone" — mas A está **em pé** nelas — e o close
reclinado C1 lido como "chair" — mas **nenhuma cadeira é visível** e o apoio
de C1 não é resolvível no enquadramento (ver §2.1.6). **Consequência:** a
transição prone→chair é **decisão de produto, não reprodução de vídeo** — o
planejador de transições não tem referência corporal nela; os endpoints prone
(D1) e `chair_lean` (N3) são poses de produto, e a sequência de waypoints
entre elas deve ser desenhada por critério de produto. O que V1 **demonstra**
e é utilizável: (i) mudanças de pose escondidas por fade/corte — o produto
pode usar fade/corte como dispositivo de transição (coerente com V1-C7);
(ii) as mãos soltam e vão para neutro na troca de pose (entrelaçadas entre
os joelhos → braços ao lado, mãos abertas e relaxadas); (iii) o papel de B
muda no fade (observadora atrás → agente ativa na frente). Para a N3, a
referência de cadeira **não** é V1 — é V2 ("Inclinada sobre cadeira").

**[FATO, resolvido 2026-12-06]** Os dois picos de diferença entre quadros
sem mudança de enquadramento: (a) **40,6 s (F2):** deslocamento de poucos px
do tronco dentro da oscilação do loop (o tronco desce/sobe com o ciclo do
quadril entre 40,5 e 40,7 s), sem mudança de pose, enquadramento ou estado —
é a fase de velocidade máxima da oscilação, não um evento escondido; (b)
**94,0 s (E1):** variação de desenho do loop — o mamilo de A muda de forma
(círculo → oval vertical) entre 93,9 e 94,1 s, um coraçãozinho vermelho do
grafite "I love" aparece no topo do quadro, e o enquadramento treme poucos
px — sem mudança de pose, pegada ou estado. Ambos eram artefatos de leitura,
não eventos.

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
- **[FATO, segunda passada 2026-12-06]** A peça **não atravessa nenhuma
  transição engajada**: em F/R ela está engajada por trás (R1/R2) ou fora de
  quadro (F1–F3, POV traseiro); some no fade T5 e **não aparece em E1**
  (o abraço é corpo↔corpo, sem peça visível em 60–107,6 s); reaparece em C1
  já em outro contato — oral, atravessada sobre o rosto, pixelizada e
  estática. Não há quadro de desengajamento, reaproximação ou transferência
  de contato: a peça sai de quadro num fade e volta noutro, em outro regime.
  As mãos de A mudam de estado no mesmo fade (entrelaçadas entre os joelhos
  → braços ao lado, mãos abertas e relaxadas); as mãos de B mudam de objeto
  (pano junto à própria boca → quadril/abdômen de A → canto superior direito
  do quadro em C1, com a perna/pé de B à direita).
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

- **[FATO, segunda passada 2026-12-06]** Postura de A em C1: **reclinada** —
  tronco inclinado para trás (~30–45° da vertical, [ESTIMATIVA]), cabeça para
  trás, uma coxa visível na base do quadro (com a faixa preta), perna/pé de B
  em pé à direita do quadro. A se apoia numa superfície escura à esquerda/
  atrás, mas o enquadramento é um close de rosto/tronco: **o apoio não é
  visível e não é resolvível** — não é uma cadeira identificável, nem cama,
  nem parede confirmada; **[NÃO OBSERVÁVEL]** o que sustenta A em C1. C1
  **não** é referência de configuração sentada (`chair`/`chair_lean`): não há
  assento, encosto ou apoio de pelve visível. O que C1 referencia, e com
  força, é **P-1 (b) permanência**: A fica ~16 s no mesmo estado posterior
  (fluido presente, peça estática sobre o rosto, gesto "V" mantido sem
  variação, língua para fora), sem se levantar, sem limpar o fluido, sem
  retorno — a única evolução é o filete do queixo crescendo. O brilho médio
  de C1 (~132) é maior que o de E1 (~102): é um plano mais claro e próximo,
  não só outro ângulo.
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
- **[FATO, segunda passada 2026-12-06 — fades medidos por brilho médio a 60
  fps]** T5: fade-out a partir de ~58,2 s (brilho 102 → 85 em 58,3 s, 38 em
  58,5 s, 25 em 58,7 s), **preto total 58,9–59,3 s** (brilho 2,0), fade-in
  59,5–59,9 s (25 → 56 → 101), E1 totalmente visível a 59,9 s. T6: fade-out
  a partir de ~107,1 s (103 → 56 em 107,2 s, 39 em 107,4 s), **preto total
  107,6–108,6 s** (brilho 2,0), fade-in 108,8–109,2 s (49 → 72 → 109), C1
  totalmente visível a ~109,2 s. As duas mudanças de pose acontecem inteiras
  dentro do preto — a duração visível de cada transição corporal é zero
  quadros.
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
· **Duração:** 27,4 s · **Resolução:** 800×590 @ 20 fps · **Sem áudio** · **Autoria visível:** não-PeachyPop34 (pixel-art, sem marca; confirmado por Lucas em 2026-12-06).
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

**[FATO, adendo 2026-12-06]** A peça **cresce entre os inserts da régua**,
medida contra a própria régua (o mesmo objeto nos três inserts, o que controla
o enquadramento): R0 a ponta alcança ~40% do comprimento visível da régua;
R1 ~65%; R2 ~100% (a ponta chega ao topo da régua). A reação dela escala
junto, em cada insert: R0 surpresa (olhos bem abertos, boca em "o", rubor
leve); R1 olhos semicerrados, língua para fora, rubor mais forte (corações
aparecem no loop seguinte, ~33 s); R2 olhos semicerrados/embaçados, língua
para fora, rubor forte, **gotas de suor no rosto/cabelo**. Nos loops traseiros
a escalada é a mesma: T1 contato seco sem fluido → T2 fluido presente → T3
intensidade alta (corações) → T4 fluido pesado → T5 exaustão (suor, sopro) →
T6 grade rosa + fluido de volta. O vídeo é uma comparação controlada: mesma
personagem, mesma pose (`rear`), mesmo ritmo; só o tamanho da peça muda — e
a reação escala com ele. Grossura medida em §2.5.11: a haste cresce ~2,0× e a glande ~2,4× entre R0 e R2 (contra a régua) — o "tamanho" tem duas dimensões.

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
- **[INTERPRETAÇÃO, refinamento 2026-12-06]** A escada de marcadores não é
  só função do tempo: o driver é a **magnitude do estímulo** (tamanho/
  engajamento da peça), não o tempo decorrido. V5 é a evidência mais limpa
  disso — mesma personagem, mesma pose, mesmo ritmo, e a reação escala com o
  tamanho medido pela régua (R0 ~40% → R1 ~65% → R2 ~100%). Para a ROSE, o
  canal expressão↔intensidade deve receber a magnitude do estímulo como
  entrada, não só o tempo em estado: a mesma pose, com engajamento maior,
  produz estágios mais altos da escada. [Adendo 2026-12-06, §2.5.11] A magnitude é bidimensional (comprimento + grossura): as duas crescem juntas R0→R1 e o comprimento lidera R1→R2; o canal deve receber as duas dimensões, não só o comprimento. E a "resistência" da grossura não aparece como avanço mais lento no ciclo (avanço ≈ retirada em T1 e T3) — aparece como encaixe: a peça grossa mantém a fenda aberta e visível, a fina some.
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
- **[FATO, resolvido 2026-12-06 — série quadro a quadro a 30 fps, 840 quadros em 4 janelas]** Frequência/amplitude do quadril ao longo de T1→T6 (confirma G16): T1 período ~1,00 s, amplitude vertical aparente 13,4% da altura do quadro (p5–p95); T3 período ~1,25 s, amplitude 22,0%; T2 quadril parado (desvio-padrão 2,2 px na posição comum — piso de ruído da medida); T6 deriva lenta sem ciclo. **Alternância esquerda/direita — medida, não anti-fase:** o topo da nádega esquerda e da direita movem-se **juntos** (correlação +0,98–1,00, atraso 0 quadros em todas as janelas) — **não há oscilação vertical em anti-fase**. O que alterna é a **inclinação (rolamento) da massa**: o contorno superior é inclinado ~3–5° (lado direito mais baixo) como traço estático, presente em todas as janelas inclusive no controle parado (diferencial médio −15 a −23 px em meia-resolução, robusto ao deslocamento das bandas de medida); em T3 a inclinação **modula com o ciclo e inverte de sinal nos extremos** (diferencial p5–p95 −48..+6 px em meia-resolução; extremos −106 px em t=44,67 s e +48 px em t=44,97 s, confirmados visualmente — a massa balança de um lado para o outro), máxima na retirada (diferencial ≈ −32 px) e mínima na aproximação (≈ −7 px), correlação −0,47 com a velocidade vertical do quadril. Em T1 a inclinação é praticamente estática (sem dependência de fase); em T6 a modulação é fraca. **Balanço lateral:** o centro da massa oscila ±~16 px em meia-resolução (~1,5% da largura do quadro) na frequência do ciclo (T1 1,00 Hz, T3 0,80 Hz), ~2× o piso de ruído do controle. **Squash/stretch:** a razão de aspecto da massa visível varia sistematicamente com a fase do ciclo — ~1,6 com o quadril mais afastado, ~1,1 com o quadril mais próximo (variação de ~30%), com a largura quase constante (±10%) e a altura visível variando ~80%: **alongamento vertical na aproximação, arredondamento no afastamento**. (Ruído por quadro na largura ±80 px, por filetes de fluido — as médias perto/longe usam 75 quadros cada.) **[INTERPRETAÇÃO]** Para a ROSE, o alvo de `rear` é: (i) avanço/recuo do quadril (já conhecido, G16); (ii) **rolamento da pelve** de ~3–5° estático + balanço travado ao ciclo que inverte a inclinação nos extremos no regime de alta intensidade (T3); (iii) balanço lateral de ~1,5% da largura; (iv) **alongamento vertical de ~30% na aproximação** — não duas alturas de nádega independentes. A leitura "uma sobe enquanto a outra desce" é o balanço, não anti-fase vertical. A distinção entre alongamento vertical (desenho) e pitch da pelve (3D) não é resolvível numa única vista 2D. O rolamento **não** é o driver da oscilação lenta do `rear` (é travado ao ciclo, não lento) — o driver lento continua sem correspondente nos vídeos.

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
- **[FATO, 2026-12-06 — crops de rosto em T3 comparados quadro a quadro]** A face **não acompanha** o ciclo do quadril nem o balanço: o rosto é o mesmo estágio de expressão com o quadril mais próximo (t=41,13 s) e mais afastado (t=42,83 s), e o mesmo nos extremos de inclinação (t=44,67 s vs t=44,97 s) — olhos semicerrados voltados para a câmera, boca aberta, língua para fora, rubor forte. **Não há reação por lado** (ela não reage diferente quando a esquerda vs. a direita está mais alta) **nem reação por fase** (aproximação vs. retirada). O driver da reação é a **intensidade acumulada** (a escada de marcadores) e a **magnitude do estímulo** (o tamanho da peça, §2.5.2) — não o movimento. O canal expressão↔intensidade não ganha um segundo driver no ciclo: o ciclo e o balanço são canal corporal; a face é canal cumulativo separado.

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
  (i) oscilação do quadril (contato) — que passa a incluir o **rolamento
  (balanço) da pelve e o alongamento vertical** medidos em 2026-12-06
  (§2.5.4: rolamento ~3–5° + inversão de inclinação nos extremos em T3,
  balanço lateral ~1,5% da largura, aspecto 1,6→1,1 na aproximação); (ii)
  cabeça/olhar fixo na câmera (desacoplado); (iii) expressão em estágios
  cumulativos. Se qualquer um dos três for acoplado aos outros dois, a cena
  quebra (é o que a análise existente já aponta para o yaw cervical — aqui
  acrescenta-se o desacoplamento da expressão). O rolamento pertence ao canal
  (i), não é um quarto canal: a face não reage ao ciclo nem ao lado (§2.5.5).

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

Série temporal da pelve em `rear` (alvo medido, G16 2026-12-05): trem de impulsos irregulares, não senoide única — espaçamento entre impulsos 0,5–1,4 s conforme o trecho; amplitude vertical aparente 13–30% da altura do quadro por ciclo (V5 T1 12,7%, T3 21,1%; V8 27–30%); largura aparente 7–20%; regimes de pausa (quadril parado, V5 T2) e de deriva lenta (~10 s por excursão, V5 T5/T6; V8 pausa sem periodicidade). O "driver da oscilação lenta do rear" não tem correspondente periódico lento nos vídeos. Adendo 2026-12-06 (alternância): a pelve carrega ainda um rolamento ~3–5° (direita mais baixa) + balanço travado ao ciclo que inverte a inclinação nos extremos em T3, balanço lateral ~1,5% da largura e alongamento vertical ~30% na aproximação — **sem** anti-fase vertical das nádegas; o rolamento é travado ao ciclo, não é o driver lento.
| V5-C10 | Acoplamento quadril↔peça | Quadril avança/recua em fase com o comprimento visível da peça; cabeça fora de fase por desenho (fixa na câmera) | Série pelve z × comprimento visível da peça; atraso <0,2 s |
| V5-C8 | Câmera como ação do parceiro | Push-ins/wipe acoplados à intensidade, sem mudança de pose | Teste de câmera: push-in no loop, pose idêntica |
| V5-C11 | Rolamento da pelve em `rear` | Inclinação do contorno superior ~3–5° (direita mais baixa) + balanço travado ao ciclo que inverte a inclinação nos extremos em T3; balanço lateral ~1,5% da largura; **sem** anti-fase vertical das nádegas | Série quadro a quadro a 30 fps (2026-12-06): correlação esquerda×direita +0,98–1,00, atraso 0; diferencial T3 p5–p95 −48..+6 px (meia-res.) |
| V5-C12 | Squash/stretch do quadril em `rear` | Razão de aspecto da massa visível ~1,6 (afastado) → ~1,1 (próximo), largura quase constante (±10%), altura visível +80% | Série quadro a quadro a 30 fps (2026-12-06): aspecto perto/longe T1 1,14/1,57, T3 1,07/1,60 |

#### 2.5.10 Proporções da personagem — alvos para o reshape (pós-R7)

**Método [FATO, 2026-12-06]:** quadros a 30 fps, resolução nativa 2200×2200, medidos por coordenadas normalizadas (0–1000) com grounding visual: loop traseiro T1 (t=8/10/12/14 s), T3 (t=38/40/42/44 s), T6 (t=80/82 s); inserts da régua R0 (t=1,5 s), R1 (t=30 s), R2 (t=65,5 s). Razões formadas dentro de um mesmo quadro. Largura do quadril estável entre janelas: 642 (T1), 661 (T3), 646 (T6) — média ~650, ±1,5%.

**Regra de classificação (restrição do dono, 2026-12-06):** os alvos do reshape são proporções **intrínsecas do corpo** (independentes de pose) — têm que fazer sentido em todas as poses (prone, chair, stand_lean, oral etc.), não só no `rear` do V5. Uma razão só é alvo se os dois termos forem medidos na mesma profundidade e sem encurtamento pela pose (larguras esquerda–direita no plano frontal são invariantes ao pitch da pelve/tronco; alturas e profundidades na vista traseira misturam altura e profundidade pelo pitch ~45° + squash/stretch do ciclo). Razões que dependem da pose são registradas como **dependentes de pose** e **não** são alvo — ou com a correção explícita. O que não desambigua é [NÃO OBSERVÁVEL].

**Tabela A — Razões intrínsecas (alvos do reshape):**

| # | Razão | V5 (medido) | BUBUROSTO (baseline) | Delta | Classe |
|---|---|---|---|---|---|
| P-1 | Cada nádega / largura do quadril | 0,50 / 0,50 (esq./dir., média T1/T3/T6; simétrica dentro do ruído) | 0,39 (AABB pele, sonda R5, n=72) / 0,415 (elipsóide do código) | **+20–28%** (alargar cada nádega em relação ao quadril) | Intrínseca |
| P-2 | Separação entre centros das nádegas / largura do quadril | 0,50 (T1/T3/T6) | 0,585 (código) / 0,66 (AABB) | **−15–24%** (centros mais próximos; mesma mudança que P-1, outra expressão) | Intrínseca |
| P-3 | Largura de cada seio / separação entre centros dos seios | 1,00 (R0 e R1) | 0,88 (AABB pele, sonda R5) | **+14%** (seios relativamente mais largos/próximos; encontram-se na linha média, sem vão) | Intrínseca |
| P-4 | Altura / largura de cada seio | 1,24–1,54 (central ~1,4; R0 1,24, R1 ~1,5) | 0,82 (AABB pele, média esq./dir.) | **+50–90%** (central ~+70%: seios mais altos em relação à largura) | Intrínseca |
| P-5 | Largura do rosto / largura dos ombros | 0,48 (R0 e R1 idênticos) | — sem baseline autorada | — medir na malha antes do reshape | Intrínseca |
| P-6 | Largura do cabelo / largura dos ombros | 1,39–1,50 (média ~1,45) | — sem baseline autorada | — medir na malha antes do reshape | Intrínseca |
| P-7 | Largura do cabelo / largura do rosto | 2,9–3,1 (média ~3,0) | — sem baseline autorada | — medir na malha antes do reshape | Intrínseca |
| P-8 | Envergadura dos seios (total) / largura dos ombros | 0,65 (R0 e R1) | — sem baseline autorada (ombros) | — medir na malha antes do reshape | Intrínseca |
| P-9 | Cada seio / largura dos ombros | 0,32 (R0 e R1) | — sem baseline autorada (ombros) | — medir na malha antes do reshape | Intrínseca |
| P-10 | Envergadura dos óculos / largura do rosto | 1,14 (R0; medida única) | — acessório, não geometria | — alvo visual (óculos mais largos que o rosto) | Intrínseca (visual) |

Notas da Tabela A: P-1/P-2 — no V5 as nádegas encontram-se na linha média (a fenda é uma linha, sem vão); a baseline da BUBUROSTO vem da amostra fina da sonda R5 (n=72) e do elipsóide do código — ambas subestimam a largura real da pele (o resto da nádega tem peso dominante nas coxas), então o delta verdadeiro fica no extremo inferior da faixa ou menor; firmar com medição da malha inteira antes do reshape. P-3 — a separação de centros do elipsóide do código (±38,9 mm → 77,8 mm; largura/separação 1,39) diverge da AABB da sonda (124 mm; 0,88); a referência para a forma visível é a AABB da sonda (nota da sonda R5) e o elipsóide é o volume de contato — o delta usa a sonda. P-4 — a divergência R0/R1 (1,24 vs ~1,5) é variação de desenho + enquadramento; a faixa é o valor honesto. P-5–P-9 — não há números autorados para rosto/ombros/cabelo em `contact_query.gd` (os volumes do envelope são calculados em runtime em `body_envelope.gd`); a malha tem que ser medida antes do reshape para calcular o delta. **Confirmação independente — V15 (2026-12-07):** cada nádega 0,46–0,51 da largura das nádegas (quadro mais frontal, t=2 s: 0,51/0,49), por um criador diferente (WutBoi, toon Blender) — confirma P-1 (0,50) fora do PeachyPop34. Ressalva: câmera baixa e próxima amplia as nádegas; a medida é a largura aparente na banda y 0,45–0,85 (ver §2.15.1).

**Tabela B — Medidas dependentes de pose (registradas, NÃO são alvo):**

| # | Razão (aparente) | Valor medido | Por que depende da pose | Correção / status |
|---|---|---|---|---|
| Q-1 | Cintura / quadril (vista traseira) | 0,51 (T1) – 0,63 (T3); cintura = ponto mais estreito da camisa (justa, proxy da cintura) | A cintura está mais longe da câmera POV que o quadril (a perspectiva a encolhe); a camisa tem dobras e o ponto mais estreito muda com a fase | Verdadeira > aparente; intrínseca **[NÃO OBSERVÁVEL]** no V5 (nenhuma vista com cintura e quadril na mesma profundidade; os inserts cortam a cintura). [ESTIMATIVA] com premissa (câmera ~0,5–1,0 m atrás do quadril): ~0,6–0,8 — premissa, não medida. |
| Q-2 | Aspecto da massa do quadril (largura/altura, vista traseira) | 1,72–1,77 (T1/T3; T6 1,89 com a base cortada pelo quadro) | A altura aparente mistura altura e profundidade pelo pitch ~45° + squash/stretch do ciclo (altura visível +80%, §2.5.4/V5-C12) | Não é alvo. Altura intrínseca e profundidade intrínseca das nádegas: **[NÃO OBSERVÁVEL]** na vista traseira sozinhas. |
| Q-3 | Largura do cabelo / largura do quadril (vista traseira) | 0,98 (T1) | A cabeça está mais longe da câmera que o quadril (a perspectiva a encolhe) | Não é alvo; a versão intrínseca é P-6 (cabelo/ombros, inserts frontais, mesma profundidade). |
| Q-4 | Largura das costas (ombros) / largura do quadril (vista traseira) | 0,57 (T1) | Ombros mais longe que o quadril (perspectiva) — é um limite inferior do verdadeiro ombro/quadril | Não é alvo; quadril/ombros intrínseco: **[NÃO OBSERVÁVEL]** no V5 (quadril e ombros nunca na mesma profundidade no mesmo quadro). |

**[INTERPRETAÇÃO] — o que o delta das nádegas NÃO é:** assumindo pitch ~45°, a altura aparente da massa ≈ 0,707×(altura + profundidade) por nádega; na escala da largura, (altura+profundidade)/largura ≈ 1,59 no V5 vs 1,63–1,67 na BUBUROSTO (AABB/elipsóide) — compatível dentro do ruído. Ou seja, o delta das nádegas é **principalmente largura** (P-1/P-2), não altura/profundidade. Premissas: pitch 45° [ESTIMATIVA], altura do bbox como mistura altura+profundidade, fase média. Não é alvo; é checagem de consistência.

**[NÃO OBSERVÁVEL] no V5 (não estimar):** largura das coxas (cortadas pela borda do quadro no loop traseiro e nos inserts, sempre); comprimento das pernas (nunca totalmente visível — a perna da BUBUROSTO, 0,846 m, não tem contraparte no V5); comprimento do tronco, ombro→quadril ao longo do corpo (encurtado pelo pitch ~45° na vista traseira; os inserts cortam a cintura/quadril); braços, comprimento/largura (dobrados à frente do tronco, fora de quadro no loop traseiro; nos inserts só antebraços/mãos segurando a régua); profundidade (projeção) dos seios (vista frontal — a profundidade é ao longo da direção de visão); profundidade (projeção) das nádegas (vista traseira — idem); cintura/quadril intrínseco (Q-1), altura intrínseca das nádegas (Q-2), quadril/ombros intrínseco (Q-4), tamanho da cabeça em relação ao corpo (cabeça/quadril — nunca na mesma profundidade; o substituto intrínseco é rosto/ombros, P-5). Baselines da BUBUROSTO para cintura, ombros, cabeça, cabelo e pernas: não há números autorados em `contact_query.gd` — **medir na malha antes do reshape** para firmar os deltas de P-5–P-9 e o Q-1.

**Traços visuais (direção, não geometria):** cabelo castanho volumoso, ~3× a largura do rosto (P-7), ~1,4–1,5× os ombros (P-6), até os ombros/parte superior das costas, com ondas/cachos nas pontas e uma mecha longa caindo ao lado do rosto até o ombro. Óculos redondos, grandes, mais largos que o rosto (P-10, 1,14×), armação fina escura, assentados baixos no nariz. Brincos de cereja: duas cerejas vermelhas + uma folha verde por orelha, pendem até ~a altura da mandíbula; visíveis nos inserts e no look-back. Camisa branca justa (segue a cintura, com dobras), manga longa; nos inserts é um jaleco aberto sobre top azul-marinho justo; no loop traseiro as costas são brancas e justas, barra logo acima do quadril. Unhas com esmalte vermelho (mão segurando a régua nos inserts).

**Exclusões e limites:** R2 (t=65,5 s) não entra nas razões — o enquadramento corta a cabeça e o ombro direito (bbox encosta na borda do quadro) e o corpo está virado; as larguras de R2 não são comparáveis às de R0/R1. R0 e R1 concordam em todas as razões frontais (rosto/ombros 0,48 nos dois; seios/ombros 0,65 nos dois). A largura do quadril é estável entre fases (±1,5%) e janelas; a altura da massa varia com a fase (squash/stretch, §2.5.4) — por isso só a largura entra como alvo. O reshape será validado na suíte postural inteira (todas as poses), não só no `rear` — os alvos acima são do corpo; as medidas Q-1–Q-4 são aparência de pose e não entram como alvo.

#### Regra de não-clipping — etapa do reshape (decidido pelo dono, 2026-12-07)

**[DECIDIDO] Na etapa do reshape, todos os clippings devem ser exterminados.** Nenhuma parte da peça atravessa a pele em nenhum momento, em nenhuma pose. A regra é "sem clipping, nunca" — e o comportamento que substitui o clipping é o corpo/peça se adaptando, não a penetração:

- **Traseira (nádegas → vagina):** a peça que antes faria clipping na nádega **escorrega naturalmente na pele da nádega até a vagina e recentraliza em algum momento, sem nenhum clipping**. O contato com a pele empurra a peça ao longo da superfície (deslizamento tangencial) em direção à abertura, e ela se alinha/entra quando chega lá — nunca atravessa a pele. Isto resolve o item 8 (clipping de ~28–31 mm na entrada vaginal, por não haver abertura modelada na malha) como parte do trabalho de malha + contato do reshape.
- **Oral (boca/garganta):** quando a peça iria fazer clipping numa boca que não abre, **a boca abre exatamente no tamanho da peça** (a abertura da boca é dirigida pela grossura da peça, até a abertura máxima da boca). **Ou, se a peça for muito grande, ela simplesmente não penetra na garganta inteiramente** — a profundidade de inserção é limitada pela capacidade da boca/garganta (a peça para onde não cabe, em vez de atravessar). As duas regras se complementam: a boca se adapta até o máximo, e além do máximo a inserção é limitada.

**Implicações para a implementação (etapa do reshape, não agora):** a malha precisa da abertura vaginal modelada (item 8) e da abertura de boca capaz de acompanhar a grossura da peça (morph de boca dirigido pela peça); o contato da peça precisa do deslizamento tangencial sobre a pele (a peça segue a superfície até a abertura, em vez de penetrar); a profundidade de inserção oral é limitada pela capacidade da boca/garganta. Os mecanismos exatos (como o deslizamento é guiado, qual é a abertura máxima da boca, como a profundidade é limitada) são desenho da etapa do reshape — a regra aqui é o resultado exigido (zero clipping), não o mecanismo.

#### 2.5.11 Grossura e resistência à entrada (medição 2026-12-06)

**Método [FATO]:** medição por pixel em quadros nativos 2200×2200 a 30 fps; a régua é a referência interna (o mesmo objeto nos 3 inserts; largura ~134 px nos três, enquadramento semelhante). Haste medida no meio da haste; glande na sua maior largura; razões formadas dentro de um mesmo quadro. A haste é estável dentro de cada insert (5 quadros amostrados: R0 136 px em todos; R1 221–224 px; R2 273–280 px) — a peça cresce **entre** os inserts (degrau), não dentro deles. (O primeiro quadro de R2, t=64,0 s, está no meio do corte e dá leitura fragmentada; os outros 5 quadros são estáveis.)

| Dimensão | R0 (t~1 s) | R1 (t~30 s) | R2 (t~65 s) | Crescimento |
|---|---|---|---|---|
| Haste (largura) | ~132 px (0,99 × régua) | ~215 px (1,60 × régua) | ~265 px (1,98 × régua) | ×1,63; ×1,23; **×2,01** |
| Glande (largura máx.) | ~115 px (0,86 × régua) | ~201 px (1,50 × régua) | ~271 px (2,02 × régua) | ×1,75; ×1,35; **×2,36** |
| Comprimento (spec, visual) | ~40% | ~65% | ~100% | ×1,63; ×1,54; ×2,5 |

**[FATO] A grossura cresce junto com o comprimento.** R0→R1 as duas crescem quase igual (comprimento ×1,63, haste ×1,63, glande ×1,75) — crescimento quase isométrico. R1→R2 o comprimento lidera (×1,54 contra haste ×1,23 e glande ×1,35). Proporção comprimento/largura (em larguras de régua): 2,9 / 2,9 / 3,2 — a peça não fica desproporcionalmente mais grossa no último degrau; fica relativamente mais comprida.

**[FATO] Checagem do comprimento por pixel:** ponta (topo rosa) em y=1768 / 1522 / 1219; topo da régua em y=1149 / 1180 / 1111; base da régua em y≈2060 / 2117 / 2048. Altura da ponta acima da base / comprimento da régua: R0 ~32%, R1 ~64%, R2 ~89%. Os ~40/65/100% visuais do spec são consistentes no crescimento; os valores por pixel ficam ~8–11 pontos abaixo em absoluto (o "100%" de R2 é a ponta chegando visualmente ao topo da régua; por pixel ela chega a ~89% do comprimento). O crescimento e a conclusão da escada não mudam — os ~40/65/100% seguem como estimativa visual ("aprox.").

**Resistência — tempo (série do topo do quadril, banda central x 800–1400, y0=1000, 30 fps, 120 quadros por janela):**

- **[FATO] T1 (8–12 s, peça R0):** avanço (entrada, mínimo→máximo) média 11,0 quadros (0,37 s); retirada média 12,0 quadros (0,40 s); n=5 cada. Razão avanço/retirada ≈0,92. Faixa 1160–1427 px, p5–p95 1170–1421 — consistente com a amplitude de 13,4% já medida.
- **[FATO] T3 (40–44 s, peça R1):** avanço média 9,4 quadros (0,31 s); retirada média 11,4 quadros (0,38 s); n=5 cada. Razão ≈0,82. O extremo de retirada é cortado pelo piso da banda (y=1000) — a amplitude é um limite inferior (p5–p95 1000–1473, ≥22%, consistente com os 22,0% já medidos).
- **[FATO] O avanço NÃO fica mais lento quando a peça engrossa:** nas duas janelas o avanço dura o mesmo que a retirada, ou um pouco menos. O alongamento do período T1→T3 (1,00→1,25 s, medição anterior) não é carregado por uma fase de avanço mais longa. Ressalvas: n=5 ciclos por janela, incerteza de ±2 quadros pela suavização, extremo de retirada de T3 cortado.

**Resistência — encaixe/deformação (fenda):**

- **[FATO] A peça É visível na fenda no extremo de retirada, na vista traseira larga, tanto em T1 quanto em T6.** T1 (peça R0, t≈8,37 s): ponta da glande ~132 px de largura, haste ~121 px. T6 (peça R2, t=91 s): cúpula da glande ~260 px de largura, coluna da haste ~160–180 px (interior por varredura; a bbox de grounding, 297 px, é inflada por filetes de fluido e contornos). Crescimento da glande na fenda ~2,0×, igual ao crescimento da glande nos inserts (2,36×).
- **[FATO] Close de T4 (peça R1, t≈57 s, wipe):** disco da glande ~286 px, haste ~308 px (bbox; disco/haste ≈0,93, igual à razão do insert R1, 0,93). Em escala de vista larga (fator de push-in ~1,7×, estimado pela largura das nádegas), o disco ≈168 px — consistente com a glande do insert R1 (201 px) dentro da incerteza da escala.
- **[FATO] Fim de T6 (t=99 s, composto de wipe):** cúpula da glande + coluna da haste na fenda em escala de close, com filetes de fluido na haste.
- **[FATO] A diferença visível:** em T1 a peça fina quase some (só uma pontinha rosa no extremo de retirada, fenda de resto fechada); em T6 a peça grossa mantém a fenda aberta — a cúpula da glande fica visível entre as nádegas com a coluna da haste abaixo, estriada de fluido. A fenda é afastada ao redor da peça.
- **[NÃO OBSERVÁVEL] O crescimento da abertura da fenda em si, como série medida:** os únicos closes são T4 (R1) e o composto final de T6 (R2), em enquadramentos diferentes (compositos de wipe), e a fenda na vista larga fica na borda inferior do quadro. A deformação cresce visivelmente, mas não é uma série medida.
- **Ressalva:** T6 é regime de deriva (sem ciclo), então o quadro de T6 mostra a peça visível na fenda por um trecho longo, enquanto T1 a mostra só no extremo de retirada de cada ciclo. A diferença de visibilidade é em parte fase (deriva vs ciclo) e em parte tamanho.

**Reação na entrada:**

- **[FATO] Não há gesto próprio da entrada:** §2.5.5 já estabeleceu que a face não muda com a fase do ciclo (mesmo estágio nos extremos de aproximação e retirada em T3, t=41,13 vs 42,83 s). A face difere entre T1 (olhos abertos, boca pequena) e T6 (olhos fechados/semicerrados, boca aberta, língua para fora, suor) — isso é o estágio cumulativo da escada, não uma reação ao momento da entrada.

**O driver em duas dimensões:**

- **[INTERPRETAÇÃO] A escada correlaciona com a magnitude do estímulo nas duas dimensões juntas, não com uma só.** R0→R1 as duas crescem juntas (não dá para atribuir o degrau ao comprimento ou à grossura sozinho); R1→R2 o comprimento lidera. O driver é bidimensional (comprimento + grossura).
- **[INTERPRETAÇÃO] A "resistência" do dono é visível como encaixe, não como tempo:** a peça grossa mantém a fenda aberta e fica visível nela (cúpula de T6), enquanto a fina some (pontinha de T1); o tempo do ciclo não fica mais lento. Para a ROSE: **não** implementar a resistência como avanço mais lento na entrada (contradiz o vídeo); implementar (i) a abertura do portal/fenda escalando com a grossura, e (ii) a escada de reações recebendo as duas dimensões (comprimento + grossura) como magnitude do estímulo. A entrada de magnitude do estímulo do canal expressão↔intensidade precisa de duas dimensões, não de uma.
- **[HIPÓTESE] A grossura pode também dirigir o dent/contato:** uma peça mais grossa desloca mais tecido na zona de contato (o afastamento da fenda é o traço visível). Não medido — a zona de contato está fora de quadro na vista larga e os closes não resolvem profundidade.

**Adendo 2026-12-06 — Fase de adaptação: avanço mais lento transitório (refinamento do dono verificado)**

Refinamento do dono: "o avanço mais lento é só até a vagina se adaptar e lubrificar" (transitório — as primeiras entradas), e "a grossura pode sim crescer em proporção com o comprimento". A segunda parte já estava confirmada em §2.5.11 (R0→R1 quase isométrico, R1→R2 o comprimento lidera um pouco, razão comprimento/largura 2,9/2,9/3,2). A primeira parte foi verificada aqui, medindo a duração do avanço (quadros, a 30 fps, mínimo→máximo do topo do quadril, mesmo método de §2.5.11) nas primeiras entradas vs. o regime estacionário, em duas séries independentes (topo do quadril e centroide da massa de pele na banda central x 800–1400 — os extremos coincidem dentro de 1 quadro; meia-resolução vs. resolução cheia diferem em média 0,7 px).

**[FATO] O avanço mais lento existe como transitório — mas o caso limpo é o início de T3 (peça R1, maior), não o início de T1.** Em T3 o avanço vai de ~18 quadros no início para ~10 quadros no regime estacionário, e não volta: início (31–36 s) avanço 19, 18, 17 (média 18,0), retirada 21, 22, período ~39 quadros (~1,3 s); intervalo (36–40 s) avanço 18, 16 (média 17,0), período ~40 quadros; meio (40–44 s) avanço 12, 10, 11, 10 (média 10,75), retirada 9–10, período ~21 quadros (~0,7 s) — confirma §2.5.11 (avanço 9,4, retirada 11,4) dentro de ~1–2 quadros; fim (44–55 s) avanço ~8–10, retirada 7–10, período ~18 quadros (~0,6 s), sem recorrência do ciclo lento em 15 s de observação. A transição é brusca, entre ~39 s e ~41 s, sem evento editorial visível (sem corte, wipe ou mudança de enquadramento; o rosto fica no mesmo estágio intenso). Fator de lentidão no início de T3: ~1,8× o avanço estacionário, durando ~8–10 s (~8–10 ciclos).

**[FATO] No início de T1 (peça R0, a menor) o avanço NÃO é seletivamente mais lento.** Primeiros ciclos (3–6 s): avanço 15, 13, 14 (média 14,0), retirada 15, 14, 17 (média 15,3), período ~29 quadros (~0,98 s). Ciclos lentos posteriores (8–11 s): avanço 16, 13, 15 (média 14,7), retirada 14, 16, 11 (média 13,7) — iguais aos primeiros. Razão avanço/retirada: 0,92 nos primeiros ciclos e 0,92 no estacionário. O ritmo em T1 alterna agrupamentos lentos (~1,0 s) e rápidos (~0,6 s) ao longo de todo o loop (3–6 s lento, 6–8 s rápido, 8–11 s lento, 11–15 s rápido) — sem tendência monotônica lento→rápido. Os primeiros ciclos só parecem mais lentos quando comparados com a média da janela de §2.5.11 (avanço 11,0), que mistura os dois tipos de ciclo. Ressalvas: n=3 por grupo, incerteza de ±2 quadros; o vídeo corta para dentro do loop num extremo de avanço (máximo em t≈3,03 s), então a verdadeira primeira entrada não é mostrada — o primeiro avanço mensurável é o do ciclo 2 (3,53→4,03 s, 15 quadros).

**[FATO] O avanço estacionário NÃO depende do tamanho da peça.** T1 estacionário (peça R0): avanço 11,0 quadros. T3 meio/fim (peça R1, 1,63× maior em comprimento e grossura): avanço ~10,75/9 quadros. Iguais, dentro da incerteza. O tamanho só atrasa os primeiros ~8–10 s depois de um degrau de crescimento, não o regime estacionário.

**[FATO] O fluido (lubrificação visível) aparece tarde e NÃO marca a mudança de ritmo.** Primeira aparição do fluido na banda inferior das nádegas (pixels quase-brancos, y 1600–2000): **t≈18,67 s** (pequeno filete na fenda), filete claro em ~18,70 s; zero pixels antes de 18,63 s; a 1 fps, t=18 limpo e t=19 com filetes nas duas nádegas. T1 fica seco nos primeiros ~15,7 s (~15–19 ciclos); o fluido aparece abrupto e marca a fronteira T1→T2. Os ciclos rápidos já existem em T1 a 6–8 s e 11–15 s, antes do fluido; e a aceleração de T3 (39–41 s) acontece com o fluido já presente desde o início de T3. Lubrificação visível e ritmo são canais separados no vídeo.

**[FATO] O encaixe não facilita ao longo dos primeiros ciclos.** Largura da ponta da peça visível no extremo de retirada: primeiros 3 ciclos 140, 150, 150 px; ciclos posteriores de T1 148, 138, 146 px (resolução cheia). Média 146,7 vs 144 — sem tendência. A abertura da fenda não alarga visivelmente com os ciclos.

**[FATO] O sinal de adaptação mais rápido é o rosto.** t=3–5 s: olhos bem abertos, boca pequena em "o", sem língua (a surpresa do insert R0 carregada para o loop). t=6 s em diante: olhos semicerrados; língua para fora a partir de ~t=7 s. O primeiro degrau da escada é cruzado em ~3 s (~3 ciclos), e não volta.

**[INTERPRETAÇÃO] Leitura para a ROSE:** implementar o avanço lento como **transitório de degrau de tamanho**, não como propriedade permanente nem como regra geral das primeiras entradas: quando a magnitude do estímulo dá um degrau para cima (peça maior), o avanço começa lento (~1,8× o avanço estacionário) e facilita para o avanço estacionário em ~8–10 s (~8–10 ciclos), ficando rápido depois. Não implementar avanço permanentemente mais lento para peça maior (o estacionário é independente do tamanho), e não condicionar a facilitação ao fluido visível (o fluido é outro canal, com seu próprio instante de entrada, ~18,7 s em T1). O rosto cruza o primeiro degrau da escada em ~3 s — a adaptação expressa é rápida, enquanto a adaptação do ritmo leva ~8–10 s.

### 2.6 V6 — Compilação (457,5 s): professora loira + supina de pernas para cima + oral

**Arquivo:** `69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4`
· **Duração:** 457,5 s · **Resolução:** 360×360 @ 50 fps · **Autoria visível:**
PeachyPop34 · **Cenário:** sala de aula (quadro-negro), depois praia (fundo
claro), depois interior escuro. **É uma compilação de cenas distintas** — os
segmentos abaixo são separados por fades, não por transições corporais.

#### 2.6.0 Segmentação corrigida (detecção por variação de cor + leitura direta)

| Seg. | Tempo | Conteúdo (corrigido) |
|---|---|---|
| A | ~0–~154,7 s | Professora loira ("Miss Bigbun"): intro com diálogo → surpresa → apresentação do tronco + oral em POV frontal |
| — | ~154,7–~157,2 s | **Fade para preto (não corte)** — fade-out ~154,7–155,5 s, preto total ~155,5 s (~0,1 s), fade-in ~155,6–157,2 s **[CORREÇÃO 2026-12-06, 50 fps]** |
| B | ~155,7–~229,4 s | **Mesma professora, reclinada com as pernas elevadas** (sobre a mesa), vista frontal/lateral, com legendas em inglês; termina em tela dividida |
| — | ~229,4–~230,8 s | **Fade para preto (não corte)** — fade-out ~229,4–230,2 s, preto ~230,2 s, fade-in ~230,3–230,8 s **[CORREÇÃO 2026-12-06, 50 fps]** |
| C | ~230,8–~335,3 s | Mesma professora, curvada de costas com saia (sala de aula), virando o rosto, sorrindo e acenando |
| — | ~335,3–~336,5 s | **Fade para preto (não corte)** — fade-out ~335,3–336,0 s, preto ~336,0 s, fade-in ~336,0–336,5 s **[CORREÇÃO 2026-12-06, 50 fps]** |
| D | ~336,5–~392,0 s | Mesma professora, **supina de pernas para cima** (praia), vista frontal por entre as pernas |
| — | ~392,0–~395,2 s | **Fade para preto + cartela "the next day.."** no preto (~392,5–394,2 s, brilho médio ~4), fade-in de E ~394,2–395,2 s **[CORREÇÃO 2026-12-06, 50 fps]** |
| E | ~394,2–~447 s | Personagem de cabelo escuro, óculos, oral em POV frontal, **duas peças** (uma clara do POV, uma escura segurada por ela) |
| — | ~448–~455 s | Cartela final "PATREON / PeachyPop34" |
| — | ~456–457 s | Preto + logotipo "CapCut" (fim) |

**[FATO, correções à análise existente]** (1) A termina em ~155 s, não ~150 s,
e contém uma **intro narrativa com diálogo** (~0–19 s) que a análise anterior
não registrava; (2) **B foi reclassificado**: não são "planos traseiros
aproximados do quadril" — B é uma cena reclinada de pernas elevadas, vista
frontal/lateral, com legendas; (3) D começa em ~336,5 s (não ~330 s) e E em
~394,2 s (não ~390 s), com cartela de passagem de tempo ("the next day..")
entre elas; (4) E termina com cartela de Patreon e logotipo CapCut — o vídeo é
uma compilação editada, não uma sequência contínua.
**[FATO]** Cada segmento é uma cena independente: a compilação reutiliza a
mesma personagem (professora) em poses distintas sem mostrar nenhuma transição
entre elas. O valor de referência é o **catálogo de poses**, não a
continuidade.
**[FATO, segunda passada 2026-12-06, 50 fps]** As quatro fronteiras são
**fades para preto** (medido por brilho médio a 50 fps), não cortes duros —
a gramática da compilação é fade entre cenas independentes, o mesmo
dispositivo dos fades do V1 (T5/T6) e da decisão de transição por fade+reload
do produto. Nenhum segmento continua o anterior: cada um é uma cena
independente (pose distinta e, em E, personagem distinta). **Reações:**
cada segmento tem **um regime de expressão fixo** — A é a única exceção, com
arco em 5 estágios (contrariedade → surpresa → flerte → envolvimento →
saturação). Não há escada de marcadores como no V5 (rubor → língua →
corações → suor → sopro) em nenhum segmento de V6; os únicos marcadores
gráficos são o coração branco em D2, os corações rosa em E2 e os
balões/cartelas narrativos em A (e as legendas em B). **Personagem:** a
professora de V6 (loira, suéter vermelho) é outro desenho da mesma artista
(PeachyPop34) — óculos e brincos de cereja como no V5, mas cabelo e roupa
distintos; a referência de personagem do produto é a do V5, não a daqui — o
valor de V6 são as poses, os ritmos e os regimes de reação.

#### 2.6.1 Segmento A — Professora loira, frontal POV (~0–~154,7 s)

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
Fade para preto começa em **~154,8 s** (não ~156–157 s) — refinado a 50
fps em 2026-12-06: fade-out começa ~154,7 s, preto total ~155,5 s (~0,1 s),
fade-in ~155,6–157,2 s. **[NÃO OBSERVÁVEL]**
saliva a 360p (método: zoom da boca a 50 fps, 40–45 s).

**Adendo 2026-12-06 — segunda passada a 50 fps (A):** **[CORREÇÃO]** A
transição A0→A1 não é um "quadro preto": é a **cartela de título** ("After
Class with Miss Bigbun", fundo preto, brilho médio ~7), correndo exatamente
**13,16–14,16 s (1,0 s)**, seguida de **corte duro** para o close do rosto
em ~14,17 s (brilho 7 → 162 em 1 quadro). A transição escura em A0 é um
**fade-out para preto ~3,0–3,7 s (preto em ~3,7 s, média 3) + fade-in
~3,8–4,2 s** para o plano da sala de aula — o "~4 s" do spec é o fim do
fade-in. A alternância de A4 começa com o close do tronco (~65,5–66,0 s) e
corta de volta para o rosto em ~66,2 s. **Ritmo:** ~0,7 Hz confirmado como a
componente lenta dominante (pico de 0,7 Hz na FFT da energia de movimento
40–50 s; o vão de 5,1 s em 43,5→48,6 s na lista de picos é preenchido por
candidatos a cabeça embaixo em ~45–46,5 s, perdidos a 1 fps porque a cabeça
estava fora de quadro no close do tronco) — mas o ciclo é **irregular**
(intervalos 1,0–1,5 s com pausas; a energia de movimento mostra também
componente ~1,0–1,1 Hz): a taxa é melhor dita como **~0,7 Hz para os
mergulhos profundos, irregular, não senoide limpa**. Segmento mais lento de
V6. **Pose:** tronco frontal, ~0–15° da vertical (apresentado à câmera),
cabeça se movendo ao longo do eixo da peça; seios pressionados juntos pelas
mãos dela o trecho inteiro **[ESTIMATIVA ±10°, vista única a 360p]**.

#### 2.6.2 Segmento B — Reclinada de pernas elevadas, com legendas (~155,7–~229,4 s)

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
| B0 — entrada | ~156–~162 s | Fade-in do preto; ela reclinada, pernas elevadas e afastadas, vista frontal/lateral; legenda em inglês; rosto sorrindo para a câmera | Fade |
| B1 — loop reclinado | ~163–~205 s | Alternância de planos médios (ela reclinada, pernas para cima, peça entrando pela lateral) e closes extremos do contato; mãos dela apoiadas nas próprias coxas/quadril; face: olhos semicerrados, boca aberta, sorriso frequente | Alternância de planos |
| B2 — fluido | ~208–~223 s | Filetes brancos de fluido sobre o ventre/pernas e junto ao contato; a peça segue engajada; face: olhos bem fechados, boca aberta **[CORREÇÃO 2026-12-06: onset ~208,1 s (207,9 limpo → 208,2 filetes), não ~206 s]** | Fluido |
| B3 — tela dividida | ~224–~229,4 s | Quadro dividido verticalmente: à esquerda close do contato/peça, à direita o rosto dela sorrindo (olhos semicerrados, rubor); os dois planos simultâneos; fade para C a partir de ~229,4 s | Tela dividida |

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

**Progressão e clímax.** **[FATO]** Fluido em B2 (~208,1–223 s — onset
corrigido 2026-12-06, não ~206 s), sem jato visível
nem retirada; a tela dividida (B3) funciona como **plano de reação simultâneo**
ao contato — o rosto e o contato são mostrados ao mesmo tempo, em vez de
alternados por corte. Depois: fade para C, sem recuperação.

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
(~208,1–223 s). Escurecimento começa em **~229,4 s** (a fronteira para C é
um fade — **[CORREÇÃO 2026-12-06]**). Ritmo **~3,0 Hz** (picos de engajamento a cada
~0,33 s), medido a 50 fps em 2026-12-05 — a estimativa a 5 fps estava aliased (3,0 Hz → aparente 2,0 Hz). Profundidade parcial e contínua,
sem separação; nos closes a pele ao redor do ponto de entrada **indenta
levemente** no engajamento e relaxa na retirada. **Acoplamento ausente:**
pernas elevadas, pelve e tronco imóveis; só a peça entra/sai — o oposto de
V5. **Face desacoplada do ciclo rápido:** a face é uma rampa lenta (~5 s)
enquanto a peça alterna em ~0,5 s; ela não reage a cada ciclo, reage ao
estado acumulado. Mãos em apoio (uma na própria coxa/quadril, outra na
superfície ao lado), sem tocar peça ou cabeça.

**Adendo 2026-12-06 — segunda passada a 50 fps (B):** **[FATO]** A tela
dividida de B3 é confirmada em quadros inteiros a 50 fps (225–229,5 s):
painel esquerdo ~55% (close do contato, peça ciclando) + painel direito
~45% (rosto dela: olhos fechados/semicerrados, boca aberta, sorriso
esmaecendo, resíduo de fluido no rosto/seio) — simultâneos, sem espelho.
**Ritmo confirmado: ~3,01 Hz** (pico da energia de movimento em 6,02 Hz =
2× o ciclo, janela 190–195 s a 50 fps) — confirma o G21 B ~3,0 Hz medido
em 2026-12-05. **Fronteira B→C corrigida:** fade-out começa ~229,4 s (não
~229,8 s) — os últimos ~1,5 s de B3 já são o fade. **Pose:** tronco
reclinado ~45–60° da vertical (deitada para trás sobre a mesa); quadril
flexionado ~80–100° (coxas para cima); uma perna estendida, outra dobrada
(pé junto ao quadril) — a configuração difere entre os planos médios (muda
por corte, sem movimento contínuo visível das pernas); a configuração exata
por plano é **[NÃO OBSERVÁVEL]** a 360p (escorço + enquadramento).
**Reação:** regime fixo — sorriso como marcador estável (some só em B2,
com olhos bem fechados); sem escada de marcadores.

#### 2.6.3 Segmento C — Curvada de costas, saia, rosto virado e aceno (~230,8–~335,3 s)

**Postura.** **[FATO]** Sala de aula; ela curvada de costas, suéter vermelho,
saia levantada; a câmera alterna por corte entre close traseiro do quadril
(peça atrás) e plano de três-quartos em que ela vira o rosto por cima do
ombro, **sorri e acena com uma das mãos** (palma aberta para a câmera); olhos
abertos, rubor moderado. **Pose ROSE:** `rear` / `stand_lean` (igual a V5),
com sorriso.

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável | Gatilho |
|---|---|---|---|
| C0 — entrada e aceno | ~231–~272 s | Sala de aula; ela curvada de costas, suéter vermelho, saia levantada; alternância close traseiro do quadril ↔ rosto virado sorrindo/acenando; olhos abertos, rubor moderado | Fade |
| C1 — primeiro fluido | ~272–~290 s | Filetes brancos de fluido sobre a saia/nádegas e um filete em arco junto à mão levantada/rosto; ela **mantém o sorriso e o aceno** durante o fluido; olhos abertos → semicerrados **[CORREÇÃO 2026-12-06: onset ~272 s (271 limpo → 272,0 filetes), não ~278 s]** | Fluido |
| C2 — loop limpo | ~291–~324 s | Fluido some (quadros limpos); retorno à alternância close traseiro ↔ rosto virado sorrindo/acenando; peça segue engajada; face estável | Limpeza do fluido |
| C3 — segundo fluido | ~324–~335,3 s | Fluido branco reaparece sobre nádegas/saia; olhos fechados/semicerrados, boca aberta; fade para D a partir de ~335,3 s **[CORREÇÃO 2026-12-06: onset ~324,0 s (323,8 limpo → 324,0 1º filamento), não ~325 s]** | Fluido reaparece |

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

**Progressão e clímax.** **[FATO]** Dois eventos de fluido (C1 ~272–290 s;
C3 ~324,0–336 s — onsets corrigidos 2026-12-06, não ~278 s e ~325 s), ambos
sem jato visível nem retirada, ambos seguidos de retorno ao loop (C2 limpo
entre eles). **[INTERPRETAÇÃO]** O loop de C contém **dois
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

**Adendo 2026-12-06 — segunda passada a 50 fps (C):** **[FATO] Ritmo
confirmado: ~1,60 Hz** (pico da energia de movimento em 3,21 Hz = 2× o
ciclo, janela 250–255 s a 50 fps) — confirma o G21 C ~1,6 Hz medido em
2026-12-05 (há também componente ~0,6 Hz = a alternância de planos
traseiro↔rosto por corte). **Pose:** tronco curvado para a frente
~70–85° da vertical (quase horizontal, quadril no ponto mais alto); rosto
virado ~180° por cima do ombro (mesmo gesto do V5, aqui com sorriso em vez
de ofego); mão levantada em aceno sustentado **[ESTIMATIVA ±10°, vista
única a 360p]**. **Reação:** regime fixo — sorriso + aceno + olhar por cima
do ombro mantidos ~100 s, olhos fecham só em C1/C3; sem escada de
marcadores. **Fronteira C→D corrigida:** fade-out começa ~335,3 s (não
corte em ~336–337 s) — C3 termina no fade.

#### 2.6.4 Segmento D — Supina de pernas para cima, praia (~336,5–~392,0 s)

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
| D0 — entrada | ~337–~350 s | Fade-in para a praia; ela supina, pernas elevadas na vertical e afastadas, pés no ar nos cantos superiores; rosto visível entre as pernas, invertido, olhando para a câmera; peça do POV central, vertical, entre as pernas | Fade |
| D1 — loop supino | ~351–~363 s | Peça em ciclo de entrada/saída parcial (comprimento visível varia); pernas mantidas elevadas e afastadas, sem apoio visível; face: sorriso, olhos semicerrados, boca aberta, rubor | Loop |
| D2 — fluido | ~358,6–~364,7 s | Filetes brancos de fluido escorrendo da região genital sobre as coxas internas (não há jato da peça); peça fora de quadro em 360,8–364,0 s durante o escorrimento; pequeno coração branco junto à cabeça em ~362,4–363,0 s; face: olhos bem fechados, boca aberta **[CORREÇÃO 2026-12-06: a linha dizia "~364–~370 s, jatos/filetes em arco" — o adendo já a corrigia para ~358,6–364,7 s e "não há jato"; corrigida para o escorrimento medido]** | Fluido (escorrimento) |
| D3 — loop limpo | ~371–~388 s | Fluido some; retorno ao loop (peça engajada, pernas elevadas, rosto sorrindo entre as pernas) | Limpeza |
| D4 — fluido de novo | ~387,5–~392 s | Filetes brancos reaparecem junto ao contato; peça fora de quadro a partir de ~389,4 s durante o escorrimento; corte para preto em ~393 s **[CORREÇÃO 2026-12-06: onset ~387,5 s (387,0 limpo → 387,5 1ºs filetes), não ~389 s]** | Fluido reaparece |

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
— corrigido em 2026-12-04, não ~364–370 s; D4 ~387,5–392 s — onset corrigido
2026-12-06, não ~389 s), com limpeza entre eles (D3) — mesmo padrão de C
(dois eventos, loop limpo no meio). O fluido de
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

**Adendo 2026-12-06 — segunda passada a 50 fps (D):** **[FATO] Ritmo
confirmado: ~2,77 Hz** (pico da energia de movimento em 5,53 Hz = 2× o
ciclo, janela 351–355 s a 50 fps; há também pico direto em 2,76 Hz) —
confirma o G21 D ~2,78 Hz medido em 2026-12-05. **Pose:** tronco supino
(~90° da vertical, deitada de costas); quadril flexionado ~90–110° (coxas
na vertical); joelhos levemente flexionados; pés no ar nos cantos
superiores; rosto invertido entre as pernas, olhando para a câmera
**[ESTIMATIVA ±15°, vista única a 360p]**. Pernas imóveis durante todo o
evento (confirmado nos quadros 355,0 e 365,0 s — mesma posição, só a peça
cicla). **Reação:** regime fixo — sorriso quase contínuo, olhos fecham em
D2/D4; o coração branco em D2 é o único marcador gráfico do segmento; sem
escada de marcadores. **Fronteira D→E corrigida:** fade-out começa ~392,0 s
(não corte em ~393 s); a cartela "the next day.." ocupa o preto
~392,5–394,2 s.

#### 2.6.5 Segmento E — Cabelo escuro, oral em POV, duas peças (~394,2–~447 s)

**Postura.** **[FATO]** Fade-in (após cartela "the next day.."); nova personagem:
cabelo escuro, óculos, top azul escuro; POV frontal; **duas peças em quadro**:
uma clara (do POV, central, na boca) e uma escura (segurada pela mão direita
dela, à lateral); face: sobrancelhas franzidas, olhos semicerrados,
concentração. **Pose ROSE:** `low_front` oral (igual a V3/V7), com duas peças
— **fora do escopo de peça única da ROSE** (N4: backlog explícito).

**Linha do tempo de estados:**

| Estado | Tempo aprox. | Fato observável | Gatilho |
|---|---|---|---|
| E0 — entrada | ~395–~405 s | Fade-in; nova personagem: cabelo escuro, óculos, top azul escuro; POV frontal; **duas peças em quadro**; face: sobrancelhas franzidas, olhos semicerrados, concentração | Fade-in + cartela |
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
(cabeça maior e centrada, peça fora da boca) — **[CORREÇÃO 2026-12-06, 50
fps] não há corte/punch-in:** os quadros inteiros em 440,8 s e 441,1 s têm
**enquadramento idêntico** (mesma composição, mesmo tamanho/posição da
cabeça, mesmas peças e mãos); o que muda é o fluido aparecendo em voo
(filetes finos sobre o cabelo) + a boca abrindo + a língua para fora. O
salto de brilho (+17) em 441,00 s é os filetes brancos aparecendo, não um
corte. A leitura "cabeça maior e centrada" era a cabeça virando de perfil
para frontal, não mudança de câmera. As duas peças ficam **estáticas**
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

**Adendo 2026-12-06 — segunda passada a 50 fps (E):** **[FATO] Ritmo: sem
ciclo único** (confirmado) — o regime é de lambidas em blocos (~4 s)
separados por pausas de ~1,4 s; a energia de movimento 410–420 s mostra
componente rápida ~4 Hz (a lambida) e componente lenta ~0,7 Hz (o balanço /
os blocos). E é o único segmento de V6 **sem vaivém**. **Pose:** tronco
frontal, inclinado para a frente ~15–30° da vertical, cabeça se movendo ao
longo do eixo da peça; duas peças (N4, fora de escopo) **[ESTIMATIVA ±10°,
vista única a 360p]**. **Reação:** regime fixo — esforço/concentração
(sobrancelhas franzidas) como base; língua para fora funcional (lamber);
em E2 olhos bem fechados + boca aberta + língua para fora + corações rosa;
sem escada de marcadores. **Fronteira D→E corrigida:** E começa com fade-in
~394,2–395,2 s (não ~396 s).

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
- **[FATO, 2026-12-06, segunda passada a 30 fps] Anatomia da pegada** (lida
  nos closes do tronco s 24,5 / 25,5 / 42,5 e nos planos de rosto s 13,5 /
  55,5 / 56,0 / 61,0 / 66,5): três dedos visíveis — indicador, médio e
  anelar — estendidos sobre a frente da haste, unhas roxas voltadas para a
  câmera; **polegar nunca visível** em nenhum quadro (oculto atrás da haste);
  **mínimo não resolvível** (não aparece em nenhum quadro — enrolado atrás
  ou fora de quadro, [NÃO OBSERVÁVEL]). Tipo de pegada: **power frouxo** —
  dedos enrolados em torno da haste com curvatura rasa (repousam sobre a
  frente, sem fechar o punho ao redor do dorso); a curvatura varia levemente
  com a posição do deslizamento (mais enrolada junto à glande, mais estendida
  no meio da haste), não com a intensidade ou o clímax. A pegada **não muda
  de tipo em nenhum momento** do vídeo (mesma configuração de s 13,5 a
  s 66,5); não há aperto/soltura legível com a intensidade, a batida ou o
  fluido.
- **[FATO, 2026-12-06] O lado da mão inverte entre enquadramentos:** nos
  planos de rosto a mão está à **esquerda** da haste (s 13,5 / 55,5 / 56,0 /
  57,0 / 61,0 / 66,5); nos closes do tronco, à **direita** (s 24,5 / 25,5 /
  42,5). A configuração da pegada é idêntica nos dois lados — é
  inconsistência do desenho, não troca de pegada. O lado não é propriedade
  estável da referência: a N5 não deve tratá-lo como requisito. A leitura
  "mão direita" é consistente com a geometria (polegar oculto atrás da haste
  em todos os quadros); o polegar em si nunca é visível, então a
  lateralidade é inferida, não observada diretamente.
- **[FATO, 2026-12-06] Deslizamento medido (janela s 55,5–57,0, 30 fps):**
  um ciclo completo sobe-desce em **~1,5 s** — meio da haste (55,5) → logo
  abaixo da glande (56,0) → permanência ~0,5 s (56,5) → meio da haste
  (57,0). Consistente com o período de ~1,8 s (±0,2 s) já registrado. O
  deslizamento é independente da oscilação da cabeça e dos eventos de
  fluido. **Correção:** a leitura a 1 fps ("ponto de pegada fixo, sem
  deslizamento visível", acima) era artefato da amostragem — a 30 fps o
  deslizamento é legível.
- **[FATO, 2026-12-06] Entrada da mão (s 12,5 → 13,5):** em s 12,5 a peça
  está **diagonal e sem mão** (glande à esquerda, boca em "o" sem contato);
  em s 13,5 a mão segura a haste e a peça está **vertical e centrada**, com
  a boca na glande. A entrada coincide com o alinhamento da peça — a mão
  toma a peça e a fixa no eixo para a boca trabalhar.
  **[INTERPRETAÇÃO]** O driver da entrada é alinhamento/estabilização, não
  intensidade: nada muda na expressão ou no ritmo entre s 12,5 e s 13,5
  além da peça e da mão.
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
- **[FATO, 2026-12-06, segunda passada] Pegada na batida e no clímax:** a mão
  não é visível nos quadros de s 52–53 (cabeça inclinada para o lado,
  enquadramento fecha no rosto) nem durante a batida (53,2–55,0 s) — a
  continuidade da pegada nesse intervalo segue [NÃO OBSERVÁVEL].
  Imediatamente depois (s 55,5) a mão está na mesma pegada (power frouxo, 3
  dedos) no meio da haste; em s 61,0 (abertura ampla da boca) e s 66,5
  (último quadro) a pegada é a mesma. Não há aperto, soltura ou troca de
  pegada legível no clímax — a única variável da mão é a posição do
  deslizamento.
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
- **[INTERPRETAÇÃO, 2026-12-06, segunda passada]** A mão não reage a nada na
  cena: não aperta com a intensidade, não solta na batida, não muda no
  fluido. O que ela faz é (i) **alinhar** a peça na entrada (s 13, diagonal →
  vertical) e (ii) **deslizar lentamente** ao longo da haste em ciclos
  próprios (~1,5–1,8 s), independentes da cabeça e do fluido. Para a N5,
  isso significa que a mão ativa precisa de dois modos — **fixação** (tomar
  e manter a peça no eixo) e **deslizamento lento** — e não de um modo
  "aperto por intensidade".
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
sobreposto ("🔥 LIVE P.M 5:00" no celular; "☾ REFRESH A.M 3:00 For In35" nos
quadros traseiros — [CORREÇÃO 2026-12-07] o texto é "For In35", não "For 1Q35"; o sentido de "In35" é [NÃO OBSERVÁVEL]).

**Autoria visível:** não-PeachyPop34 (pixel-art, sem marca; confirmado por Lucas em 2026-12-06).

**Segunda passada 2026-12-07 (o tapa):** a primeira passada não documentou o tapa; a segunda passada (24 fps, 1260 quadros) mede dois tapas na nádega do lado direito do quadro, a marca em forma de impressão da mão, a reação (rosto + corações) e o flash único de 33,75 s — ver §2.8.10 e critérios V8-C8–C10.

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
| s 6,92–7,00 | **Dissolve** (f_0167–f_0168, ~2 quadros) do celular para a vista traseira + espelho — não corte duro; o texto muda para "☾ REFRESH A.M 3:00 For In35" (permanece até o fim; [CORREÇÃO 2026-12-07] "For In35", não "For 1Q35") | Dissolve; texto de interface muda de estado junto |
| s 7–8 | Traseira: quadril grande em quadro, peça ainda não visível; no espelho, rosto de frente, boca aberta | Corte |
| s 9–14 | Peça visível entre as coxas (haste descendo até a base do quadro); quadril próximo da câmera; no espelho, boca bem aberta, olhos semicerrados | Peça visível |
| s 15–17 | Peça oculta; quadril mais afastado (mais costas/torso visível, nádegas menores no quadro); no espelho, olhos fechados, boca fechada em leve sorriso | Peça oculta |
| s 18,25–18,29 | **Tapa 1 — contato:** a mão do parceiro (POV, tom mais escuro que a pele dela) sobre a nádega do lado direito do quadro, palma espalmada, dedos juntos apontando para cima-esquerda; levanta em 18,33–18,38 e reaparece no espelho ao lado do rosto refletido (18,33–18,75) | Golpe 1 |
| s 19,00 | **Impacto do tapa 1:** blur de 1 quadro só na nádega atingida (resposta do tecido) + rosto (b)→(c) no mesmo quadro (boca em "o") + dois corações rosas surgem flanqueando o rosto no espelho | Reação ao tapa |
| s 19,04 | **Marca:** impressão da mão em vermelho aparece na nádega atingida (dedos visíveis) | Marca do tapa |
| s 19,08 | Mão em movimento rápido cruza a base do quadro (borrão horizontal, 1 quadro) — [NÃO OBSERVÁVEL] se é a mesma mão | Saída da mão |
| s 19,71–19,75 | **Tapa 2 — contato:** mesma mão, mesma nádega, mesma pose (palma espalmada, dedos para cima-esquerda); levanta em 19,79–19,83; no espelho 19,83–20,42 | Golpe 2 |
| s 20,46–20,50 | **Impacto do tapa 2:** blur de 2 quadros só na nádega atingida; marca refrescada (mais forte) a partir de 20,54; rosto permanece em (c), sem mudança | Impacto 2 |
| s 21–23 | Quadril de volta à posição de repouso; no espelho, boca aberta, olhos semicerrados | Retorno |
| s 24–27 | Peça visível novamente; no espelho, boca bem aberta | Peça visível |
| s 28–29 | Peça oculta (s 28) / visível (s 29) — alternância rápida | Alternância |
| s 30–33 | Peça visível; no espelho, olhos fechados, boca em "o" | Peça visível |
| s 33,71–33,83 | **Flash branco único** (4 quadros, pico 33,75 s, brilho médio 232,3 vs ~125 da linha de base; o único quadro acima de 150 em todo o vídeo); precede a transição (c)→(d) em 34,00 s; sem causa visível na cena | Flash editorial |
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
- **[FATO, CORREÇÃO 2026-12-07, segunda passada a 24 fps] Mão — o tapa:** a leitura anterior ("a mão está só no espelho, não toca o quadril") estava errada — era um artefato da amostragem de 1 fps, que perdeu os contatos de 2 quadros. A mão **toca a nádega**: são **dois tapas** da mão do parceiro (POV) na nádega do lado direito do quadro — contatos em **18,25–18,29 s** (f_0439–f_0440) e **19,71–19,75 s** (f_0474–f_0475), palma espalmada, dedos juntos apontando para cima-esquerda, entrando pela base-direita do quadro. A mão que a primeira passada viu **no espelho** (levantada ao lado do rosto refletido, 18,33–18,75 s e 19,83–20,42 s) é **a mesma mão se afastando** após cada contato — não a mão dela, e não um gesto separado. O tom da mão (bronzeado/escuro) é distinto da pele pálida dela [FATO]; é a mão do parceiro em POV, flutuante (sem braço visível) — a mesma convenção das mãos flutuantes do V11. A mão que segura o telefone (0–7 s) é outra imagem (a do espectador do "live") e não se conecta aos tapas. A lateralidade da mão (direita/esquerda) é [NÃO OBSERVÁVEL] (o polegar não se resolve em pixel-art; um relevo no bordo superior-esquerdo da mão sugere mão direita — [ESTIMATIVA]). Detalhes em §2.8.10.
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
- **[FATO, segunda passada 2026-12-07] Reação ao tapa (controle positivo):** no instante do **primeiro impacto** (blur em 19,00 s), o rosto muda de (b) para (c) **no mesmo quadro** — boca passa a "o", olhos fecham — e **dois corações rosas pequenos surgem flanqueando o rosto no espelho** (ausentes em 18,00 s, presentes em 19,00 e 19,13 s; persistem até o fade, ~51 s). O segundo tapa (19,71 s) não produz mudança nova de rosto (já em (c)). O rosto **reage ao tapa no mesmo quadro do impacto** (não no contato — o contato é 18,25 s, a reação é 19,00 s, 0,75 s depois), mas **não reage ao onset do fluido** (o estado (e) começa em 41,42 s, antes do fluido; nenhuma mudança em 41,67–41,79 s). Ver §1.4.1 (achado 3) e §2.8.10.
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
  singulares: os dois tapas (contatos 18,25 e 19,71 s) e os blurs de impacto (19,00 e 20,46–20,50 s). **[CORREÇÃO 2026-12-07]** Os blurs de s 19,00 e s 20,46 não são picos de velocidade do ciclo — são a resposta do tecido a cada tapa (só na nádega atingida, 0,71–0,75 s após o contato); os blurs de pico de ciclo são bilaterais (as duas nádegas), estes são unilaterais. O ritmo **acelera após os tapas**: intervalos entre picos da vermelhidão da nádega esquerda ~0,79–1,12 s (7–18 s, antes dos tapas) → ~0,83–0,87 s (22–25 s) → 0,54–0,66 s (25,4–29,5 s) → 0,42–0,50 s (30–36 s); a aceleração é progressiva a partir de ~25 s (~5 s após o tapa 2) — a causalidade com os tapas é [INTERPRETAÇÃO] (pode ser também a subida pré-clímax); os intervalos são [FATO].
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
- **[FATO, segunda passada 2026-12-07] Flash único em 33,71–33,83 s:** um único flash branco de 4 quadros (f_0810–f_0813), pico f_0811 (33,75 s, brilho médio 232,3 vs ~125 da linha de base) — a varredura de luminância do vídeo inteiro não encontra nenhum outro quadro acima de 150. O flash precede imediatamente a transição do rosto (c)→(d) em 34,00 s; nenhuma causa é visível na cena (flash editorial). É o único flash do V8 (contrastar com os 3 flashes do V11, que marcam o clímax — aqui o flash marca uma transição de expressão, não o fluido).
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
  A batida da mão (s 18–20) é do parceiro (POV) — dois tapas na nádega dela, visíveis no quadril e no espelho [CORREÇÃO 2026-12-07, §2.8.10]; ela conduz o quadril, ele dá os tapas.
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
  muda de "🔥 LIVE P.M 5:00" para "☾ REFRESH A.M 3:00 For In35" no dissolve (6,92–6,96 s; [CORREÇÃO 2026-12-07] "For In35", não "For 1Q35").
  Ou seja, a interface diegética muda de estado junto com o dissolve.

#### 2.8.8 Câmera

- **[FATO, CORREÇÃO 2026-12-07]** Moldura de celular (s 0–6,92) → **dissolve de ~2 quadros (f_0167–f_0168, 6,92–6,96 s)** para vista traseira + espelho (não corte duro — o telefone permanece visível e semitransparente sobre a cena traseira por 2 quadros; a vista traseira está estabelecida em 7,00 s). Texto de interface como marcador de estado: "🔥 LIVE P.M 5:00" (celular, com ícone de chama antes de LIVE) → "☾ REFRESH A.M 3:00 **For In35**" (traseira — [CORREÇÃO] a leitura anterior era "For 1Q35"; o pixel-font lê-se "In", não "1Q"; o sentido de "In35" é [NÃO OBSERVÁVEL]). A troca de texto coincide com o dissolve — é um marcador editorial de mudança de registro (ao vivo → replay/atualização), não um elemento do mundo.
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
| V8-C8 | Tapa | Dois tapas do parceiro (POV) na nádega do lado direito do quadro, contatos 18,25–18,29 s e 19,71–19,75 s, palma espalmada, dedos juntos para cima-esquerda; blur de impacto de 1–2 quadros ~0,71–0,75 s após cada contato, só na nádega atingida | Canal de impulso (gesto de golpe + impulso de contato + resposta do tecido + reação), distinto do dent de pressão sustentada |
| V8-C9 | Marca do tapa | Impressão da mão em vermelho na nádega atingida a partir de 19,04 s (dedos visíveis), unilateral, reforçada em 20,54 s, persistindo até o fade (~51 s) sem desaparecer; sem terceiro tapa em 33–34 s | Decal/marca por lado, com persistência longa |
| V8-C10 | Reação ao tapa | Rosto (b)→(c) no mesmo quadro do primeiro impacto (19,00 s) + dois corações rosas no espelho a partir de 19,00 s, persistindo até o fade; ritmo do loop acelera após os tapas (intervalos ~0,9 s → ~0,45 s em 30–36 s) | Marcador gráfico P-5 (corações) chaveado ao impacto; aceleração de ritmo pós-estímulo |

#### 2.8.10 O tapa — segunda passada (2026-12-07)

**Método:** 1260 quadros extraídos a 24 fps (nativo) com ffmpeg; medição quadro a quadro em resolução integral + pranchas de contato (17–22 s, 31–36 s, 40–44 s, 21–31 s, 44–51 s) e varredura de luminância do vídeo inteiro. O vídeo é animado a **12 fps** (cada desenho segurado por 2 quadros a 24 fps — as diferenças entre quadros alternam ~0,1 / grande) [FATO, medido pela alternância das diferenças]. Isso explica a visibilidade de 2 quadros da mão e o blur de 1–2 quadros: cada "instante" desenhado dura 2 quadros de arquivo.

**[FATO] São dois tapas, não um.** A primeira passada não documentou nenhum (grep "tapa" = 0); a segunda passada mede dois, com a mesma estrutura, na mesma nádega:

| Evento | Tapa 1 | Tapa 2 |
|---|---|---|
| Contato (mão sobre a nádega) | 18,25–18,29 s (f_0439–f_0440) | 19,71–19,75 s (f_0474–f_0475) |
| Saída da mão | 18,33–18,38 s (f_0441–f_0442) | 19,79–19,83 s (f_0476–f_0477) |
| Mão no espelho (afastando-se) | 18,33–18,75 s | 19,83–20,42 s |
| Blur de impacto (tecido) | 19,00 s (f_0457, 1 quadro) | 20,46–20,50 s (f_0492–f_0493, 2 quadros) |
| Marca (impressão da mão) | aparece 19,04 s (f_0458) | reforçada 20,54 s (f_0494) |

**[FATO] A mão.** Entra pela base-direita do quadro (a ponta dos dedos aparece 1 quadro antes do contato no tapa 2 — f_0473, 19,67 s); palma espalmada sobre a nádega, dedos juntos apontando para cima-esquerda, punho na base-direita; levanta imediatamente após o contato (não há apoio nem deslizamento — o contato dura 2 quadros, 0,08 s). Tom bronzeado/escuro, distinto da pele pálida dela — é a mão do parceiro em POV, flutuante (sem braço visível), a mesma convenção das mãos flutuantes do V11. A mão não vem de um gesto visível antes do contato (não há quadro de aproximação — a mão aparece já sobre a nádega; a velocidade de aproximação é [NÃO OBSERVÁVEL]). Uma forma escura de mão/antebraço cruza a base-esquerda do quadro por 1 quadro 0,08 s após cada blur (19,08 s e 20,58 s) — direção e identidade [NÃO OBSERVÁVEL].

**[FATO] O lado.** O tapa cai na nádega do **lado direito do quadro** (a primeira passada e o dono chamaram-na "direita"). [ESTIMATIVA] Com as costas para a câmera, a nádega do lado direito do quadro é a nádega anatômica **esquerda** dela (o mesmo lado do espelho). Para o produto, o fato que importa é a unilateralidade: só a nádega atingida marca — a outra nunca marca; o mapeamento para `glute_l`/`glute_r` do jogo precisa ser resolvido contra a nomeação espelhada (ver N5 item 2: o "_l"/"_r" do jogo é espelhado vs o esqueleto) e não deve ser assumido aqui.

**[FATO] A marca.** Impressão da mão em vermelho (dedos distintos) sobre a nádega atingida, a partir de **19,04 s**; a fração de vermelho na caixa da nádega direita salta de 0,020 (linha de base 17,00–18,50 s) para 0,287 em 19,00 s; reforçada em **20,54 s** (segundo tapa); **persiste até o fade (~51 s), sem nunca voltar à linha de base** (0,06–0,35 conforme a fase do ciclo; patamar tardio 0,077–0,085 em 43,5–50,5 s; 0,000 em 51,0+ s no fade). Duração: ~32 s. **Não há terceiro tapa em 33–34 s** (nenhuma mão em 21–36 s, verificado quadro a quadro em pranchas 21–31 s e 31–36 s): a impressão de que a marca fica mais forte por volta de 33–34 s é fase do ciclo + persistência da marca (fração 0,30–0,35 em 29–32,5 s, 0,348 em 33,50 s, mas 0,030 em 33,00 s).

**[FATO] A reação.** O rosto muda de (b) para (c) **no mesmo quadro do primeiro impacto** (19,00 s — não no contato, 18,25 s): boca passa a "o", olhos fecham. **Dois corações rosas pequenos surgem flanqueando o rosto no espelho em 19,00 s** (ausentes em 18,00 s; presentes em 19,00 e 19,13 s; confirmados em varredura 1 fps de 7–52 s) e **persistem até o fade (~51 s)** — um marcador gráfico P-5 novo, ausente da primeira passada. O segundo tapa não produz mudança nova de rosto (já em (c)). O corpo não dá sobressalto visível além do blur local do tecido — o "sobressalto" é o blur unilateral da nádega, não um deslocamento do quadril (a largura aparente do quadril não muda nos quadros de impacto além do blur). A reação é, portanto, **imediata ao impacto** (mesmo quadro), não ao contato.

**[FATO] Ritmo.** O loop acelera após os tapas: intervalos entre picos da vermelhidão da nádega esquerda ~0,79–1,12 s (7–18 s) → ~0,83–0,87 s (22–25 s) → 0,54–0,66 s (25,4–29,5 s) → 0,42–0,50 s (30–36 s); depois a pausa (36–41 s, sem oscilação periódica). A aceleração é progressiva a partir de ~25 s (~5 s após o tapa 2). [INTERPRETAÇÃO] A causalidade com os tapas é plausível mas não provada (pode ser também a subida pré-clímax); os intervalos são [FATO].

**[FATO] Relação com o fluido.** Os tapas (19–20 s) antecedem o fluido (primeira gota 41,67–41,79 s) em ~21 s, com a pausa (36–41,7 s) entre eles. O tapa **não muda a gramática** do evento do V8 (§1.4.1): o fluido continua depositado, sem jato aéreo, com a peça oculta. O tapa é um canal de impulso (golpe + resposta do tecido + reação), distinto do dent de pressão sustentada — ver §1.4.1 (achado 3, controle positivo) e critérios V8-C8–C10.

**[FATO] Contexto.** O telefone (0–6,92 s) é uma imagem essencialmente estática: uma mão segura o celular, na tela a personagem (cabelo azul-roxo, saia xadrez verde/vermelha, casaco preto com dourado, babado branco) aponta para a câmera, sorrindo, boca aberta; o texto é "🔥 LIVE P.M 5:00" (ícone de chama antes de LIVE). A passagem para a vista traseira é um dissolve de ~2 quadros (6,92–6,96 s), não corte duro. O overlay traseiro é "☾ REFRESH A.M 3:00 For In35" ([CORREÇÃO] "For In35", não "For 1Q35"; o sentido de "In35" é [NÃO OBSERVÁVEL]).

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
- **[FATO, 2026-12-06, segunda passada a 25 fps] Mão do parceiro — configuração
  medida:** claramente legível em s 10,5 / 15,0 / 20,0 / 30,0 / 32,0 / 34,1 /
  36,0 — **idêntica em todos**: dedos espalmados sobre o topo da cabeça,
  pulso para cima-esquerda, viajando com a cabeça. Sem mudança de abertura
  dos dedos, de pressão ou de posição relativa à cabeça em nenhum deles —
  inclusive durante a batida (s 30–33) e no início do fluido (34,08 s). Em
  s 1,0–8,0 a mão **não é separadamente resolvível** (escuro-sobre-escuro: a
  mão tem a cor da massa do parceiro e do fundo) — [NÃO OBSERVÁVEL] nesses
  quadros exatos; a configuração idêntica sempre que legível sustenta a
  leitura de continuidade (s 0–37). No trecho frontal (s 39–46) nenhuma mão
  é visível (fora de quadro).
- **[FATO, 2026-12-06] Dedo levantado — gesto estático, não movimento:** em
  s 1,0 / 4,0 / 8,0 o indicador direito está na **mesma posição e ângulo**
  (erguido junto ao peito, demais dedos enrolados) — sem oscilação, tremor
  ou deslocamento. É um gesto **mantido**, não um movimento. Abaixado a
  partir de s 10 (mão ao lado do corpo, braço ao longo do tronco); a
  transição segue escondida pelo flash de s 9,4–9,7.
- **[FATO, 2026-12-06] Outra mão dela (esquerda):** nunca visível em nenhum
  quadro examinado (s 1,0–39,5) — fora de quadro ou atrás do corpo
  ([NÃO OBSERVÁVEL]).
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
- **[INTERPRETAÇÃO, 2026-12-06, segunda passada]** As mãos não dirigem
  nenhuma mudança em V9: a mão do parceiro é uma **âncora estática** (mesma
  abertura e posição do início ao fim do perfil, sem reagir à batida ou ao
  fluido); a mão dela tem uma única troca de estado (o fim do gesto do dedo,
  ~s 9,5, escondido pelo flash), que precede qualquer mudança no contato ou
  na expressão. Para a N5, V9 é a referência do modo **apoio/âncora** — uma
  mão que repousa sobre um segmento e viaja com ele sem apertar, soltar ou
  empurrar — e do gesto **estático independente do ciclo** (dedo levantado
  mantido).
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

### 2.10 V10 — Enfermeira, oral em perfil, "testing" (dois tamanhos)

**Arquivo:** `e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4`
· **Duração:** 128,7 s · **Resolução:** 1280×720 @ 24 fps · **Áudio:** AAC —
presente, **não avaliável por quadros**.

**Autoria visível:** não-PeachyPop34 (outro traço — olhos de pálpebra pesada, paleta roxa apagada — sem marca; confirmado por Lucas em 2026-12-06).

**Aviso de escopo (2026-12-06).** A personagem do V10 é **outro desenho**
(enfermeira — touca branca com cruz, cabelo roxo escuro longo) — **não é a
personagem do V5**. A referência de personagem do produto continua sendo a
do V5; o valor do V10 é a **mecânica oral** (o loop, o ritmo, a gramática
do fluido, a reação por tamanho, o enquadramento por cartões de diálogo),
não a personagem. **O achado principal do V10 para o produto é a diferença
de tamanho da peça no oral** (comprimento + grossura, com a reação por
tamanho — §2.10.6): o V10 é o exemplo dessa diferença no oral, como o V5 é
o exemplo no traseiro. **O brilho branco NÃO é alvo** (ver §2.10.6 e
V10-C9): o brilho branco nos olhos dela e na peça no momento da alteração
do tamanho é floreio de desenho, detalhe inútil — documentado aqui para o
spec ser honesto sobre o que está no vídeo, mas marcado explicitamente
como **não-alvo** (mesma categoria da exclusão do P-7); não é marcador
gráfico nem estado.

#### 2.10.1 Postura

- **[FATO]** Uma personagem, cabelo roxo escuro longo (até abaixo dos
  ombros, cobrindo a lateral do rosto), touca branca de enfermeira com cruz
  vermelha, olhos pesados (pálpebras semicerradas, olhar para cima/de lado),
  blush nas bochechas, pequena pinta sob o olho visível, ombros nus
  visíveis na base do quadro. Nenhuma outra peça de roupa é visível no
  enquadramento.
- **[FATO]** Enquadramento: **close fixo em perfil** (rosto de lado, voltado
  para a direita), cabeça no terço esquerdo do quadro, peça entrando
  **horizontalmente pela direita**; fundo liso roxo em gradiente, **sem
  ambiente** (sem quarto, mesa, cama ou qualquer objeto — só a personagem,
  a peça e uma barra vertical branca à direita, o suporte/parede por onde a
  peça atravessa). O tamanho da cabeça/rosto no quadro é **constante** do
  início ao fim (sem zoom, sem push-in).
- **[FATO]** A cabeça oscila ao longo do eixo horizontal da peça
  (avanço/recuo); o tronco não aparece (só cabeça e ombros). **Nenhuma mão
  aparece em nenhum quadro** — nem a dela, nem a do parceiro.
- **Pose ROSE:** `low_front` oral em perfil (o perfil é o enquadramento de
  validação do alinhamento, como em V9 — o POV frontal esconde desvios de
  eixo). A diferença central para V3/V7 é que **a peça é ancorada** (não se
  move com a cabeça — a cabeça se move ao longo dela) e que **a peça muda
  de tamanho no meio da cena** (§2.10.6).

#### 2.10.2 Linha do tempo de estados (tempos medidos a 24 fps)

| Trecho | Estado | Gatilho |
|---|---|---|
| s 0–4,6 | Cartões de abertura sobre preto: "HEY, HURRY UP." (visto em 1,5 s) + "TAKE IT OUT ALREADY." (visto em 3,5 s) | Abertura |
| s 4,75–5,96 | Fade-in do preto para o perfil (a personagem aparece sozinha, sem a peça) | Fade |
| s 7–8 | **Entrada da peça:** a peça desliza da direita para dentro do quadro (a glande aparece; a ponta chega a ~x=700 em ~t=10 s); a boca está aberta, língua para fora, esperando | Entrada |
| s 6–41,6 | Loop oral, peça **pequena**: cabeça oscila ao longo do eixo da peça (~0,63 Hz); boca abre/fecha (aberta com a língua para fora no recuo, fechada em torno da peça no avanço); olhos pesados para cima/de lado; blush leve–moderado | Loop |
| s 41,62–43,33 | Fade para preto; cartão "NOT YET..." | Cartão |
| s 43,5–45,8 | Cartão "WE'RE JUST GETTING STARTED ♥" junta-se ao "NOT YET..." (os dois cartões juntos até ~45,5 s, desbotando) | Cartão |
| s 45,83–46,17 | **Flash/brilho branco** (9 quadros, brilho máximo 191,2 em 45,83 s): a peça e o olho dela brilham em branco — é o instante da alteração de tamanho (**não-alvo**, ver §2.10.6) | Transição |
| s ~46,2–96,4 | Loop oral, peça **grande**: ritmo irregular em ~47–70 s (sem pico de FFT limpo), depois ~1,3 Hz em 70–96 s; cabeça passa mais tempo profunda; blush mais forte; fio de saliva ~52 s; lágrima ~78 s | Loop |
| s 52,08–52,17 | **Blink preto** (3 quadros, 1251–1253): corte seco para preto no meio do loop, sem cartão e sem mudança de pose | Batida editorial |
| s 96,42–96,54 | **Flash branco de quadro inteiro** (4 quadros) — transição editorial para o fluido (**não-alvo** como dispositivo; o dispositivo de transição do produto é o fade) | Flash |
| s ~96,9 | **Início do fluido:** respingo/depósito branco sobre a haste/base e junto à boca; a boca sai da peça no mesmo instante (sem pausa prévia) | Fluido |
| s 96,9–102 | Fluido persiste sobre a peça/rosto (sem crescimento visível após ~98 s); boca fora da peça; olhos fechados, lágrima escorrendo | Resíduo |
| s 102,33–104,88 | Fade para preto | Fade |
| s ~106–112 | **Loop pós-fluido (mais escuro):** a peça volta a engajar, com resíduo desenhado como textura hachurada/pontilhada sobre cabelo, rosto e peça/base; olhos fechados, lágrima; sem fluido novo | Resíduo |
| s ~112–113,25 | Fade para preto | Fade |
| s 114,5–119,5 | Cartões de encerramento sobre preto: "TESTING COMPLETE." (visto em 114,5 s) + "RESULTS ARE... INCONCLUSIVE." (visto em 117,5–119,5 s) | Cartão |
| s 120,5–123,9 | Cartões: "...FURTHER TESTING REQUIRED ♥" (visto sozinho em 120,5 s) + "I'LL SEE YOU TOMORROW" (visto em 121,5–123,5 s) | Cartão |
| s 123,92–128,7 | Preto até o fim do arquivo | Fim |

#### 2.10.3 Respiração

- **[FATO]** Nenhum ciclo respiratório separável do movimento principal: o
  tronco não aparece no enquadramento (só cabeça e ombros em perfil) e o
  movimento visível é todo a oscilação da cabeça ao longo do eixo da peça.
- **[NÃO OBSERVÁVEL]** Se há respiração como canal próprio (o enquadramento
  não mostra o tórax). **Método:** não há método por vídeo — decidir no
  projeto (canal próprio, como em §1.8).

#### 2.10.4 Toque (dois pontos, sem mãos)

- **[FATO] Contatos presentes:** dois — (i) boca↔peça (eixo); (ii)
  peça↔suporte (a peça atravessa a barra vertical branca à direita e é
  ancorada nela — a peça não se desloca com a cabeça).
- **[FATO] Boca↔peça:** contato intermitente por desenho do ciclo — a boca
  fecha-se em torno da peça no avanço (lábios esticados ao redor da haste)
  e abre-se no recuo (lábios entreabertos, língua rosa para fora, visível
  em t=8, 10, 50, 52 s). A língua aparece **só no recuo** (nunca durante o
  avanço engajado). Não há lambida como regime próprio (diferente de V6-E,
  que é lambidas em blocos) — a língua é a posição de repouso da boca fora
  da peça.
- **[FATO] Saliva:** fio fino pendendo da língua/lábio em ~52,0 s (visível
  em 52,04 s, gotejando). Não há fios persistentes como em V9 nem gotícula
  fixa como em V7 — é um fio único, transitório, logo após a mudança de
  tamanho.
- **[FATO] Sem mãos:** nenhuma mão aparece em nenhum quadro amostrado (1 fps
  em todo o vídeo + 24 fps nos trechos de transição). A peça não é segurada,
  guiada ou estabilizada por mão alguma — a âncora é o suporte. Para a N5,
  o V10 é o caso-limite oposto ao V7: **oral sem mão** (a peça se sustenta
  pelo suporte, não pela pegada).

#### 2.10.5 Reações (escada por tamanho, não por tempo)

- **[FATO] Estados de expressão observáveis:**
  - (a) **Olhos pesados para cima/de lado + boca aberta com a língua para
    fora**, blush leve: peça pequena (s 6–41), no recuo do ciclo. É o estado
    dominante da primeira metade.
  - (b) **Olhos pesados + boca fechada em torno da peça**, blush moderado:
    peça pequena, no avanço do ciclo; e peça grande no início (s 47–70).
  - (c) **Olhos fechados/semicerrados + boca em torno da peça**, blush
    forte, lágrima: peça grande, s ~78–96. A lágrima aparece primeiro como
    gotícula no canto do olho (~78 s) e vira filete escorrendo pela
    bochecha até ~90 s. Não há lágrima em nenhum quadro da peça pequena.
  - (d) **Olhos fechados + lágrima + boca fora da peça**, fluido presente:
    s 96,9–102 e loop pós-fluido s 106–112. A expressão de (d) é a mesma de
    (c) — o fluido não muda o rosto.
- **[FATO] Rubor:** presente desde a abertura; **aprofunda-se com o tamanho
  da peça** (leve na peça pequena, forte na peça grande, máximo no
  pós-fluido). Qualitativo — não medido por cor.
- **[FATO] Olhar:** sempre para cima/de lado, nunca para a câmera (o
  enquadramento é perfil — não há olhar para a câmera em nenhum quadro) e
  nunca fixo na peça.
- **[INTERPRETAÇÃO]** A reação é uma **escada por tamanho**, não por tempo
  decorrido: os estágios mudam no degrau de tamanho (~46 s), não
  gradualmente ao longo do vídeo. A peça pequena sustenta (a)/(b) por ~36 s
  sem progressão visível; a peça grande produz (c) em ~30 s (lágrima em
  ~78 s, ~32 s após o degrau). O driver é a magnitude do estímulo
  (tamanho), como no V5 — aqui no oral, em uma única cena contínua, sem
  inserts de régua.

#### 2.10.6 Diferença de tamanho no oral (o achado principal)

- **[FATO] A peça muda de tamanho duas vezes; a primeira é marcada pelos
  cartões e pelo flash, a segunda não tem marcador editorial.** Medido a
  24 fps, em px a 1280×720 (não há régua no vídeo — comprimentos e
  grossuras são relativos, não absolutos; as razões abaixo usam a própria
  peça e a cabeça como referência interna).
  - **Passo 1 (~45,8–46,2 s):** cartões "NOT YET..." / "WE'RE JUST GETTING
    STARTED ♥" (s 41,6–45,8) + flash/brilho branco (45,83–46,17 s, 9
    quadros) → a peça volta **maior**. Grossura da haste medida por coluna
    em x=880: **73–75 px (peça pequena, t=10/30 s) → 122–123 px (peça
    grande, t=50–61 s)**, fator **×1,65**.
  - **Passo 2 (~62 s, sem flash e sem cartão):** a haste vai de 122–123 px
    para **141–146 px (t=62–73, 80, 90 s)**, fator **×1,18 sobre o passo 1,
    ×1,95 sobre a peça pequena**. A grossura varia ±~20 px com a
    profundidade média da cabeça, então a separação entre "segundo degrau
    discreto" e "engrossamento gradual" não é limpa — **[ESTIMATIVA]** com
    a premissa explícita de que as leituras diretas por quadro (122 em
    t=58–61 → 146 em t=62–64 → 123 em t=65 → 142–146 em t=66–72) mostram
    dois patamares, não uma rampa monotônica.
  - **Glande (bulbo cinza, quadros de recuo):** pequena **~60 px de largura
    × ~50 px de altura** (t=8–10 s) → grande **~100 px × ~95 px**
    (t=50 s), fator **×~1,7 em largura, ×~1,9 em altura**.
  - **Comprimento: [NÃO OBSERVÁVEL] como razão limpa.** A ponta da glande
    em repouso fica na mesma posição nas duas fases (~x=700), mas o
    comprimento visível não é ratioável porque o suporte também muda: a
    barra vertical branca à direita alarga (borda esquerda a y=100:
    x≈1019 em t=10 s → x≈855 em t=90 s) e o bulbo da base cresce junto.
    O crescimento mensurável é **grossura + glande**; o comprimento não é
    resolvível por este enquadramento.
- **[FATO] O ritmo muda com o tamanho.** FFT (janelas a 24 fps, dois sinais
  independentes — centroide do cabelo e borda esquerda da haste — com o
  mesmo pico): peça pequena **~0,63 Hz (período ~1,6 s)** em 10–40 s;
  peça grande **~1,3 Hz (período ~0,77 s)** em 70–96 s. A janela 47–70 s
  (logo após o degrau) **não tem pico limpo** — só deriva lenta
  (0,04–0,13 Hz): o ritmo fica irregular por ~20 s após a mudança de
  tamanho e só depois assenta no novo regime. **[INTERPRETAÇÃO]** O ritmo
  **dobra** após o degrau de tamanho, com um transitório irregular de
  ~20 s — o análogo oral do transitório de adaptação do V5 (§2.5.11: avanço
  ~1,8× por ~8–10 s após um aumento de magnitude). Aqui o transitório é no
  ritmo, não no avanço — e dura mais (~20 s).
- **[FATO] A reação muda com o tamanho (a escada do §2.10.5).** Peça
  pequena: ritmo ~0,63 Hz, blush leve, sem lágrima, sem fio de saliva.
  Peça grande: ritmo ~1,3 Hz, blush forte, fio de saliva ~52 s, lágrima
  ~78 s, filete escorrendo ~90 s. **Os cartões de abertura ("HEY, HURRY
  UP." / "TAKE IT OUT ALREADY.", s 0–4,6) NÃO são reação ao tamanho** —
  eles precedem a entrada da peça (a peça só entra em s 7–8): são a
  impaciência de abertura ("anda logo, tira logo"), não uma reação medida
  à peça pequena. Os cartões que marcam o tamanho são os do meio ("NOT
  YET..." / "WE'RE JUST GETTING STARTED ♥") — eles vêm **depois** do loop
  da peça pequena e **antes** da peça grande, como os inserts da régua no
  V5.
- **[FATO, não-alvo] O brilho branco existe e NÃO é alvo.** No instante da
  alteração (45,83–46,17 s) a peça e o olho dela brilham em branco (brilho
  máximo 191,2 em 45,83 s; o olho segue brilhando em 46,5–47,5 s). É
  floreio de desenho — o destaque que o desenho usa para marcar a mudança
  de tamanho — e **não precisa ser reproduzido**: não é marcador gráfico
  (não entra na P-5), não é estado, não é reação. Mesma categoria da
  exclusão do P-7. O flash branco de quadro inteiro do clímax (96,42–96,54 s)
  é transição editorial, não alvo (o dispositivo de transição do produto é
  o fade, decisão registrada na folha de decisões).

#### 2.10.7 Progressão e clímax

- **[FATO] Progressão:** a intensidade não cresce por mudança de pose ou de
  enquadramento — cresce por **degrau de tamanho + acúmulo de marcadores**:
  cartões de abertura (s 0–4,6) → loop da peça pequena (s 6–41,6) → cartões
  do meio (s 41,6–45,8) → flash + peça grande (s 46,2) → fio de saliva
  (~52 s) → blink preto (52,1 s) → lágrima (~78 s) → filete escorrendo
  (~90 s) → flash + fluido (~96,9 s). Não há aceleração gradual do ciclo
  dentro de cada fase — o ritmo muda no degrau, não em rampa.
- **[FATO] Transição para o clímax — tempos cravados a 24 fps:** **não há
  pausa pré-clímax** — a boca está engajada até o flash de 96,42–96,54 s
  (último quadro limpo com a boca na peça: 96,0 s; quadro do flash:
  96,42–96,54 s). O fluido aparece **~0,4 s depois do flash**, no quadro
  em que a boca sai da peça. É o caso sem pausa do caminho fora (como
  V6-E2), não a pausa de V7/V9 (§1.5).
- **[FATO] Durante — fluido a 24 fps:** primeiro quadro com fluido
  **~96,9 s** (último limpo 96,83 s; primeiro com fluido 96,92 s) — a
  boca ainda está junto à haste no quadro do onset (engajada) e sai dela
  em ~0,1 s (em 97,0 s a peça já está claramente fora). O fluido aparece
  como **respingo/depósito branco sobre a haste e a base e junto à boca**
  — **sem arcos balísticos espessos como V3, sem fios aéreos finos como
  V7/V6-E2, sem trajetória em voo**. **Evento único, sem pulsos discretos
  contáveis:** o fluido aparece de uma vez e não cresce após ~98 s; a
  quantidade visível fica inalterada até o fade (~102 s). Não há
  escorrimento por gravidade legível depois do onset.
- **[FATO] Reação da peça:** **nenhuma reação observável.** A haste e a
  base, em resolução plena em 96,83 / 96,92 / 97,0 / 98,0 / 100,0 s:
  contorno, largura e posição **constantes** — sem pulsação, latejo,
  contração ou espessamento no fluido. (A mudança de tamanho é editorial,
  em s 46 e ~62 — não no clímax.)
- **[FATO] Depois:** s 96,9–102 mantém o fluido visível sobre a peça/rosto,
  boca fora da peça, olhos fechados com lágrima. Fade para preto
  102,33–104,88 s. **A peça volta a engajar em ~106 s** (loop pós-fluido
  s 106–112, **mais escuro** que o loop principal — grade
  escurecida): boca em torno da haste, resíduo desenhado como textura
  hachurada/pontilhada sobre cabelo, rosto e peça/base, olhos fechados com
  lágrima, sem fluido novo. Fade para preto ~112–113,25 s. **Não há
  relaxamento, afastamento nem retorno a neutro** — o vídeo termina nos
  cartões de encerramento.
- **[NÃO OBSERVÁVEL]** Áudio: não avaliável por quadros (a trilha existe;
  nada sobre vocalização pode ser afirmado).

#### 2.10.8 Interação entre as personagens

- **[FATO] POV/peça:** a peça é o único traço do parceiro e é **ancorada**
  (atravessa a barra branca à direita; não se move com a cabeça). O POV
  não inicia nenhum movimento visível durante o loop: não há avanço/recuo
  da peça, nem entrada/saída de mão. As únicas ações da peça são
  editoriais — a entrada deslizante (s 7–8) e as duas mudanças de tamanho
  (s ~46 e ~62), nenhuma delas um gesto do POV.
- **[INTERPRETAÇÃO] Quem conduz:** ela conduz o ritmo (oscilação da cabeça,
  profundidade, lágrima) e os cartões conduzem a estrutura (a "sessão de
  teste": abertura impaciente → teste com a peça pequena → "ainda não,
  estamos só começando" → teste com a peça grande → "teste completo,
  resultados inconclusivos" → "mais testes necessários, vejo você amanhã").
  O POV é um ponto de vista estático com a peça como referência fixa — o
  modo POV puro, sem corpo visível (como o V11, sem as mãos flutuantes).
- **[FATO] Os cartões são a máquina de estados do vídeo.** Quatro blocos
  sobre preto, sempre com a mesma caixa lilás: abertura (impaciência),
  meio (continuação), encerramento (resultado inconclusivo), continuação
  marcada (amanhã). O vídeo é uma **sessão de teste com resultado
  inconclusivo e continuação marcada** — não uma cena com arco fechado. É
  um regime de reação editorial próprio do V10: a reação não é só facial
  (escada por tamanho), é também textual (os cartões narram o teste).

#### 2.10.9 Câmera

- **[FATO]** Câmera **fixa** o vídeo inteiro: um único plano (close em
  perfil), sem cortes de câmera, sem mudança de ângulo, sem zoom. As
  únicas interrupções do plano são os fades para preto (cartões, fade-in
  s 4,75–5,96, fade-out s 102,33–104,88 e ~112–113,25), o blink preto de
  3 quadros em 52,08–52,17 s e os dois flashes brancos (45,83–46,17 s e
  96,42–96,54 s). O enquadramento nunca muda — a cabeça mantém o mesmo
  tamanho no quadro do início ao fim.
- **[FATO]** A barra vertical branca à direita é o único elemento de
  "cenário" além do fundo liso roxo. Sua borda esquerda desloca-se para a
  esquerda ao longo do vídeo (x≈1019 em t=10 s → x≈855 em t=90 s, a
  y=100) — acompanha o crescimento da peça, não é um cenário fixo.
- **[INTERPRETAÇÃO]** O perfil fixo é o enquadramento de validação do
  alinhamento boca↔peça (como em V9): qualquer desvio de eixo seria
  legível aqui; o POV frontal o esconderia.

#### 2.10.10 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V10-C1 | Eixo | Cabeça move-se ao longo do eixo horizontal da peça, sem desvio vertical sistemático | Trajetória da cabeça em perfil (análise quadro a quadro a 24 fps) |
| V10-C2 | Dois tamanhos | Haste ~74 px (pequena) → ~122 px (passo 1) → ~144 px (passo 2) a x=880, 1280×720; glande ~60×50 px → ~100×95 px | Razões ×1,65 e ×1,95 na grossura; ×~1,7–1,9 na glande; comprimento [NÃO OBSERVÁVEL] como razão limpa |
| V10-C3 | Ritmo por tamanho | Peça pequena ~0,63 Hz (período ~1,6 s); peça grande ~1,3 Hz (período ~0,77 s); janela 47–70 s irregular, sem pico limpo | FFT em janelas a 24 fps; o ritmo dobra no degrau, com transitório irregular de ~20 s |
| V10-C4 | Cartões como estados | 4 blocos: abertura s 0–4,6 ("HEY, HURRY UP." / "TAKE IT OUT ALREADY.") → meio s 41,6–45,8 ("NOT YET..." / "WE'RE JUST GETTING STARTED ♥") → encerramento s 114,5–119,5 ("TESTING COMPLETE." / "RESULTS ARE... INCONCLUSIVE.") → continuação s 120,5–123,9 ("...FURTHER TESTING REQUIRED ♥" / "I'LL SEE YOU TOMORROW") | Tempos medidos a 24 fps; os cartões marcam o degrau de tamanho e o resultado inconclusivo |
| V10-C5 | Escada por tamanho | Peça pequena: blush leve, sem lágrima, sem saliva; peça grande: blush forte, fio de saliva ~52 s, lágrima ~78 s, filete ~90 s | Estágios por tamanho, não por tempo; a lágrima só existe na peça grande |
| V10-C6 | Clímax | Flash 96,42–96,54 s → fluido ~96,9 s (respingo/depósito sobre haste/base e boca, sem jato aéreo, sem pulsos) → fade 102,33–104,88 s → loop pós-fluido com resíduo s 106–112 (mais escuro) → fade ~112–113,25 s | Teste de estado flash → fluido → resíduo → reengaje; gramática de depósito (não P-4) |
| V10-C7 | Sem pausa pré-clímax | Boca engajada até o flash (96,0 s limpo); fluido ~0,4 s depois do flash, simultâneo à saída da boca | Contraponto a V7/V9 (§1.5); caso sem pausa do caminho fora |
| V10-C8 | Sem mãos | Nenhuma mão em nenhum quadro; a peça é ancorada no suporte | Oral sem mão — caso-limite oposto ao V7 |
| V10-C9 | Brilho branco não-alvo | Brilho branco na peça e no olho em 45,83–46,17 s (e olho brilhando em 46,5–47,5 s) existe no vídeo e **não é reproduzido**; flash de quadro inteiro em 96,42–96,54 s é transição editorial, não alvo | Exclusão explícita (categoria P-7); não tratar como marcador gráfico nem estado |

---

### 2.11 V11 — Pijama, mãos flutuantes, titjob e cum (pixel-art)

**Arquivo:** `bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4`
· **Duração:** 41,6 s · **Resolução:** 518×720 @ 60 fps · **Áudio:** ausente
(só vídeo) · **Cenário:** cama — travesseiro branco sob a cabeça, lençóis
brancos, fundo lilás-azulado liso; câmera fixa o vídeo inteiro, sem corte de
plano (só flashes, dissolve e reinício). Renderização em pixel-art (pixels
visíveis, paleta limitada).

**Referência para quatro coisas, registrar as quatro:** (a) **interação com
roupa** (desabotoar o pijama, retirar o sutiã); (b) **o modo de mãos
flutuantes** (as mãos e a peça são flutuantes, sem corpo visível — o modo
POV); (c) **titjob** (a peça entre os seios); (d) **cum** (a ejaculação no
rosto/peito). A personagem é OUTRO desenho (cabelo azul escuro curto, pijama
azul claro de bolinhas) — não é a personagem do V5; a referência de
personagem do produto continua sendo a do V5. O valor do V11 é a
**interação/mecânica**, não a personagem.

#### 2.11.1 Postura

- **[FATO]** Uma personagem, cabelo azul escuro curto até o queixo, **supina na
  cama**, cabeça no travesseiro, corpo de frente para a câmera (vista
  superior/frontal, enquadramento fixo do rosto à cintura — as pernas aparecem
  só até a cintura da calça do pijama). Tronco imóvel o vídeo inteiro.
- **[FATO] Braço direito dela levantado ao lado da cabeça** (mão fechada,
  dedos enrolados, punho junto à cabeça) — **estático o vídeo inteiro** (t=0
  até o reinício); **braço esquerdo abaixado ao lado do corpo**, mão junto ao
  quadril — também estático. As mãos dela **nunca participam de nada**: nem
  da roupa, nem do titjob, nem do clímax. É o caso mais limpo do conjunto de
  "mãos dela como pose, não como ação".
- **[FATO]** Pijama azul claro de bolinhas brancas: parte de cima abotoada na
  frente (botões escuros, gola com debrum), calça com cordão/laço na cintura.
  Sutiã rosa claro, alças sobre os ombros, bojo com detalhe central. **A
  calça do pijama nunca é tocada nem retirada** — fica abotoada/amarrada do
  início ao fim.
- **Pose ROSE:** supina deitada — **não existe na ROSE** (como a supina de
  V6-D, N1, backlog). O que o V11 prova para o produto não é a pose, e sim a
  **interação com roupa + o modo de mãos flutuantes + o titjob + o cum** —
  quatro mecanismos que não dependem da pose supina.
- **[NÃO OBSERVÁVEL]** Postura inferior (pernas estendidas? dobradas?) — o
  enquadramento corta na cintura da calça.

#### 2.11.2 Linha do tempo de estados (tempos medidos a 60 fps)

| Trecho | Estado | Gatilho |
|---|---|---|
| s 0–0,58 | Pijama abotoado; duas mãos flutuantes juntas na frente do peito (sobre os botões); mão direita dela levantada, esquerda ao lado | Início (o vídeo começa com as mãos já no pijama) |
| s 0,58–1,0 | **Desabotoar, 1º tempo:** as duas mãos flutuantes puxam as abas para os lados — abertura parcial no alto (gola/decote), sutiã rosa visível na fresta | Mãos flutuantes |
| s 1,1–1,25 | **Fecha de novo:** as abas voltam juntas, mãos juntas no centro — o pijama fecha (tease: abre, fecha, abre) | Mãos flutuantes |
| s 1,3–1,5 | **Desabotoar, 2º tempo:** as mãos puxam as abas para os lados e o pijama abre por inteiro — sutiã rosa totalmente visível, abas caídas para os lados do tronco | Mãos flutuantes |
| s 1,5–~2,4 | Pijama aberto (abas para os lados, mangas nos braços); sutiã rosa à mostra; mãos flutuantes fora de quadro | Roupa aberta |
| s ~2,4–4,25 | **Mão flutuante no abdômen:** uma só mão flutuante, palma para baixo, dedos apontando para baixo, pressionando o centro do abdômen logo abaixo do sutiã | Mão flutuante |
| s 4,3–4,5 | **Sutiã sai:** o sutiã desliza para baixo em ~0,2 s com blur de movimento (borrão rosa descendo) e some abaixo do quadro; seios expostos | Mão flutuante |
| s 4,5–~6,0 | Seios expostos; pijama aberto; sem peça, sem mãos (só a mão direita dela levantada) | Roupa retirada |
| s ~6,0–6,3 | **A peça entra:** uma mão flutuante traz a peça da direita, na horizontal (haste branca, glande vermelha) | Mão flutuante |
| s 6,3–7,0 | A peça gira para a vertical entre os seios e se posiciona (primeiros pixels brancos da haste no centro em ~6,3 s; vertical e em posição em ~7,0 s) | Mão flutuante |
| s 7,0–12,4 | **Titjob sem mãos:** a peça oscila verticalmente entre os seios, sem mãos flutuantes (só a peça e os seios) | Ciclo |
| s ~12,4–27,8 | **Titjob com mãos:** duas mãos flutuantes aparecem ao mesmo tempo (~12,4 s) nas laterais externas dos seios e seguram/apertam os seios ao redor da peça; a peça segue oscilando | Mãos flutuantes |
| s ~27,80 | **Flash branco 1:** o quadro inteiro esmaece para branco por ~0,1 s (pico de diferença 51,7) — antes do fluido | Flash (marcador editorial) |
| s ~28,4–28,5 | **Início do fluido:** primeiro fio fino branco no pescoço/peito (~28,4 s); flash branco 2 em ~28,50 s (fração branca 0,63; pico de diferença 31,7) | Fluido |
| s 28,6–29,5 | Fios brancos finos sobre rosto/pescoço/peito (bochecha, testa, entre os seios); a peça segue ciclando, baixa; mãos flutuantes seguem segurando | Fluido (engrossando) |
| s ~29,62 | **Flash branco 3** (pico de diferença 50,5; fração branca 0,63) — o quadro esmaece de novo por ~0,1 s | Flash |
| s 29,9–31,75 | Fluido mais grosso (mais fios, cobertura maior no rosto/pescoço/peito); titjob continua até ~31,7 s | Fluido + ciclo |
| s ~31,75 | **Saída por corte:** a peça E as duas mãos flutuantes somem juntas num corte (~0,1 s; contagem de pixels vermelhos 6.670 → 2.141 entre 31,70 e 31,80 s) — sem deslizar, sem fade | Corte |
| s 31,8–38,8 | **Resíduo congelado:** quadro estático (sem movimento — contagem de pixels vermelhos 1.727–1.746 e fração branca 0,472–0,491 constantes): seios nus, fios de fluido no rosto/peito, sem peça, sem mãos, expressão idêntica | Resíduo |
| s 39,5–39,9 | **Dissolve pontilhado** (padrão de meio-tom sobre o quadro) | Dissolve |
| s 39,9–40,85 | **Azul sólido** (fração branca 0,000 em 40,00 s) | Transição |
| s 40,9–41,6 | **Reinício do loop:** a pose de abertura de novo (pijama abotoado, mesmas cores — média RGB 183/196/219 vs. 186/195/216 em t=0; média |diferença| ≈ 8,3 — mesma pose e enquadramento, não pixel-idêntica) | Loop fechado |

#### 2.11.3 Respiração

- **[FATO]** O tronco é imóvel e o peito não tem ciclo próprio separável: o
  único movimento do tronco é o balanço sutil dos seios com o ciclo da peça e
  com a pressão das mãos. Não há expansão/contração torácica periódica
  legível a 60 fps.
- **[INTERPRETAÇÃO]** Como em V7–V9, não há respiração como camada própria
  neste vídeo. A respiração da ROSE em supino/titjob precisa ser canal
  próprio — a referência não fornece uma.
- **[NÃO OBSERVÁVEL]** Se os seios têm componente periódica fora de fase com
  a peça (o squash dos seios com o ciclo é sutil demais para separar da
  compressão das mãos no pixel-art).

#### 2.11.4 Toque

**Roupa — o achado principal (mecanismo genérico, vai pelo sandbox, S2i):**

- **[FATO] Desabotoar em dois tempos (tease).** Duas mãos flutuantes, uma por
  aba, trabalham a frente do pijama: as mãos começam juntas no centro (sobre
  os botões, dedos entrelaçados sobre a frente); puxam as abas para os lados
  (1º tempo, ~0,58–1,0 s — abertura parcial só no alto, gola/decote, sutiã
  visível na fresta); **voltam juntas e o pijama fecha** (~1,1–1,25 s); puxam
  de novo e o pijama abre por inteiro (2º tempo, ~1,3–1,5 s — maior pico de
  diferença do trecho, 11,3). Depois de aberto, as abas ficam caídas para os
  lados do tronco e as mãos saem de quadro. Os botões não são mostrados
  soltando um a um — a abertura é o **afastamento das abas**, não o desabotoar
  botão a botão.
- **[FATO] As mãos do desabotoar são flutuantes, não dela.** As duas mãos
  dela estão ocupadas o tempo todo (direita levantada junto à cabeça,
  esquerda ao lado do corpo) — as mãos no pijama não têm braço nem manga e
  entram pelas laterais do quadro. É a prova mais limpa do conjunto de que a
  interação com roupa é feita **pelas mãos flutuantes do modo POV**, não
  pelas mãos da personagem.
- **[FATO] Retirar o sutiã: mão no abdômen + deslize para baixo.** Uma só mão
  flutuante (~2,4–4,35 s), palma para baixo, dedos apontando para baixo,
  pressiona o centro do abdômen logo abaixo do sutiã (âncora/pressão — não
  puxa o sutiã por cima); em ~4,3–4,5 s o sutiã **desliza para baixo como um
  todo** (bojos + alças) com blur de movimento vertical e some abaixo do
  quadro em ~0,2 s (mancha rosa no rodapé do quadro em 4,45 s; nada em
  4,5 s). Não há desengate visível (nem atrás, nem no centro) — o mecanismo
  desenhado é **deslizar para baixo e sumir**, não desabotoar/desenganchar.
  [NÃO OBSERVÁVEL] o caminho exato das alças (pixel-art + blur impedem
  resolver se as alças escorregam dos ombros ou somem junto com o bojo).
- **[FATO] A calça do pijama não é tocada.** Cordão/laço na cintura visível
  em todos os quadros; nenhuma mão se aproxima da cintura.
- **[INTERPRETAÇÃO]** Para o mecanismo genérico (S2i/Claude): desabotoar =
  duas mãos, uma por aba, puxando para os lados, em dois tempos (parcial →
  fecha → total); retirar = uma mão pressionando o abdômen como âncora +
  deslize da peça para baixo com blur, fora do quadro. O que o vídeo NÃO
  mostra (e o mecanismo não precisa inventar): botão a botão, desengate do
  sutiã, e qualquer interação com a parte de baixo.
- **[FATO]** O outro modo de abertura de roupa — **por ela mesma** — está em
  §2.12 (V12): a mão esquerda dela pinça o cursor do zíper e puxa para
  baixo, em um puxão contínuo; a roupa fica aberta no corpo. O contraste
  completo (por ela mesma vs. pelo parceiro) e a regra de produto
  (remoção total → some; abertura → permanece vestida) estão em §2.12.4.

**Mãos flutuantes — pegada (o requisito de pegar por lado, no modo POV):**

- **[FATO] Pegada do titjob — configuração medida.** Duas mãos flutuantes,
  uma por seio, aparecem ao mesmo tempo (~12,4 s) e seguram até ~31,75 s:
  cada mão envolve a **lateral externa** de um seio, dedos enrolados ao redor
  do tecido externo (4 dedos visíveis enrolando a lateral, polegar na parte
  superior-externa), dedos apontando para dentro/para baixo — **apertando os
  seios um contra o outro ao redor da haste**. Mãos pequenas (punho à ponta
  dos dedos ~60 px), cor da pele, sem braço visível.
- **[FATO] A pegada é fixa — não há abrir/fechar com o ciclo.** Comparação
  ampliada da mão esquerda em fase baixa (t=15,0 s, peça embaixo) e fase alta
  (t=15,3 s, peça em cima): mesma posição, mesma curvatura dos dedos, sem
  abertura ou fechamento mensurável. As mãos **seguram e pressionam**; quem
  se move é a peça. É o modo **fixação** da N5 (manter a peça no eixo), não
  o modo deslizamento — e é a referência do modo POV em que as mãos
  flutuantes fazem o trabalho que em V7/V9 é apoio/âncora.
- **[FATO] As mãos flutuantes entram e saem por corte.** Entram as duas de
  uma vez (~12,4 s, sem deslizar de fora do quadro — aparecem nas laterais
  dos seios); saem as duas de uma vez junto com a peça (~31,75 s, corte).
  Entre 12,4 e 31,75 s estão sempre presentes e sempre na mesma posição.
- **[FATO] Mão que traz a peça (~6,0–7,0 s).** Uma mão flutuante traz a peça
  da direita na horizontal (segurando a haste), gira-a para a vertical entre
  os seios e a posiciona (~6,3 s entra no centro; ~7,0 s vertical e em
  posição). Depois a mão some — a peça fica sozinha entre os seios até as
  mãos do titjob chegarem (~12,4 s).
- **[INTERPRETAÇÃO]** O V11 é a referência do requisito de pegar por lado
  (pegar em cada seio separadamente, abrir/fechar mais): cada mão flutuante
  segura um seio, por lado, com pegada própria — e a compressão é o que fecha
  o sulco ao redor da peça. O que o vídeo NÃO mostra é a variação de
  pressão (abrir/fechar mais): a pegada é uma só, fixa, do início ao fim do
  titjob. A variação de aperto por lado é trabalho da N5, sem referência de
  variação neste vídeo.

**Titjob — o ciclo:**

- **[FATO] Frequência e amplitude medidas.** A peça oscila verticalmente
  entre os seios: FFT do centroide vermelho (glande + aréolas) em 13–27,8 s
  tem pico em **~1,15 Hz (período ~0,87 s)**; contagem visual de ciclos
  (baixo → alto → baixo) dá 0,7–0,9 s por ciclo; o padrão de picos de
  diferença entre quadros repete a cada ~0,82 s. **Período ~0,85 s
  (0,7–1,0 s conforme o ciclo), ~1,2 Hz.** Da entrada da peça (~7,0 s) à
  saída (~31,75 s) são ~25 s de ciclo → ~29 ciclos; com as mãos
  (~12,4–31,75 s, 19,35 s) → ~23 ciclos.
- **[FATO] Excursão vertical medida.** A ponta da glande vai do alto do
  sulco (junto ao pescoço, y≈0,39 da altura do quadro) ao baixo do sulco
  (junto ao abdômen, y≈0,58) — **~0,20 da altura do quadro (~140 px)**. Em
  fase alta a haste inteira fica visível entre os seios (da glande junto ao
  pescoço à base junto ao abdômen); em fase baixa só a ponta da glande
  aparece embaixo (a haste fica escondida entre/atrás dos seios). A peça
  nunca sai do sulco durante o titjob — não há retirada/pausa.
- **[FATO] Peça — dimensões visuais.** Haste branca, glande vermelha; em
  fase alta o comprimento visível é ~0,30 da altura do quadro (~215 px),
  largura da haste ~35–40 px, glande ~45 px de largura (razão
  comprimento/largura ~5,5–6). Tamanho **constante** o vídeo inteiro — não há
  crescimento como no V5 (R0/R1/R2) nem no V10.
- **[FATO] Os seios são pressionados juntos ao redor da haste.** Com as mãos
  flutuantes, o sulco fecha ao redor da haste (os seios se tocam no centro);
  sem as mãos (7,0–12,4 s) o sulco fica mais aberto e a haste mais visível.
  A compressão é estática (mãos fixas); o que varia com o ciclo é a posição
  da peça, não a pressão.
- **[ESTIMATIVA]** O sulco abre/fecha sutilmente com a posição da peça (mais
  fechado em fase alta, mais aberto em fase baixa) — sutil demais para medir
  separado da compressão das mãos no pixel-art.

#### 2.11.5 Reações

- **[FATO] Expressão única e fixa o vídeo inteiro.** Olhos fechados (linhas
  curvas escuras), sobrancelhas levemente inclinadas para baixo, blush nas
  bochechas desde t=0, boca levemente aberta (pequeno "o") — **idênticos em
  t=0, 5, 15 e 25 s** (comparação quadro a quadro do rosto). Não há mudança
  de expressão no desabotoar, na retirada do sutiã, na entrada da peça, no
  titjob, nem no fluido.
- **[FATO] O fluido cai no rosto sem mudar a expressão.** Em t=30 e t=35 s
  (fios brancos grossos sobre testa, bochechas e queixo) os olhos seguem
  fechados, as sobrancelhas e a boca são as mesmas. A única ambiguidade é o
  olho esquerdo em t=35 s (a área do olho fica parcialmente coberta pelo
  fluido — [NÃO OBSERVÁVEL] se abre ou se é o desenho do fluido sobre o
  olho fechado).
- **[INTERPRETAÇÃO]** O V11 é o caso mais forte do conjunto para "não há
  reação ao fluido" (§1.4.1, achado 3): aqui não é só o onset que não muda o
  rosto — **nada muda o rosto em nenhum estágio**. Não há escada de estágios
  (como no V5), nem regime fixo com arco (como no V6-A), nem reação editorial
  (como no V1): há **um único estado facial para o vídeo inteiro**. O canal
  de expressão, neste vídeo, é constante — o que muda de estágio é só a
  roupa, a peça e o fluido.
- **[NÃO OBSERVÁVEL]** Áudio (ausente no arquivo) — nada sobre vocalização
  pode ser afirmado.

#### 2.11.6 Progressão e clímax

- **[FATO] Progressão sem escada:** os estágios são roupa → peça → titjob →
  fluido → resíduo, marcados por entradas/saídas de elementos (mãos, peça,
  fluido) e por flashes — não por mudança de ritmo, de expressão ou de
  intensidade. O ritmo do titjob não acelera antes do clímax (período ~0,85 s
  de 12,4 a 27,8 s, sem tendência).
- **[FATO] Transição para o clímax — tempos cravados a 60 fps.** Não há
  pausa pré-clímax (§1.5): o titjob corre contínuo até o fluido; o único
  marcador pré-fluido é o **flash branco 1 em ~27,80 s** (~0,7 s antes do
  onset). O fluido começa com um primeiro fio fino no pescoço/peito
  (~28,4 s) e o **flash branco 2 em ~28,50 s** (fração branca 0,63 na região
  rosto+peito; pico de diferença 31,7) — o onset é **~28,5 s**. Os fios
  engrossam de 28,6 a 29,5 s; o **flash branco 3 em ~29,62 s** (fração branca
  0,63; pico 50,5) marca o segundo engrossamento. Cada flash dura ~0,1–0,15 s
  (quadros 27,80 e 27,85 esmaecidos, 27,9 normal; o mesmo em 29,67/29,93).
- **[FATO] Durante — fluido a 60 fps.** O fluido aparece como **fios brancos
  finos já depositados sobre a pele** (rosto — testa, bochechas, queixo —,
  pescoço e peito, entre e sobre os seios), **sem jato aéreo visível, sem
  trajetória em voo, sem origem visível**: nenhum quadro mostra gotas no ar
  ou um jato saindo da peça; os fios surgem diretamente sobre a pele e
  engrossam em número e cobertura (fração branca na região rosto+peito: 0,32
  antes → 0,35–0,37 com os fios finos → 0,39–0,40 após o flash 3 → 0,47–0,49
  no resíduo). **Um único evento, sem pulsos contáveis** — os dois
  engrossamentos são marcados pelos flashes, não por pulsos de jato. A peça
  está **baixa, entre os seios**, no onset (centroide vermelho y≈0,64) e
  segue ciclando durante o fluido até ~31,7 s.
- **[NÃO OBSERVÁVEL]** A origem do fluido (a peça está baixa entre os seios
  no onset; nenhum quadro mostra o jato em voo ou a saída da peça) e a
  trajetória aérea (não há gotas em voo em nenhum quadro). [HIPÓTESE] o
  desenho sugere um jato ascendente da ponta para o rosto (a zona de depósito
  é rosto/pescoço/peito, acima da peça), mas nenhum quadro o mostra — não
  afirmar como fato.
- **[FATO] Depois.** O titjob continua ~3,3 s após o onset (até ~31,7 s);
  em ~31,75 s a peça e as duas mãos flutuantes somem juntas por corte; o
  resíduo fica **congelado** de ~31,8 a ~38,8 s (quadro estático — sem
  movimento, sem escorrimento adicional, sem limpeza); dissolve pontilhado
  ~39,5–39,9 s; azul sólido ~39,9–40,85 s; reinício do loop ~40,9–41,6 s.
  Não há relaxamento, afastamento, retorno a neutro nem limpeza do fluido:
  o estado pós-clímax é o próprio fim do arquivo.
- **[NÃO OBSERVÁVEL]** Pulsação, contração ou mudança de tamanho da peça: o
  pixel-art impede resolver pulsação; o tamanho é constante em todas as
  medidas visuais.

#### 2.11.7 Interação entre as personagens

- **[FATO] Parceiro = mãos flutuantes + peça flutuante.** Não há corpo
  visível do parceiro em nenhum quadro: só mãos (desabotoar, abdômen, trazer
  a peça, segurar os seios) e a peça. É o modo POV em sua forma mais pura —
  mais puro que V7/V9 (onde há uma massa escura do parceiro) e que V3 (onde
  há pernas/tronco do POV). O V11 é a referência canônica do modo **"mãos
  flutuantes"** do produto.
- **[INTERPRETAÇÃO] Quem conduz:** as mãos flutuantes conduzem **tudo que
  muda de estágio** (roupa, entrada da peça, compressão dos seios, saída) —
  ela não conduz nada: não move as mãos, não muda a expressão, não muda de
  pose. É uma divisão extrema: ele (só mãos) move, ela recebe. O oposto
  assimétrico de V9 (ela move, ele ancora).
- **[FATO] Sincronia:** as mãos entram e saem juntas (as duas do titjob ao
  mesmo tempo em ~12,4 s e ~31,75 s); a peça entra sozinha e sai junto com
  as mãos. Não há assincronia observável.

#### 2.11.8 Câmera e encenação

- **[FATO] Câmera fixa, sem corte de plano.** Um único enquadramento (rosto
  à cintura, supina na cama) do início ao fim; as únicas interrupções são os
  3 flashes brancos (~27,80 / ~28,50 / ~29,62 s), o dissolve pontilhado
  (~39,5–39,9 s), o azul sólido (~39,9–40,85 s) e o reinício (~40,9 s). Não
  há zoom, pan ou troca de ângulo.
- **[FATO] Estrutura de loop fechado.** O vídeo termina na pose de abertura
  (pijama abotoado) e recomeçaria dali — o último quadro é a mesma pose do
  primeiro (média RGB 183/196/219 vs. 186/195/216; não pixel-idêntica,
  média |diferença| ≈ 8,3). O loop tem duas batidas editoriais de saída
  (dissolve + azul) e três flashes de clímax.
- **[FATO] Flash branco como marcador de clímax.** Os 3 flashes são o único
  marcador editorial do clímax (não há mudança de ritmo, de expressão ou de
  enquadramento). O flash 1 (~27,80 s) antecede o fluido em ~0,7 s; o flash
  2 (~28,50 s) coincide com o onset; o flash 3 (~29,62 s) marca o segundo
  engrossamento. É um dispositivo novo no conjunto: em V6-D o flash marca o
  retorno da peça; aqui os flashes marcam o onset e os engrossamentos do
  fluido.
- **[FATO]** Pixel-art como limite de leitura: a renderização em pixels
  grandes limita a leitura de microexpressões e do mecanismo exato dos
  botões e das alças; os estados faciais são discretos (olhos fechados),
  não contínuos.

#### 2.11.9 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V11-C1 | Desabotoar em dois tempos | Duas mãos flutuantes, uma por aba: abertura parcial no alto (~0,6–1,0 s) → fecha (~1,1–1,25 s) → abertura total (~1,3–1,5 s); as abas caem para os lados; as mãos dela não participam | Sequência de estados da roupa; teste de interação com roupa (S2i) |
| V11-C2 | Retirar o sutiã | Uma mão flutuante pressionando o abdômen (~2,4–4,35 s) + sutiã deslizando para baixo com blur e sumindo em ~0,2 s (4,3–4,5 s); calça do pijama intacta | Sequência de estados da roupa; o mecanismo é deslizar para baixo, não desenganchar |
| V11-C3 | Mãos flutuantes = modo POV | Nenhum corpo do parceiro visível em nenhum quadro; só mãos e peça flutuantes; as mãos dela estáticas (direita levantada, esquerda ao lado) o vídeo inteiro | Teste do modo POV (mãos flutuantes) |
| V11-C4 | Pegada do titjob | Duas mãos flutuantes, uma por seio, na lateral externa, dedos enrolados ao redor do tecido, apertando os seios ao redor da haste; pegada fixa (sem abrir/fechar com o ciclo); presentes ~12,4–31,75 s | Pegada por lado (N5); medir a distância entre as mãos e a compressão do sulco |
| V11-C5 | Titjob | Peça vertical entre os seios, período ~0,85 s (0,7–1,0 s), ~1,2 Hz; excursão da glande ~140 px (~0,20 da altura do quadro); sem retirada/pausa durante o ciclo | Frequência e amplitude do ciclo vertical; teste de titjob |
| V11-C6 | Clímax | Flash branco 1 (~27,80 s) → fluido em ~28,5 s (fios já depositados sobre rosto/pescoço/peito, sem jato aéreo visível) → flash 3 (~29,62 s) → titjob até ~31,7 s → peça + mãos somem por corte (~31,75 s) → resíduo congelado ~31,8–38,8 s | Teste de estado flash → fluido → resíduo; gramática de depósito (não P-4) |
| V11-C7 | Reação | Uma única expressão fixa (olhos fechados, boca levemente aberta, blush) do início ao fim; nenhuma mudança no onset do fluido | Teste de expressão constante por estágio |
| V11-C8 | Loop | Dissolve pontilhado ~39,5–39,9 s → azul sólido ~39,9–40,85 s → reinício na pose de abertura (pijama abotoado) ~40,9–41,6 s | Loop fechado; transição por dissolve + cor sólida |

### 2.12 V12 — Onesie de Eevee, auto-despir (zíper)

**Arquivo:** `7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4`
· **Duração:** 3,9 s (118 quadros) · **Resolução:** 1080×1424 @ 30 fps
(retrato) · **Áudio:** AAC presente, **não ouvido, não avaliado** (lacuna G1)
· **Cenário:** fundo liso malva-acinzentado, sem ambiente; câmera fixa o clipe
inteiro, sem corte de plano. Marca d'água "@Smug blue fawn" no canto superior
direito em todos os quadros.

**Referência para uma coisa: interação com roupa (auto-despir).** A
personagem é OUTRO desenho (cabelo vermelho, óculos redondos, macacão/onesie
de Eevee — capuz com orelhas, coleira vermelha com sino) — não é a personagem
do V5; a artista é @smug blue fawn — outro estilo, não PeachyPop34 — então o
V12 vale como **referência adicional de estados e funcionamento**, não de
estilo. A referência de personagem do produto continua sendo a do V5. O valor
do V12 é a **interação com roupa**, não a personagem. Não há peça, não há
fluido, não há parceiro neste clipe — é só o despir + a revelação + o estado
aberto mantido.

#### 2.12.1 Postura

- **[FATO]** Uma personagem, cabelo vermelho curto com franja, **de frente
  para a câmera**, enquadramento fixo da cabeça aos quadris (retrato) — o
  corpo abaixo dos quadris fica fora do quadro. Tronco imóvel o clipe
  inteiro; só se movem a mão esquerda (o zíper), as abas do onesie e os seios
  (emergência + balanço).
- **[FATO] Braço direito dela abaixado ao lado do corpo** (manga comprida do
  onesie, visível na borda esquerda do quadro) — **estático o clipe inteiro**:
  nunca se move, nunca toca a roupa. **Braço esquerdo executa tudo**: começa
  levantado (punho junto à boca) e desce com o zíper.
- **[FATO]** Onesie marrom/tan (cor de Eevee), de zíper frontal (linha cinza
  escura + cursor pequeno cinza escuro), capuz levantado com duas orelhas
  longas para os lados (orelha esquerda na borda esquerda do quadro, direita
  no alto à direita), mangas compridas. Coleira vermelha com sino dourado
  redondo (pata desenhada no sino) no pescoço — escondida pelo zíper fechado
  e revelada quando o cursor passa do pescoço (~0,6–0,8 s).
- **[NÃO OBSERVÁVEL]** Postura inferior (em pé? sentada?) e o que há abaixo
  dos quadris — o enquadramento corta nos quadris; o cursor termina em
  y≈0,90, perto da borda inferior do quadro.

#### 2.12.2 Linha do tempo de estados (tempos medidos a 30 fps)

| Trecho | Estado | Gatilho |
|---|---|---|
| s 0–0,17 (f1–5) | Onesie fechado; mão esquerda levantada, punho junto à boca, pontas dos dedos no cursor no alto do peito (y≈0,35); braço direito ao lado do corpo; rosto estágio A | Início (o clipe começa com a mão já no zíper) |
| s 0,17–0,33 (f6–11) | **O cursor começa a descer; a mão desce ao peito e pinça o cursor** (polegar + indicador, unhas azul-claro e vermelho-escuro); primeira pele visível no alto do peito (pequeno V, f11) | Mão esquerda |
| s 0,33–0,67 (f11–21) | **Descida rápida do cursor** (y 0,439 → 0,529 → 0,676 → 0,773); o V alarga (largura da pele no meio do peito 0 → 0,166 → 0,274 → 0,424); coleira/sino revelados; primeiras aréolas visíveis nas bordas do V (f21, 0,67 s); rosto estágio B (olhos fechando) | Mão esquerda |
| s 0,67–1,00 (f21–31) | **O cursor chega embaixo** (y 0,863 → 0,872); o V segue alargando (largura 0,424 → 0,481 → 0,469 no meio do peito; 0,281 → 0,389 → 0,527 no peito baixo); as abas se afastam empurradas pelos seios; olhos quase fechados (f26) → totalmente fechados (f36) | Mão esquerda + seios empurrando |
| s 1,00–1,50 (f31–46) | O cursor rasteja até o repouso (y≈0,90–0,91); a abertura segue alargando mesmo com o cursor parado (largura 0,469 → 0,528 no meio do peito); os seios emergem mais | Seios empurrando (o cursor já parou) |
| s 1,50–1,57 (f46–48) | **"Pop": os seios saltam para fora** (largura no meio do peito 0,528 → 0,619); olhos ainda fechados | Emergência dos seios |
| s 1,60–1,63 (f49–50) | **"Squash": os seios comprimem/sobem** (largura 0,619 → 0,490 no meio do peito; 0,512 → 0,340 no peito baixo); olhos ainda fechados (f49) | Balanço dos seios |
| s 1,67 (f51) | **Snap do rosto: os olhos abrem bem, olhando para a câmera** (fechados em f49, 1,60 s → bem abertos em f51, 1,67 s); destaque branco em zigue-zague aparece no cabelo; bolhas translúcidas aparecem nas bordas do quadro; **exposição total** (os dois seios fora, aréolas + mamilos visíveis) | Revelação completa |
| s 1,67–1,90 (f51–58) | **Máxima abertura** (largura 0,503 → 0,582 no meio do peito; 0,544 → 0,689 no peito baixo) — o pico do balanço | Balanço dos seios |
| s 1,90–2,10 (f59–64) | Assentamento (largura 0,542 → 0,595 → 0,560 no meio do peito) | Balanço |
| s 2,10–3,90 (f64–118) | **Estado final mantido:** onesie aberto, seios expostos, mão esquerda em repouso sobre o cursor em y≈0,90, olhos bem abertos na câmera, blush, gotas de suor; só um balanço suave (±0,005 na largura, período ~0,3–0,5 s); bolhas à deriva nas bordas | Estado aberto |
| fim (3,90 s) | O arquivo termina aberto, sem fade; o reinício volta ao estado fechado (f1) por corte seco | Corte seco no reinício |

#### 2.12.3 Respiração

- **[FATO]** O tronco é imóvel e o peito não tem ciclo próprio separável: o
  único movimento do tronco depois de ~2,1 s é o balanço suave dos seios
  (±0,005 na largura da pele, período ~0,3–0,5 s). Não há expansão/contração
  torácica periódica legível a 30 fps.
- **[INTERPRETAÇÃO]** Como em V7–V9 e V11, não há respiração como camada
  própria neste vídeo. O balanço final é um balanço dos seios, não
  respiração — a respiração da ROSE em auto-despir precisa ser canal próprio.
- **[NÃO OBSERVÁVEL]** Se o balanço suave tem componente respiratória (o
  período ~0,3–0,5 s é rápido demais para respiração e coincide com o
  assentamento do balanço dos seios).

#### 2.12.4 Toque

**O zíper — o achado principal (mecanismo genérico, vai pelo sandbox, S2i
follow-up):**

- **[FATO] O cursor desce em um puxão contínuo, lento-rápido-lento.**
  Posições do cursor medidas por grounding visual (coordenadas normalizadas,
  y = fração da altura do quadro): f1 ~0,35 [ESTIMATIVA — pontas dos dedos
  no cursor no alto do peito]; f11 (0,33 s) 0,439; f16 (0,50 s) 0,529; f19
  (0,60 s) 0,676; f21 (0,67 s) 0,773; f26 (0,83 s) 0,863; f31 (1,00 s) 0,872;
  f46 (1,50 s) 0,910; f51 (1,67 s) 0,898; f118 (3,90 s) 0,900. Velocidades:
  início lento ~0,53 alturas/s (0,17–0,50 s), meio rápido ~1,4 alturas/s
  (0,50–0,83 s), parado a partir de ~1,00 s, rastejo até 0,90 em ~1,50 s e
  repouso. Percurso total 0,35 → 0,90 = 0,55 da altura do quadro (~780 px).
  **Não há paradas nem hesitações na descida** — um só puxão, com o meio
  mais rápido que o início e o fim.
- **[FATO] O movimento é renderizado em passos discretos (animação
  limitada).** Cada desenho é mantido por 2–5 quadros; os saltos grandes de
  diferença entre quadros estão em 5→6, 10→11, 15→16, 18→19, 20→21, 23→24,
  25→26, 28→29, 30→31, 33→34, 35→36, 38→39, 40→41, 43→44, 45→46, 48→49,
  50→51, 53→54, 55→56, 58→59 e 60→61 — depois disso os passos ficam pequenos
  (~2,1 s) e o quadro fica quase estático (diferenças ~0,05–0,3 por quadro).
  A taxa efetiva de poses é ~5–6 por segundo na fase rápida. O puxão é
  contínuo na intenção e discreto no desenho — o mecanismo não precisa
  inventar pausas; precisa reproduzir o perfil lento-rápido-lento.
- **[FATO] A abertura acompanha o cursor com atraso — e continua depois que
  ele para.** Largura da pele medida por segmentação de cor (fração da
  largura do quadro): no meio do peito (y=0,55) 0 → 0,166 (0,50 s) → 0,274
  (0,60 s) → 0,424 (0,67 s) → 0,481 (0,83 s) → 0,469 (0,93–1,23 s) → 0,528
  (1,43 s) → 0,619 (1,50 s, o "pop") → 0,490 (1,60 s, o "squash") → 0,503
  (1,67 s) → 0,582 (1,83 s, máximo) → ~0,57 final; no peito baixo (y=0,65)
  0 → 0,281 (0,67 s) → 0,389 (0,83 s) → 0,527 (1,00 s) → 0,478 (1,43 s) →
  0,512 (1,50 s) → 0,340 (1,60 s) → 0,544 (1,67 s) → 0,689 (1,83 s, máximo)
  → ~0,63 final. O cursor já está na cintura (y 0,77) em 0,67 s, mas a
  largura segue crescendo até 1,9 s: as abas seguem se afastando depois que
  o cursor passa, empurradas pelos seios — e o "pop"/"squash" (1,50–1,63 s)
  é dos seios, não do cursor (que já está parado em ~0,87–0,91).
- **[FATO] A revelação é gradual, com um beat de "pop".** Primeira pele em
  f11 (0,33 s, pequeno V no alto do peito); primeiras aréolas nas bordas do
  V em f21 (0,67 s); exposição total em f49–51 (1,60–1,67 s). Não há
  revelação súbita: a pele aparece acompanhando o cursor e os seios
  empurrando as abas — exceto o "pop" de 1,50–1,57 s, em que os seios saltam
  para fora de uma vez (a largura salta 0,528 → 0,619) e depois assentam com
  o "squash" (1,60–1,63 s) e o máximo de abertura (1,83–1,90 s).
- **[FATO] As abas caem para os lados e a roupa fica aberta no corpo.** As
  duas abas do onesie se afastam para os lados à medida que o cursor desce e
  ficam abertas nas laterais do tronco; o tecido é desenhado liso, com poucas
  linhas de dobra na cintura. O onesie **não é removido**: mangas nos braços,
  capuz levantado, roupa vestida no estado aberto do início ao fim do estado
  final. [NÃO OBSERVÁVEL] o mecanismo interno do zíper (dentes, trava) — o
  cursor é um pequeno retângulo cinza escuro, sem detalhe interno legível.

**A mão dela — quem executa (auto-despir):**

- **[FATO] A mão é a esquerda dela.** O braço vem do lado direito do quadro
  (o lado esquerdo dela — ela está de frente para a câmera), cruza o corpo
  até o centro e a mão pinça o cursor com os dedos apontando para
  baixo/esquerda. A mão direita nunca participa: fica abaixada ao lado do
  corpo o clipe inteiro.
- **[FATO] A pegada é uma pinça (polegar + indicador) no cursor.** O cursor
  é um pequeno retângulo cinza escuro; o polegar fica de um lado e o
  indicador do outro, com as unhas pintadas em cores alternadas
  (azul-claro no indicador, vermelho-escuro no médio — visíveis em f11 e
  f21). Os outros dedos ficam levemente enrolados. Não é punho fechado nem
  pegada de força — é a pinça fina de puxar um cursor pequeno.
- **[FATO] A mão começa levantada, junto à boca.** Em f1–5 a mão esquerda
  está levantada em frente ao rosto (punho junto à boca, pontas dos dedos no
  cursor no alto do peito); entre f6 e f11 (0,17–0,33 s) ela desce ao peito e
  pinça o cursor de fato. Depois segue o cursor para baixo (o x do cursor
  deriva 0,56 → 0,62 enquanto desce — a mão vai levemente para a direita ao
  descer) e fica em repouso sobre ele em y≈0,90 de ~1,5 s ao fim.
- **[INTERPRETAÇÃO]** Para o mecanismo genérico (S2i follow-up/Claude):
  auto-despir = a própria mão em pinça no cursor + puxão único
  lento-rápido-lento + as abas se afastando com atraso (o tecido cede e os
  seios empurram) + a roupa permanecendo vestida no estado aberto. O que o
  vídeo NÃO mostra (e o mecanismo não precisa inventar): o zíper subindo de
  volta, a retirada total do onesie, e qualquer interação com a parte de
  baixo (fora do quadro).

**Contraste com o V11 — os dois modos de abertura de roupa:**

| | V11 — pelo parceiro | V12 — por ela mesma |
|---|---|---|
| Quem abre | Mãos flutuantes (POV), sem corpo visível | A mão esquerda dela |
| Peça | Pijama (botões) + sutiã | Onesie (zíper) |
| Mecanismo | Desabotoar em dois tempos (abre → fecha → abre); sutiã desliza para baixo e some em ~0,2 s | Zíper desce em um puxão contínuo lento-rápido-lento (0,17–1,00 s); as abas se afastam com atraso e a roupa fica aberta no corpo |
| Mãos dela | Estáticas, nunca participam | A esquerda executa tudo; a direita fica parada ao lado do corpo |
| Rosto | Uma expressão fixa o vídeo inteiro | 3 estágios (semicerrado → fechado → olhos bem abertos na câmera no instante da revelação) |
| Fim da roupa | O sutiã some (removido totalmente); o pijama fica aberto no corpo | O onesie fica aberto no corpo (não removido) |
| Loop | Fechado (dissolve + azul + reinício com o pijama abotoado) | Aberto (o arquivo termina aberto; o reinício é um corte seco para o estado fechado) |

- **[INTERPRETAÇÃO — regra de produto, decisão do dono 2026-12-06, não é
  fato do vídeo]** **Se a roupa for removida totalmente, ela some** (o
  sutiã do V11 — desliza para baixo e desaparece em ~0,2 s). **Se não for
  removida totalmente, ela permanece** (o onesie do V12 — aberto, mas
  continua vestido no corpo, no estado aberto; o pijama do V11 também
  permanece aberto no corpo). É a regra do mecanismo de interação com roupa:
  remoção total → desaparece; remoção parcial/abertura → permanece no corpo,
  no estado aberto. A regra vale para o step de follow-up depois do S2i (o
  S2i é só roupas presas ao manequim) e para a integração na ROSE — não muda
  nenhuma medição deste vídeo nem do V11.

#### 2.12.5 Reações

- **[FATO] O rosto tem 3 estágios — e muda com a revelação.** Estágio A
  (s 0–0,47): olhos semicerrados, olhar para o lado esquerdo dela (para
  fora da câmera), boca pequena aberta, blush forte, gota de suor na bochecha
  direita. Estágio B (s 0,50–1,60): os olhos fecham progressivamente
  (semicerrados → quase fechados em f26 → totalmente fechados em f36–f49,
  pálpebras pesadas com cílios), a boca fecha para uma linha pequena; o blush
  fica; gotas de suor na bochecha e abaixo do queixo. Estágio C (s
  1,67–3,90): **os olhos abrem bem de repente** — fechados em f49 (1,60 s),
  bem abertos em f51 (1,67 s) — **olhando para a câmera** (o olhar muda de
  lado para a câmera junto com a abertura); boca pequena fechada em "o";
  blush; gotas de suor nas duas bochechas; destaque branco em zigue-zague
  aparece no cabelo; a cabeça inclina levemente para o lado esquerdo dela.
  Mantido até o fim.
- **[INTERPRETAÇÃO]** Ao contrário do V11 (uma expressão fixa o vídeo
  inteiro), aqui o rosto é chaveado à revelação: o snap B→C coincide com a
  exposição total e com o "pop" dos seios (1,60–1,67 s). É a reação de
  "flagrada/exposta" no instante da revelação — o canal de expressão, neste
  vídeo, é dirigido pela abertura da roupa, não por um evento de fluido
  (não há fluido aqui). Os dois vídeos juntos dão os dois regimes: expressão
  fixa por estágio (V11) e expressão chaveada à revelação (V12).
- **[NÃO OBSERVÁVEL]** Áudio (presente no arquivo, não ouvido — lacuna G1)
  — nada sobre vocalização pode ser afirmado.

#### 2.12.6 Progressão e clímax

- **[FATO] Não há clímax neste clipe.** Não há peça, não há fluido, não há
  parceiro: a progressão é só fechar → abrir → revelação → estado aberto
  mantido. Nada a acrescentar a §1.4.1 — o V12 não tem evento de fluido e
  não entra na tabela comparada.
- **[FATO] A progressão é a abertura em si:** o único arco é o cursor
  descendo (0,17–1,00 s) → as abas se afastando (0,33–1,90 s) → o "pop" e o
  "squash" dos seios (1,50–1,63 s) → o snap do rosto (1,67 s) → o estado
  aberto mantido (2,10–3,90 s). Não há aceleração, pausa pré-revelação nem
  segundo estágio: depois do snap, nada mais muda.
- **[FATO] Depois.** O estado final é o próprio fim do arquivo: onesie
  aberto, seios expostos, mão em repouso no cursor, olhos bem abertos na
  câmera — sem relaxamento, afastamento, retorno a neutro nem fechamento da
  roupa. O arquivo termina aberto.

#### 2.12.7 Interação entre as personagens

- **[FATO] Não há parceiro — só ela e a câmera.** Nenhuma outra mão, nenhum
  corpo, nenhuma peça em nenhum quadro. A única "outra parte" é o observador:
  o olhar do estágio C é direto para a câmera (o estágio A olha para o
  lado, o C olha para quem vê). É o caso mais limpo do conjunto de
  auto-despir para a câmera.
- **[INTERPRETAÇÃO]** O V12 é o contraponto assimétrico do V11: no V11 as
  mãos flutuantes conduzem tudo e ela não conduz nada; aqui **ela conduz
  tudo** (a mão, o zíper, a revelação) e não há parceiro para conduzir. Os
  dois modos juntos cobrem a abertura de roupa: por ela mesma (V12) vs.
  pelo parceiro (V11).

#### 2.12.8 Câmera e encenação

- **[FATO] Câmera fixa, sem corte de plano.** Um único enquadramento
  (cabeça aos quadris, retrato) do início ao fim; não há zoom, pan, corte,
  fade ou dissolve dentro do arquivo.
- **[FATO] Bolhas decorativas.** Bolhas brancas translúcidas aparecem nas
  bordas do quadro a partir de ~1,67 s (junto com o snap do rosto) e ficam à
  deriva até o fim — duas a três bolhas grandes, desfocadas, nas laterais.
  São um elemento decorativo, não um marcador de estado: não marcam tempo,
  não mudam com a abertura, não interagem com a personagem.
- **[FATO] O arquivo termina aberto; o reinício é um corte seco.** O último
  quadro (f118) é o estado aberto final; o primeiro quadro (f1) é o estado
  fechado (diferença média entre f118 e f1: 33,0 — os quadros são muito
  diferentes). Não há fade nem dissolve no fim: o "loop" é o reinício do
  arquivo, que volta ao fechado por corte seco. O onesie nunca fecha de novo
  dentro do arquivo.
- **[FATO]** Marca d'água "@Smug blue fawn" no canto superior direito em
  todos os quadros; o estilo é desenho limpo colorido (não pixel-art, não
  toon PeachyPop34) — o limite de leitura aqui é a curta duração e o
  enquadramento único, não a resolução.

#### 2.12.9 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V12-C1 | Cursor desce em um puxão | Cursor y≈0,35 → 0,90 (grounding); lento ~0,53/s no início, rápido ~1,4/s no meio (0,50–0,83 s), parado ~1,00 s; sem pausas | Trajetória do cursor; teste de interação com roupa (S2i follow-up) |
| V12-C2 | Abertura com atraso | Largura da pele 0 → ~0,57 (meio do peito) e ~0,63 (peito baixo); segue crescendo depois que o cursor para (~1,0 s) até ~1,9 s | Abertura como estado da roupa; o atraso é o tecido cedendo + os seios empurrando |
| V12-C3 | Auto-despir: a mão esquerda dela | A mão esquerda pinça o cursor (polegar + indicador, unhas azul/vermelho) e puxa para baixo; a direita fica parada ao lado do corpo o clipe inteiro | Modo de abertura por ela mesma (vs. V11, pelo parceiro) |
| V12-C4 | Revelação gradual com "pop" | Primeira pele ~0,33 s; primeiras aréolas ~0,67 s; exposição total ~1,60–1,67 s; "pop" dos seios 1,50–1,57 s (largura 0,528 → 0,619) + "squash" 1,60–1,63 s | Sequência de estados da revelação; o "pop" é o beat da saída dos seios |
| V12-C5 | Rosto em 3 estágios | Semicerrado olhando para o lado (0–0,47 s) → fechando até totalmente fechado (0,50–1,60 s) → olhos bem abertos na câmera (1,67–3,90 s); boca pequena fechada no fim | Expressão chaveada à revelação (não a fluido — não há fluido aqui) |
| V12-C6 | Estado final aberto e parado | Onesie aberto, seios expostos, mão no cursor em y≈0,90, de ~2,1 s ao fim (3,90 s); só um balanço suave (±0,005, ~0,3–0,5 s) | Estado aberto mantido; a roupa não some nem fecha |
| V12-C7 | Bolhas decorativas | Bolhas brancas translúcidas nas bordas do quadro a partir de ~1,67 s, à deriva até o fim | Elemento decorativo, não marcador de estado |
| V12-C8 | Reinício por corte seco | O arquivo termina aberto, sem fade; o reinício volta ao estado fechado (f1) por corte | Loop aberto; transição por corte seco |

### 2.13 V13 — Traseira em close, peça engajada, retirada + filetes no final

**Arquivo:** `da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4`
· **Duração:** 23,85 s (714 quadros) · **Resolução:** 720×1028 @ 30 fps
(retrato) · **Áudio:** AAC presente, **não ouvido, não avaliado** (lacuna G1)
· **Cenário:** fundo quente desfocado (tons de marrom/laranja, sem ambiente
legível); câmera fixa no mesmo enquadramento o clipe inteiro, sem corte de
plano; zoom lento de aproximação [ESTIMATIVA, ver §2.13.8]. Sem marca d'água
nem assinatura visível — autoria [NÃO OBSERVÁVEL].

**[CORREÇÃO À TAREFA — ler primeiro]** O arquivo `da/…` **não é o vídeo
dos peitos balançando**: é uma traseira em close (nádegas + peça engajada,
símbolo rosa no alto do quadro). O vídeo dos peitos balançando — blusa vinho
de decote em V, gargantilha com pingente de lua crescente — é o **V14**
(`32/…`, §2.14), e é ele a referência para física de roupas pedida pelo dono.
Os dois vídeos **não são o mesmo clipe** (ver §2.14.9): enquadramentos
opostos (traseira vs. peito), durações diferentes (23,85 s vs. 42,19 s),
proporções diferentes (retrato 720×1028 vs. paisagem 1920×1080), e nenhum
quadro em comum.

**Referência para: traseira em close com retirada + fluido depositado na
peça retirada.** A personagem tem cabelo claro (coque branco/cinza visível no
alto do quadro) e nádegas muito grandes; a peça é do parceiro (tom escuro,
só a peça e as coxas dele aparecem, desfocadas, embaixo do quadro). O estilo
é desenho limpo colorido com sombreamento suave (não pixel-art, não toon
PeachyPop34) — vale como **referência adicional de estados e funcionamento**,
não de estilo; a referência de personagem do produto continua sendo a do V5.

#### 2.13.1 Postura

- **[FATO]** Uma personagem de costas para a câmera, enquadramento fixo
  fechado nas nádegas (retrato) — as nádegas preenchem quase toda a largura
  do quadro (largura da pele 0,974–0,999 da largura do quadro na faixa
  y 0,30–0,40); a cabeça está fora do quadro (só o coque de cabelo claro
  aparece no alto, cortado pela borda superior); as pernas/coxas dela não
  são legíveis (fora do quadro ou cobertas pelo corpo do parceiro embaixo).
- **[FATO]** A peça do parceiro (tom marrom escuro) está engajada entre as
  nádegas a maior parte do vídeo, apontando para baixo; o escroto é visível
  abaixo da haste. As coxas do parceiro (tom marrom, desfocadas) ocupam a
  parte inferior do quadro. Nenhuma mão aparece em nenhum quadro.
- **[FATO]** Um símbolo rosa luminoso (círculo com um quadrado no centro,
  com pontas) flutua no alto do quadro, acima da cabeça dela, o vídeo
  inteiro — presente do primeiro ao último quadro (ver §2.13.6).
- **[NÃO OBSERVÁVEL]** A pose do corpo dela abaixo das nádegas (em pé?
  curvada? deitada?) e a posição das pernas — o enquadramento corta tudo
  abaixo das nádegas; a postura é só "traseira em close, nádegas para a
  câmera".

#### 2.13.2 Linha do tempo de estados (tempos medidos a 30 fps)

Energia de movimento = diferença absoluta média entre quadros consecutivos
na região das nádegas (y 0,10–0,70); brilho dos filetes = percentil 99 do
canal R na caixa da haste (x 0,50–0,73, y 0,50–0,92).

| Trecho | Estado | Gatilho / medida |
|---|---|---|
| s 0–~10 | Peça engajada; haste curta visível (a peça está funda); movimento suave (energia 1,2–2,0 por s) | Contato contínuo; sem mudança de estado |
| s ~10–18 | Movimento mais vigoroso (energia 2,8–3,9 por s); a borda inferior das nádegas desce/sobe (fundo da nádega direita 0,56 → 0,535 em médias de 2 s); o símbolo estável (fração rosa ~0,21) | Intensidade crescente, sem evento delimitável |
| s ~18–20 | O movimento cai (energia 2,23 → 0,63 → 0,48); **a peça se retira** — a haste visível alonga (curta em 18 s → longa em 20 s, prancha de cortes da haste) | Retirada |
| s ~20,5 | **Filetes brancos aparecem na haste retirada** — o percentil 99 do R na caixa da haste salta de ~156–161 (19,5–20,5 s) para ~187–196 (20,5–24 s) e fica alto até o fim | Onset do fluido ~20,5 s |
| s ~19–23,85 | **Quase-parada** (energia 0,37–0,63 por s); os filetes permanecem na haste; **o símbolo cresce** (fração rosa 0,21 → 0,33 → 0,44 → 0,47 nas médias de 2 s; no último quadro ele é cortado pela borda superior) | Estado pós-fluido, parado |
| fim (23,85 s) | O arquivo termina parado, com os filetes na haste retirada e o símbolo grande; o último quadro difere muito do primeiro (diferença média \|f1−f714\| = 29,6) — **não é um loop** | Fim do arquivo |

#### 2.13.3 Respiração

- **[NÃO OBSERVÁVEL]** Não há tórax nem abdômen no quadro — só nádegas,
  peça e coxas do parceiro. Nenhum ciclo respiratório pode ser medido aqui.
  A respiração da ROSE em `rear` precisa ser canal próprio (§1.8).

#### 2.13.4 Toque

**O contato — peça engajada, retirada, filetes:**

- **[FATO] Não há frequência de vaivém estacionária mensurável.** A
  energia de movimento não tem pico periódico (o pico da FFT é 0,084 Hz =
  tendência, não período); a borda esquerda da nádega mostrou 1,55 Hz numa
  faixa (y 0,30–0,40) mas **não reproduziu** na faixa adjacente
  (y 0,20–0,30, pico 0,084 Hz) — é artefato de borda, não achado. O vídeo
  é uma rampa lenta (movimento crescendo de ~1,2 para ~3,9 em 0–17 s) e
  depois uma parada — não um ritmo estacionário. [NÃO OBSERVÁVEL] a
  frequência do vaivém neste vídeo.
- **[FATO] O balanço das nádegas é conjunto, não alternado.** O fundo da
  nádega esquerda varia 0,11 e o da direita 0,19 da altura do quadro (médias
  por lado, faixa y 0,45–0,75); a correlação entre os dois lados é +0,46
  (movem-se juntas, não em oposição) — consistente com o achado do V5
  (correlação +0,98–1,00, sem alternância literal).
- **[FATO] A retirada é o evento que separa os dois estados.** Até ~18 s a
  haste visível é curta (peça funda); em 20 s ela é longa (peça retirada).
  A retirada acontece em ~18–20 s, junto com a queda da energia de
  movimento (2,23 → 0,63). Não há pausa pré-retirada delimitável como nos
  orais (V7 ~1,8 s, V9 ~4 s) — a retirada aqui é a saída do estado
  engajado, não uma pausa anunciada.
- **[FATO] Os filetes aparecem DEPOIS da retirada, já depositados.** Não
  há jato, arco, gota em voo nem origem visível do fluido em nenhum quadro:
  em 20 s a haste retirada está limpa; em 22 s ela carrega filetes brancos
  ramificados (filamentos claros sobre a haste, com brilho úmido na base).
  O fluido aparece como resíduo já depositado — a gramática é a da traseira
  (§1.4.1): depositado, nunca aéreo.

#### 2.13.5 Reações

- **[NÃO OBSERVÁVEL]** Não há rosto no quadro (só o coque, cortado) — não
  há expressão, olhos nem boca para medir. A única "reação" legível é
  corporal: a parada do movimento (~19 s em diante) e o crescimento do
  símbolo (§2.13.6). Não há sobressalto, recuo nem mudança de pose.

#### 2.13.6 Progressão e clímax

- **[FATO] O evento de fluido é ~20,5 s, na haste retirada.** Onset medido
  pelo salto do percentil 99 do R na caixa da haste (~156–161 →
  ~187–196 em 20,5 s). Peça no onset: **FORA** (retirada em ~18–20 s).
  Retirada→fluido: ~0,5–2,5 s. Gramática: filetes brancos ramificados
  sobre a haste retirada, sem componente aérea, sem pulsos, sem jato —
  depósito, como V8 (filete único por gravidade) e V5 (fio depositado).
  O fluido persiste até o fim do arquivo (23,85 s), sem limpeza.
- **[FATO] O símbolo rosa é um marcador gráfico que infla no evento.**
  O símbolo (círculo rosa com quadrado no centro, no alto do quadro)
  está presente o vídeo inteiro, com fração rosa ~0,19–0,23 até ~18 s, e
  cresce a partir de ~18 s: 0,329 (18–20 s) → 0,441 (20–22 s) → 0,473
  (22–24 s) — cerca de 2× a fração inicial. No último quadro ele é cortado
  pela borda superior do quadro (maior que o enquadramento). É o segundo
  marcador gráfico do conjunto que infla no evento de fluido (o outro são
  os corações do V8, §2.8.10) — candidato a marcador P-5. O significado do
  símbolo é [NÃO OBSERVÁVEL] (sem texto, sem outro marcador).
- **[FATO] Depois.** O arquivo termina parado: peça retirada com filetes,
  nádegas paradas, símbolo grande. Sem relaxamento, afastamento, retorno a
  neutro nem saída da pose — o estado pós-fluido é o fim do arquivo.
- **[INTERPRETAÇÃO]** A estrutura em 4 fases (suave → vigoroso → retirada
  → filetes + parada) é a mesma do caminho "fora" de §1.4.1 (pausa →
  fluido → resíduo), com a retirada fazendo o papel da pausa. O V13 não
  muda a gramática: é o terceiro caso traseiro que confirma "traseira:
  nunca aéreo, sempre depositado" (V5, V8, V13 — ver §1.4.1).

#### 2.13.7 Interação entre as personagens

- **[FATO]** O parceiro está presente só como peça + coxas (tom marrom
  escuro, desfocadas, embaixo do quadro) — sem corpo, sem rosto, sem mãos.
  Não há mão dela nem dele em nenhum quadro. A interação é só o contato
  peça↔nádegas e a retirada.
- **[NÃO OBSERVÁVEL]** Se a personagem é a mesma do V14 (o cabelo claro do
  coque vs. o cabelo escuro com mechas roxas do V14 — ver §2.14.9); não há
  marca identificadora comum aos dois vídeos.

#### 2.13.8 Câmera e encenação

- **[FATO] Câmera fixa, sem corte de plano.** Um único enquadramento
  (traseira em close, retrato) do início ao fim; não há corte, fade ou
  dissolve dentro do arquivo.
- **[ESTIMATIVA] Zoom lento de aproximação.** As nádegas alargam no quadro
  ao longo do vídeo (largura da pele 0,974 → 0,999) e o símbolo cresce
  (fração rosa ~0,21 → ~0,47, com o crescimento concentrado nos últimos
  ~6 s) — compatível com um zoom lento, ou com o corpo se aproximando da
  câmera; os dois não se distinguem nestas medidas. O crescimento do
  símbolo nos últimos 6 s é maior que o das nádegas, então parte do
  crescimento do símbolo é dele próprio (o marcador infla), não só do zoom.
- **[FATO]** O arquivo termina parado e **não é um loop** (diferença média
  \|f1−f714\| = 29,6; o reinício voltaria ao estado engajado inicial por
  corte). Sem fade no fim.

#### 2.13.9 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V13-C1 | Peça engajada, haste curta | Haste curta visível (peça funda) de 0 a ~18 s; movimento suave → vigoroso (energia 1,2 → 3,9) | Estado engajado; rampa de intensidade, sem ritmo estacionário |
| V13-C2 | Sem ritmo estacionário | Nenhuma frequência de vaivém reproduzível por cor/borda (a FFT da energia de movimento não tem pico periódico) | Não inventar um ritmo para este vídeo |
| V13-C3 | Balanço conjunto das nádegas | Fundos das nádegas movem-se juntas (correlação +0,46); sem alternância literal | Consistente com o achado do V5 |
| V13-C4 | Retirada ~18–20 s | Haste visível alonga (curta em 18 s → longa em 20 s); energia de movimento cai 2,23 → 0,63 | A retirada separa os dois estados |
| V13-C5 | Fluido ~20,5 s, depositado | Filetes brancos ramificados aparecem na haste retirada (percentil 99 do R salta ~156–161 → ~187–196 em ~20,5 s); sem jato, sem aéreo, sem pulsos; persiste até o fim | Gramática traseira (§1.4.1): depositado; terceiro caso (V5, V8, V13) |
| V13-C6 | Símbolo rosa infla no evento | Símbolo presente o vídeo inteiro; fração rosa ~0,21 até ~18 s → ~0,47 em 22–24 s (~2×) | Marcador gráfico P-5 no evento de fluido |
| V13-C7 | Parada pós-fluido | Energia de movimento 0,37–0,63 por s de ~19 s ao fim; sem relaxamento, afastamento nem saída da pose | Estado pós-fluido parado |
| V13-C8 | Não é um loop | O arquivo termina parado com filetes; \|f1−f714\| = 29,6 | Fim do arquivo, sem fade |

---

### 2.14 V14 — Peito com blusa vinho, balanço contínuo (referência de física de roupas)

**Arquivo:** `32/32e249d9af3b0af8847dc42a0e73f05991355393df3f1a9512274ea60579b872.mp4`
· **Duração:** 42,19 s (2526 quadros) · **Resolução:** 1920×1080 @ 60 fps
(paisagem) · **Áudio:** AAC presente, **não ouvido, não avaliado** (lacuna G1)
· **Cenário:** fundo escuro com vinheta (sem ambiente legível; traços roxos
verticais atrás dela, possivelmente cortina ou mechas soltas); câmera fixa o
clipe inteiro, sem corte de plano. Sem marca d'água nem assinatura visível —
autoria [NÃO OBSERVÁVEL].

**Referência para uma coisa: física de roupas (o vídeo dos peitos
balançando).** Este é o vídeo que o dono mandou usar como referência para
física de roupas: close do peito de uma personagem de blusa vinho de decote
em V com laço na frente, gargantilha preta com pingente de lua crescente,
cabelo curto escuro com mechas claras e roxas. O estilo é desenho limpo
colorido com sombreamento suave (não pixel-art, não toon PeachyPop34) — vale
como **referência adicional de estados e funcionamento**, não de estilo; a
referência de personagem do produto continua sendo a do V5. Não há peça, não
há fluido, não há parceiro, não há toque neste clipe — é só o balanço do
peito com a roupa.

#### 2.14.1 Postura

- **[FATO]** Uma personagem de frente para a câmera, enquadramento fixo da
  boca à cintura (paisagem) — o rosto é cortado acima da boca (só a boca e
  o queixo aparecem, no alto do quadro); os braços ficam ao lado do corpo
  (pálidos, visíveis nas bordas laterais do quadro, estáticos); o tronco
  abaixo da cintura fica fora do quadro.
- **[FATO]** Blusa vinho/bordô de decote em V largo, mangas curtas, com
  pontos pretos (costura) ao longo da borda do V e um **laço preto na ponta
  do V** (~y 0,66), com as pontas da fita soltas caindo sobre a blusa.
  Gargantilha preta no pescoço, com um cordão fino vertical e um **pingente
  de lua crescente** cinza-escuro pendurado (~x 0,50, y 0,29).
- **[FATO]** Cabelo curto escuro (cinza-escuro/preto) com mechas
  cinza-claras emoldurando o rosto e mechas roxas atrás (à direita do
  quadro). Boca: sorriso leve, lábios escuros, aparentemente sem mudança o
  vídeo inteiro (ver §2.14.5).
- **[NÃO OBSERVÁVEL]** Postura inferior (em pé? sentada?) e o que há abaixo
  da cintura — o enquadramento corta na cintura.

#### 2.14.2 Linha do tempo de estados (tempos medidos a 60 fps)

O vídeo é um estado único estacionário: não há mudança de estado, evento,
transição ou corte em 42,19 s. O que há é um balanço quase-periódico contínuo
(ver §2.14.3). O primeiro e o último quadro são quase idênticos (diferença
média \|f1−f2521\| = 2,69, contra 5–10 no meio do vídeo) — o arquivo fecha um
loop (a fase do balanço no fim volta à do início).

| Trecho | Estado | Medida |
|---|---|---|
| s 0–42,19 | Peito balançando em regime estacionário; boca em sorriso leve; cabelo, braços e fundo estáticos | Balanço ~1,75 Hz (ver §2.14.3); sem evento, sem mudança de expressão, sem toque |
| fim (42,19 s) | O arquivo termina na mesma fase do balanço do início (loop) | \|f1−f2521\| = 2,69 |

#### 2.14.3 O balanço — frequência, amplitude e fase (o núcleo da referência de roupa)

Medido por segmentação de cor a 60 fps (pele: R>120, G>90, B>85, R−G>12;
blusa vinho: R<60). Sinais: centroide vertical da pele no peito (CY),
ponto do V (VP = ponto mais baixo da pele na coluna central, x 0,47–0,53),
largura da pele (decote) em y fixo (CW40 em y=0,40; CW50 em y=0,50),
pingente (PX/PY) e laço (BX/BY).

- **[FATO] Frequência: ~1,75 Hz (período ~0,57 s), um único regime.**
  Todos os sinais do peito concordam: centroide da pele 1,756 Hz, ponto do
  V 1,756 Hz, largura do decote em y=0,40 1,828 Hz, x do pingente 1,733 Hz,
  x do laço 1,756 Hz (FFT a 60 fps; os três picos vizinhos 1,733/1,756/1,780
  são vazamento espectral de uma só frequência, não três frequências). A
  autocorrelação do centroide tem pico em 0,53 s (r=0,337) — o período do
  ciclo. Não há pico forte de período longo (o pico em 3,42 s tem r=0,174)
  — o balanço é quase-periódico com deriva de fase, não um loop curto e
  exato.
- **[FATO] Isto é balanço (jiggle), não respiração.** 1,75 Hz = 105 ciclos
  por minuto — rápido demais para respiração. Não há componente respiratória
  lenta separável: a FFT do centroide não tem pico abaixo de 0,5 Hz. O
  vídeo não dá uma frequência respiratória — dá uma frequência de balanço
  do peito com a roupa.
- **[FATO] Amplitudes (fração do quadro, sinais suavizados em 0,25 s):**
  centroide vertical da pele ±5% ao redor da média (faixa 10,0% da altura
  do quadro); ponto do V faixa 14,8% da altura do quadro; largura do
  decote em y=0,40 faixa 18,8% da largura do quadro; pingente em x faixa
  6,4% da largura do quadro; laço em y faixa 5,6% da altura do quadro.
- **[FATO] O ponto do V segue o peito sem atraso.** Correlação
  centroide↔ponto do V = +0,953, **lag 0 quadros** a 60 fps — o tecido
  justo acompanha o corpo sem atraso mensurável. É o comportamento central
  da referência: **tecido justo = segue o corpo com lag zero**.
- **[FATO] O decote abre e fecha com o balanço (o tecido estica).** A
  largura da pele em y=0,40 é anti-correlacionada com o centroide (−0,738)
  e em y=0,50 é positivamente correlacionada (+0,842): quando o peito sobe,
  o decote estreita em cima e alarga embaixo (e vice-versa) — o V respira,
  a borda do decote estica e recolhe com o balanço. Não é o tecido
  deslizando sobre o corpo: é a abertura do V mudando de forma.
- **[FATO] O laço cavalga o tecido.** O laço (na ponta do V) move-se em x
  na frequência do balanço (FFT 1,756 Hz) e quase não se move em y (faixa
  5,6% da altura, sem relação de fase limpa com o peito) — ele vai junto
  com a roupa, não tem movimento próprio.
- **[ESTIMATIVA] O pingente é o único elemento solto (pêndulo) — e a
  medida dele é limitada pela máscara.** O pingente (lua crescente,
  ~(0,50, 0,29)) balança em x na frequência do balanço (FFT 1,733 Hz,
  faixa 6,4% da largura) e tem componente vertical em 1,73 Hz (potência
  0,65) sobre uma deriva lenta dominante (pico da FFT 0,119 Hz). A
  correlação vertical pingente↔peito é −0,629 em lag 0, sem correlação
  positiva em nenhum lag até ±2 s — o pingente não segue o peito; tem
  movimento próprio (pêndulo), mas a máscara dele é pequena e ruidosa, e o
  sinal vertical é dominado por deriva lenta. Não afirmar um lag do
  pingente a partir desta medida.
- **[INTERPRETAÇÃO — para o trabalho de roupa]** O V14 dá três
  comportamentos de tecido, em ordem de importância para a ROSE: (1) o
  **tecido justo segue o corpo com lag zero** (o ponto do V é o marcador:
  correlação +0,95, lag 0); (2) o **decote estica** — a abertura muda de
  forma com o balanço (o V abre/fecha, não desliza); (3) o **pingente é um
  pêndulo** — o único elemento solto, com movimento próprio. Não há tecido
  solto balançando, onda viajante nem dobra que se propaga neste vídeo: a
  blusa é justa e o movimento é todo do corpo, com o tecido acompanhando.
  Para o mecanismo genérico (sandbox, follow-up do S2i): o caso de
  referência é **tecido justo com ponto de referência travado ao corpo +
  abertura que estica + acessório pendular** — não tecido solto. O cloth da
  ROSE (`cloth/xpbd.gd`) não muda por este vídeo; o vídeo é a referência de
  comportamento para o trabalho de interação com roupa.

#### 2.14.4 Respiração

- **[FATO]** Não há respiração como camada própria neste vídeo: o único
  movimento do tronco é o balanço de ~1,75 Hz (§2.14.3), rápido demais para
  respiração, sem componente lenta separável. Como em V7–V9, V11 e V12, não
  há respiração como camada própria — a respiração da ROSE precisa ser
  canal próprio (§1.8).

#### 2.14.5 Reações

- **[FATO] A boca é um sorriso leve, aparentemente sem mudança.** Só a
  boca e o queixo estão no quadro; a boca mantém o mesmo sorriso leve do
  início ao fim (comparação visual dos quadros de 0 s, 20 s e 42 s). Não há
  evento no vídeo (sem fluido, sem toque, sem parceiro) — não há reação a
  medir, e a ausência de mudança aqui não diz nada sobre reação a fluido
  (não há fluido aqui).
- **[NÃO OBSERVÁVEL]** O resto do rosto (olhos, sobrancelhas, testa) — fora
  do quadro. Nada sobre expressão além da boca pode ser afirmado.

#### 2.14.6 Progressão e clímax

- **[FATO] Não há clímax neste clipe.** Não há peça, não há fluido, não há
  parceiro: a progressão é nenhuma — um estado único estacionário de
  42,19 s. Nada a acrescentar a §1.4.1 — o V14 não tem evento de fluido e
  não entra na tabela comparada.
- **[FATO]** O cabelo, os braços e o fundo são estáticos o vídeo inteiro;
  só o peito (com a blusa) balança. Não há aceleração, pausa nem segundo
  estágio: o balanço é estacionário do início ao fim.

#### 2.14.7 Interação entre as personagens

- **[FATO] Não há parceiro — só ela e a câmera.** Nenhuma outra mão, nenhum
  corpo, nenhuma peça em nenhum quadro. O olhar não é avaliável (só a boca
  está no quadro).

#### 2.14.8 Câmera e encenação

- **[FATO] Câmera fixa, sem corte de plano.** Um único enquadramento (da
  boca à cintura, paisagem) do início ao fim; não há zoom, pan, corte,
  fade ou dissolve dentro do arquivo.
- **[FATO] O arquivo fecha um loop.** O primeiro e o último quadro são
  quase idênticos (diferença média 2,69); o balanço é quase-periódico
  (~1,75 Hz com deriva de fase), não um loop curto e exato — o reinício
  volta à mesma fase do balanço sem corte visível.
- **[FATO]** Fundo escuro com vinheta; traços roxos verticais atrás dela
  (cortina ou mechas soltas — [NÃO OBSERVÁVEL] o que são). Sem marca
  d'água; o estilo é desenho limpo colorido (não pixel-art, não toon
  PeachyPop34) — o limite de leitura aqui é o enquadramento único, não a
  resolução (1920×1080 @ 60 fps).

#### 2.14.9 Comparação com o V13 — não é o mesmo clipe

- **[FATO] V13 e V14 não são o mesmo clipe nem a mesma tomada.** V13:
  traseira em close, 720×1028 @ 30 fps, 23,85 s, com peça engajada,
  retirada e filetes no final, símbolo rosa no alto do quadro. V14: peito
  com blusa, 1920×1080 @ 60 fps, 42,19 s, sem peça, sem fluido, sem
  evento, em regime estacionário. Enquadramentos opostos, durações
  diferentes, proporções diferentes (retrato vs. paisagem), nenhum quadro
  em comum, nenhum evento em comum.
- **[NÃO OBSERVÁVEL] Se é a mesma personagem.** O desenho é parecido
  (pele pálida, proporções exageradas, desenho limpo colorido) mas o cabelo
  lê diferente — coque branco/cinza no V13 vs. cabelo curto escuro com
  mechas claras e roxas no V14 — e não há marca identificadora comum (sem
  assinatura, sem acessório igual: o V13 não mostra roupa nem acessório, o
  V14 não mostra o corpo abaixo da cintura). A hipótese "mesma personagem,
  duas tomadas" não é confirmável nem refutável com estes dois arquivos.
- **[FATO] O que cada um acrescenta:** o V13 acrescenta um caso traseiro
  de retirada + fluido depositado na peça retirada (§1.4.1) e um marcador
  gráfico que infla no evento (o símbolo rosa); o V14 acrescenta a
  referência de física de roupas (tecido justo com lag zero + decote que
  estica + pingente pendular, §2.14.3). Os dois são referências de
  funcionamento, não de estilo.

#### 2.14.10 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V14-C1 | Balanço ~1,75 Hz | Centroide da pele, ponto do V, largura do decote e pingente em x com FFT ~1,73–1,83 Hz (período ~0,57 s); um só regime, sem componente lenta | Frequência do balanço do peito com a roupa; não é respiração |
| V14-C2 | Amplitude do balanço | Centroide da pele faixa ~10% da altura do quadro (suavizado 0,25 s); ponto do V faixa ~14,8% da altura; decote em y=0,40 faixa ~18,8% da largura | Amplitude do balanço; medir em fração do quadro |
| V14-C3 | Tecido justo, lag zero | Ponto do V ↔ centroide do peito: correlação +0,95, lag 0 quadros a 60 fps | O tecido justo segue o corpo sem atraso |
| V14-C4 | Decote estica | Largura da pele em y=0,40 anti-correlacionada com o centroide (−0,74) e em y=0,50 positivamente correlacionada (+0,84) — o V abre/fecha com o balanço | A abertura muda de forma; o tecido não desliza |
| V14-C5 | Laço cavalga o tecido | Laço em x na frequência do balanço (FFT ~1,76 Hz); em y quase estático (faixa ~5,6% da altura) | Acessório preso ao tecido, sem movimento próprio |
| V14-C6 | Pingente pendular | Pingente em x na frequência do balanço (FFT ~1,73 Hz, faixa ~6,4% da largura); vertical com componente em 1,73 Hz sobre deriva lenta — medida limitada pela máscara | O único elemento solto; não afirmar lag do pingente |
| V14-C7 | Boca estática | Sorriso leve sem mudança do início ao fim (0 s, 20 s, 42 s) | Sem reação — não há evento neste vídeo |
| V14-C8 | Loop fechado | Primeiro e último quadros quase idênticos (\|f1−f2521\| = 2,69); balanço quase-periódico, sem corte | Loop de balanço estacionário |

---

### 2.15 V15 — Traseira em POV, olhar para trás + fluido depositado (referência de câmera, olhar e ambiente)

**Arquivo:** `a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4`
· **Duração:** 57,68 s (1730 quadros) · **Resolução:** 1280×720 @ 30 fps
(paisagem) · **Áudio:** AAC presente, **não ouvido, não avaliado** (lacuna G1)
· **Cenário:** quarto vivido (prateleira com pôsteres, violão na parede,
sofá/cama com almofadas, luminária de tripé, pôster "JUST LISTEN") — ver
§2.15.9; câmera fixa o clipe inteiro, sem corte de plano. Marca d'água
"Twitter.com/Wutboi1 / Patreon.com/WutBoi" no canto superior direito em
todos os quadros; assinatura "Wutboi" no canto inferior esquerdo — autoria:
**WutBoi** (Twitter.com/Wutboi, Patreon.com/WutBoi).

**Referência para: traseira em POV com olhar para trás + fluido depositado,
câmera e ambiente.** A personagem é loira de maria-chiquinha (duas tranças
laterais com laços vermelhos), olhos vermelhos, top preto com detalhe
vermelho, meia-calça preta com listras vermelhas. O estilo é **toon**
(cel-shading, cores planas, contornos limpos, sombras suaves) — 3D feito em
Blender, na leitura do dono (referência de workflow/estilo para a etapa do
toon da ROSE, que é baseada em Blender). Vale como **referência adicional de
estados e funcionamento** e, neste caso, também de estilo toon e de cenário;
a referência de personagem do produto continua sendo a do V5.

#### 2.15.1 Postura

- **[FATO]** Uma personagem de costas para a câmera, em POV baixo traseiro,
  debruçada sobre uma cama (de quatro / apoiada nas mãos à frente, tronco
  inclinado para a frente). As nádegas preenchem os 2/3 inferiores do
  quadro; a cabeça e os ombros ficam no alto; a peça do parceiro (tom escuro,
  só a peça e as pernas dele aparecem, em primeiro plano embaixo) está entre
  as nádegas, apontando para a câmera.
- **[FATO]** Os braços dela ficam apoiados na cama à frente a maior parte do
  vídeo (sustentação); no olhar final (~53–57 s) o braço direito estende-se
  para trás, em direção ao parceiro (mão perto da perna dele).
- **[FATO]** Roupa: top preto com detalhe vermelho (cropped), meia-calça
  preta com listras vermelhas, luvas/mangas pretas nos antebraços. Cabelo
  loiro em maria-chiquinha (duas tranças laterais) com laços vermelhos;
  olhos vermelhos.
- **[FATO] Proporções (medidas na banda das nádegas, y 0,45–0,85):** cada
  nádega é 0,46–0,51 da largura das nádegas (quadro mais frontal, t=2 s:
  0,51/0,49 esq./dir.; t=10 s: 0,46/0,54; t=23 s: 0,44/0,56; t=40 s:
  0,41/0,59 — a variação é perspectiva/encurtamento enquanto a pelve balança
  e a câmera está baixa; média ~0,48). **Confirma o alvo P-1 de §2.5.10**
  (cada nádega = 0,50 do quadril), por um criador diferente do PeachyPop34.
  Ressalva: a câmera baixa e próxima amplia as nádegas (são o objeto mais
  próximo); a medida é a largura aparente das nádegas, não a largura
  anatômica do quadril na mesma profundidade.
- **[NÃO OBSERVÁVEL]** A pose exata das pernas (joelhos dobrados? pernas
  estendidas?) — as pernas ficam fora do quadro ou cobertas (só as
  meias-calças aparecem nas bordas inferiores); a postura é só "traseira em
  POV, debruçada, nádegas para a câmera".

#### 2.15.2 Linha do tempo de estados (tempos medidos a 30 fps)

Energia de movimento e sinais medidos na sequência 320×180 a 30 fps:
centroide vertical da pele das nádegas (CY), fração de pixels escuros na
caixa da haste (x 0,38–0,58, y 0,30–0,80; visibilidade da haste), fração de
pixels brancos pouco saturados na caixa da haste (fluido sobre a haste).

| Trecho | Estado | Medida |
|---|---|---|
| s 0–~5 | Olhar para trás (rosto para a câmera, 3/4); peça engajada; vaivém ~1,35–1,4 Hz | Olhar ~0–5 s; FFT 0–20 s 1,40 Hz |
| s ~6–~19 | De costas (nuca); vaivém ~1,2–1,4 Hz | Sem rosto no quadro; haste pouco visível (fração escura ~0,095) |
| s ~20–23 | Olhar para trás; haste mais exposta (mudança de pose — ela inclina-se para a frente) | Olhar ~20–23 s; fração escura da haste 0,095 → 0,210 |
| s ~24–~39 | De costas; vaivém estacionário ~1,2 Hz (a seção mais estável) | FFT 20–40 s 1,20 Hz; correlação entre os lados +0,979 (30–45 s) |
| s ~40–~47 | Olhar para trás | Olhar ~40–47 s |
| s ~48–~52 | De costas (transição); vaivém continua | Sem rosto; haste ~0,18 |
| s ~52 | **Fluido aparece** — filetes brancos depositados sobre a haste exposta; haste marcadamente mais exposta (retirada parcial) | Primeiro visível no quadro de 52 s; sinal branco na haste sobe 52–54 s (0,0009 → 0,0021) e tem pico em 54–56 s (0,0044); fração escura da haste 0,18 → 0,39 |
| s ~53–57,68 | Olhar para trás (rosto para a câmera, sorriso/boca aberta); fluido persiste (filetes na haste e nas nádegas, gotejando); vaivém continua ~1,35 Hz | Olhar ~53–57 s; fluido presente até o fim; FFT 40–58 s 1,36 Hz |
| fim (57,68 s) | O arquivo termina com ela olhando para trás, fluido presente, sem fade, sem retorno a neutro nem saída da pose; o primeiro e o último quadro diferem muito (\|f1−f1730\| = 42,45) — **não é um loop** | Fim do arquivo |

#### 2.15.3 O ciclo — frequência, amplitude e fase

Medido por segmentação de cor a 30 fps (pele: R>190, G>165, B>150,
R−G 10–45, R−B>10; haste escura: R<130, G<110, B<110 na caixa central).
Sinais: centroide vertical da pele das nádegas (CY), fração escura na caixa
da haste, energia de movimento (diferença entre quadros consecutivos).

- **[FATO] Frequência: ~1,2 Hz (período ~0,83 s) no trecho estacionário,
  variando ~1,2–1,4 Hz ao longo do vídeo.** FFT do centroide 1,179 Hz e da
  fração escura da haste 1,214 Hz (vídeo inteiro); a FFT da energia de
  movimento tem pico em 2,393 Hz — o 2º harmônico (a energia tem pico duas
  vezes por ciclo, ida e volta), confirmando o fundamental ~1,2 Hz. Por
  janelas: 0–20 s 1,40 Hz; 20–40 s 1,20 Hz; 40–58 s 1,36 Hz (FFT, os dois
  sinais concordam); intervalos entre picos do centroide: 0–15 s 1,34 Hz,
  30–45 s 1,26 Hz (a mais estável, intervalos 0,73–0,83 s), 45–58 s 1,37 Hz.
  O ritmo **não é uma frequência única fixa**: ~1,2 Hz no meio (20–40 s),
  ~1,35–1,4 Hz no início (0–20 s) e no fim (40–58 s).
- **[FATO] Amplitude:** o centroide vertical das nádegas (suavizado, sem
  tendência) tem desvio-padrão ~0,05 e faixa p10–p90 ~0,13 da altura do
  quadro na seção estacionária (30–45 s) — o centroide move-se ~13% da
  altura do quadro entre os extremos do ciclo.
- **[FATO] As nádegas movem-se juntas, não alternadas.** A correlação entre
  os centroides verticais da nádega esquerda e da direita é **+0,88** no
  vídeo inteiro e **+0,979** na seção estacionária (30–45 s); os
  desvios-padrão são simétricos (esq. 0,050, dir. 0,046 da altura do quadro).
  Consistente com o achado do V5 (correlação +0,98–1,00) e do V13 (+0,46):
  sem alternância literal — o que há é o balanço conjunto da pelve.
- **[FATO] A haste fica mais exposta em dois momentos.** A fração escura na
  caixa da haste (visibilidade da haste): ~0,07–0,10 em 0–20 s → ~0,21 em
  20–40 s (mudança de pose ~20 s, ela inclina-se para a frente) → ~0,18 em
  40–52 s → **~0,39 em 52–58 s** (a haste dobra de visibilidade no evento
  de fluido — retirada parcial, §2.15.6).

#### 2.15.4 Respiração

- **[NÃO OBSERVÁVEL]** Não há tórax nem abdômen no quadro — só nádegas,
  peça, braços e cabeça. Nenhum ciclo respiratório pode ser medido aqui.
  O único movimento do tronco é o vaivém de ~1,2 Hz (§2.15.3), rápido demais
  para respiração. Como em V13, a respiração da ROSE em `rear` precisa ser
  canal próprio (§1.8).

#### 2.15.5 Reações (o olhar para trás — achado para N2)

- **[FATO] Quatro janelas de olhar para trás: ~0–5 s, ~20–23 s, ~40–47 s e
  ~53–57 s** (total ~22 s de 57,68 s, ~38% do vídeo). Nas quatro, o rosto
  está virado para a câmera em vista 3/4 (os dois olhos visíveis, sorriso
  leve, boca aberta), e o tronco está visivelmente torcido (a linha dos
  ombros é diagonal, o braço direito estende-se para trás no olhar final).
  Entre as janelas, a nuca (cabelo loiro + laços vermelhos).
- **[ESTIMATIVA] O olhar é giro de cabeça + torção de tronco, não torção
  cervical de ~180°.** O rosto está em 3/4 (não totalmente frontal por cima
  do ombro): o yaw cabeça-vs-pelve é **~120–150° (central ~135°)**, composto
  de torção do tronco ~30–45° + yaw da cabeça ~70–90° + leve inclinação.
  Premissa: a vista 3/4 é ~45° fora do frontal total; a linha diagonal dos
  ombros e o braço estendido para trás são a torção do tronco.
- **[INTERPRETAÇÃO — para N2]** ~135° está **na faixa do limite da cadeia
  medido em R0 (~128°)**, ao contrário do olhar do V5 (~180°, V5-C2,
  bloqueado). Ou seja: o olhar para trás **não exige ~180°** — a variante
  do V15 (rosto em 3/4 por cima do ombro, ~135°) está dentro (ou no limite)
  do alcance da cadeia cabeça+tronco. A decisão N2 (corte para close
  frontal) continua valendo até o dono revisitá-la, mas o V15 dá um alvo
  concreto e alcançável para a variante do olhar em pose (em vez do corte):
  cabeça + tronco, rosto em 3/4, ~135°. Não prometer o olhar de ~180° do V5
  por torção — o V15 não o mostra.
- **[FATO] Não há reação ao fluido.** No onset (~52 s) ela está de costas
  (nuca) — não há rosto para reagir. Ela olha para trás em ~53 s com o
  mesmo sorriso/boca aberta das janelas anteriores — o olhar é uma janela
  recorrente (~0, ~20, ~40, ~53 s), não um gatilho do fluido, e a expressão
  não muda no onset. Consistente com o achado transversal (§1.4.1): não há
  "reação ao fluido" em nenhum vídeo.

#### 2.15.6 Progressão e clímax (o fluido)

- **[FATO] O evento de fluido é ~52 s, sobre a haste exposta.** Onset
  medido pelo sinal branco na caixa da haste (fração de pixels brancos pouco
  saturados): ~0,0009 em 50–52 s → 0,0012 em 52–53 s → 0,0021 em 53–54 s →
  0,0044 em 54–56 s (pico) → 0,0034 em 56–58 s; primeiro visível no quadro
  de 52 s (filetes brancos sobre a haste). Peça no onset: **parcialmente
  retirada** — a haste fica marcadamente mais exposta a partir de ~52 s
  (fração escura na caixa 0,18 → 0,39), mas a ponta permanece entre as
  nádegas (não é retirada total como a do V13). Retirada→fluido: ~0 s (o
  fluido aparece junto com a exposição da haste).
- **[FATO] Gramática: filetes brancos depositados, sem componente aérea.**
  O fluido é branco e opaco, em filetes/estrias sobre a haste escura e nas
  nádegas, gotejando por gravidade (um fio branco desce pela nádega direita
  e outro pela perna do parceiro em 54–57 s). Sem jato, sem arco, sem gotas
  em voo, sem pulsos. Persiste até o fim do arquivo (57,68 s), sem limpeza.
  É o **quarto caso traseiro** que confirma "traseira: nunca aéreo, sempre
  depositado" (V5, V8, V13, V15 — ver §1.4.1).
- **[FATO] Depois.** Ao contrário do V13 (que para após o fluido), o vaivém
  **continua** após o evento (FFT 40–58 s 1,36 Hz; intervalos entre picos
  45–58 s 1,37 Hz) — o arquivo termina no meio da ação, com ela olhando
  para trás e o fluido presente. Sem relaxamento, afastamento, retorno a
  neutro nem saída da pose — o estado pós-fluido é o fim do arquivo.

#### 2.15.7 Interação entre as personagens

- **[FATO]** O parceiro está presente só como peça + pernas (tom escuro, em
  primeiro plano embaixo do quadro; um pé descalço visível no canto inferior
  direito em ~52–57 s) — sem corpo, sem rosto, sem mãos. É POV puro: só a
  peça e as pernas dele entram no quadro.
- **[FATO]** Não há mão dela na peça em nenhum quadro. As mãos dela ficam
  apoiadas na cama à frente (sustentação); no olhar final o braço direito
  estende-se para trás (mão perto da perna do parceiro) — não há pegada na
  peça.
- **[NÃO OBSERVÁVEL]** Se a personagem é a mesma de outro vídeo do conjunto
  (não há marca identificadora comum — o V15 é o único do WutBoi no
  conjunto; o estilo toon é distinto do PeachyPop34 e do pixel-art de
  V1/V8).

#### 2.15.8 Câmera e encenação

- **[FATO] Câmera fixa, sem corte de plano.** Um único enquadramento (POV
  baixo traseiro, paisagem) do início ao fim; não há corte, fade, dissolve,
  pan ou zoom. Correlação de fase da região superior do quadro vs. t=0 dá
  deslocamento 0 em 5, 15, 20, 25, 30, 40, 50 e 57 s (um outlier em 10 s,
  dx=+28 px, é a trança varrendo a região superior, não movimento de
  câmera).
- **[FATO] Enquadramento:** as nádegas preenchem os 2/3 inferiores do
  quadro (largura das nádegas 0,45–0,51 da largura do quadro); a peça fica
  no centro inferior, em primeiro plano; a cabeça e os ombros ficam no alto
  (y ~0,05–0,30 quando ela olha para trás); o quarto aparece no terço
  superior e nas laterais. A câmera está baixa, atrás e levemente à direita
  dela (POV do parceiro).
- **[FATO]** O arquivo **não é um loop** (diferença média |f1−f1730| = 42,45;
  o reinício voltaria ao olhar inicial sem fluido por corte). Sem fade no fim.

#### 2.15.9 O ambiente — o quarto vivido (referência de cenário)

- **[FATO]** O quarto é legível o vídeo inteiro (não é um fundo desfocado):
  prateleira/placa de madeira na parede (canto superior esquerdo) com
  pôsteres e fotos pregados; **violão** pendurado na parede de tijolos
  (canto superior esquerdo); **luminária de tripé** (esquerda); sofá/cama
  com almofadas azuis e verdes (fundo); borda de madeira da cama/mesa em
  primeiro plano; pôster **"JUST LISTEN"** na parede direita. Iluminação
  quente e fraca (noite), com o brilho da luminária.
- **[INTERPRETAÇÃO — para o trabalho de cenário]** É o primeiro vídeo do
  conjunto com um quarto **totalmente legível** (os outros têm fundo
  desfocado, escuro ou cortado). É a referência de cenário para a ROSE —
  hoje o jogo é um vazio escuro com chão cinza. Os elementos reutilizáveis:
  cama/sofá como apoio, prateleira com pôsteres, instrumento na parede,
  luminária, luz quente fraca. Relevante para as rotas de cama (D3) e para o
  trabalho de sala/props (S2i, sandbox) — o quarto vivido é o alvo, não o
  vazio.

#### 2.15.10 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V15-C1 | Vaivém ~1,2 Hz | Centroide das nádegas e fração escura da haste com FFT ~1,18–1,21 Hz no vídeo inteiro (período ~0,83 s); ~1,2 Hz no trecho estacionário (20–40 s), ~1,35–1,4 Hz no início e no fim | Ritmo varia ao longo do vídeo — não fixar uma frequência única |
| V15-C2 | Amplitude do vaivém | Centroide vertical das nádegas (sem tendência) com desvio-padrão ~0,05 e faixa p10–p90 ~0,13 da altura do quadro na seção estacionária (30–45 s) | Amplitude do balanço da pelve; medir em fração do quadro |
| V15-C3 | Nádegas juntas, sem alternância | Centroides verticais esq./dir. com correlação +0,88 no vídeo inteiro, +0,979 na seção estacionária (30–45 s); desvios-padrão simétricos (0,050/0,046) | Consistente com V5 (+0,98–1,00) e V13 (+0,46) |
| V15-C4 | Olhar para trás em 4 janelas | Rosto para a câmera em 3/4 em ~0–5 s, ~20–23 s, ~40–47 s e ~53–57 s (~38% do vídeo); tronco torcido, braço direito para trás no olhar final | Janelas recorrentes, não gatilhadas por evento |
| V15-C5 | Olhar por cabeça+tronco, ~135° | Yaw cabeça-vs-pelve ~120–150° (central ~135°): torção do tronco ~30–45° + yaw da cabeça ~70–90°; rosto em 3/4, nunca frontal total por cima do ombro | Achado para N2: ~135° está na faixa do limite R0 (~128°); não prometer ~180° do V5 |
| V15-C6 | Fluido ~52 s, depositado | Filetes brancos sobre a haste exposta (primeiro visível no quadro de 52 s; sinal branco na haste 0,0009 → 0,0044 em 54–56 s); sem jato, sem aéreo, sem pulsos; persiste até o fim | Gramática traseira (§1.4.1): depositado; quarto caso (V5, V8, V13, V15) |
| V15-C7 | Haste mais exposta ~52 s | Fração escura na caixa da haste 0,18 (40–52 s) → 0,39 (52–58 s); ponta permanece entre as nádegas (retirada parcial, não total como V13) | Retirada parcial no evento |
| V15-C8 | Sem reação ao fluido | Expressão (sorriso/boca aberta) idêntica nas janelas de olhar antes e depois do onset; no onset ela está de costas | Não há "reação ao fluido" (achado transversal) |
| V15-C9 | Proporções confirmam P-1 | Cada nádega 0,46–0,51 da largura das nádegas (t=2 s, mais frontal: 0,51/0,49); confirma o alvo §2.5.10 (0,50) por criador independente | Medir na banda y 0,45–0,85; ressalva de perspectiva (câmera baixa e próxima) |
| V15-C10 | Câmera fixa, POV baixo traseiro | Correlação de fase da região superior vs. t=0 com deslocamento 0 em 5–57 s; sem corte, pan, zoom ou fade; nádegas nos 2/3 inferiores, peça no centro inferior em primeiro plano | Enquadramento do `rear` em POV |
| V15-C11 | Quarto vivido | Prateleira com pôsteres, violão, luminária de tripé, sofá com almofadas, pôster "JUST LISTEN" — todos legíveis o vídeo inteiro | Referência de cenário (§2.15.9) |
| V15-C12 | Não é um loop | Primeiro e último quadros muito diferentes (\|f1−f1730\| = 42,45); arquivo termina no meio da ação, com fluido presente | Fim do arquivo, sem fade |

### 2.16 V16 — Visão raio-X do canal vaginal + transição sutil de deitar na cama (referência de qualidade anatômica e de transição)

**Arquivo:** `f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4`
· **Duração:** 6,95 s (417 quadros) · **Resolução:** 360×640 @ 60 fps
(retrato) · **Áudio:** nenhum (só trilha de vídeo, h264) · **Cenário:** cama
(lençol branco, cabeceira escura) — o fundo é só a cama; nenhum objeto
legível além dela · **Câmera:** fixa o clipe inteiro, frontal em POV, sem
corte, pan, zoom ou fade. Sem marca d'água visível nos quadros amostrados;
criador **[NÃO OBSERVÁVEL]** (não identificado — não estimar).

**Referência para: a visão raio-X do canal vaginal (qualidade anatômica) e
a transição sutil de deitar na cama.** A personagem é a mesma do V17:
cabelo verde curto, uniforme escolar (blusa branca, laço azul, colete
cinza, calcinha verde-menta). O estilo é **desenho 2D anime** (cel-shading
suave, traço limpo) — **não** é o toon 3D do V5/V15. Vale como referência
de **anatomia/apresentação do canal** e de **qualidade de transição**; a
referência de personagem do produto continua sendo a do V5, e a referência
de estilo toon continua sendo V5/V15.

**Correção de atribuição:** a transição de deitar na cama está **neste
vídeo (V16)**, não no V17 — o V17 fica sentado ereto o clipe inteiro
(§2.17.1). O dono disse "em um deles"; a medição mostra que é o V16.

#### 2.16.1 Postura

- **[FATO]** Uma personagem de frente para a câmera, em POV frontal,
  sentada na cama com as pernas abertas (joelhos dobrados, coxas
  afastadas), a peça do parceiro entre as pernas, apontando para a câmera.
  As mãos do parceiro (POV, tom marrom escuro — bem mais escuro que a pele
  pálida dela) aparecem nos cantos inferiores, segurando os quadris/coxas
  dela (dedos na parte externa do quadril, polegares na parte interna da
  coxa).
- **[FATO]** Roupa: blusa branca de manga curta, laço azul grande no peito,
  colete cinza sem mangas por cima, calcinha verde-menta. Cabelo verde
  curto (na altura do queixo), olhos castanhos; rubor nas bochechas o clipe
  inteiro.
- **[FATO]** Ao longo do clipe ela **reclina**: começa sentada ereta
  (tronco vertical, cabeceira escura atrás da cabeça) e termina deitada de
  costas na cama (tronco inclinado para trás, cabeça apoiada no lençol,
  lençol branco atrás da cabeça, coxas mais abertas). Ver §2.16.3.
- **[NÃO OBSERVÁVEL]** A pose exata das pernas abaixo do joelho (fora do
  quadro); a posição dos braços dela (atrás do tronco, fora do quadro ou
  apoiados na cama — não visíveis).

#### 2.16.2 A visão raio-X — o canal vaginal mostrado

- **[FATO]** Uma **janela de corte/transparência vermelha** (um slot
  vertical vermelho-rosado) cobre a região da virilha o clipe inteiro,
  desde o quadro 0. Dentro da janela vê-se o **canal vaginal em corte**:
  paredes internas rosadas/vermelhas, a **peça dentro do canal** (haste
  bege-clara, visível da abertura até onde sai por baixo) e **filetes
  brancos** (fluido) ao redor da haste, dentro do canal. A janela é um
  dispositivo de apresentação (um corte anatômico), não uma posição de
  câmera — a vista externa (corpo, roupa, rosto) continua normal ao redor
  dela.
- **[FATO] Geometria da janela (medida no quadro de t≈2,25 s, 360×640):**
  o corpo do slot (vermelho saturado, R−G>70) tem x 0,433–0,558 (largura
  ~0,125 do quadro, ~45 px) e y 0,675–0,848 (altura ~0,173, ~111 px); a
  janela completa, incluindo o anel oval vermelho do topo (a abertura),
  vai de y ≈0,58 a y ≈0,78 (altura total ~0,20 do quadro). A janela fica
  centrada na linha média do corpo (x ~0,50).
- **[FATO]** A peça **permanece engajada** o clipe inteiro: a ponta da
  haste dentro da janela é estável na cauda (t=3–7 s, ponta em y
  0,647–0,662, desvio-padrão 0,005 da altura do quadro) — não há retirada
  nem re-entrada visível; o que se move dentro da janela são pequenos
  deslocamentos da haste e da massa branca do fluido.
- **[FATO]** O branco dentro da janela é **persistente** (estado do canal),
  não um evento: está presente desde o quadro 0 e não há onset, jato,
  pulso ou escorrimento novo em nenhum momento do clipe. Não há evento de
  ejaculação neste vídeo.
- **[FATO]** A janela não pisca, não se move e não muda de tamanho ao
  longo do clipe (fração de vermelho saturado na caixa da virilha
  ~0,11–0,20, estável; a variação é a haste/fluido dentro dela, não a
  janela).

#### 2.16.3 A transição — deitar na cama (~1,75–2,5 s)

- **[FATO]** Entre ~1,75 s e ~2,5 s (quadros ~105–150, ~0,75 s) ela
  **reclina de sentada ereta para deitada de costas**, em movimento
  contínuo. Medidas: o brilho da banda superior do quadro (y 0–0,12) vai
  de ~80 (cabeceira escura) para ~177 (lençol branco) — em t=2,0 s está em
  116,5 (meio da transição) e em t=2,5 s em 164,6 (pronta); as maiores
  diferenças quadro a quadro do clipe inteiro se concentram nos quadros
  105–123 (t=1,75–2,05 s); o centroide vertical do rosto desce de 0,153
  (primeiros 0,5 s) para 0,201 (últimos 0,5 s); as coxas se abrem mais
  (joelhos para fora).
- **[FATO]** Não há corte, fade, nem movimento de câmera na transição: a
  maior diferença quadro a quadro do clipe é 6,15 (na transição — valor
  baixo, de movimento contínuo, não de corte); o rosto dela fica no mesmo
  lugar do quadro (centroide vertical ~0,15–0,20 o clipe inteiro); o que
  muda é o corpo dela dentro do quadro — e, como consequência, o fundo
  atrás da cabeça (a cabeceira escura "sobe" para fora do quadro e o
  lençol branco toma o lugar). A câmera não acompanha nem corta: ela
  reclina e o fundo varre.
- **[FATO]** O engajamento **não pausa** durante a transição: a peça
  continua dentro do canal e a janela raio-X continua visível o tempo
  todo. A transição acontece *dentro* da ação, não entre duas ações.
- **[FATO]** O rosto acompanha a transição: olhos abertos (t=0–1,5 s) →
  olhos fechados + sorriso em t≈2,5 s (logo após deitar) → olhos abertos
  com a boca levemente aberta em t=5–6,9 s. A expressão muda com a
  transição e com a intensidade acumulada, não com nenhum evento de
  fluido (não há evento de fluido no clipe).
- **O que a torna "sutil" (leitura para replicar):** (1) não há corte nem
  fade — o corpo se move continuamente; (2) a câmera não se move — o rosto
  fica no mesmo lugar do quadro, então o olho não registra troca de cena;
  (3) o recline é parcial e modesto (o tronco inclina para trás, a cabeça
  desce só ~0,05 da altura do quadro, o colete quase não encurta); (4) a
  ação não pausa — o engajamento continua durante a transição; (5) a
  mudança de fundo (cabeceira → lençol) é consequência do corpo se mover,
  não uma troca de cenário. É o modelo para as **transições simples de
  posição** da ROSE (futuro): deitar na cama, e outras transições simples,
  com essa suavidade — em vez do fade + recarregar de hoje. Atenção: isto
  não contradiz o fade + recarregar para **troca de pose** (V1, decisão de
  produto); é o modelo para transições simples *dentro* da mesma cena
  (mesma cama, mesmo engajamento).

#### 2.16.4 O ciclo — frequência

- **[FATO]** Não há um ciclo de vaivém periódico limpo e mensurável neste
  clipe. A ponta da haste dentro da janela é estável na cauda (t=3–7 s,
  faixa 0,647–0,662, desvio-padrão 0,005); a FFT da ponta não tem pico
  dominante (picos 0,5/1,0/1,5 Hz todos com magnitude ~0,1–0,2 — ruído).
  A abertura (t=0–2 s) é dominada pelo recline, não por um ciclo. O
  regime do clipe é **engajamento mantido** (a peça dentro do canal, com
  pequenos deslocamentos), não um vaivém marcado.
- **[NÃO OBSERVÁVEL]** Uma frequência de vaivém para o V16 (não há ciclo
  periódico limpo para medir — não estimar um número).

#### 2.16.5 Interação entre as personagens

- **[FATO]** O parceiro é POV: só as mãos (tom marrom escuro) e a peça
  aparecem; não há corpo, rosto ou voz dele. As mãos seguram os
  quadris/coxas dela o clipe inteiro, sem soltar — é o apoio/controle do
  quadril dela durante o recline e o engajamento. As mãos se movem pouco
  (centroide vertical ~0,83–0,88 da altura do quadro, estável).
- **[FATO]** Ela não usa as mãos no clipe (braços fora do quadro/atrás do
  tronco); não há mão dela na peça nem no corpo dele.

#### 2.16.6 Câmera e encenação

- **[FATO]** Câmera fixa, frontal, em POV, o clipe inteiro: sem corte,
  pan, zoom, tilt ou fade (a maior diferença quadro a quadro é 6,15, na
  transição de recline — movimento do corpo, não corte). O rosto dela
  fica no terço superior do quadro; a janela raio-X fica no centro
  inferior; as mãos do parceiro ficam nos cantos inferiores.
- **[FATO]** Não é um loop: o primeiro quadro (sentada ereta, cabeceira
  escura) e o último (deitada, lençol branco) são muito diferentes. O
  arquivo termina no meio da ação, com a peça engajada e a janela visível.

#### 2.16.7 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V16-C1 | Janela raio-X presente desde t=0 | Slot vermelho na virilha, x 0,433–0,558, y ~0,58–0,78 (corpo do slot y 0,675–0,848 em vermelho saturado), centrado na linha média; presente do quadro 0 ao fim | Medir o bbox do vermelho saturado (R−G>70) no quadro de t≈2,25 s |
| V16-C2 | Canal mostrado, peça dentro | Paredes internas rosadas/vermelhas, haste bege-clara visível dentro do canal, filetes brancos ao redor da haste; peça engajada o clipe inteiro (ponta na cauda y 0,647–0,662, desvio-padrão 0,005) | A peça não atravessa a pele fora da janela; o canal é um volume, não uma textura plana |
| V16-C3 | Recline ~1,75–2,5 s, contínuo | Sentada ereta → deitada de costas em ~0,75 s; brilho da banda superior 80 → 177; maiores diffs nos quadros 105–123; centroide do rosto 0,153 → 0,201; sem corte (diff máx. 6,15) e sem fade | A transição é movimento contínuo do corpo, não troca de cena |
| V16-C4 | Câmera fixa, rosto enquadrado | Rosto no mesmo lugar do quadro durante o recline (centroide vertical ~0,15–0,20); sem pan, zoom, tilt ou corte; o fundo varre (cabeceira → lençol) como consequência do corpo | Enquadramento do frontal em POV |
| V16-C5 | Mãos do parceiro segurando o quadril | Mãos de tom marrom escuro nos cantos inferiores, segurando quadris/coxas (dedos fora, polegares dentro), o clipe inteiro, sem soltar | O parceiro é POV — só mãos e peça |
| V16-C6 | Rosto acompanha a transição | Olhos abertos (0–1,5 s) → fechados + sorriso (~2,5 s, após deitar) → abertos com boca levemente aberta (5–6,9 s); rubor o clipe inteiro | Expressão por intensidade/transição, não por evento de fluido |
| V16-C7 | Sem evento de ejaculação | Nenhum jato, onset, pulso ou escorrimento novo; o branco dentro da janela é persistente (estado do canal) desde o quadro 0 | Não há "reação ao fluido" — não há fluido como evento |
| V16-C8 | Não é um loop | Primeiro quadro (sentada, cabeceira escura) ≠ último (deitada, lençol branco) | Fim do arquivo, sem fade |

### 2.17 V17 — Sentada ereta, vaivém rápido + janela raio-X que surge (referência de ciclo e de revelação da janela)

**Arquivo:** `ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4`
· **Duração:** 7,02 s (421 quadros) · **Resolução:** 360×640 @ 60 fps
(retrato) · **Áudio:** nenhum (só trilha de vídeo, h264) · **Cenário:** cama
(lençol branco, cabeceira escura) — o mesmo cenário do V16 · **Câmera:**
fixa o clipe inteiro, frontal em POV, sem corte, pan, zoom ou fade. Sem
marca d'água visível nos quadros amostrados; criador **[NÃO OBSERVÁVEL]**.

**Referência para: o vaivém rápido no início e a janela raio-X que surge
no meio do clipe.** Mesma personagem e mesmo cenário do V16 (cabelo verde
curto, uniforme escolar, desenho 2D anime — não o toon 3D do V5/V15). A
referência de personagem do produto continua sendo a do V5.

**Não há transição de deitar neste vídeo** — ela fica sentada ereta o
clipe inteiro (o centroide vertical do rosto sobe de 0,234 para 0,178 e o
do laço de 0,381 para 0,335; visualmente ereta em todos os quadros
amostrados). A transição de deitar está no V16 (§2.16.3).

#### 2.17.1 Postura

- **[FATO]** Uma personagem de frente para a câmera, em POV frontal,
  sentada ereta na cama com as pernas abertas (joelhos dobrados, coxas
  afastadas), a peça do parceiro entre as pernas, apontando para a câmera.
  Postura estável o clipe inteiro — sem recline, sem mudança de pose.
- **[FATO]** Roupa: igual à do V16 (blusa branca, laço azul, colete cinza,
  calcinha verde-menta). Cabelo verde curto, olhos castanhos, rubor nas
  bochechas o clipe inteiro.
- **[FATO]** As mãos do parceiro (POV, tom marrom escuro) são mais
  proeminentes aqui que no V16: seguram os quadris dela pelas laterais,
  dedos espalmados nas coxas/quadris, polegares na parte interna da coxa,
  e **pulsam junto com o vaivém** na abertura do clipe (apertam e afrouxam
  no ritmo do ciclo).

#### 2.17.2 O ciclo — vaivém ~3,0 Hz na abertura

- **[FATO]** Na abertura (t=0–2 s) há um **vaivém rápido e regular**: a
  ponta da haste (externa, abaixo da virilha) oscila entre y 0,67 e 0,72
  (amplitude ~0,05 da altura do quadro, ~32 px) com período de ~20
  quadros (0,33 s) — **~3,0 Hz**. Medida por três vias concordantes: a
  série da ponta da haste tem 12 cruzamentos de zero em 2 s (6 ciclos);
  os picos de energia de movimento quadro a quadro ocorrem a cada ~10
  quadros (2 picos por ciclo); o quimógrafo da coluna da haste mostra
  ~7 dentes de serra regulares nos primeiros ~1,8 s. É o ciclo mais
  rápido do conjunto (V15 ~1,2 Hz; V14 ~1,75 Hz; V11 ~1,15 Hz).
- **[FATO]** Depois que a janela raio-X surge (t>3,5 s) o vaivém some da
  medida: a ponta da haste estabiliza (cauda t=4–7 s, faixa 0,697–0,728,
  desvio-padrão 0,008) — a peça fica engajada e o movimento residual é
  pequeno. O regime muda de **vaivém rápido** (abertura) para
  **engajamento mantido** (cauda), sem nenhum evento marcando a mudança
  (não há fluido, corte ou pausa entre os regimes — a transição de regime
  é gradual).
- **[FATO]** A diferença de movimento entre os vídeos é real: a energia
  média de movimento quadro a quadro é 2,72 no V17 contra 1,06 no V16
  (mesma escala, 60 fps) — o V17 é o clipe "rápido", o V16 é o clipe
  "lento" (recline + engajamento mantido).

#### 2.17.3 A janela raio-X — surge no meio do clipe

- **[FATO]** A janela raio-X **não está presente no início**: em t=2,5 s a
  virilha mostra só a vista externa (lábios rosados, peça abaixo, sem
  slot vermelho, sem haste dentro de uma janela). Em t=3,25 s a janela
  está surgindo (slot vermelho tênue aparecendo ao redor da virilha, a
  haste começando a aparecer dentro dela). Em t=3,75 s a janela está
  totalmente presente — mesmo formato e geometria do V16 (slot vertical
  vermelho, x ~0,43–0,57; bbox do vermelho saturado no quadro de t≈4,25 s:
  x 0,428–0,569, y 0,734–0,848 para o corpo do slot). **Onset da janela:
  ~3,0–3,5 s, com fade-in de ~0,5 s.**
- **[FATO]** Depois de surgir, a janela fica até o fim do clipe, com o
  mesmo conteúdo do V16: canal em corte (paredes rosadas/vermelhas), haste
  dentro, filetes brancos ao redor da haste. O branco dentro da janela é
  persistente (estado do canal), não um evento.
- **Leitura:** a janela é um dispositivo de **revelação** — o vídeo
  começa na vista externa e "liga" o raio-X no meio. Para a ROSE (futuro),
  isto sugere que a visão raio-X pode ser um **modo que se ativa** (não
  precisa estar sempre ligada): a cena continua a mesma, só a visualização
  do canal aparece.

#### 2.17.4 Reações

- **[FATO]** Olhos fechados/estreitos na maior parte do clipe, com sorriso
  em t≈3,5–5,5 s (depois que a janela surge) e olhos abertos em t≈6,75 s.
  A boca fica levemente aberta o clipe inteiro. O rosto muda com a
  intensidade acumulada e com a fase do ciclo, não com nenhum evento —
  não há evento de fluido no clipe (nenhum jato, onset ou escorrimento).
- **[FATO]** Não há "reação ao fluido" (não há fluido como evento).

#### 2.17.5 Câmera e encenação

- **[FATO]** Câmera fixa, frontal, em POV, o clipe inteiro: sem corte,
  pan, zoom ou fade (a maior diferença quadro a quadro é 7,59 — valor
  baixo, de movimento contínuo). O fundo (cabeceira escura) fica o clipe
  inteiro — ao contrário do V16, não há varredura de fundo.
- **[FATO]** Não é um loop: o primeiro quadro (sem janela, olhos
  fechados) e o último (com janela, olhos abertos) são diferentes. O
  arquivo termina no meio da ação, com a peça engajada e a janela visível.

#### 2.17.6 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V17-C1 | Sentada ereta o clipe inteiro | Sem recline: centroide vertical do rosto 0,234 → 0,178 (sobe) e do laço 0,381 → 0,335; visualmente ereta em todos os quadros amostrados | A transição de deitar está no V16, não aqui |
| V17-C2 | Vaivém ~3,0 Hz na abertura | Ponta da haste 0,67 ↔ 0,72 (amplitude ~0,05 do quadro) com período ~20 quadros (0,33 s) em t=0–2 s; 12 cruzamentos de zero em 2 s; picos de energia de movimento a cada ~10 quadros | O ciclo mais rápido do conjunto; medir a série da ponta da haste a 60 fps |
| V17-C3 | Janela raio-X surge ~3,0–3,5 s | Ausente em t=2,5 s (só vista externa); tênue em t=3,25 s; presente em t=3,75 s; fade-in de ~0,5 s; mesma geometria do V16 (x ~0,43–0,57) | Onset por inspeção de quadros a 60 fps |
| V17-C4 | Engajamento mantido na cauda | Após a janela surgir, a ponta estabiliza (t=4–7 s, faixa 0,697–0,728, desvio-padrão 0,008); sem retirada | Mudança de regime gradual, sem evento |
| V17-C5 | Mãos do parceiro pulsando | Mãos de tom marrom escuro segurando os quadris pelas laterais, dedos espalmados, pulsando no ritmo do vaivém na abertura | O parceiro é POV — só mãos e peça |
| V17-C6 | Rosto por intensidade, sem evento | Olhos fechados/estreitos, sorriso t≈3,5–5,5 s, olhos abertos t≈6,75 s; sem jato, onset ou escorrimento no clipe | Não há "reação ao fluido" |
| V17-C7 | Não é um loop, sem corte | Primeiro quadro (sem janela) ≠ último (com janela); maior diff quadro a quadro 7,59 | Fim do arquivo, sem fade |

### 2.18 V18 — De quatro na cama, raio-X em perfil + parceiro masculino visível (referência de janela lateral e de parceiro visível)

**Arquivo:** `c5/c59fa3e49cabe2855c5a87000c986512fd55cf9cc5f2a64e55f12f4e982c039b.mp4`
· **Duração:** 6,97 s (209 quadros) · **Resolução:** 640×438 @ 30 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** cama (lençol branco, travesseiro branco no canto inferior
esquerdo, parede cinza-clara lisa atrás) — o fundo é só a cama e a parede;
nenhum objeto legível além delas · **Câmera:** fixa o clipe inteiro, em
**perfil lateral**, sem corte, pan, zoom, tilt ou fade. Sem marca d'água
visível nos quadros amostrados; criador **[NÃO OBSERVÁVEL]** (não
identificado — não estimar).

**Referência para: a janela raio-X em vista lateral/perfil (o canal visto
de lado, com a haste entrando na horizontal) e o parceiro masculino
visível de corpo inteiro — o primeiro do conjunto.** A personagem é
diferente da do V16/V17 (cabelo rosa, não verde) e do V5. O estilo é
**desenho 2D anime** (cel-shading suave, traço limpo) — **não** é o toon 3D
do V5/V15. Vale como referência de **janela raio-X lateral**, de
**parceiro visível** e de **pose de quatro na cama**; a referência de
personagem do produto continua sendo a do V5, e a referência de estilo
toon continua sendo V5/V15.

#### 2.18.1 Postura — de quatro na cama, ele ajoelhado atrás

- **[FATO]** Ela está **de quatro na cama** (doggy): mãos apoiadas na cama
  à frente (dedos espalmados, canto inferior esquerdo do quadro), joelhos
  apoiados na cama sob os quadris, cabeça baixa à esquerda, dorso levemente
  arqueado, nádegas levantadas. Cabelo rosa, solto, na altura dos ombros;
  pele pálida; rubor nas bochechas o clipe inteiro. Não há roupa visível
  nela (nua no quadro).
- **[FATO]** Ele está **ajoelhado na cama atrás dela**, com o tronco
  inclinado para a frente sobre ela, os braços estendidos para baixo e as
  mãos apoiadas na cama ao lado dos quadris/cintura dela, a cabeça no canto
  superior esquerdo em perfil, olhando para baixo, para ela. A pele dele é
  marrom (tom bem mais escuro que a pele pálida dela). O corpo dele é
  **visível por inteiro** — tronco, braços, pernas e cabeça — o primeiro
  parceiro masculino visível de corpo inteiro do conjunto (no V16/V17 ele
  é só mãos e peça em POV; no V15 não aparece; no V5 não aparece).
- **[FATO]** A peça fica **engajada o clipe inteiro** — a haste é visível
  entrando no canal dentro da janela, sem retirada nem re-entrada.

#### 2.18.2 A janela raio-X — oval sobre o quadril, canal em perfil

- **[FATO]** Uma **janela oval vermelha** cobre o quadril/nádega dela o
  clipe inteiro, desde o quadro 0. Dentro da janela vê-se o **canal
  vaginal em corte, em perfil**: paredes internas rosadas/vermelhas com
  **pregas desenhadas** (dobras da parede vaginal, em relevo), a **haste
  dentro do canal** (tom bege-amarronzado, o tom de pele dele), entrando
  pelo canto superior direito da janela e seguindo para baixo-esquerda
  dentro do canal, e um **anel oval vermelho** no canto inferior esquerdo
  da janela — a abertura vaginal vista em corte, com o interior vermelho
  mais escuro. A borda da janela é suave: a pele ao redor do canal está
  ruborizada (rosa/vermelho), fundindo-se com a pele pálida dela — não há
  um contorno duro separando a janela do corpo.
- **[FATO] Geometria da janela (medida, 640×438):** o corpo da janela
  (vermelho saturado, R−G>80) tem x 0,588–0,747 (largura ~0,15 do quadro,
  ~98 px) e y 0,447–0,703 (altura ~0,26, ~112 px); a fração de vermelho
  saturado é ~0,013–0,016, estável do início ao fim. A janela é uma oval
  inclinada, com o eixo maior na diagonal (superior-direita →
  inferior-esquerda), acompanhando o canal.
- **[FATO]** A janela **não se move, não pulsa e não muda de tamanho** ao
  longo do clipe (bbox estável em todos os tempos amostrados: x
  0,588–0,747, y 0,447–0,703). Ela é ancorada no quadril dela — e o corpo
  dela quase não se move (a borda direita do quadril dela tem
  desvio-padrão 0,01 em y=0,55 e 0,002 em y=0,65). O que se move dentro
  dela é a haste.
- **[FATO]** Não há **fluido branco visível** dentro da janela: a fração
  de pixels brancos (R,G,B>200) dentro da janela é 0,0115 em t=0 e 0,0 em
  t=2, t=4 e t=6,9 s — ao contrário do V16, que tem filetes brancos
  persistentes ao redor da haste dentro do canal. Não há evento de
  ejaculação neste vídeo (nenhum jato, onset, pulso ou escorrimento).
- **Diferença para V16/V17 (leitura):** V16/V17 são vistas **frontais**,
  com um slot **vertical** sobre a virilha (x ~0,43–0,57; y ~0,58–0,85),
  e o canal é visto em **corte frontal** (a abertura de frente, a haste
  entrando de baixo). V18 é vista **lateral**, com uma janela **oval**
  sobre o quadril, e o canal é visto em **corte de perfil** — o que se vê
  é o **comprimento do canal** (o caminho da haste através dele), com a
  haste entrando na horizontal, pela direita. As três janelas mostram o
  mesmo canal, em três dispositivos diferentes: frontal sempre ligada
  (V16), frontal que surge (V17) e lateral sempre ligada (V18).

#### 2.18.3 O ciclo — vaivém ~1,0 Hz, estável

- **[FATO]** Há um **vaivém regular de ~1,0 Hz, estável o clipe inteiro**.
  Medido por duas vias concordantes: (1) o centroide horizontal do corpo
  dele (pixels escuros e quentes na metade direita, y 0,05–0,55) tem 6
  cruzamentos de zero em 0–3 s (→ 1,00 Hz) e 8 em 3–7 s (→ 1,01 Hz),
  com pico de FFT em 1,0 Hz e faixa x 0,692–0,731 (desvio-padrão 0,0121);
  (2) a energia de movimento quadro a quadro tem pico de FFT em 2,02 Hz
  — dois picos de movimento por ciclo (ida e volta) — nas ROIs do quadril
  dele, do quadril dela e da janela, e 1,01 Hz na ROI da cabeça dela.
  A frequência não muda entre a primeira e a segunda metade do clipe.
- **[FATO]** O vaivém é **quase todo dele**: a pelve dele oscila para a
  frente e para trás; o corpo dela fica praticamente parado (apoiado na
  cama — a borda direita do quadril dela tem desvio-padrão 0,01 em y=0,55
  e 0,002 em y=0,65; a cabeça dela acompanha o ciclo com pico em 1,01 Hz,
  acoplada ao vaivém). ~1,0 Hz está na mesma faixa do V15 (~1,2 Hz) e do
  V11 (~1,15 Hz) — e bem abaixo do V17 (~3,0 Hz).

#### 2.18.4 Reações

- **[FATO]** O rosto dela **intensifica ao longo do clipe**, com a
  intensidade acumulada: em t=1 s os olhos estão meio abertos (pálpebras
  pesadas, olhar para baixo); em t=6,5 s os olhos estão **fechados**
  (apertados, em ">") e o rubor está mais forte. A boca fica levemente
  aberta. Não há evento de fluido no clipe — não há "reação ao fluido".
- **[FATO]** Ele não tem reação facial legível: a cabeça dele fica em
  perfil, olhando para baixo, sem mudança de expressão visível.

#### 2.18.5 Câmera e encenação

- **[FATO]** Câmera fixa, em perfil lateral, o clipe inteiro: sem corte,
  pan, zoom, tilt ou fade (a maior diferença quadro a quadro é 9,82 —
  valor baixo, de movimento contínuo, não de corte; os maiores diffs
  estão espalhados pelo clipe, não concentrados num ponto). O rosto dela
  fica no terço esquerdo do quadro; a janela raio-X fica no centro-direita;
  o corpo dele ocupa a metade direita.
- **[FATO]** Não é um loop: o primeiro quadro (olhos meio abertos) e o
  último (olhos fechados) são diferentes — a diferença média entre o
  primeiro e o último quadro é 8,08, contra 4,02 entre o primeiro quadro
  e t=1 s (um ciclo depois, mesma fase a 1,0 Hz). O arquivo termina no
  meio da ação, com a peça engajada e a janela visível.

#### 2.18.6 O que isto acrescenta à ROSE

- **[FATO] Janela raio-X lateral:** a terceira geometria de janela do
  conjunto (depois do slot frontal do V16/V17) — e a primeira que mostra
  o canal **em perfil**, com o comprimento do canal e o caminho da haste
  dentro dele. Para a visão raio-X futura, isto define que a janela
  precisa funcionar também em vista lateral/traseira (a ROSE tem a
  traseira em `rear` e a de quatro em `prone`), não só em vista frontal.
  Pré-requisitos já decididos: a abertura vaginal modelada na malha
  (item 8 — o clipping de ~28–31 mm) e a regra de não-clipping do reshape
  (a peça escorrega na pele até a abertura e entra sem atravessar).
- **[FATO] Parceiro masculino visível:** o primeiro do conjunto. É
  referência para o parceiro visível futuro (pós-toon): ajoelhado atrás
  dela, tronco inclinado para a frente, mãos apoiadas na cama ao lado dos
  quadris dela, cabeça em perfil olhando para baixo. A pele dele é marrom,
  bem mais escura que a pele pálida dela — o contraste de tons é parte do
  desenho. O parceiro visível é trabalho futuro, não da refatoração atual.
- **[FATO] Pose de quatro na cama:** a pose é "de quatro" (mãos e joelhos
  na cama, cabeça baixa, nádegas levantadas). O conjunto de poses da ROSE
  tem `prone` (de bruços, deitada) e `rear` (em pé, inclinada), mas **não
  tem uma pose de quatro** (mãos e joelhos) — este vídeo é referência de
  pose para uma futura pose de quatro, não para uma pose atual.
- **Não é referência de:** personagem (ela não é a personagem do V5 —
  cabelo rosa, rosto diferente) nem de estilo (2D anime, não o toon 3D
  do V5/V15).

#### 2.18.7 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V18-C1 | Janela raio-X presente desde t=0 | Oval vermelha sobre o quadril/nádega, x 0,588–0,747, y 0,447–0,703 (vermelho saturado, R−G>80), fração ~0,013–0,016, estável do quadro 0 ao fim | Medir o bbox do vermelho saturado em quadros a 30 fps |
| V18-C2 | Canal em perfil, haste dentro | Paredes rosadas/vermelhas com pregas desenhadas, haste bege-amarronzada entrando pelo canto superior direito e seguindo para baixo-esquerda, anel oval vermelho (abertura) no canto inferior esquerdo; sem fluido branco visível (fração de branco 0,0 em t=2/4/6,9 s) | O canal é um volume em perfil, não uma textura plana; sem evento de ejaculação |
| V18-C3 | Vaivém ~1,0 Hz, estável | Centroide horizontal do corpo dele: 6 cruzamentos de zero em 0–3 s (1,00 Hz) e 8 em 3–7 s (1,01 Hz), pico de FFT em 1,0 Hz; energia de movimento com pico em 2,02 Hz (2 picos por ciclo) | Mesma faixa do V15 (~1,2 Hz) e do V11 (~1,15 Hz); medir a 30 fps |
| V18-C4 | O vaivém é dele; ela fica parada | Corpo dela quase estático (borda direita do quadril, desvio-padrão 0,01 em y=0,55 e 0,002 em y=0,65); centroide dele x 0,692–0,731 (desvio-padrão 0,0121) | Ela está apoiada na cama; o movimento é a pelve dele |
| V18-C5 | Parceiro masculino visível | Ajoelhado atrás dela, tronco inclinado para a frente, mãos apoiadas na cama ao lado dos quadris dela, cabeça em perfil olhando para baixo; pele marrom, bem mais escura que a pele pálida dela | Primeiro parceiro visível de corpo inteiro do conjunto |
| V18-C6 | Pose de quatro na cama | Mãos e joelhos na cama, cabeça baixa à esquerda, dorso levemente arqueado, nádegas levantadas | Referência para uma futura pose de quatro (não é `prone` nem `rear`) |
| V18-C7 | Rosto intensifica, sem evento | Olhos meio abertos em t=1 s → fechados em t=6,5 s, rubor mais forte; sem jato, onset ou escorrimento no clipe | Expressão por intensidade acumulada, não por evento de fluido |
| V18-C8 | Câmera fixa em perfil, sem corte, sem loop | Sem pan, zoom, tilt ou corte (maior diff quadro a quadro 9,82); primeiro quadro ≠ último (diff médio 8,08, contra 4,02 entre o primeiro quadro e t=1 s) | Fim do arquivo, sem fade |

---

### 2.19 V19 — Oral deitada de costas, mão do parceiro na cabeça + fluido em filetes (referência de oral com mão na cabeça e de gramática oral depositada)

**Arquivo:** `82/822b637c237706bf2bd1d3068917ba193d85eae1cea85b858b944e799eca5be4.mp4`
· **Duração:** 6,89 s (414 quadros) · **Resolução:** 640×362 @ 60 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** quarto roxo escuro, cama/sofá com travesseiros escuros,
moldura na parede ao fundo — o fundo é só a cama e a parede; nenhum objeto
legível além delas · **Câmera:** frontal em POV, close no rosto dela, com
um **re-enquadramento (zoom-out) contínuo nos primeiros ~1,4 s** e depois
fixa (ver §2.19.3). Sem marca d'água visível nos quadros amostrados;
criador **[NÃO OBSERVÁVEL]** (não identificado — não estimar).

**Referência para: o oral deitada de costas com a mão do parceiro na
cabeça dela, e a gramática oral depositada (fluido em filetes, sem jato
aéreo).** A personagem é a mesma do V20/V21/V22: cabelo preto, óculos,
olhos azuis, pele pálida. O estilo é **toon 3D** (cel-shading suave, traço
limpo, render 3D — mesma família de estilo do V5/V15, feito em Blender)
— **não** é o desenho 2D anime do V16/V17/V18. Vale como referência de
**oral supina**, de **mão do parceiro na cabeça** e de **fluido oral
depositado**; a referência de personagem do produto continua sendo a do
V5 (esta personagem é outra: cabelo preto, não castanho volumoso; sem
brincos de cereja; quarto roxo, não laboratório), e a referência de estilo
toon continua sendo V5/V15.

#### 2.19.1 Postura — supina, braços atrás da cabeça, mão dele na cabeça dela

- **[FATO]** Ela está **deitada de costas na cama**, com os **braços atrás
  da cabeça** (cotovelos abertos para os lados, mãos atrás da nuca), a
  cabeça apoiada num travesseiro, o rosto para a câmera. Cabelo preto,
  solto, na altura dos ombros; óculos; olhos azuis; pele pálida; rubor nas
  bochechas. Nua no quadro (seios visíveis na parte inferior).
- **[FATO]** A peça do parceiro (POV, haste bege-amarronzada) entra por
  baixo-esquerda do quadro e fica **na boca dela** durante quase todo o
  clipe (t≈1,4–4,7 s engajada). A **mão do parceiro** (tom bege-amarronzado,
  bem mais escuro que a pele pálida dela) fica **sobre a cabeça dela** o
  clipe inteiro, com os dedos no cabelo dela — segurando a cabeça durante
  o oral. É a segunda referência de "mão na cabeça" do conjunto (a
  primeira é o V9, de perfil, pixel-art).
- **[NÃO OBSERVÁVEL]** A pose das pernas (fora do quadro — o enquadramento
  corta na altura do peito/quadril); se ela está nua por inteiro ou com
  alguma roupa fora do quadro.

#### 2.19.2 O fluido — onset ~4,7 s, filetes ligando a boca à peça retirada

- **[FATO]** O fluido aparece no final do clipe. Medido pela fração de
  branco (R,G,B>200) numa caixa sobre a boca/queixo (x 0,05–0,55;
  y 0,45–0,95): ~0,0004–0,0010 até t=4,6 s (linha de base — o branco da
  pele/clareamento), **0,0044 em t=4,7 s, 0,0089 em t=4,8–4,9 s, 0,0154
  em t=5,0 s, 0,023 em t=5,2 s e 0,032 em t=6,5–7,0 s**. O primeiro quadro
  acima de 0,01 é o quadro 301 (t=5,02 s); o início da subida é **~4,7 s**
  — este é o onset.
- **[FATO]** No onset a peça **já está retirada**: em t=5,0 s ela está
  fora da boca (a glande visível embaixo-esquerda, fora dos lábios), e há
  um **fio branco fino ligando a boca dela à glande** — um filete que se
  estica entre a boca e a peça. Em t=5,8–6,5 s há **vários filetes
  brancos** (fios ondulados) sobre o queixo/pescoço dela e ligando a boca
  à peça. A gramática é **depositada**: filetes/fios já depositados,
  **sem jato aéreo, sem arcos balísticos, sem gotas em voo, sem pulsos**.
- **[FATO]** Isto faz do V19 o **sexto caso oral de fluido** do conjunto
  (V3, V7, V9, V6-E2, V10, V19) — e o **terceiro oral depositado** (depois
  de V9 e V10). A contagem de §1.4.1 passa a ser **3 de 6 orais com
  componente aérea** (arcos espessos em V3, fios finos em V7 e V6-E2); as
  exceções são V9 (massa estática), V10 (respingo/depósito) e V19
  (filetes ligando a boca à peça retirada). A gramática por zona não muda:
  oral pode ser aéreo ou depositado; traseira nunca é aérea.
- **[FATO]** O fluido **persiste até o fim** do arquivo (fração de branco
  0,032 em t=6,5–7,0 s, ainda subindo). O arquivo termina no meio do
  estado pós-fluido, sem limpeza, sem fade, sem retorno a neutro.

#### 2.19.3 O ciclo — contato oral mantido, sem vaivém periódico

- **[FATO]** Não há vaivém periódico limpo e mensurável. A peça fica na
  boca dela com pequenos movimentos de cabeça/boca; a energia de movimento
  quadro a quadro (janela estável t=2–5 s) tem pico de FFT em 0,33 Hz
  (fatia 0,28) — sem pico dominante, sem ciclo. O oral aqui é um **contato
  mantido**, não um vaivém rítmico.
- **[FATO]** A câmera faz um **re-enquadramento contínuo (zoom-out) nos
  primeiros ~1,4 s**: em t=0 o quadro é um close no rosto dela (a cabeça
  preenche a metade superior, a mão na cabeça é proeminente); em t=1,4 s
  o enquadramento é mais aberto (o tronco dela e mais da peça são
  visíveis). Não é um corte: os cinco maiores diffs quadro a quadro estão
  espalhados por 0,38–1,38 s (44,92 em 1,38 s; 21,8 em 0,38 s; 21,79 em
  1,30 s; 21,57 em 0,83 s; 20,96 em 0,58 s) — um movimento contínuo, não
  um salto único. A contagem de pixels bege (peça) na metade inferior
  sobe de ~440 (t=0–1 s) para ~900–1000 (t=1,5–3,5 s) à medida que o
  enquadramento abre. Depois de ~2 s a câmera fica fixa (energia de
  movimento 0,38–0,70 por s).
- **[FATO]** A animação é **12 fps**: os quadros com movimento concentram-se
  a cada 5 quadros de vídeo (68 dos 87 quadros com diff>1,0 estão
  espaçados de exatamente 5 quadros); na janela t=2–4 s, o diff médio por
  classe de quadro%5 é [0,02; 0,02; 0,03; 5,0; 0,32] — só a classe 3
  carrega movimento. O container é 60 fps, mas a animação subjacente
  atualiza a 12 fps (cada quadro de animação é segurado por 5 quadros de
  vídeo). Mesmo regime do V8 (animado a 12 fps).

#### 2.19.4 Reações

- **[FATO]** Os olhos dela ficam **abertos, olhando para a câmera**,
  durante quase todo o clipe (t=0–6,9 s). A boca fica ocupada pela peça
  (t≈1,4–4,7 s) e depois aberta, com a língua para fora, no fluido
  (t=5,0–6,9 s). **Não há mudança de expressão no onset do fluido**: os
  olhos já estavam abertos antes e continuam abertos depois; a boca já
  estava aberta. Não há "reação ao fluido" — mais uma confirmação de §1.4.1.
- **[NÃO OBSERVÁVEL]** O que ela sente/estágio da escada além do rosto
  (o corpo está fora do quadro).

#### 2.19.5 Câmera e encenação

- **[FATO]** POV frontal, close no rosto dela, com o zoom-out de abertura
  (~0–1,4 s) e depois fixa até o fim. Sem corte, pan ou fade. Não é um
  loop: o primeiro quadro (close, sem fluido) e o último (fluido presente,
  enquadramento aberto) são muito diferentes (|f1−fN| = 44,24; |f1−f60| =
  15,54 contra |f1−f120| = 48,56). O arquivo termina no meio da ação, com
  a peça retirada e o fluido presente.

#### 2.19.6 O que isto acrescenta à ROSE

- **[FATO] Mão do parceiro na cabeça durante o oral:** a segunda referência
  do conjunto (depois do V9, de perfil) — aqui em POV frontal, com a mão
  segurando a cabeça/cabelo dela durante o oral inteiro. É referência para
  a mão do parceiro no oral (o trabalho de pegada oral, adiado) e para o
  gesto de segurar a cabeça — diferente da mão dela segurando a peça (V7,
  V21).
- **[FATO] Gramática oral depositada (filetes):** o terceiro caso oral sem
  componente aérea — o fluido aparece como fios ligando a boca à peça
  retirada, não como jato. Para a gramática de fluido da ROSE, isto define
  que o oral tem duas gramáticas (aérea e depositada em filetes) e que a
  retirada antes do onset produz filetes (como V13 na traseira).
- **[FATO] Braços atrás da cabeça:** a pose supina com os braços dela fora
  do caminho (atrás da cabeça) — a personagem não usa as mãos no oral; o
  controle é todo do parceiro (mão na cabeça + peça). Relevante para Q7
  ("Elevar braços" — aqui os braços dela estão atrás da cabeça por
  decisão dela, não do usuário).
- **Não é referência de:** personagem (ela não é a do V5) nem de ciclo
  (não há vaivém mensurável — é contato mantido).

#### 2.19.7 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V19-C1 | Oral supina, braços atrás da cabeça | Deitada de costas, braços atrás da cabeça (cotovelos abertos), cabeça no travesseiro, rosto para a câmera | Pose supina, não `low_front` em pé nem `prone` |
| V19-C2 | Mão do parceiro na cabeça | Mão bege-amarronzada sobre a cabeça dela, dedos no cabelo, o clipe inteiro | Segunda referência de "mão na cabeça" (depois do V9); mão do parceiro, não dela |
| V19-C3 | Fluido onset ~4,7 s, em filetes | Fração de branco na caixa boca/queixo ~0,001 até 4,6 s → 0,0044 em 4,7 s → 0,0154 em 5,0 s → 0,032 em 6,5–7,0 s; fios brancos ligando a boca à peça retirada; sem jato aéreo, sem arco, sem gotas em voo | Medir a fração de branco (R,G,B>200) na caixa x 0,05–0,55, y 0,45–0,95 a 60 fps |
| V19-C4 | Peça retirada no onset | Em t=5,0 s a peça está fora da boca, com um fio branco ligando-a aos lábios | Retirada antes do onset (como V13 na traseira) |
| V19-C5 | Sem vaivém periódico | Energia de movimento t=2–5 s com pico de FFT em 0,33 Hz (fatia 0,28) — contato mantido, não ciclo | Medir a FFT da energia de movimento a 60 fps |
| V19-C6 | Re-enquadramento de abertura ~0–1,4 s | Zoom-out contínuo (não corte): cinco maiores diffs espalhados por 0,38–1,38 s (máx. 44,92 em 1,38 s); câmera fixa depois de ~2 s | Diffs quadro a quadro a 60 fps |
| V19-C7 | Sem reação ao fluido | Olhos abertos antes, durante e depois do onset; boca aberta antes (ocupada) e depois (língua para fora) | Expressão por intensidade, não por evento de fluido |
| V19-C8 | Animação 12 fps | Quadros com movimento a cada 5 quadros de vídeo (68/87 ativos espaçados de 5); na janela t=2–4 s só a classe quadro%5==3 carrega movimento (diff médio 5,0 contra ~0,02 nas demais) | Diffs quadro a quadro a 60 fps; container 60 fps, animação 12 fps |
| V19-C9 | Não é um loop | Primeiro quadro ≠ último (\|f1−fN\| = 44,24); arquivo termina no meio do estado pós-fluido, sem fade | Fim do arquivo, sem fade |

---

### 2.20 V20 — Traseira, jeans puxado para baixo + auto-despir em pé (referência de tirar roupa e de dois momentos num clipe)

**Arquivo:** `d8/d8854c0de73461b6733749cea27d24cd9f45d90728242af6b84c97f37641c9b3.mp4`
· **Duração:** 6,92 s (415 quadros) · **Resolução:** 640×362 @ 60 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** o mesmo quarto roxo escuro do V19/V21/V22 (mesa à esquerda
no segmento 1; cadeira gamer + janela com nuvens no segmento 2) ·
**Câmera:** fixa em cada segmento, com um **corte em t=4,95 s** entre dois
momentos diferentes (ver §2.20.1). Sem marca d'água visível nos quadros
amostrados; criador **[NÃO OBSERVÁVEL]** (não identificado — não estimar).

**Referência para: o auto-despir em dois tempos (jeans puxado para baixo
pelas próprias mãos + jaqueta retirada em pé) e a regra da roupa que
desce mas não some.** A personagem é a mesma do V19/V21/V22: cabelo preto
comprido, óculos (visíveis no segmento 2, onde o rosto aparece cortado
na altura do nariz). O estilo é **toon 3D** (mesma família do V5/V15) —
**não** é desenho 2D anime. Vale como referência de **tirar roupa
sozinha** e de **montagem com corte entre dois momentos**; a referência de
personagem do produto continua sendo a do V5.

#### 2.20.1 Os dois segmentos — corte em t=4,95 s

- **[FATO]** O clipe tem **dois segmentos com um corte** entre eles. O
  corte é medido: o maior diff quadro a quadro do clipe é 51,61 no quadro
  297 (t=4,95 s), com os vizinhos em ~0,0–0,2 — um salto único, não um
  movimento contínuo. O segmento 1 vai de t=0 a t=4,95 s; o segmento 2 de
  t=5,0 s ao fim (6,92 s). Não é uma tomada única (ao contrário de
  V19/V21/V22).
- **[FATO] Segmento 1 (t=0–4,95 s) — traseira, jeans para baixo:** ela
  está em pé, levemente inclinada para a frente, de costas para a câmera.
  Ela **puxa o jeans para baixo com as duas mãos** (mãos na cintura, nos
  quadris) — o movimento concentra-se em t≈0,9–1,3 s (os maiores diffs do
  segmento estão aí: 8,72 em t=1,00 s; 8,69 em t=1,08 s; 7,85 em t=1,25 s;
  7,45 em t=0,95 s). Em t≈1,5 s o jeans já está abaixo das nádegas e as
  **nádegas nuas** (com uma calcinha fio azul-clara) ficam para a câmera
  até o corte. Ela veste uma jaqueta escura (preta, manga comprida). Não
  há parceiro visível, nem peça, nem fluido no segmento.
- **[FATO] Segmento 2 (t=5,0–6,92 s) — em pé, tirando a jaqueta:** ela
  está em pé, em 3/4, de camiseta branca, **retirando a jaqueta escura
  com a própria mão** (puxando-a para baixo, atrás das costas — em t=6,5 s
  a jaqueta está meio caída, pendurada atrás dela). O rosto dela está
  cortado na altura do nariz (só boca/queixo visíveis, com um leve
  sorriso). Nua abaixo da barra da camiseta (quadris/coxas nus visíveis).
  Ao fundo, uma cadeira gamer escura e uma janela com nuvens (céu
  noturno). Não há parceiro, peça ou fluido no segmento.
- **[FATO]** A animação é **12 fps** nos dois segmentos: 68 dos 79 quadros
  com diff>1,0 estão espaçados de exatamente 5 quadros de vídeo; na
  janela t=2–4 s, o diff médio por classe de quadro%5 é [1,37; 0,04; 1,83;
  0,04; 0,06] — as classes 0 e 2 carregam o movimento (o balanço das
  nádegas tem fase própria).

#### 2.20.2 O ciclo — sem vaivém periódico (segmento 1)

- **[FATO]** Não há vaivém periódico limpo no segmento 1. A energia de
  movimento do segmento (t=0–4,95 s) tem pico de FFT em 1,01 Hz (fatia
  0,12) — sem pico dominante. As nádegas têm um balanço lento e irregular
  (energia de movimento 0,59–1,13 por s) depois que o jeans desce — não
  é um ciclo rítmico como V15 (~1,2 Hz) ou V17 (~3,0 Hz).
- **[FATO]** O segmento 2 é uma ação de mão única (tirar a jaqueta), sem
  ciclo.

#### 2.20.3 A roupa — desce mas não some

- **[FATO]** O jeans é **puxado para baixo, mas não removido**: ele desce
  até as coxas e fica lá (não sai do quadro, não some). A jaqueta é
  **retirada, mas fica pendurada atrás dela** (não some — em t=6,5 s ela
  ainda está visível atrás das costas). Isto confirma a regra de roupa
  decidida em 2026-12-06: **se a roupa não é removida totalmente, ela
  permanece** (como o onesie do V12, que é aberto mas continua vestido).
  Aqui as duas peças descem/saem parcialmente e permanecem visíveis.
- **[FATO]** A calcinha fio azul-clara **permanece vestida** o segmento 1
  inteiro (não é removida).

#### 2.20.4 Reações

- **[FATO]** Não há rosto legível no segmento 1 (de costas). No segmento 2
  o rosto está cortado na altura do nariz; a boca visível tem um leve
  sorriso, sem mudança ao longo do segmento. Não há evento de fluido —
  não há "reação ao fluido".

#### 2.20.5 Câmera e encenação

- **[FATO]** Câmera fixa em cada segmento: segmento 1 em close traseiro
  (nádegas/quadril preenchem o quadro); segmento 2 em plano médio 3/4
  (tronco inteiro, da cabeça aos joelhos). Um corte em t=4,95 s liga os
  dois momentos — o clipe é uma **montagem**, não uma tomada única. Não é
  um loop: o primeiro quadro (jeans subido, de costas) e o último (de
  camiseta, tirando a jaqueta) são muito diferentes (|f1−fN| = 60,00).

#### 2.20.6 O que isto acrescenta à ROSE

- **[FATO] Auto-despir em dois tempos, pela própria personagem:** a
  segunda referência de auto-despir do conjunto (depois do V12, zíper do
  onesie) — aqui ela tira a própria roupa em pé, com as próprias mãos,
  em dois gestos (jeans para baixo + jaqueta para trás). É referência para
  o mecanismo de auto-despir da personagem (a agência dela sobre a própria
  roupa, §6 do desenho de controle) e para a jogabilidade de conversa com
  recompensa (ela tira a roupa sozinha).
- **[FATO] A roupa que desce mas não some:** o jeans puxado até as coxas
  e a jaqueta pendurada atrás dela confirmam a regra "não removida
  totalmente → permanece" — e mostram que "permanecer" pode ser "descer
  e ficar" (o jeans não some, fica nas coxas). Para o trabalho de roupa
  da ROSE, isto define que baixar uma peça é um estado legítimo (a peça
  fica onde parou), não uma transição para "sumiu".
- **[FATO] Montagem com corte entre dois momentos:** o único clipe do
  conjunto (além do V6, que é uma compilação) que corta entre dois
  momentos da mesma personagem no mesmo quarto. Para as transições da
  ROSE, isto é o contraste com V16: aqui a troca de momento usa **corte**
  (não fade, não movimento contínuo) — o corte é a gramática da montagem
  entre momentos, enquanto o fade é a gramática da troca de pose e o
  movimento contínuo é a gramática da transição simples.
- **Não é referência de:** ciclo (não há vaivém), fluido (não há evento),
  parceiro (não aparece em nenhum segmento).

#### 2.20.7 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V20-C1 | Dois segmentos com corte em t=4,95 s | Maior diff quadro a quadro 51,61 no quadro 297 (t=4,95 s), vizinhos ~0,0–0,2; segmento 1 traseiro (0–4,95 s), segmento 2 em pé 3/4 (5,0–6,92 s) | Diffs quadro a quadro a 60 fps; corte único, não movimento contínuo |
| V20-C2 | Jeans puxado para baixo com as duas mãos | Mãos na cintura/quadris; movimento em t≈0,9–1,3 s (diffs 7,45–8,72); em t≈1,5 s o jeans está abaixo das nádegas e as nádegas nuas (calcinha fio azul) ficam para a câmera até o corte | Medir os diffs e os quadros a 60 fps |
| V20-C3 | Jaqueta retirada em pé, com a própria mão | Em t=5,0–6,92 s ela puxa a jaqueta para baixo atrás das costas; em t=6,5 s a jaqueta está meio caída, pendurada atrás dela; rosto cortado na altura do nariz, boca com leve sorriso | Ação de mão única, sem ciclo |
| V20-C4 | Roupa desce mas não some | O jeans fica nas coxas (não sai do quadro); a jaqueta fica pendurada atrás dela (não some); a calcinha permanece vestida | Regra "não removida totalmente → permanece" (§2.12) |
| V20-C5 | Sem vaivém periódico | Energia de movimento do segmento 1 com pico de FFT em 1,01 Hz (fatia 0,12) — balanço lento e irregular, não ciclo | Medir a FFT da energia de movimento a 60 fps |
| V20-C6 | Animação 12 fps | Quadros com movimento a cada 5 quadros de vídeo (68/79 ativos espaçados de 5); na janela t=2–4 s as classes quadro%5==0 e ==2 carregam o movimento (diff médio 1,37 e 1,83 contra ~0,04 nas demais) | Diffs quadro a quadro a 60 fps |
| V20-C7 | Não é um loop | Primeiro quadro ≠ último (\|f1−fN\| = 60,00); dois momentos diferentes ligados por corte | Fim do arquivo, sem fade |

---

### 2.21 V21 — De bruços, segurando a peça com a própria mão junto à boca (referência de pegada oral)

**Arquivo:** `a5/a55bebcc26beef9d3096c0683774c6a2f653163176e6f562300b26ed9045c8d6.mp4`
· **Duração:** 6,88 s (413 quadros) · **Resolução:** 640×362 @ 60 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** o mesmo quarto roxo escuro do V19/V20/V22 (cama/sofá com
travesseiros escuros) · **Câmera:** fixa o clipe inteiro, frontal em POV,
plano médio (o corpo dela inteiro, da cabeça aos pés levantados). Sem
marca d'água visível nos quadros amostrados; criador **[NÃO OBSERVÁVEL]**
(não identificado — não estimar).

**Referência para: a pegada oral — a própria mão dela segurando a peça
junto à boca — e a pose de bruços com as pernas levantadas.** A personagem
é a mesma do V19/V20/V22: cabelo preto, óculos, olhos azuis, pele pálida.
O estilo é **toon 3D** (mesma família do V5/V15) — **não** é desenho 2D
anime. Vale como referência de **pegada oral** (o trabalho de pegada
adiado), de **oral de bruços** e de **pose mantida**; a referência de
personagem do produto continua sendo a do V5.

#### 2.21.1 Postura — de bruços, pernas levantadas, a mão dela na peça

- **[FATO]** Ela está **de bruços na cama** (deitada de barriga para baixo,
  virada para a câmera), com as **pernas dobradas para cima atrás dela**
  (joelhos dobrados, pés levantados, tornozelos cruzados, solas para cima).
  A cabeça está virada para a câmera; o cabelo preto cai sobre o rosto;
  óculos; olhos azuis abertos; boca levemente aberta. Os seios estão
  pressionados contra a cama.
- **[FATO]** A **mão direita dela segura a peça** (um punho frouxo ao redor
  da haste, dedos fechados sem apertar) e a mantém **junto à boca** — a
  glande fica nos lábios dela o clipe inteiro. A peça (do parceiro, POV,
  haste bege-amarronzada) entra por baixo-esquerda do quadro. A mão
  esquerda dela está dobrada, com a mão junto à cabeça/cabelo (canto
  superior esquerdo do quadro).
- **[FATO]** A pegada é **mantida, sem bombear**: a mão segura a haste no
  mesmo lugar o clipe inteiro (a posição da mão e da glande em relação à
  boca não muda de t=0 a t=6 s — os quadros de t=0 e t=3,0 s são quase
  idênticos). Não há vaivém da mão nem da peça.

#### 2.21.2 O ciclo — pose mantida, sem vaivém

- **[FATO]** Não há vaivém. A energia de movimento é ~0,2 por s em
  t=0–6 s (a menor do conjunto V19–V22) e a FFT da energia de movimento
  (t=0–6 s) tem pico em 2,33 Hz com fatia 0,10 — sem pico dominante. O
  clipe é uma **pose mantida** (respiração/micro-movimento apenas), não um
  ciclo.
- **[FATO]** O único evento do clipe é a **virada de cabeça em ~6,6 s**:
  ela vira a cabeça mais para a câmera e **fecha os olhos** (diff 40,72
  no quadro 397, t=6,62 s; depois 7,27 em 6,70 s e 10,85 em 6,78 s).
  Antes disso há só pequenos movimentos de cabeça em 6,03–6,53 s (diffs
  ~3–5 a cada 5 quadros — o update de 12 fps). O arquivo termina logo
  depois da virada (t=6,88 s), com os olhos fechados e a boca na glande.

#### 2.21.3 A pegada — a mão dela na peça (o achado principal)

- **[FATO]** A mão dela segura a haste com um **punho frouxo** (os dedos
  fecham ao redor da haste sem apertar, a mão fica na vertical, o punho
  junto à base da glande). A mão **não se move ao longo da haste** — não
  há bombeamento, não há deslizamento, não há troca de pegada. A função
  da mão aqui é **segurar a peça no lugar junto à boca**, não movê-la.
- **[FATO]** Isto contrasta com V7 (a mão dela segura a peça na oral em
  POV, com a mão se movendo — ver §2.7) e com o problema da ROSE (a mão
  dela para na bochecha/cabelo e não chega à peça). Aqui a mão **chega à
  peça e fica nela** — é a referência mais direta do conjunto para o
  trabalho de pegada oral adiado: a mão dela, ligada ao braço dela,
  levada ao alvo e mantida lá.
- **[NÃO OBSERVÁVEL]** A força da pegada (o desenho não mostra tensão nos
  dedos além do punho frouxo); se a mão guia a peça ou só a estabiliza
  (a peça não se move, então não dá para distinguir).

#### 2.21.4 Reações

- **[FATO]** Os olhos dela ficam **abertos** (azuis, olhando para a
  câmera) de t=0 a t≈6,5 s, com a boca levemente aberta e a língua junto
  à glande. Em ~6,6 s ela **fecha os olhos** ao virar a cabeça — a única
  mudança de expressão do clipe. Não há evento de fluido — não há "reação
  ao fluido".

#### 2.21.5 Câmera e encenação

- **[FATO]** Câmera fixa, frontal em POV, plano médio, o clipe inteiro:
  sem corte, pan, zoom, tilt ou fade (o maior diff fora da virada de
  cabeça é 5,18 em t=6,20 s). Não é um loop: o primeiro quadro (olhos
  abertos, cabeça de lado) e o último (olhos fechados, cabeça virada para
  a câmera) são diferentes (|f1−fN| = 37,51; |f1−f60| = 1,78 — o quadro
  de t=1 s é quase idêntico ao primeiro, porque a pose é mantida).
- **[FATO]** A animação é **12 fps**: 19 dos 27 quadros com diff>1,0 estão
  espaçados de exatamente 5 quadros de vídeo; na janela t=2–4 s, o diff
  médio por classe de quadro%5 é [0,78; 0,03; 0,15; 0,01; 0,06] — só a
  classe 0 carrega movimento.

#### 2.21.6 O que isto acrescenta à ROSE

- **[FATO] A pegada oral (o achado principal):** a referência mais direta
  do conjunto para o trabalho de pegada oral adiado — a mão dela segura a
  haste junto à boca, com um punho frouxo, mantida no lugar. Para a ROSE,
  isto define a forma da pegada: a mão dela, levada ao alvo e mantida lá,
  sem bombear. O problema atual da ROSE (a mão para na bochecha/cabelo)
  é exatamente a ausência disto — a mão precisa chegar à peça, como
  aqui.
- **[FATO] Oral de bruços, pernas levantadas:** uma pose de oral que a
  ROSE não tem — de bruços na cama, de frente para a câmera, com as
  pernas dobradas para cima atrás dela. Não é `low_front` (em pé/sentada)
  nem `prone` (de bruços, de costas para o POV traseiro). É referência de
  pose para uma futura variação de oral de bruços.
- **[FATO] Pose mantida como regime:** o clipe inteiro é uma pose mantida
  com micro-movimento — um regime que o conjunto quase não tinha (os
  outros vídeos são ciclos ou transições). Para a ROSE, isto define que
  "manter a pose com a mão na peça" é um estado legítimo, não uma falha
  de animação.
- **Não é referência de:** ciclo (não há vaivém), fluido (não há evento),
  parceiro (só a peça em POV).

#### 2.21.7 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V21-C1 | De bruços, pernas levantadas | Deitada de barriga para baixo, virada para a câmera, pernas dobradas para cima atrás dela (pés levantados, tornozelos cruzados, solas para cima); seios pressionados contra a cama | Pose de oral de bruços — não é `low_front` nem `prone` |
| V21-C2 | A mão dela segura a peça junto à boca | Punho frouxo da mão direita ao redor da haste, glande nos lábios o clipe inteiro; a mão não se move ao longo da haste (quadros de t=0 e t=3,0 s quase idênticos) | A mão chega à peça e fica nela — referência de pegada oral |
| V21-C3 | Sem vaivém, pose mantida | Energia de movimento ~0,2 por s em t=0–6 s; FFT da energia (t=0–6 s) com pico em 2,33 Hz (fatia 0,10) — sem ciclo | Medir a energia de movimento a 60 fps |
| V21-C4 | Virada de cabeça ~6,6 s | Diff 40,72 no quadro 397 (t=6,62 s); depois 7,27 em 6,70 s e 10,85 em 6,78 s; olhos abertos até ~6,5 s → fechados ao virar a cabeça | Diffs quadro a quadro a 60 fps |
| V21-C5 | Sem fluido | Nenhum branco, jato, filete ou escorrimento no clipe | Sem evento de ejaculação |
| V21-C6 | Animação 12 fps | Quadros com movimento a cada 5 quadros de vídeo (19/27 ativos espaçados de 5); na janela t=2–4 s só a classe quadro%5==0 carrega movimento (diff médio 0,78 contra ~0,03 nas demais) | Diffs quadro a quadro a 60 fps |
| V21-C7 | Não é um loop | Primeiro quadro ≠ último (\|f1−fN\| = 37,51); arquivo termina logo depois da virada de cabeça, sem fade | Fim do arquivo, sem fade |

---

### 2.22 V22 — Supina de pernas abertas, vaginal em POV (referência de vaginal supina + avanço lento)

**Arquivo:** `7f/7fa6cd858f7932d28a64b64f8a56396aded324888de411e5e159647b08360629.mp4`
· **Duração:** 6,93 s (416 quadros) · **Resolução:** 640×362 @ 60 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** o mesmo quarto roxo escuro do V19/V20/V21 (cama/sofá com
travesseiros escuros) · **Câmera:** fixa o clipe inteiro, frontal em POV
por baixo (entre as pernas dela, olhando para o rosto dela). Sem marca
d'água visível nos quadros amostrados; criador **[NÃO OBSERVÁVEL]** (não
identificado — não estimar).

**Atenção — não confundir:** há outro arquivo no diretório `7f/`
(`7ffa81e4…`, 1080×1424 @ 30 fps, 3,99 s) que é o **V12** (onesie de
Eevee). O V22 é o `7fa6cd85…` de 6,93 s.

**Referência para: o vaginal supino em POV e o avanço lento (inserção
profunda mantida, não vaivém rápido).** A personagem é a mesma do
V19/V20/V21: cabelo preto, óculos, olhos azuis, pele pálida. O estilo é
**toon 3D** (mesma família do V5/V15) — **não** é desenho 2D anime. Vale
como referência de **vaginal supina** e de **regime de avanço lento**; a
referência de personagem do produto continua sendo a do V5.

#### 2.22.1 Postura — supina, braços atrás da cabeça, pernas abertas

- **[FATO]** Ela está **deitada de costas na cama**, com os **braços atrás
  da cabeça** (cotovelos abertos para os lados, como no V19), as **pernas
  abertas e levantadas** (joelhos dobrados, coxas afastadas, pés para
  cima, fora do quadro ou no alto). A cabeça dela fica no topo do quadro,
  com os olhos abertos e um leve sorriso, óculos. Os seios estão visíveis.
- **[FATO]** A peça do parceiro (POV, haste bege-amarronzada) entra por
  baixo-centro do quadro e fica **engajada o clipe inteiro** — a haste é
  visível entrando nela, sem retirada total nem re-entrada. O parceiro
  não aparece (só a peça, em POV).
- **[NÃO OBSERVÁVEL]** A pose exata dos pés/pernas abaixo do joelho
  (fora do quadro ou no alto, sem detalhe).

#### 2.22.2 O ciclo — avanço lento, sem vaivém periódico

- **[FATO]** Não há vaivém periódico limpo. O que há é um **avanço lento
  e irregular**: medido pela contagem de pixels bege (peça) numa ROI no
  centro inferior (x 0,25–0,85; y 0,45–1,0 — a área da haste visível), a
  contagem fica em ~317–375 em t=0–2 s, **cai bruscamente em t=2,0–2,5 s
  (178 → 53)** — uma inserção profunda em torno de t≈2,1 s (a entrada da
  haste, medida pela coordenada y do pixel bege mais alto na banda central,
  salta de ~23 para 41,1 em t=2,12 s) — depois fica baixa (~53–143) em
  t=3–6 s (**mantida profunda**), com uma **retirada parcial em
  ~6,0–6,3 s** (a contagem sobe para 207) e volta a entrar. A FFT da
  contagem tem pico em 0,29 Hz (fatia 0,25) e só 3 cruzamentos de zero
  suavizados (~0,22 Hz) — não é um ciclo, é **uma ida-e-volta lenta no
  clipe inteiro**.
- **[FATO]** A energia de movimento é muito baixa o clipe inteiro (média
  0,28 por s; máximo 3,36) — o movimento é lento e suave, sem solavancos.
  Isto contrasta com V17 (~3,0 Hz, o ciclo mais rápido do conjunto) e com
  V15 (~1,2 Hz): aqui o regime é **avanço lento com inserção profunda
  mantida**, não vaivém rítmico.
- **[FATO]** A animação é **12 fps**: os quadros com movimento concentram-se
  a cada 5 quadros de vídeo (20 dos 44 ativos espaçados de 5; 11 de 7 e 9
  de 8 — a estrutura de 5 quadros está presente, menos limpa que nos
  outros três porque o movimento é muito lento e há poucos quadros
  ativos).

#### 2.22.3 Reações

- **[FATO]** Os olhos dela ficam **abertos, com um leve sorriso**,
  estáveis o clipe inteiro — sem mudança de expressão, sem intensificação
  visível. Não há evento de fluido — não há "reação ao fluido".

#### 2.22.4 Câmera e encenação

- **[FATO]** Câmera fixa, frontal em POV por baixo (entre as pernas dela),
  o clipe inteiro: sem corte, pan, zoom, tilt ou fade (o maior diff
  quadro a quadro é 3,36 — o menor máximo dos quatro vídeos). O rosto dela
  fica no topo do quadro; a peça entra por baixo-centro. Não é um loop: o
  primeiro quadro e o último são diferentes (|f1−fN| = 16,02; |f1−f60| =
  7,17 contra |f1−f180| = 19,85 — o quadro se afasta do inicial ao longo
  do clipe). O arquivo termina no meio da ação, com a peça engajada.

#### 2.22.5 O que isto acrescenta à ROSE

- **[FATO] Vaginal supina em POV:** uma pose vaginal que a ROSE não tem —
  deitada de costas, pernas abertas e levantadas, em POV frontal por
  baixo. As poses vaginais da ROSE são `prone` (de bruços), `rear` (em pé,
  inclinada) e `chair` (sentada); nenhuma é supina de pernas abertas. É
  referência de pose para uma futura pose supina.
- **[FATO] Braços atrás da cabeça (de novo):** a mesma postura de braços
  do V19 (oral) — aqui no vaginal. Os braços atrás da cabeça são a
  postura supina canônica desta personagem (nos dois vídeos supinos, os
  braços dela estão atrás da cabeça e fora do caminho). Para a ROSE, isto
  define que a supina tem os braços atrás da cabeça por padrão.
- **[FATO] Avanço lento como regime:** o regime de avanço lento com
  inserção profunda mantida — diferente do vaivém rítmico (V15 ~1,2 Hz,
  V17 ~3,0 Hz) e do avanço lento como transitório de degrau de tamanho
  (§2.5.2/§2.5.3, ~1,8× por ~8–10 s após um aumento de magnitude). Aqui o
  avanço lento **é** o regime, não um transitório: a peça entra fundo,
  fica lá e só recua parcialmente no fim. Para a escada de reações, isto
  define que a profundidade mantida é um estado (não um ciclo).
- **Não é referência de:** ciclo rítmico (não há vaivém), fluido (não há
  evento), parceiro (só a peça em POV).

#### 2.22.6 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V22-C1 | Supina de pernas abertas, braços atrás da cabeça | Deitada de costas, braços atrás da cabeça (cotovelos abertos), pernas abertas e levantadas (joelhos dobrados, coxas afastadas); cabeça no topo do quadro, olhos abertos, leve sorriso | Pose vaginal supina — não é `prone`, `rear` nem `chair` |
| V22-C2 | Peça engajada o clipe inteiro | Haste visível entrando por baixo-centro, sem retirada total nem re-entrada | Engajamento contínuo |
| V22-C3 | Avanço lento, sem vaivém periódico | Contagem de pixels bege na ROI centro-inferior: ~317–375 em t=0–2 s → 178→53 em t=2,0–2,5 s (inserção profunda ~2,1 s) → ~53–143 em t=3–6 s (mantida profunda) → 207 em ~6,0–6,3 s (retirada parcial); FFT com pico em 0,29 Hz (fatia 0,25); 3 cruzamentos de zero suavizados (~0,22 Hz) | Medir a contagem de pixels bege (R>G+20, R>B+35, R>120) na ROI x 0,25–0,85, y 0,45–1,0 a 60 fps |
| V22-C4 | Movimento lento e suave | Energia de movimento média 0,28 por s; máximo 3,36 | Diffs quadro a quadro a 60 fps |
| V22-C5 | Sem reação, sem fluido | Olhos abertos e leve sorriso estáveis o clipe inteiro; nenhum branco, jato, filete ou escorrimento | Sem evento de ejaculação |
| V22-C6 | Animação 12 fps | Quadros com movimento concentrados a cada 5 quadros de vídeo (20/44 ativos espaçados de 5); estrutura menos limpa que V19–V21 porque o movimento é muito lento | Diffs quadro a quadro a 60 fps |
| V22-C7 | Não é um loop | Primeiro quadro ≠ último (\|f1−fN\| = 16,02); arquivo termina no meio da ação, com a peça engajada, sem fade | Fim do arquivo, sem fade |

---

### 2.23 V23 — Traseira em loop, vaivém 1,6 Hz + olhar para trás (referência de ciclo traseiro e de transição de expressão)

**Arquivo:** `d7/d760879a9c28a52227b8dc95f10659ac1dab0f0d0e63440148324ee2fab532cd.mp4`
· **Duração:** 6,96 s (167 quadros) · **Resolução:** 640×362 @ 24 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** interior quente (parede de pedra/tijolo, estrutura de madeira,
luz laranja) · **Câmera:** fixa o clipe inteiro, traseira em POV por
trás-direita, plano médio (o corpo dela da cabeça às nádegas, a peça
entrando pela direita). Sem marca d'água visível nos quadros amostrados;
criador **[NÃO OBSERVÁVEL]** (não identificado — não estimar).

**Atenção — V23 e V25 são dois recortes da mesma fonte** (ver §2.25.7): os
167 quadros do V23 têm correspondência quase idêntica (MAD 1,0–2,5) nos
quadros 137–164 do V25. O V23 é o recorte em loop do vaivém com a peça
engajada; o V25 é o recorte da sequência de inserção (plano aberto sem
peça → close-up da entrada → plano aberto com a peça engajada). Não são
duas referências independentes — contam como **uma fonte** para fins de
confirmação independente (por exemplo, as proporções das nádegas medidas
aqui são uma medida, não duas).

**Candidato a amplected:** o estilo toon 3D e a família de V19–V22 fazem
do V23 um candidato a ser do artista **amplected** (autor dos 8 arquivos
.blend recebidos). O mapeamento exato (quais vídeos são dele) está **a
confirmar — não afirmar sem conferir**. Se confirmado, os frames dele
viram referências-chave para o trabalho com os modelos dele (rig,
anatomia, poses, peça).

**Referência para: o ciclo traseiro em loop (1,6 Hz) e a transição de
expressão no olhar para trás.** A personagem é a mesma do V25: cabelo
branco/prateado longo, rosa azul no cabelo, olhos roxos, pele pálida. O
estilo é **toon 3D** (mesma família do V5/V15) — **não** é desenho 2D
anime. Vale como referência de **ciclo traseiro**, de **olhar para trás
com transição de expressão** e de **peça engajada em vaivém**; a referência
de personagem do produto continua sendo a do V5.

#### 2.23.1 Postura — inclinada para frente, traseira, olhando para trás

- **[FATO]** Ela está **inclinada para frente** (em pé, tronco inclinado,
  apoiada numa superfície à frente — mesa/altar), de **costas para a
  câmera**, com as **nádegas para a câmera** e o **rosto virado para trás
  por cima do ombro**, olhando para a câmera. Uma mão está no quadril/
  nádega; a outra, apoiada à frente. As pernas estão juntas, joelhos
  levemente dobrados.
- **[FATO]** A peça (do parceiro, POV por trás-direita) é uma **haste
  bege-clara com um padrão ondulado desenhado e glande rosa definida**,
  entrando pela **direita do quadro**, na horizontal, entre as nádegas.
  A peça está **engajada o clipe inteiro** (a partir do quadro ~8; no
  quadro 1 ela ainda não está visível — entra durante a introdução).
  Nunca é retirada por completo.

#### 2.23.2 O ciclo — loop de 15 quadros, 1,6 Hz

- **[FATO]** O vaivém é um **loop exato de 15 quadros (0,625 s → 1,6 Hz)**:
  a partir do quadro 30, |f_k − f_{k+15}| ≈ 1,6 (só ruído de compressão)
  para k = 30, 45, 60, 75, 90, 105, 120, 135 — o mesmo ciclo de 15
  quadros repetido ~9 vezes até o fim do arquivo. A série de diffs repete
  exatamente a cada 15 quadros (picos de 14,4–14,5 nos quadros 25, 40, 55,
  70, 85, 100, 115, 130, 145, 160).
- **[FATO]** Há **dois pulsos de movimento por ciclo** (a FFT da série de
  diffs tem o pico em 3,18 Hz — o 2º harmônico de 1,6 Hz): um pulso
  moderado (~10,9) e um pulso forte (~14,5), separados por 3 quadros —
  a ida e a volta têm velocidades diferentes (assimetria ida/volta, como
  no V24). A amplitude do vaivém, medida pela posição da ponta/haste
  visível (pixel creme mais à esquerda na faixa da haste): x ≈ 447–478
  (~31 px, ~10% da largura das nádegas, ~300 px) nos quadros 30–42.
- **[FATO]** Os quadros 1–30 (0–1,25 s) são uma **introdução**: o ciclo
  de 15 quadros já está no movimento do corpo, mas o rosto muda (ver
  §2.23.3) — |f0−f15| = 18,0 e |f15−f30| = 14,25, contra ~1,6 depois
  do quadro 30. O arquivo não é um loop fechado como arquivo (|f1−fN| =
  24,92 — começa e termina em fases diferentes), mas o conteúdo a partir
  de 1,25 s é um loop perfeito.
- **[FATO]** A animação é a **24 fps cheios**: as médias de diff por
  classe quadro%2 são [7,92; 7,75] — sem concentração; a animação
  atualiza a cada quadro (não é 12 fps como V19–V22).

#### 2.23.3 A expressão — olhar para trás, olhos abertos → fechados

- **[FATO]** No quadro 1 (t=0) ela olha para trás com os **olhos abertos**
  (roxos, olhando para a câmera), boca levemente aberta, rubor. Os olhos
  seguem abertos em t=0,33 s (quadro 8) e t=0,63 s (quadro 15). Em
  t≈0,92 s (quadro 22) os olhos já estão **fechados**, com um sorriso,
  o rosto virado mais de lado. A partir do quadro 30 o loop repete com
  os **olhos fechados + sorriso** — a transição de expressão acontece
  na introdução (~0,6–0,9 s) e depois fica fixa.
- **[FATO]** Não há evento de fluido — não há "reação ao fluido". A
  expressão muda uma vez (olhos abertos → fechados + sorriso) e depois
  não muda mais, acoplada ao início do loop, não a nenhum evento.

#### 2.23.4 As nádegas — juntas, sem alternância

- **[FATO]** As nádegas se movem **juntas** (sem alternância de altura
  entre esquerda e direita) — o movimento é o vaivém do quadril inteiro
  com a deformação das duas juntas, como em V5/V15. Não há confirmação
  de alternância literal aqui (o mesmo resultado de V5/V15).
- **[FATO]** As nádegas são grandes e redondas, com um ponto de brilho
  (highlight) em cada uma; o brilho se desloca com o vaivém. A peça
  entra entre as nádegas sem afastá-las — elas permanecem juntas ao
  redor da haste.

#### 2.23.5 Câmera e encenação

- **[FATO]** Câmera fixa, traseira em POV por trás-direita, plano médio,
  o clipe inteiro: sem corte, pan, zoom, tilt ou fade (o maior diff fora
  do ciclo é o da introdução). A energia de movimento é ~7,8 por s,
  constante do início ao fim (t=0–1 s: 7,27; t=5–6 s: 8,25).

#### 2.23.6 O que isto acrescenta à ROSE

- **[FATO] Ciclo traseiro em loop (1,6 Hz):** um ciclo traseiro limpo e
  perfeitamente periódico — 1,6 Hz fica entre V15 (~1,2 Hz) e V17
  (~3,0 Hz) e é o ciclo traseiro mais regular do conjunto (o loop de 15
  quadros é exato). Para a ROSE, isto define um ritmo traseiro de
  referência e confirma a assimetria ida/volta (dois pulsos por ciclo,
  um mais forte).
- **[FATO] Transição de expressão no olhar para trás:** ela olha para
  trás com os olhos abertos no início e fecha os olhos com um sorriso
  em ~0,6–0,9 s, e o loop depois mantém os olhos fechados. Para a ROSE,
  isto define que o olhar para trás pode ter uma transição de expressão
  no início (não precisa ser um estado fixo) — relevante para o trabalho
  de olhar para trás (N2) e para a escada de reação.
- **[FATO] Peça engajada em vaivém, sem retirada:** a peça nunca sai —
  o regime é vaivém contínuo com a peça engajada, sem retirada parcial
  nem total. Contrasta com V13/V15 (retirada no evento) e V25 (a peça
  entra no close-up).
- **Não é referência de:** fluido (não há evento), abertura vaginal em
  close-up (ver V25), sucção (ver V24).

#### 2.23.7 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V23-C1 | Traseira inclinada, olhar para trás | Em pé inclinada para frente, de costas para a câmera, nádegas para a câmera, rosto virado para trás por cima do ombro olhando para a câmera; uma mão no quadril | Pose traseira em POV por trás-direita — não é `rear` em pé reta nem `prone` |
| V23-C2 | Loop de 15 quadros, 1,6 Hz | A partir do quadro 30, \|f_k − f_{k+15}\| ≈ 1,6; picos de diff 14,4–14,5 a cada 15 quadros (25, 40, 55, …, 160); período 0,625 s | Diffs quadro a quadro a 24 fps |
| V23-C3 | Dois pulsos por ciclo (assimetria) | FFT da série de diffs com pico em ~3,18 Hz (2º harmônico); pulso moderado ~10,9 e pulso forte ~14,5 separados por 3 quadros | FFT da energia de movimento |
| V23-C4 | Olhos abertos → fechados na introdução | Olhos abertos em t=0, 0,33 s e 0,63 s (quadros 1, 8, 15); fechados + sorriso em t≈0,92 s (quadro 22) e no loop a partir do quadro 30 | Quadros 1, 8, 15, 22, 30 |
| V23-C5 | Peça engajada o clipe inteiro | Haste bege-clara com padrão ondulado e glande rosa, entrando pela direita, engajada do quadro ~8 ao fim; nunca retirada por completo; amplitude da ponta/haste visível x ≈ 447–478 (~31 px) | Medir a posição da haste por quadro |
| V23-C6 | Nádegas juntas, sem alternância | As duas nádegas se movem juntas com o vaivém; sem alternância de altura esquerda/direita | Comparar as duas nádegas por quadro |
| V23-C7 | Animação 24 fps cheios | Médias de diff por classe quadro%2 [7,92; 7,75] — sem concentração; a animação atualiza a cada quadro | Diffs quadro a quadro a 24 fps |
| V23-C8 | Não é um loop fechado como arquivo (mas o conteúdo é) | \|f1−fN\| = 24,92 (começa e termina em fases diferentes); o conteúdo do quadro 30 em diante é um loop perfeito de 15 quadros | \|f1−fN\| e \|f_k − f_{k+15}\| |

---

### 2.24 V24 — Oral em perfil, sucção com a bochecha (referência de sucção e de ritmo oral lento)

**Arquivo:** `93/93a0c5cd9d5f694535405e73fde6a33e0fe46b5f9c694e57c294533cb3b7e884.mp4`
· **Duração:** 6,77 s (203 quadros) · **Resolução:** 640×360 @ 30 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** interior natalino (árvore de Natal com bolas vermelhas,
cortina branca) · **Câmera:** fixa o clipe inteiro, perfil lateral,
plano médio (o rosto dela em perfil, a peça entrando pela esquerda). Sem
marca d'água visível nos quadros amostrados; criador **[NÃO OBSERVÁVEL]**
(não identificado — não estimar). Há uma legenda em inglês ("Yeah yeah",
ver §2.24.4).

**Referência para: a sucção da bochecha e o ritmo oral lento.** A
personagem é outra (não é a do V5 nem a do V19–V22 nem a do V23/V25):
cabelo castanho-escuro longo, olhos escuros, pele pálida, roupa vermelha
com pompons brancos (natalina), gargantilha. O estilo é **2D anime**
(desenho, detalhado) — **não** é toon 3D. Vale como referência de
**sucção oral** (a bochecha como canal de expressão), de **ritmo oral
lento e assimétrico** e de **saliva**; a referência de personagem do
produto continua sendo a do V5.

#### 2.24.1 Postura — oral em perfil, peça grande

- **[FATO]** Ela está em **perfil lateral**, virada para a esquerda, com
  a boca na peça. A peça (do parceiro, fora de quadro à esquerda) é
  **muito grande e grossa, marrom, com veias visíveis** — bem maior que
  a peça do V23/V25. Ela trabalha ao longo da haste: a boca desliza
  entre a base (fundo) e o meio da haste; a peça **nunca sai da boca**
  (engajada o clipe inteiro) e nunca é retirada por completo.
- **[FATO]** A boca está **aberta no tamanho da peça**: os lábios
  envolvem a haste grossa, esticados ao redor dela — a abertura da boca
  acompanha o diâmetro da haste. Isto é a referência direta da regra de
  não-clipping para a oral (a boca abre exatamente no tamanho da peça).

#### 2.24.2 A sucção — a bochecha afunda (o achado principal)

- **[FATO]** A **bochecha afunda visivelmente quando ela puxa para trás**
  (sugando ao longo da haste): na posição recuada (lábios no meio da
  haste — quadros ~45, ~122), a bochecha tem uma **concavidade clara**,
  um afundamento desenhado ao redor da boca, com a boca puxada para
  dentro ao redor da haste. É a marca visível da sucção.
- **[FATO]** Na posição funda (lábios na base da haste — quadros ~15,
  ~30, ~184), a bochecha está **cheia/neutra** (levemente inchada, sem
  concavidade) — a boca está cheia ao redor da haste, sem o afundamento.
  A bochecha alterna entre **cheia (fundo)** e **afundada (recuada)** a
  cada ciclo — é um canal de expressão acoplado à fase do ciclo oral,
  não ao fluido (não há evento de fluido).
- **[FATO]** Há **saliva**: um fio fino/gotas saindo do canto da boca,
  visível na maioria dos quadros (por exemplo, quadros 15, 30, 45, 60).
  É saliva, não fluido de clímax (ver §3.2: saliva ≠ fluido de clímax —
  a saliva desce por gravidade e é contínua pré-clímax).

#### 2.24.3 O ciclo — vaivém oral lento, ~0,48 Hz, assimétrico

- **[FATO]** O ciclo completo (ida e volta da cabeça) tem período de
  **~62–63 quadros = 2,07–2,1 s → ~0,48 Hz**: as paradas (diff < 1,2)
  acontecem em duas fases por ciclo — fase funda nos quadros ~16, ~78,
  ~141 (espaçados 62, 63) e fase recuada nos quadros ~50, ~113, ~176
  (espaçados 63, 63). A FFT da série de diffs tem o pico em ~1,04 Hz
  (2º harmônico — dois eventos de movimento por ciclo).
- **[FATO]** O ritmo é **assimétrico**: o recuo é **lento** (~1 s, o diff
  sobe gradualmente de ~0,4 a ~8,9) e a ida (empurrão para dentro) é
  **rápida** (~0,3–0,4 s, picos de diff ~10,7 nos quadros 60–62, 122–124,
  184–188, espaçados 62 quadros). A sequência por ciclo é: parada funda
  (~0,3–0,5 s) → recuo lento (~1 s) → parada recuada (~0,3 s) →
  empurrão rápido (~0,35 s) → parada funda.
- **[FATO]** É o ciclo oral mais lento do conjunto (V3 ~0,5 Hz
  [ESTIMATIVA]; V7 e V19 sem vaivém periódico medido; V17 ~3,0 Hz é
  vaginal). O ritmo lento com empurrão rápido é um regime oral próprio.

#### 2.24.4 Reações e legenda

- **[FATO]** Os olhos dela ficam **semicerrados/meio abertos** o clipe
  inteiro, olhando para cima/para a câmera; rubor nas bochechas. A
  expressão é **estável** — não há mudança de expressão em nenhum
  momento do clipe (só a bochecha afunda/incha com o ciclo e a boca
  muda de posição ao longo da haste). Não há evento de fluido — não há
  "reação ao fluido".
- **[FATO]** Há uma **legenda em inglês, "Yeah yeah"** (texto branco, no
  centro inferior do quadro), que surge no quadro 53 (t=1,77 s) e fica
  até o fim do arquivo (medido pela contagem de pixels brilhantes na
  região da legenda: 0 nos quadros 34–52, 353+ a partir do quadro 53).
  É uma fala/legenda, não um marcador de fluido.

#### 2.24.5 Câmera e encenação

- **[FATO]** Câmera fixa, perfil lateral, plano médio, o clipe inteiro:
  sem corte, pan, zoom, tilt ou fade. Não é um loop: o primeiro quadro
  ≠ último (|f1−fN| = 32,32); o arquivo termina no meio da ação, com
  ela sugando, sem fade.
- **[FATO]** A animação é a **30 fps cheios**: as médias de diff por
  classe quadro%2 são [5,74; 5,74] — sem concentração; a animação
  atualiza a cada quadro (não é 12 fps como V19–V22).

#### 2.24.6 O que isto acrescenta à ROSE

- **[FATO] A sucção da bochecha (o achado principal):** um canal de
  expressão facial novo e mensurável — a bochecha afunda (concavidade)
  quando ela suga/recua e fica cheia quando está funda. Para a ROSE,
  isto define um **morph/canal de sucção da bochecha** acoplado à fase
  do ciclo oral (recuada = afundada, funda = cheia), separado da abertura
  da boca e do fluido. É o marcador visual de sucção que faltava — até
  aqui a escada de reação não tinha um canal para "sugando".
- **[FATO] A boca abre no tamanho da peça:** os lábios envolvem uma
  haste muito grossa, esticados ao redor dela — a referência direta da
  regra de não-clipping para a oral (a boca abre exatamente no tamanho
  da peça, até o máximo). A peça do V24 é a mais grossa do conjunto.
- **[FATO] Ritmo oral lento e assimétrico (~0,48 Hz):** recuo lento
  (~1 s) + empurrão rápido (~0,35 s), com paradas breves nas duas
  fases. Para a ROSE, isto define um regime oral próprio — diferente
  do vaivém rápido vaginal (V17 ~3,0 Hz) e do loop traseiro (V23
  1,6 Hz). O ritmo oral não é um único valor.
- **[FATO] Saliva como estado contínuo:** o fio de saliva no canto da
  boca está presente na maioria dos quadros, sem evento — confirma a
  distinção de §3.2 (saliva ≠ fluido de clímax).
- **Não é referência de:** fluido (não há evento), pegada (as mãos
  dela não aparecem), vaginal (não há).

#### 2.24.7 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V24-C1 | Oral em perfil, peça grande | Perfil lateral virada para a esquerda, boca na haste grossa marrom com veias; a boca desliza entre a base e o meio da haste; a peça nunca sai da boca | Oral em perfil — não é `low_front` frontal |
| V24-C2 | Bochecha afunda no recuo (sucção) | Na posição recuada (lábios no meio da haste — quadros ~45, ~122) a bochecha tem concavidade clara ao redor da boca; na posição funda (quadros ~15, ~30, ~184) a bochecha está cheia/neutra | Comparar os quadros 15/30/184 (cheia) com 45/122 (afundada) |
| V24-C3 | Ciclo oral ~0,48 Hz, assimétrico | Período ~62–63 quadros (2,07–2,1 s); paradas (diff < 1,2) em duas fases por ciclo (funda: ~16, ~78, ~141; recuada: ~50, ~113, ~176); recuo lento ~1 s, empurrão rápido ~0,35 s (picos de diff ~10,7 nos quadros 60–62, 122–124, 184–188) | Diffs quadro a quadro a 30 fps |
| V24-C4 | Boca abre no tamanho da peça | Lábios esticados ao redor da haste grossa, sem atravessar/clipping; a abertura acompanha o diâmetro da haste | Regra de não-clipping (oral) |
| V24-C5 | Saliva contínua, sem fluido | Fio/gotas de saliva no canto da boca na maioria dos quadros; nenhum branco de clímax, jato, filete ou escorrimento | Sem evento de ejaculação |
| V24-C6 | Legenda "Yeah yeah" | Texto branco no centro inferior a partir do quadro 53 (t=1,77 s) até o fim; ausente nos quadros 1–52 | Contagem de pixels brilhantes na região da legenda |
| V24-C7 | Animação 30 fps cheios | Médias de diff por classe quadro%2 [5,74; 5,74] — sem concentração | Diffs quadro a quadro a 30 fps |
| V24-C8 | Não é um loop | Primeiro quadro ≠ último (\|f1−fN\| = 32,32); arquivo termina no meio da ação, sem fade | Fim do arquivo, sem fade |

---

### 2.25 V25 — Inserção em close-up: a vagina se abre (referência de abertura vaginal e de mãos nas nádegas)

**Arquivo:** `81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4`
· **Duração:** 6,83 s (164 quadros) · **Resolução:** 640×362 @ 24 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** o mesmo interior quente do V23 (parede de pedra/tijolo,
estrutura de madeira, luz laranja) · **Câmera:** fixa dentro de cada
parte, com **dois cortes** (ver §2.25.1); traseira em POV por
trás-direita no plano aberto, close-up das nádegas na parte central. Sem
marca d'água visível nos quadros amostrados; criador **[NÃO OBSERVÁVEL]**
(não identificado — não estimar).

**Atenção — V23 e V25 são dois recortes da mesma fonte** (ver §2.25.7):
os 167 quadros do V23 têm correspondência quase idêntica (MAD 1,0–2,5)
nos quadros 137–164 do V25. O V25 é o recorte da sequência de inserção;
o V23 é o recorte em loop do vaivém com a peça engajada. Não são duas
referências independentes — contam como **uma fonte**.

**Candidato a amplected:** como o V23 (mesma fonte), o V25 é candidato a
ser do artista **amplected** (autor dos 8 arquivos .blend recebidos).
Mapeamento a confirmar — não afirmar sem conferir. Se confirmado, os
frames dele viram referências-chave para o trabalho com os modelos dele.

**Referência para: como a vagina se abre e se comporta na entrada, e as
mãos do parceiro nas nádegas.** A personagem é a mesma do V23: cabelo
branco/prateado longo, rosa azul no cabelo, olhos roxos, pele pálida. O
estilo é **toon 3D** (mesma família do V5/V15) — **não** é desenho 2D
anime. Vale como referência de **abertura vaginal** (o achado principal
para a fase de anatomia/clipping), de **mãos nas nádegas** e de **sequência
de inserção com corte para close-up**; a referência de personagem do
produto continua sendo a do V5.

#### 2.25.1 Estrutura — três partes, dois cortes

- **[FATO]** O clipe tem **três partes com dois cortes duros**:
  - **Parte 1 (quadros 1–93, t=0–3,88 s):** plano aberto traseiro, a
    mesma pose do V23 — mas a **peça NÃO está visível** (retirada/fora
    de quadro à direita). Ela olha para trás com os **olhos abertos**,
    boca levemente aberta, sorrindo; uma mão no quadril. As nádegas se
    movem (movimento de antecipação, sem peça engajada). Energia de
    movimento ~3,1–3,3 por s (mais lenta que o loop do V23).
  - **Corte no quadro 94 (t=3,92 s, diff 40,64)** para o close-up.
  - **Parte 2 (quadros 94–136, t=3,92–5,67 s, ~1,75 s):** **close-up
    das nádegas por trás** — as duas mãos do parceiro nas nádegas, a
    abertura vaginal visível, a glande se aproximando e entrando (ver
    §2.25.2).
  - **Corte no quadro 137 (t=5,71 s, diff 50,90)** de volta ao plano
    aberto.
  - **Parte 3 (quadros 137–164, t=5,71–6,83 s):** plano aberto traseiro,
    a **peça agora engajada** (haste visível entrando pela direita, como
    no V23). Ela olha para trás com os **olhos abertos**, sorrindo.
- **[FATO]** Não há evento de fluido em nenhuma das três partes.

#### 2.25.2 A abertura — a vagina se abre e se conforma (o achado principal)

- **[FATO]** A abertura vaginal, no close-up, comporta-se em quatro
  estágios medidos (larguras aproximadas, medidas por olho no recorte
  3× da região da abertura, 180×180 px em x=250–430, y=120–300):
  - **Quadro 100 (t=4,17 s) — aproximação:** a abertura é uma **fenda
    vertical estreita, ~30–35 px de largura**, com as pregas internas
    visíveis; a glande (rosa, arredondada) está no canto inferior
    esquerdo, ainda sem tocar o centro da abertura.
  - **Quadro 110 (t=4,58 s) — a abertura se abre:** os lábios se
    afastam e a abertura vira um **oval vertical, ~45–47 px de largura
    (~1,5× a fenda)**; as pregas internas ficam mais visíveis/espalhadas.
    A glande está mais perto, pressionando em direção à abertura, mas
    **ainda sem entrar** — a abertura já se alargou **antes do contato**,
    em parte porque as mãos espalham as nádegas (ver §2.25.3).
  - **Quadro 120 (t=5,0 s) — a glande entra:** a glande está **na
    abertura, pressionando para dentro** — a abertura se estica ao redor
    da glande (**~60+ px, ~2× a fenda**); os lábios se conformam ao
    formato da glande.
  - **Quadro 130 (t=5,42 s) — a haste entra:** a glande já está
    totalmente dentro; a haste está entrando; a abertura se estica ao
    redor da haste (**~40 px — a haste é mais fina que a glande**).
- **[FATO]** A regra que emerge: **a largura da abertura acompanha o
  diâmetro local do objeto que penetra** (glande > haste) — a abertura
  se abre antes do contato (em parte pelas mãos), se estica ao máximo
  na glande e se fecha parcialmente ao redor da haste. Os lábios se
  conformam ao objeto; a abertura nunca é atravessada nem fica aberta
  num buraco fixo — ela é uma fenda que se deforma.
- **[FATO]** O **ânus** está visível acima da abertura no close-up (uma
  pequena forma rosa em estrela/triângulo), estável durante a entrada.
  Não há fluido visível em nenhum quadro do close-up.

#### 2.25.3 As nádegas e as mãos — pressionadas e abertas

- **[FATO]** No close-up, as **duas mãos do parceiro** (pálidas, sem
  braços visíveis — mãos flutuantes em POV) estão nas nádegas: uma mão
  em cada nádega, dedos espalhados, **pressionando e espalhando** as
  nádegas. As mãos ficam nas nádegas o close-up inteiro (quadros
  94–136) e não se movem ao longo dele — a função é segurar/espalhar,
  não bombear.
- **[FATO]** As nádegas se movem **juntas** (sem alternância) e são
  **espalhadas pelas mãos** — o espalhamento das nádegas pelas mãos é o
  que ajuda a abrir a abertura antes do contato (ver §2.25.2). Os pontos
  de brilho nas nádegas se deslocam com o movimento.
- **[FATO]** No plano aberto (partes 1 e 3), as nádegas são grandes e
  redondas, com um ponto de brilho em cada uma; a peça entra entre elas
  sem afastá-las — elas permanecem juntas ao redor da haste (parte 3).

#### 2.25.4 O rosto — olhos abertos o clipe inteiro

- **[FATO]** Ela olha para trás com os **olhos abertos** o clipe inteiro
  (partes 1 e 3 — no close-up o rosto não aparece): olhos roxos olhando
  para a câmera, boca levemente aberta, sorrindo, rubor. Diferente do
  V23, onde os olhos fecham na introdução (~0,6–0,9 s) e o loop mantém
  os olhos fechados — aqui os olhos ficam abertos do início ao fim.
  Não há evento de fluido — não há "reação ao fluido".

#### 2.25.5 Câmera e encenação

- **[FATO]** Câmera fixa dentro de cada parte; **dois cortes duros**
  (quadro 94 para o close-up, quadro 137 de volta ao plano aberto).
  Sem pan, zoom, tilt ou fade. Não é um loop: o primeiro quadro ≠
  último (|f1−fN| = 19,95); o arquivo termina no meio da ação, com a
  peça engajada, sem fade.
- **[FATO]** A FFT da série de diffs não tem pico dominante (maior
  fatia 0,021) — **não há ciclo periódico**: o clipe é uma sequência
  (plano aberto → close-up de inserção → plano aberto), não um ciclo.
  A animação é a **24 fps cheios** (médias de diff por classe quadro%2
  [4,19; 4,09] — sem concentração; não é 12 fps como V19–V22).

#### 2.25.6 O que isto acrescenta à ROSE

- **[FATO] A abertura vaginal (o achado principal):** a referência mais
  direta do conjunto para a **abertura vaginal modelada (item 8)** e
  para a **regra de não-clipping**: a abertura é uma fenda que se abre
  (~1,5×) antes do contato, se estica ao máximo na glande (~2×) e se
  conforma ao diâmetro da haste (~40 px) — a abertura se deforma ao
  objeto, nunca é atravessada. Para a ROSE, isto define o modelo de
  abertura: fenda com lábios que se afastam e se conformam ao diâmetro
  local da peça (glande > haste), com as pregas internas visíveis. É o
  comportamento que o reshape/anatomia precisa reproduzir — e o que
  torna desnecessário o clipping atual (a haste atravessando a pele
  fechada por ~28–31 mm).
- **[FATO] As mãos espalhando as nádegas:** as mãos do parceiro
  pressionam/espalham as nádegas e ajudam a abrir a abertura antes do
  contato — um mecanismo secundário de abertura (mãos → nádegas →
  abertura). Para a ROSE, isto define que a interação das mãos com as
  nádegas pode afetar a abertura — relevante para o trabalho de mãos
  (as mãos flutuantes do parceiro, com as palmas para dentro e
  agarrando, não as mãos de apresentação removidas).
- **[FATO] Sequência de inserção com corte para close-up:** o clipe
  mostra a inserção como uma sequência em três partes (sem peça →
  close-up da entrada → com peça), com cortes duros — um modelo de
  encenação para a entrada da peça (o close-up da abertura como momento
  de revelação, não como estado permanente).
- **[FATO] Olhos abertos no olhar para trás:** contrasta com o V23
  (olhos fechados no loop) — o mesmo olhar para trás tem duas
  expressões possíveis (olhos abertos / fechados + sorriso). Para a
  ROSE, isto define que o olhar para trás não tem uma única expressão
  fixa.
- **Não é referência de:** fluido (não há evento), ciclo (não há
  vaivém periódico), sucção (ver V24).

#### 2.25.7 Duplicata — V23 e V25 são a mesma fonte

- **[FATO]** Os **167 quadros do V23 têm correspondência quase idêntica
  nos quadros 137–164 do V25 (MAD 1,0–2,5)**: cada quadro do V23
  encontra um quadro quase idêntico na parte 3 do V25. O V23 é o
  recorte em loop do vaivém com a peça engajada; o V25 é o recorte da
  sequência de inserção da mesma cena. São **dois recortes da mesma
  fonte**, não dois vídeos independentes.
- **[FATO]** Nenhum dos dois é recorte de V1–V22: a melhor correspondência
  do V23/V25 contra os quadros de referência de V5, V15, V18, V3, V7,
  V19 e V22 é MAD 40–77 (sem correspondência — o limiar usado em V19–
  V22 foi MAD 37–60 para "sem correspondência"). O V24 também não é
  recorte de V1–V22 (melhor MAD 56 contra V23/V25 e 64–71 contra as
  referências).

#### 2.25.8 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V25-C1 | Três partes, dois cortes | Parte 1 (quadros 1–93): plano aberto sem peça; corte no quadro 94 (diff 40,64) para o close-up; parte 2 (94–136): close-up da entrada; corte no quadro 137 (diff 50,90) de volta ao plano aberto; parte 3 (137–164): plano aberto com a peça engajada | Diffs quadro a quadro a 24 fps |
| V25-C2 | Abertura se abre antes do contato | Quadro 100: fenda vertical estreita ~30–35 px; quadro 110: oval vertical ~45–47 px (~1,5×) com a glande ainda sem entrar; as mãos espalham as nádegas | Medir a largura da abertura no recorte 3× da região |
| V25-C3 | Abertura se estica na glande e se conforma à haste | Quadro 120: a abertura se estica ao redor da glande (~60+ px, ~2× a fenda); quadro 130: a glande dentro, a abertura ao redor da haste (~40 px) — a largura acompanha o diâmetro local do objeto | Medir a largura da abertura no recorte 3× da região |
| V25-C4 | Mãos nas nádegas | Duas mãos pálidas do parceiro, uma em cada nádega, dedos espalhados, pressionando/espalhando, paradas no close-up inteiro (quadros 94–136) | As mãos seguram/espalham, não bombeiam |
| V25-C5 | Olhos abertos o clipe inteiro | Olhos abertos olhando para trás nas partes 1 e 3 (quadros 1, 48, 90, 140, 160); diferente do V23 (olhos fechados no loop) | Quadros 1, 48, 90, 140, 160 |
| V25-C6 | Sem ciclo periódico | FFT da série de diffs sem pico dominante (maior fatia 0,021) — o clipe é uma sequência, não um ciclo | FFT da energia de movimento |
| V25-C7 | Mesma fonte que V23 | Os 167 quadros do V23 têm correspondência nos quadros 137–164 do V25 com MAD 1,0–2,5; nenhum dos dois é recorte de V1–V22 (melhor MAD 40–77) | Comparação quadro a quadro (MAD) |
| V25-C8 | Sem fluido | Nenhum branco, jato, filete ou escorrimento em nenhuma das três partes, incluindo o close-up | Sem evento de ejaculação |

---

### 2.26 V26 — Oral, ciclo que desacelera + cabeça parada e fluido crescendo (referência de clímax oral sem pulso da peça)

**Arquivo:** `63/63a5bad3fe1853cb265c3c2f106d49f5ed8dd93d0e8ca2272b35d6b9c167f558.mp4`
· **Duração:** 6,92 s (166 quadros) · **Resolução:** 640×360 @ 24 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** interior (parede quente, luz laranja) · **Câmera:** fixa o
clipe inteiro, frontal em POV, plano médio (o rosto dela e o torso do
parceiro). Marca d'água "@Code_Arct" no canto superior direito — criador
identificado pela marca: **@Code_Arct** (mesmo artista do V27).

**Referência para: o clímax oral com a cabeça parada e o fluido crescendo
— e a AUSÊNCIA de pulso da peça.** A personagem: cabelo longo
lavanda/branco, olhos azuis, pele morena, blusa cinza, mamilo rosa
visível. O parceiro: uniforme escuro com suspensórios marrons (só o torso
visível à direita). O estilo é **toon 3D** (mesma família do V5/V15).
A peça é uma haste bege-clara longa com glande definida, na vertical,
entrando na boca dela.

#### 2.26.1 O ciclo oral — desacelera de ~1,4 Hz para ~1,0 Hz, depois para

- **[FATO]** A cabeça dela balança (sobe/desce ao longo da haste): o
  centroide da pele do rosto/pescoço varia de y≈80 (cabeça em cima) a
  y≈188 (cabeça embaixo) — **~108 px pico a pico (~30% da altura do
  quadro de 360 px)**. Os mínimos (cabeça em cima) em f1-3, f16-19,
  f33-36, f57-60, f81-84; os máximos (cabeça embaixo) em f9-10, f26-27,
  f45-47, f69-71.
- **[FATO]** O ciclo **DESACELERA**: os dois primeiros ciclos têm período
  ~17 quadros (0,71 s → ~1,4 Hz); os dois seguintes, ~24 quadros
  (1,0 s → ~1,0 Hz). A autocorrelação da série do centroide tem o pico
  no lag 21 quadros (0,875 s → ~1,14 Hz, média).
- **[FATO]** A cabeça **PARA** de balançar em f96-97 (t≈4,0 s): os diffs
  colapsam de ~2-5 para ~0,06-0,09 e a cena fica praticamente estática
  de f96 até o fim (diffs 0,04-1,8). A cabeça fica parada com a boca na
  peça — a parada precede o fluido (ver §2.26.2).

#### 2.26.2 O fluido — cresce gradualmente durante a parada, sem jato

- **[FATO]** O fluido cresce durante a fase parada: a fração de branco na
  caixa boca/peito (x 200-420, y 150-360) sai da linha de base ~0,021
  (f96-99) e cresce monotonicamente: 0,023 (f100), 0,029 (f121), 0,033
  (f126), 0,038 (f139), 0,050 (f150), 0,066 (f158), 0,093 (f160), 0,115
  (f162), 0,143 (f164), 0,181 (f166) — **~8,5×**. Onset mensurável
  ~f100 (t≈4,2 s).
- **[FATO]** O primeiro filete fino **visível** aparece ~f120-130
  (t≈5,0-5,4 s): um fio branco fino que sai da boca e arqueia para o
  peito (quadro 130). O jorro grosso (corrente branca da boca pelo
  peito) só aparece em f160-166 (t≈6,7-6,9 s). Não há jato aéreo, arco
  balístico nem gotas em voo — o fluido escorre/deposita a partir da
  boca, sem trajetória aérea.
- **[FATO]** A peça está **ENGAJADA** no onset (a boca está na peça; a
  cabeça parada com a boca na haste). Sétimo caso oral com fluido;
  **sem componente aérea** (§1.4.1: 3 de 8 orais com componente aérea —
  V26 é o quarto oral depositado, após V9, V10 e V19).

#### 2.26.3 A peça NÃO pulsa; as bolas não são visíveis

- **[FATO]** A largura da haste na fase parada é **constante: 74-76 px**
  em y=250, do quadro 96 ao 166 — sem oscilação rítmica. O único
  alargamento (f139-146, 106-139 px) é o filete de fluido cruzando a
  linha de medição, não um engrossamento da haste. **Não há pulso
  visível da haste no clímax.**
- **[FATO]** Não há testículos visíveis (o corpo do parceiro está fora
  de quadro; só a haste aparece). A contração das bolas é
  **[NÃO OBSERVÁVEL]** aqui.
- **[FATO]** Não há "reação ao fluido": os olhos seguem abertos com um
  leve sorriso antes, durante e depois do onset do fluido; a expressão
  não muda no onset.

#### 2.26.4 Câmera e encenação

- **[FATO]** Câmera fixa, frontal em POV, plano médio, o clipe inteiro:
  sem corte, pan, zoom, tilt ou fade. Animação a 24 fps cheios (sem
  concentração ímpar/par nos diffs). Não é um loop (|f1-f166| = 13,77).

#### 2.26.5 O que isto acrescenta à ROSE

- **[FATO] Clímax oral com parada + crescimento gradual do fluido:** a
  cabeça para (t≈4,0 s) ANTES do fluido crescer — a parada é o marcador
  do clímax, não o fluido. Para a ROSE, isto define que o clímax oral
  pode ser uma parada da cabeça seguida de crescimento gradual do
  fluido, sem jato e sem pulso da peça.
- **[FATO] A peça não pulsa:** a haste mantém a largura constante
  (74-76 px) durante todo o evento de fluido. Isto corrige a expectativa
  de um pulso visível da haste no clímax — em V26 não há. (Ver §2.27
  para o comportamento das bolas e a nota transversal em §1.4.1 sobre
  pulso/contração.)
- **[FATO] Ciclo oral que desacelera:** ~1,4 Hz → ~1,0 Hz — o ritmo oral
  não é constante; desacelera antes da parada. Relevante para o ritmo
  dinâmico (Q2) e para a escada de reação (a desaceleração precede a
  parada do clímax).
- **Não é referência de:** pulso da peça (não há), contração das bolas
  (não visível), jato aéreo (não há).

#### 2.26.6 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V26-C1 | Ciclo oral que desacelera | Centroide da pele do rosto/pescoço: mínimos (cabeça em cima) em f1-3, f16-19, f33-36, f57-60, f81-84; máximos (cabeça embaixo) em f9-10, f26-27, f45-47, f69-71; dois primeiros ciclos ~17 quadros (~1,4 Hz), dois seguintes ~24 quadros (~1,0 Hz); autocorrelação com pico no lag 21 quadros | Centroide da pele na caixa do rosto, a 24 fps |
| V26-C2 | Amplitude do balanço da cabeça | Centroide da pele varia y≈80 → y≈188, ~108 px pico a pico (~30% da altura do quadro) | Centroide da pele na caixa do rosto |
| V26-C3 | Cabeça para antes do fluido | Diffs colapsam para ~0,06-0,09 em f96-97 (t≈4,0 s); cena praticamente estática de f96 ao fim (diffs 0,04-1,8) | Diffs quadro a quadro a 24 fps |
| V26-C4 | Fluido cresce gradualmente, sem jato | Fração de branco na caixa boca/peito: ~0,021 (f96-99) → 0,023 (f100) → 0,050 (f150) → 0,181 (f166); primeiro filete fino visível ~f120-130; jorro grosso f160-166; sem jato aéreo, arco ou gotas em voo | Fração de branco (R,G,B > 225) na caixa |
| V26-C5 | Peça engajada no onset | Boca na peça no onset (~f100); cabeça parada com a boca na haste; sem retirada | Quadros 96-130 |
| V26-C6 | Haste sem pulso | Largura da haste em y=250 constante 74-76 px de f96 a f166; o alargamento f139-146 (106-139 px) é o filete de fluido cruzando a linha, não a haste | Largura da haste (creme) na linha y=250 |
| V26-C7 | Sem reação ao fluido | Olhos abertos, leve sorriso antes, durante e depois do onset; expressão não muda no onset | Quadros 96, 115, 130, 160 |
| V26-C8 | Não é loop; 24 fps cheios | \|f1-f166\| = 13,77; sem concentração ímpar/par nos diffs; marca "@Code_Arct" no canto superior direito | \|f1-fN\| e paridade dos diffs |

---

### 2.27 V27 — Traseira, vaivém 0,6 Hz com as bolas balançando junto ao ciclo (referência de testículos visíveis e de legendas)

**Arquivo:** `b7/b7a7b1889d03faae955132aacdc2fb3d60fc00914b937979da319f6501bff083.mp4`
· **Duração:** 6,75 s (162 quadros) · **Resolução:** 640×360 @ 24 fps
(paisagem) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único stream)
· **Cenário:** interior quente (piso de cerâmica laranja, luz quente) ·
**Câmera:** fixa o clipe inteiro, traseira em POV por trás, plano médio
(o corpo dela da cintura às nádegas, a peça e as bolas). Marca d'água
"@Code_Arct" no canto superior direito — mesmo artista do V26.

**Correção ao preview da tarefa:** o preview descrevia o V27 como "a
loira de chifres e boné rosa num carro, oral" — **esse é o V28** (ver
§2.28). O V27 é a traseira descrita aqui.

**Referência para: os testículos visíveis balançando junto ao ciclo de
vaivém — e a AUSÊNCIA de evento de fluido.** A personagem: saia branca,
blusa escura com listras azul/branca na manga (uniforme estilo Fire
Force), de costas, inclinada para frente. O parceiro: uniforme escuro
(só torso/pernas visíveis atrás). A peça é uma haste bege-clara com
glande rosa, na horizontal, entrando por trás; **os testículos (duas
bolas pálidas) ficam visíveis pendurados abaixo da haste o clipe
inteiro** — o único vídeo do conjunto com as bolas visíveis em quadro.

#### 2.27.1 O ciclo — vaivém 0,6 Hz, loop de 40 quadros

- **[FATO]** O vaivém é um **ciclo de 40 quadros (1,67 s → 0,6 Hz)**:
  inserção total (haste presente na coluna x=430 com extensão 73-83 px)
  em f1, f41, f81, f121, f161; retirada total (extensão 0) em f10-11,
  f25-30, f50-51, f65-70, f90-91, f105-110, f130-131, f145-151. O ciclo
  repete quase perfeito: |f1-f41| = 4,35; |f41-f81| = 5,88; |f81-f121|
  = 3,45; |f121-f161| = 3,61. O arquivo não é um loop fechado
  (|f1-f162| = 10,26 — termina logo após o pico de f161).
- **[FATO]** Dentro de cada ciclo há **dois picos de movimento** (os
  diffs têm picos a cada ~20 quadros: 11, 29-30, 51, 70, 90-91, 110,
  131, 151) — a retirada e a inserção são os dois tempos do ciclo, com
  velocidades diferentes (a retirada é mais lenta que a inserção).

#### 2.27.2 As bolas — balançam junto ao ciclo, sem contração própria

- **[FATO]** As bolas **balançam junto ao vaivém**: a borda inferior
  delas desce de y≈328 (inserção total) para y≈359 (retirada — cortada
  pela borda inferior do quadro) — **~31 px ou mais** — e volta a subir
  na inserção. A descida leva ~13 quadros (f1→f14, 0,54 s); a subida,
  ~10 quadros (f31→f41, 0,42 s); as bolas ficam embaixo por ~17 quadros
  (f14-30, 0,71 s) a cada ciclo.
- **[FATO]** A largura das bolas na linha y=300 oscila 34↔69 px com o
  mesmo período de 40 quadros: 69 px na inserção total (f1, f41), 34-35
  px na retirada (f18-19, f58-59) — a largura aparente muda porque as
  bolas descem (a parte mais larga sai da linha y=300), não porque
  encolhem.
- **[FATO]** **Não há contração própria das bolas:** o movimento é um
  balanço suave travado ao ciclo de 0,6 Hz — não há um evento distinto
  em que as bolas subam e apertem fora do ritmo do vaivém, nem
  encolhimento mensurável. A medição da borda inferior fica
  contaminada pela legenda a partir de f78 (o texto branco entra na
  faixa de medição); a largura em y=300 (acima da legenda) confirma o
  padrão até o fim do clipe.

#### 2.27.3 A peça não pulsa; não há fluido

- **[FATO]** A haste **não tem pulso próprio**: as medidas de diâmetro
  variam com a fase do vaivém (a haste + as bolas passam pelas colunas
  de medição), sem um ritmo de espessamento independente do ciclo de
  0,6 Hz. Não há espessamento rítmico rápido (throbbing) em nenhum
  trecho.
- **[FATO]** **Não há evento de fluido:** a fração de branco na caixa
  de contato oscila 0,016-0,042 travada ao ciclo, sem pico e sem onset
  em nenhum quadro. O branco na haste é o brilho especular (presente
  desde o quadro 1), não fluido. V27 é o segundo vídeo do conjunto sem
  evento de fluido (após o V2).

#### 2.27.4 Legendas em espanhol

- **[FATO]** Duas legendas em espanhol na parte inferior do quadro:
  linha 1 **"Esta silla tiene un bulto enorme."** de f78 (t=3,25 s)
  até ~f157; linha 2 **"Es imposible sentarme en ti así."** de f158
  (t≈6,6 s) até o fim. São legendas do vídeo (não são diálogo da
  personagem para a ROSE — ver §2.27.5).

#### 2.27.5 Câmera e encenação

- **[FATO]** Câmera fixa, traseira em POV, plano médio, o clipe inteiro:
  sem corte, pan, zoom, tilt ou fade. Animação a 24 fps cheios (sem
  concentração ímpar/par nos diffs). As nádegas se movem juntas com o
  vaivém (sem alternância, como V5/V15/V23).

#### 2.27.6 O que isto acrescenta à ROSE

- **[FATO] As bolas balançam com o vaivém (0,6 Hz):** descem ~31 px na
  retirada e sobem na inserção, travadas ao ciclo. Para a ROSE, isto
  define que as bolas têm um movimento próprio acoplado ao vaivém — não
  ficam paradas — e que a amplitude do balanço é ~31 px (na escala
  deste enquadramento). **Isto NÃO é uma contração de clímax:** não há
  evento de fluido nem contração distinta no V27 — o balanço é o regime
  estacionário do vaivém.
- **[FATO] A peça não pulsa:** nem a haste do V27 nem a do V26 mostram
  espessamento rítmico. O "pulso" do pênis no clímax, como evento
  visível de espessamento, **não se confirma em V26–V28** (ver a nota
  transversal em §1.4.1). O que existe é o vaivém (V27) e o crescimento
  do fluido (V26, V28).
- **[FATO] Verificação no Blender 4.0.2 (2026-12-08) — o que o modelo
  facilita:** o rig da peça (`RIG-Armature.001`, 15 ossos) **tem o osso
  dedicado `balls.bone`** e as bolas fazem parte da malha do pênis
  (`penis.001` / `penis.comdom`) com vertex group `balls.bone` (e o
  vertex group `tight`) — animar esse osso (subir/encolher) contrai as
  bolas, e isso transfere para o Godot como osso animável. **O pulso
  NÃO é facilitado diretamente:** não há shape key de pulso nem osso
  dedicado a pulso; a haste tem 3 ossos de deformação (`DEF-Bone`,
  `DEF-Bone.001`, `DEF-Bone.002`) que dobram a haste, e a malha tem
  modificador **WAVE** (onda viajante — o mais próximo de um pulso no
  modelo), mas modificador do Blender **não transfere para o Godot**
  (seria perdido ou viraria forma estática na exportação). No Godot, o
  pulso teria de ser feito animando os 3 ossos DEF (escala rítmica) ou
  por código. Nenhuma shape key em nenhuma malha do pênis. As malhas
  `.glare` só seguem os ossos DEF (sem `balls.bone` nem WAVE). A malha
  `penis` sem pai é cópia estática/não rigada — a rigada a usar é
  `penis.001` (ou `penis.comdom`).
- **Não é referência de:** fluido (não há evento), pulso da peça (não
  há), contração de clímax das bolas (não há evento distinto).

#### 2.27.7 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V27-C1 | Vaivém 0,6 Hz, loop de 40 quadros | Inserção total (extensão da haste na coluna x=430: 73-83 px) em f1, f41, f81, f121, f161; retirada total (0) em f10-11, f25-30, f50-51, f65-70, f90-91, f105-110, f130-131, f145-151; período 40 quadros (1,67 s) | Extensão vertical de creme na coluna x=430, a 24 fps |
| V27-C2 | Ciclo repete quase perfeito | \|f1-f41\| = 4,35; \|f41-f81\| = 5,88; \|f81-f121\| = 3,45; \|f121-f161\| = 3,61; arquivo não é loop fechado (\|f1-f162\| = 10,26) | MAD entre quadros separados por 40 |
| V27-C3 | Bolas descem na retirada, sobem na inserção | Borda inferior das bolas: y≈328 (inserção) → y≈359 (retirada, cortada pela borda do quadro), ~31 px ou mais; descida ~13 quadros, subida ~10 quadros, embaixo ~17 quadros por ciclo | Borda inferior de creme em x 380-460 (antes de f78; depois, a legenda contamina) |
| V27-C4 | Largura das bolas oscila com o ciclo | Largura de creme na linha y=300: 69 px na inserção total, 34-35 px na retirada, período 40 quadros — a largura aparente muda porque as bolas descem, não porque encolhem | Largura de creme na linha y=300 |
| V27-C5 | Sem contração própria das bolas | Nenhum evento distinto de subida/aperto fora do ritmo do vaivém; nenhum encolhimento mensurável; o movimento é um balanço suave travado ao ciclo de 0,6 Hz | Séries de borda inferior e largura por quadro |
| V27-C6 | Haste sem pulso | Sem espessamento rítmico independente do vaivém em nenhum trecho; as medidas de diâmetro variam só com a fase do ciclo | Diâmetro da haste nas colunas x=480/520 por quadro |
| V27-C7 | Sem fluido | Fração de branco na caixa de contato oscila 0,016-0,042 travada ao ciclo, sem pico nem onset; o branco na haste é brilho especular desde o quadro 1 | Fração de branco na caixa de contato por quadro |
| V27-C8 | Legendas em espanhol | Linha 1 "Esta silla tiene un bulto enorme." de f78 (t=3,25 s) a ~f157; linha 2 "Es imposible sentarme en ti así." de f158 (t≈6,6 s) ao fim | Fração de branco na faixa inferior y 335-355 |

---

### 2.28 V28 — Oral no carro, fluido em três ondas (referência de fluido em ondas e de cenário)

**Arquivo:** `ad/ade0d95f8b864e620059f82d94eb33dffe106797ab78ae273aed28da4cc8cad6.mp4`
· **Duração:** 6,83 s (164 quadros) · **Resolução:** 368×368 @ 24 fps
(quadrado) · **Áudio:** nenhum (só trilha de vídeo, h264 — um único
stream) · **Cenário:** interior de um carro (bancos, volante, painel) ·
**Câmera:** fixa o clipe inteiro, frontal em POV, plano médio (o rosto e
o peito dela). Sem marca d'água visível nos quadros amostrados; criador
**[NÃO OBSERVÁVEL]** (não identificado — não estimar).

**Correção ao preview da tarefa:** o preview descrevia este vídeo como
o V27 — **é o V28**. O V27 é a traseira (§2.27).

**Referência para: o fluido em três ondas.** A personagem: loira de
chifres e boné rosa, mechas verde/azul no cabelo, olhos verdes, seios
grandes, no banco do carro. O estilo é **toon 3D** (mesma família do
V5/V15). A peça **não é visível no quadro** — só os filetes de fluido
saindo da boca dela; o parceiro está fora de quadro.

#### 2.28.1 Estrutura — assentamento, depois fluido em ondas

- **[FATO]** Os quadros 1-20 (0-0,83 s) são um **assentamento**: os diffs
  decaem de ~10,7 para ~1,5 — a cabeça/cabelo dela se acomoda, a boca
  passa de fechada a levemente aberta. Não há ciclo estacionário no
  clipe.
- **[FATO]** O fluido vem em **três ondas**: onset ~f57 (t≈2,4 s — a
  fração de branco na caixa do peito sai da linha de base ~0,0016).
  **Onda 1** f57-80 (pico ~0,0205, filetes chegando a y≈220);
  **recesso parcial** f81-101 (~0,0136 — os filetes afinam);
  **onda 2** f102-108 (pico 0,0323); **platô** ~0,028-0,033 (f109-139);
  **onda 3** f140-147 (pico 0,0389); **platô** ~0,036 até o fim
  (f164). Cada onda soma mais fluido que a anterior (0,0205 → 0,0323 →
  0,0389).
- **[FATO]** Os filetes saem da boca e descem pelo peito; o fundo deles
  chega a y≈220 em f73 e fica por ali — depois disso os filetes
  **engrossam** em vez de alongar. Não há jato aéreo, arco balístico
  nem gotas em voo — o fluido escorre/deposita a partir da boca.

#### 2.28.2 A peça não é visível; não há pulso observável

- **[FATO]** A peça **não aparece em nenhum quadro amostrado** — só os
  filetes de fluido saindo da boca. Não há testículos visíveis. O pulso
  da peça e a contração das bolas são **[NÃO OBSERVÁVEIS]** aqui.
- **[FATO]** A peça está **ENGAJADA por contexto** no onset (os filetes
  saem da boca dela, em oral) — a peça em si não é visível, então o
  estado é inferido pelo ponto de origem do fluido, não visto
  diretamente. Oitavo caso oral com fluido; **sem componente aérea**
  (§1.4.1: 3 de 8 orais com componente aérea).

#### 2.28.3 Reação — sem mudança no onset

- **[FATO]** Não há "reação ao fluido": olhos abertos/semicerrados e
  leve sorriso antes, durante e depois do onset; a expressão não muda
  no onset. (Em f140 os olhos estão mais fechados, mas isso é parte da
  progressão do clipe, não um salto no onset.)

#### 2.28.4 Câmera e encenação

- **[FATO]** Câmera fixa, frontal em POV, plano médio, o clipe inteiro:
  sem corte, pan, zoom, tilt ou fade. Animação a 24 fps cheios (sem
  concentração ímpar/par nos diffs). Não é um loop (|f1-f164| = 18,52).
  Primeiro cenário de carro do conjunto — referência de cenário fechado
  (o interior do carro é totalmente legível: bancos, volante, painel).

#### 2.28.5 O que isto acrescenta à ROSE

- **[FATO] Fluido em ondas:** o fluido oral pode vir em ondas sucessivas
  (três, aqui), cada uma somando mais fluido, com recessos parciais
  entre elas — não é um único crescimento monotônico (V26) nem um jato
  em pulsos (V3). Para a ROSE, isto define um terceiro regime de
  entrega do fluido oral: ondas com recesso parcial.
- **[FATO] Os filetes engrossam em vez de alongar:** depois de chegarem
  ao peito (~y220), os filetes param de descer e engrossam. Para a
  ROSE, isto define que o fluido depositado tem um alcance (até o
  peito) e depois acumula em espessura — relevante para o jato líquido
  (o depósito tem comprimento máximo e crescimento em espessura).
- **[FATO] Cenário de carro:** o interior do carro é o segundo cenário
  totalmente legível do conjunto (após o quarto do V15) — referência de
  cenário fechado para o trabalho de quarto/ambiente.
- **Não é referência de:** pulso da peça (não observável), contração
  das bolas (não observável), vaivém (não há ciclo).

#### 2.28.6 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V28-C1 | Assentamento inicial, sem ciclo | Diffs decaem ~10,7 → ~1,5 nos quadros 1-20; sem ciclo estacionário no clipe | Diffs quadro a quadro a 24 fps |
| V28-C2 | Fluido em três ondas | Onset ~f57 (t≈2,4 s); onda 1 f57-80 (pico ~0,0205); recesso f81-101 (~0,0136); onda 2 f102-108 (pico 0,0323); platô ~0,028-0,033; onda 3 f140-147 (pico 0,0389); platô ~0,036 ao fim | Fração de branco (R,G,B > 225) na caixa do peito por quadro |
| V28-C3 | Filetes engrossam, não alongam | Fundo dos filetes chega a y≈220 em f73 e fica por ali; depois disso os filetes engrossam | Fundo dos filetes brancos na faixa x 150-250 |
| V28-C4 | Peça engajada por contexto, não visível | Filetes saem da boca em oral; a peça não aparece em nenhum quadro amostrado; sem testículos visíveis; pulso e contração das bolas [NÃO OBSERVÁVEIS] | Quadros 1, 20, 57, 80, 104, 140, 164 |
| V28-C5 | Sem jato aéreo | Sem jato, arco balístico ou gotas em voo — só filetes/correntes escorrendo da boca pelo peito | Quadros 57-164 |
| V28-C6 | Sem reação ao fluido | Olhos abertos/semicerrados, leve sorriso antes, durante e depois do onset; expressão não muda no onset | Quadros 46, 57, 80, 104, 140 |
| V28-C7 | Cenário de carro legível | Interior de carro (bancos, volante, painel) totalmente legível, câmera fixa o clipe inteiro, sem corte | Quadro 1 |
| V28-C8 | Não é loop; 24 fps cheios | \|f1-f164\| = 18,52; sem concentração ímpar/par nos diffs; 368×368 quadrado | \|f1-fN\| e paridade dos diffs |

### 2.29 V29 — Traseira debruçada na mesa, nádegas abrindo e fechando (referência de abertura/fechamento das bandas)

**Arquivo:** `b1/b1dbcb3ed10323ee9dd14c7a93034176bce10a74353840522ff46d0518d25aa4.mp4` (628.824 bytes, 6,92 s, 368×368@24, sem áudio). Toon 3D. Enviado por Lucas em 2026-12-08 22:44 como referência exata da abertura/fechamento das nádegas. Quadros em `reference-frames/v29/` (28 quadros a 4 fps).

**Cena:** escritório (mesa, monitor, janela com céu/nuvens, planta). Personagem de cabelo longo escuro, olhos vermelhos, camisa branca, debruçada na mesa, vista traseira. A mão direita dela repousa no quadril/nádega. A peça está visível no canto inferior direito, retirada (fora), com uma gota branca.

#### 2.29.1 A abertura/fechamento — as bandas se afastam lateralmente, não afundam

- **Aberta (t≈0,00 s e t≈5,00 s):** as bandas se afastam lateralmente — cada nádega inteira se desloca para fora — a fenda alarga e a abertura fica exposta. Abertura simétrica (as duas bandas movem igual).
- **Fechada (t≈1,50 s e t≈3,25 s):** as bandas se juntam, a fenda vira uma linha fina, a abertura some.
- **O movimento é de afastamento lateral da massa inteira da nádega, não de afundamento localizado.** Não há cratera nem depressão onde algo encosta — as bandas são lisas e arredondadas o tempo todo, abertas ou fechadas. A fenda alarga e estreita de forma suave.
- **A abertura/fechamento é rítmica e lenta:** aberta em t≈0 e t≈5,0 s, fechada em t≈1,5–3,25 s — período da ordem de ~5 s (~0,2 Hz, estimativa grosseira a 4 fps). A peça está retirada (fora) e as bandas mesmo assim abrem e fecham — o movimento não é dirigido só pela peça estar dentro.
- **O que isto corrige na ROSE:** o `61cda5f`/`a140165` afundava a nádega onde a peça encostava (cratera) em vez de abrir caminho; e a cratera aparecia na retirada. O V29 mostra o comportamento certo: **as bandas se afastam lateralmente e abrem um caminho, e voltam a se juntar — sem cratera em nenhum momento.**

#### 2.29.2 O que isto acrescenta à ROSE

- Referência direta do F5 (abrir/fechar os lados do quadril) e da abertura pela penetração: afastamento lateral simétrico das bandas inteiras, proporcional à abertura, sem afundamento.
- Critério de acerto: se o resultado for um afundamento localizado, está errado — tem de ser abertura de caminho.

#### 2.29.3 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V29-C1 | Bandas abrem e fecham ritmicamente | Abertas em t≈0 e t≈5,0 s; fechadas em t≈1,5–3,25 s | Quadros a 4 fps (`reference-frames/v29/frame_001, 007, 014, 021`) |
| V29-C2 | Abertura é afastamento lateral, não afundamento | Cada nádega inteira se desloca para fora; fenda alarga; sem cratera nem depressão localizada em nenhum quadro | Quadros 001, 007, 014, 021 |
| V29-C3 | Abertura simétrica | As duas bandas movem igual; a fenda fica centrada | Quadros 001, 021 |
| V29-C4 | Peça retirada, bandas mesmo assim abrem/fecham | Peça visível fora (canto inferior direito) com gota branca; o movimento das bandas não depende da peça estar dentro | Quadros 001, 007, 014, 021 |

---
### 2.30 V30 — Vídeo completo da Hibana (@Code_Arct): a referência principal (5 atos)

**Arquivo:** `11/11fa7664a202d6e00f68037b9eca49fca2e927ff5c880b3ddaf90a39013f7ec9.mp4` (17.865.829 bytes, 99,94 s, 1280×720@24, com áudio — áudio fora do escopo). Toon 2D. Marca `@Code_Arct` no canto superior direito — mesmo criador do V26/V27. Enviado por Lucas em 2026-12-09 22:31 como o vídeo completo da personagem que estamos usando agora. **É a referência principal da Hibana e o objetivo máximo de todos os agentes** (Lucas, 2026-12-09 22:34): mostra exatamente os renders que estamos usando. Quadros em `reference_frames/hibana_code_arct_main/` (100 quadros a 1 fps, `f_001`–`f_100`, ≈1 quadro por segundo — os tempos citados têm incerteza <1 s; + 556 quadros densos nos momentos-chave + 7 pranchas de contato). Cortes de ato por detecção de cena (exatos): **14,375 s; 34,458 s; 61,083 s; 79,083 s**.

#### 2.30.1 A personagem (o desenho)

- **Cabelo:** longo, ondulado, lilás/rosa claro, passando dos ombros; cai sobre o ombro e as costas no ato 1 e emoldura o rosto no ato 3. Mechas grossas, sem franja cobrindo os olhos.
- **Rosto:** redondo, nariz pequeno, boca pequena. **Olhos grandes, azul-ciano vivo, com brilhos brancos em forma de flor/estrela e cílios superiores longos e escuros.** Sobrancelhas finas e escuras. No ato 1 ela sorri (dentes à mostra, expressão travessa); no ato 3 os olhos ficam semicerrados, olhando para cima/para a câmera.
- **Pele:** morena (tom médio-escuro), lisa, com sombreado cel suave e manchas redondas de brilho claro nas nádegas e nos seios.
- **Uniforme:** blusa escura (azul-marinho/preto) de mangas longas, estilo Fire Force, com **duas listras azul-claras (ciano) + branca nas mangas e na cintura/barra**. No ato 1 a blusa está vestida e a calcinha branca cobre as nádegas; nos atos 2/4 a calcinha está afastada (nádegas nuas); nos atos 3–5 a blusa está **aberta no peito (seios nus) mas as mangas continuam nos braços** — a parte de cima abre na frente, não some.
- **Seios:** grandes, nus nos atos 3–5, redondos, com **auréolas/mamilos rosa grandes e proeminentes**.
- **Nádegas:** grandes, redondas e cheias, lisas, com **fenda estreita** (`f_077`) — a referência de redondeza contra o defeito das nádegas quadradas do Godot. No close traseiro (ato 4) elas preenchem os **2/3 inferiores do quadro**.
- **O masculino:** nunca aparece de corpo inteiro. Só partes: uniforme escuro do mesmo estilo (com cinto/tira marrom e fivela no ato 3), pernas/quadril uniformizados no ato 4, e só a peça no ato 5. É POV — o parceiro é um corpo parcial, não um personagem em quadro.

#### 2.30.2 Os cinco atos (mapa)

| Ato | Tempo | O que é | Enquadramento | Mapeia (Menu V2) |
|---|---|---|---|---|
| 1 | 0–14,375 s | Traseira curvada na cadeira, olhar para trás | Plano médio, traseira 3/4, rosto no alto à direita | `ass` (olhar); `base` (desenho) |
| 2 | 14,375–34,458 s | Vaginal por trás, ângulo lateral, **0,62 Hz** | Médio-feito, traseira lateral, nádegas + peça | `ride`, `boner` (ritmo 0,6 Hz) |
| 3 | 34,458–61,083 s | Oral, close do rosto, **1,33 Hz**, cabeça para + fluido | Close frontal 3/4 do rosto | `blow` |
| 4 | 61,083–79,083 s | Vaginal por trás, close, **1,20 Hz** | Close traseiro, nádegas nos 2/3 inferiores | `ass` (enquadramento/redondeza) |
| 5 | 79,083–99,94 s | Mãos na peça com os seios + fluido | Médio-feito frontal do torso | (sem pose — futura pose de titjob); `cum` (fluido no peito) |

#### 2.30.3 Ato 1 — traseira curvada na cadeira, olhar para trás (0–14,375 s)

- Ela está **debruçada sobre uma cadeira/mesa, de costas para a câmera, com o rosto virado para trás olhando para a câmera** — e segura esse olhar o ato inteiro, sorrindo. Não é um relance: é uma pose de olhar para trás **mantida** por ~14 s.
- **O olhar:** rosto em 3/4, os dois olhos visíveis, cabeça e ombros no alto do quadro, câmera na altura do rosto — a forma que o botão "Olhar" do Menu V2 reproduz (manual, segurado, por decisão do Lucas em 2026-12-09 22:45; o ciclo automático de 4 s a cada 20 s foi removido). A diferença para o V15: aqui o olhar é **segurado e sorrindo**, não um relance com troca de expressão.
- **Cenário:** quarto/sala com janelas (luz do dia), cadeira/mesa, paredes claras — um quarto vivido, como o V15. Legenda (ES): "A partir de ahora, tendrás el privilegio de ser mi nueva silla."
- **Sem peça visível, sem ciclo de movimento:** ela segura a pose debruçada, com leve balanço; a câmera aproxima devagar. É abertura/apresentação, não ação.
- **O que isto corrige na ROSE:** o olhar para trás é uma pose **mantida** (cabeça virada + sorriso), não só um corte de câmera. O corte de câmera (N2) reproduz o enquadramento; a variante em pose (~135°, cabeça+tronco) continua sendo trabalho futuro, Blender-first.

#### 2.30.4 Ato 2 — vaginal por trás, ângulo lateral, 0,62 Hz (14,375–34,458 s)

- Ela está de quatro/debruçada, a peça engajada, em **vaivém lento e constante**. Câmera médio-fechada, traseira lateral (3/4), nádegas + peça no quadro, piso de ladrilhos laranja.
- **Ritmo medido: 0,62 Hz** (autocorrelação 1,625 s; picos a ~1,6 s; 6 ciclos na janela t=20–30 s @ 8 fps, `dense_act2`). É o mesmo 0,6 Hz do V27 — e o mesmo 0,6 Hz dos ciclos de `ride`/`boner`/`ass` no .blend.
- A peça é branca/creme, visível abaixo/atrás, entrando e saindo; as nádegas deslocam-se levemente com o vaivém (rolamento, não alternância). **Sem fluido neste ato** — a peça está limpa/seca.
- Legendas (ES): "Esta silla tiene un bulto enorme." / "Es imposible sentarme en ti así." / "Voy a tener que castigarte por esto."
- **O que isto acrescenta à ROSE:** confirma o 0,6 Hz como o ritmo traseiro lento da Hibana (o mesmo do V27, agora na própria personagem) — o regime que `ride`/`boner`/`ass` já usam.

#### 2.30.5 Ato 3 — oral, close do rosto, 1,33 Hz, cabeça para + fluido (34,458–61,083 s)

- **Close frontal 3/4 do rosto** o ato inteiro: a cabeça dela, os ombros e o peito no quadro; a peça na boca; o torso/cinto uniformizado dele atrás dela. Os seios nus (blusa aberta), as mãos dela **ao lado do corpo (sobre as coxas/quadril), NÃO na peça** — a peça está na boca, posicionada por ele.
- **Ritmo medido: 1,33 Hz** (autocorrelação 0,75 s; picos a ~0,67–0,75 s; janela t=45–55 s @ 12 fps, `dense12_oral`). É o balanço da cabeça (a peça entra e sai da boca). É mais rápido que o oral do V3 (~0,5 Hz) e do V24 (~0,48 Hz) — o oral da Hibana tem seu próprio ritmo.
- **A cabeça desacelera e PARA:** os períodos entre picos alongam no fim da janela (0,67 → 0,75 → 0,92 → 1,0 s) e a cabeça está parada por t≈55 s — **~1,5 s antes do fluido**. É o mesmo padrão do V26 (cabeça para antes do fluido), aqui com ~1,5 s em vez de ~4,0 s.
- **Fluido (evento 1):** primeiro filete visível no canto da boca em **t≈56,0–56,5 s**; vira um fio branco contínuo descendo pela peça em **t≈57–58 s**; escorre e goteja da ponta até o corte em 61,083 s. **Um único evento crescente** (não ondas), escorrendo para baixo por gravidade, **sem jato aéreo e sem pulso da haste**. A expressão dela **não muda** no onset (mesmos olhos semicerrados, mesmo olhar) — confirma "sem reação ao fluido".
- Legenda (ES): "No creas que tu enorme pene me intimida."
- **O que isto acrescenta à ROSE:** o oral da Hibana é 1,33 Hz com parada da cabeça antes do fluido (não 0,5 Hz); o fluido oral é um fio crescente por gravidade, não jato. É a referência direta do `blow` (ritmo + parada + fluido).

#### 2.30.6 Ato 4 — vaginal por trás, close, 1,20 Hz (61,083–79,083 s)

- **Close traseiro:** as nádegas preenchem os 2/3 inferiores do quadro, a peça entrando/saindo verticalmente no centro. Parede de tijolos + armário metálico ao fundo. É o enquadramento de close traseiro que a validação do N2 (O1) apontou como alvo (no V15 as nádegas também preenchem os 2/3 inferiores).
- **Ritmo medido: 1,20 Hz** (autocorrelação 0,833 s; picos a ~0,75–1,0 s; janela t=65–75 s @ 12 fps, `dense12_act4`). É o **dobro** do ato 2 (0,62 Hz) — o ritmo traseiro **escala** entre os atos: lento no ato 2, rápido no ato 4. É o mesmo ~1,2 Hz do V15 (traseira em POV).
- **Fluido (evento 2):** fluido branco visível na peça e na abertura **desde o início do ato** — a peça chega molhada do ato oral (o fluido do evento 1 persiste através do corte) — e persiste com gotejamento o ato inteiro. Não é um novo jato: é resíduo/estado, depositado, escorrendo por gravidade.
- As nádegas movem-se juntas com o vaivém (rolamento/squash, sem alternância literal — confirma V5/V15). A fenda é uma linha fina; as bandas não abrem em cratera (confirma V29).
- Legendas (ES): "Más te vale contenerse." / "Aún estoy lejos de estar satisfecha."
- **O que isto acrescenta à ROSE:** o ritmo traseiro tem dois regimes na mesma personagem (0,62 Hz e 1,20 Hz) — o ritmo é por ato, não por zona. O close traseiro (nádegas nos 2/3 inferiores, redondas, fenda fina) é o alvo de enquadramento e de forma para o `ass`.

#### 2.30.7 Ato 5 — mãos na peça com os seios + fluido (79,083–99,94 s)

- **Médio-fechado frontal do torso:** os seios nus dela no centro do quadro, a peça **vertical entre os seios**, e **as duas mãos dela segurando a peça** — a mão direita e a esquerda juntas, dedos enrolados na haste, bombeando devagar e de forma constante. É a pegada de duas mãos mais clara do conjunto (o V21 é uma mão, frouxa; aqui são duas mãos, firmes, entre os seios). O prepúcio/glande rosa para cima, entre os seios; as mangas do uniforme continuam nos braços; uma perna/pé nu aparece na borda (ela está sentada/ajoelhada). Piso laranja.
- **Fluido (evento 3):** primeiro filete fino em **t≈89,75 s** (da ponta da peça, descendo sobre o peito); vira **dois filetes** sobre o peito/seios em **t≈91 s**; depois filetes grossos e gotejamento cobrindo peito, seios e barriga, escorrendo para baixo por gravidade até o fade-out em t≈98–99,9 s. **Um único evento crescente** (não ondas), sem jato aéreo, sem pulso da peça.
- O vídeo termina com **fade para o preto** (t≈98–99,9 s). Legendas (ES): "Qué cálido." / "De ahora en adelante, será mejor que te pongas duro más seguido mientras me siento sobre ti."
- **O que isto acrescenta à ROSE:** é o único titjob da Hibana — e **não há pose de titjob no Menu V2** (as 7 poses são `base`, `ride`, `blow`, `amazon`, `ass`, `boner`, `cum`). O ato 5 é referência de **pose futura** (titjob Blender-first) e da **pegada de duas mãos** (o trabalho de pegada oral/mão na peça). O fluido no peito é a referência do `cum` quando o fluido cai sobre ela (não só dentro).

#### 2.30.8 O fluido — três eventos, um por ato (gramática)

| Evento | Ato / zona | Início | Forma | Fim |
|---|---|---|---|---|
| 1 | Ato 3 / oral | t≈56,0–56,5 s (filete no canto da boca) | Fio branco contínuo descendo pela peça, gotejando da ponta | Corte em 61,083 s |
| 2 | Ato 4 / traseira | Já presente no início do ato (peça molhada do oral) | Depositado na peça/abertura, gotejamento, persiste | Corte em 79,083 s |
| 3 | Ato 5 / peito | t≈89,75 s (filete fino) → dois filetes t≈91 s | Filetes grossos sobre peito/seios/barriga, escorrendo para baixo | Fade-out t≈98–99,9 s |

- **Todos os três são um único evento crescente por ato** (não ondas discretas), branco e espesso, **escorrendo para baixo por gravidade, sem jato aéreo e sem pulso da peça**. A haste não pulsa em nenhum evento (a peça mantém o mesmo diâmetro; só o fluido aparece e cresce).
- **O fluido persiste através de um corte** (evento 1 → evento 2: a peça continua molhada no ato seguinte) — fluido como **estado**, não como evento de um quadro só (confirma V5: fluido como estado do loop).
- **O V30 NÃO mostra três ondas.** O `cum` do .blend tem o fluido em três ondas (779–796, 800–820, 820–839) e o V28 também. No V30 cada ato tem um único evento crescente. As três ondas continuam vindo do V28/.blend, não do V30 — registrado aqui para não atribuir ao V30 o que ele não mostra.
- **Sem reação ao fluido:** a expressão dela não muda em nenhum dos três onsets (confirma §1.4.1).

#### 2.30.9 As mãos dela

- **Ato 3 (oral):** as mãos ficam ao lado do corpo (sobre as coxas/quadril), **fora da peça**. A peça está na boca, posicionada por ele.
- **Ato 5 (titjob):** **as duas mãos na peça, entre os seios**, dedos enrolados na haste, juntas, bombeando devagar. É a referência de pegada de duas mãos do conjunto.
- **Atos 1, 2, 4:** as mãos não são o foco — no ato 1 estão fora do quadro/sobre a cadeira; no ato 4 uma mão aparece apoiada na perna/quadril dele (`f_077`, canto superior direito).
- **O que isto acrescenta à ROSE:** a mão dela na peça é **por ato** (fora na oral, duas mãos no titjob) — não há uma única "pegada" para todas as poses. O trabalho de mão na peça (oral) usa o V21 (uma mão, frouxa) e o V7; o titjob usa o ato 5 (duas mãos).

#### 2.30.10 Mapeamento às 7 poses do Menu V2

| Pose | O que o V30 governa | Fonte |
|---|---|---|
| **base** | O desenho da personagem (cabelo, rosto, olhos, pele, uniforme) — a referência do modelo | §2.30.1 |
| **ride** | Ritmo 0,6 Hz | Ato 2 (0,62 Hz, §2.30.4) |
| **blow** | Oral 1,33 Hz, cabeça para ~1,5 s antes do fluido, fluido em fio crescente por gravidade, sem pulso, sem reação | Ato 3 (§2.30.5) |
| **amazon** | Ritmo vaginal 1,2 Hz | Ato 4 (1,20 Hz, §2.30.6) |
| **ass** | Close traseiro (nádegas nos 2/3 inferiores, redondas, fenda fina); olhar para trás segurado; ritmo 0,62 Hz | Ato 4 (§2.30.6); ato 1 (§2.30.3); ato 2 (§2.30.4) |
| **boner** | Ritmo 0,6 Hz; gramática traseira (nunca jato aéreo) | Ato 2 (0,62 Hz, §2.30.4) |
| **cum** | Fluido sobre ela (peito/seios/barriga, crescendo por gravidade); fluido como estado que persiste | Ato 5 (§2.30.7); §2.30.8 |
| *(sem pose)* | **Titjob (duas mãos na peça entre os seios) — pose futura, Blender-first** | Ato 5 (§2.30.7) |

#### 2.30.11 O que isto acrescenta à ROSE

- **É a referência principal porque é a própria personagem, completa, em 5 atos:** desenho, dois ritmos traseiros (0,62 e 1,20 Hz), oral 1,33 Hz com parada da cabeça, três eventos de fluido (todos crescentes, por gravidade, sem jato e sem pulso), pegada de duas mãos, redondeza das nádegas e olhar para trás segurado. Nenhum outro vídeo cobre tanto da Hibana de uma vez.
- **O ritmo escala entre os atos:** traseiro 0,62 Hz (ato 2) → oral 1,33 Hz (ato 3) → traseiro 1,20 Hz (ato 4). O ritmo é por ato, não por zona — um mesmo par (traseira) tem dois ritmos no mesmo vídeo.
- **A cabeça para antes do fluido** (ato 3, ~1,5 s antes) — confirma o padrão do V26 na própria Hibana.
- **O fluido é estado e atravessa cortes** (oral → traseira, a peça continua molhada).
- **Achados negativos (não inventar):** sem pulso da peça em nenhum evento de fluido; sem contração das bolas (as bolas não são visíveis em nenhum ato — o masculino nunca aparece inteiro); sem reação ao fluido em nenhum onset; sem alternância literal das nádegas; sem jato aéreo em nenhum ato; sem três ondas (cada ato tem um único evento crescente).
- **Lacuna honesta:** o V30 não tem plano ereto/parado de corpo inteiro (a `base` não tem ato próprio — o desenho vem dos closes); não tem vaginal supina nem oral de bruços (essas continuam sendo V22/V21, poses futuras); não tem titjob no Menu V2 (ato 5 é pose futura).

#### 2.30.12 Critérios verificáveis

| # | Comportamento | Critério | Tolerância / método |
|---|---|---|---|
| V30-C1 | Cinco atos, cortes exatos | Cortes em 14,375 s; 34,458 s; 61,083 s; 79,083 s | Detecção de cena (threshold 0,20–0,35); quadros `f_014`/`f_015`, `f_034`/`f_035`, `f_061`/`f_062`, `f_079`/`f_080` |
| V30-C2 | Ato 2: vaivém traseiro 0,62 Hz | Autocorrelação 1,625 s; picos a ~1,6 s; 6 ciclos em t=20–30 s | `dense_act2` (80 quadros @ 8 fps); `measure_v30_rhythm2.py` |
| V30-C3 | Ato 4: vaivém traseiro 1,20 Hz | Autocorrelação 0,833 s; picos a ~0,75–1,0 s; t=65–75 s | `dense12_act4` (120 quadros @ 12 fps); `measure_v30_rhythm3.py` |
| V30-C4 | Ato 3: balanço oral 1,33 Hz, cabeça para | Autocorrelação 0,75 s; picos a ~0,67–0,75 s; períodos alongam (0,92–1,0 s) e a cabeça para por t≈55 s | `dense12_oral` (120 quadros @ 12 fps); `measure_v30_rhythm3.py` |
| V30-C5 | Fluido oral: onset e forma | Primeiro filete t≈56,0–56,5 s; fio contínuo t≈57–58 s; um evento crescente, por gravidade, sem jato e sem pulso | `dense_fluid_oral` (28 quadros @ 4 fps, 55–62 s) |
| V30-C6 | Fluido no peito: onset e forma | Primeiro filete t≈89,75 s; dois filetes t≈91 s; filetes grossos até o fade-out t≈98–99,9 s; um evento crescente, por gravidade | `dense_fluid_titjob` (48 quadros @ 4 fps, 88–99,9 s) |
| V30-C7 | Pegada de duas mãos no titjob | As duas mãos na peça entre os seios, dedos enrolados na haste, juntas | `f_080`; `sheet_B` |
| V30-C8 | Nádegas redondas, close traseiro | Redondas e cheias, fenda estreita, preenchem os 2/3 inferiores no close traseiro | `f_077`; `sheet_dense_act4` |
| V30-C9 | Olhar para trás segurado | Rosto em 3/4, os dois olhos, sorrindo, segurado o ato 1 inteiro (0–14,4 s) | `f_001`; `sheet_A` |
| V30-C10 | Achados negativos | Sem pulso da peça, sem contração das bolas, sem reação ao fluido, sem alternância das nádegas, sem jato aéreo, sem três ondas | Todos os atos; `dense_*` |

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
- V6-C: dois eventos (C1 ~272–290 s, limpeza completa ~288–290 s; C3
  ~324,0–335,3 s) com limpeza no meio (C2 limpo, contato contínuo).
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
(V7); dois tapas na nádega + mão no espelho (V8, contatos 18,25 e 19,71 s); dedo levantado → repouso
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
(V8, s 0–6); texto de interface que muda de estado com o dissolve (V8:
"LIVE P.M 5:00" → "REFRESH A.M 3:00 For In35" [CORREÇÃO 2026-12-07]).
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
| V13 — traseira em close; retirada ~18–20 s → filetes na haste retirada ~20,5 s (depositado, sem aéreo) | R4 | `adult_interaction.gd` (estados: retirada, fluido, resíduo) | — |
| V14 — peito com blusa vinho; balanço ~1,75 Hz; tecido justo com lag zero + decote que estica + pingente pendular | S2i follow-up (sandbox) → R5/R6 | Mecanismo genérico de roupa (sandbox); `cloth/xpbd.gd` como referência de comportamento (sem mudança de código por este vídeo) | Roupa (S2i follow-up) |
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
| G1 | Qualquer conteúdo de áudio (vocalizações, falas, música, sincronia som↔movimento) | Trilhas AAC existem em 13 dos 28 vídeos e não foram ouvidas (V4, V11, V16, V17, V18, V19, V20, V21, V22, V23, V24, V25, V26, V27 e V28 não têm áudio — fato) | Análise da trilha separada: onsets vocais alinhados às linhas do tempo visuais deste documento. **Maior lacuna restante** |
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
| G19 | Se a mão de V8 (s 18) é dela (reflexo) ou de outra pessoa | **Resolvido (2026-12-07, segunda passada a 24 fps):** é a mão do parceiro (POV) — dois tapas na nádega (contatos 18,25–18,29 s e 19,71–19,75 s); o tom bronzeado/escuro difere da pele pálida dela; a mão no espelho é a mesma mão se afastando. Detalhes em §2.8.10 | — |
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
8. **V8, mão de s 18:** [SUPERSEDED 2026-12-07 — ver §2.8.10] a mão TOCA o quadril: são dois tapas do parceiro (POV) na nádega (contatos 18,25–18,29 s e 19,71–19,75 s); a mão no espelho é a mesma mão se afastando. A leitura anterior era um artefato da amostragem de 1 fps.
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
24. **Reação da peça na ejaculação (2026-12-04):** em nenhum dos 9 vídeos originais a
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
  `c8/…mp4` (49,7 s, 720×720@25); V10 `e7/…mp4` (128,7 s, 1280×720@24); V11
  `bc/…mp4` (41,6 s, 518×720@60, sem áudio); V12 `7f/…mp4` (3,9 s,
  1080×1424@30); V13 `da/…mp4` (23,85 s, 720×1028@30); V14 `32/…mp4`
  (42,19 s, 1920×1080@60); V15 `a9/…mp4` (57,68 s, 1280×720@30); V16
  `f2/…mp4` (6,95 s, 360×640@60, sem áudio); V17 `ab/…mp4` (7,02 s,
  360×640@60, sem áudio); V18 `c5/…mp4` (6,97 s, 640×438@30, sem áudio);
  V19 `82/…mp4` (6,89 s, 640×362@60, sem áudio); V20 `d8/…mp4` (6,92 s,
  640×362@60, sem áudio); V21 `a5/…mp4` (6,88 s, 640×362@60, sem áudio);
  V22 `7f/7fa6cd85…mp4` (6,93 s, 640×362@60, sem áudio — não confundir com
  o outro arquivo `7f/`, `7ffa81e4…`, que é o V12); V23 `d7/d760879a…mp4`
  (6,96 s, 640×362@24, sem áudio); V24 `93/93a0c5cd…mp4` (6,77 s,
  640×360@30, sem áudio); V25 `81/81209057…mp4` (6,83 s, 640×362@24, sem
  áudio); V26 `63/63a5bad3…mp4` (6,92 s, 640×360@24, sem áudio); V27
  `b7/b7a7b188…mp4` (6,75 s, 640×360@24, sem áudio); V28 `ad/ade0d95f…mp4`
  (6,83 s, 368×368@24, sem áudio); V29
  `b1/b1dbcb3ed10323ee9dd14c7a93034176bce10a74353840522ff46d0518d25aa4.mp4`
  (6,92 s, 368×368@24, sem áudio). Áudio AAC estéreo em 13 dos 29 vídeos
  (exceto V4, V11, V16, V17, V18, V19, V20, V21, V22, V23, V24, V25, V26,
  V27 e V28);
  **conteúdo de áudio não ouvido, não avaliado** (lacuna G1).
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
