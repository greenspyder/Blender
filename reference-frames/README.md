# Frames-chave dos vídeos de referência (V1–V28)

Os quadros que o spec mede, extraídos em PNG na resolução nativa de cada vídeo,
para comparação visual com o jogo. Decisão do dono (2026-12-08 00:45): salvar os
frames-chave de todos os vídeos no repositório, porque as comparações futuras vão
precisar deles. Repositório git próprio em `phase-2-2/` (decisão do dono,
2026-12-08): as pastas de frames estão comitadas aqui, separadas do checkout do
jogo (`phase-2-1-2/proj-5802/`).

## Onde estão os vídeos inteiros

Os vídeos completos **não** estão neste repositório. Ficam na biblioteca de mídia do
usuário, em `~/workspace/user/media_library/video/<2 primeiros dígitos do hash>/<hash>.mp4`.
O que está aqui são só os frames-chave — os momentos medidos no spec
(`../VIDEO_REPRODUCTION_SPEC.md`), um PNG por momento, nomeado
`v<NN>_<tempo>s_<o-que-mostra>.png`.

## Como foram escolhidos

Para V1–V18, os tempos são os citados explicitamente no spec (§2.1–§2.18), levantados
por leitura das seções — sem estimativas e sem momentos marcados como
[NÃO OBSERVÁVEL]. Para V19–V22, cada um tem um conjunto representativo básico
(início, meio, fim) — a refinar para os momentos medidos (§2.19–§2.22 já concluídas).
V23–V25 já têm os momentos medidos (§2.23–§2.25).

## Notas de extração

- Extração com `ffmpeg -ss <tempo> -i <vídeo> -frames:v 1` (ver
  `extract_keyframes.py`); resolução nativa, sem redimensionar.
- Dois últimos quadros foram extraídos um pouco antes do tempo do spec, porque o
  fluxo de vídeo é mais curto que a duração do contêiner: V13 23,85 s → extraído a
  23,7 s (fluxo 23,80 s, 714 quadros); V14 42,19 s → extraído a 42,05 s (fluxo
  42,10 s, 2526 quadros). O nome do arquivo mantém o tempo do spec.
- Total: **180 frames, 51 MB** (2026-12-08; V1–V22: 150 frames, 45 MB; V23–V25: 15 frames em momentos medidos; V26–V28: 15 frames em momentos medidos). Nenhum vídeo precisou de mais de 8
  frames para cobrir os momentos do spec (V1–V18: 4–8 por vídeo; V19–V28: 5 cada).
- `phase-2-2/` tem repositório git próprio desde 2026-12-08 (decisão do dono:
  comitar as pastas de frames). O único git do projeto continua sendo o checkout
  `phase-2-1-2/proj-5802/` para o código do jogo; este repositório cobre só o
  trabalho da Fase 2.2 (frames, spec, relatórios).

## Índice

### V1 — `49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4`
136,94 s, 546×720 @ 60 fps — spec §2.1. 8 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v01_09-2s_corte-frontal-traseira.png` | 9,2 s | Corte frontal → traseira (T1); pose inalterada, início de R1 |
| `v01_17s_r1-ciclo-traseiro-meio.png` | 17 s | R1, meio: ciclo traseiro ~1,3 Hz, retirada parcial visível |
| `v01_50s_r2-insercao-profunda-meio.png` | 50 s | R2, meio: inserção profunda mantida, quase estática |
| `v01_58-2s_fade-t5-out.png` | 58,2 s | Fade T5: fade-out a partir daqui |
| `v01_59-9s_fade-t5-in-abraco-frontal.png` | 59,9 s | Fade T5: fade-in; dentro do preto, `stand_lean` → abraço frontal (E1) |
| `v01_94s_e1-mamilo-coracao-i-love.png` | 94 s | E1: mamilo muda de forma, coraçãozinho "I love" no topo |
| `v01_107-6s_fade-t6-preto.png` | 107,6 s | Fade T6: preto total |
| `v01_109-2s_close-reclinado-pos-fade.png` | 109,2 s | Close reclinado (C1) após o fade; fluido já presente no rosto/cabelo/peito |

### V2 — `77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4`
28,82 s, 868×720 @ 30 fps — spec §2.2. 5 frames (loop estacionário de um único estado).

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v02_00s_inicio-filete-fluido-suor.png` | 0 s | Início: filete de fluido na ponta da peça; brilho/suor nas nádegas e coxas |
| `v02_02s_mao-agarra-encosto.png` | 2 s | Mão agarra a borda superior do encosto (dedos curvados) |
| `v02_08s_pegada-encosto.png` | 8 s | Mesma pegada no encosto, sem deslizamento |
| `v02_13s_boca-abre-mais.png` | 13 s | A boca abre-se ligeiramente mais (micro-variação, 13–15 s) |
| `v02_22s_olhos-abrem.png` | 22 s | Os olhos voltam a abrir-se um pouco (22–24 s) |

### V3 — `c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4`
93,59 s, 720×720 @ 30 fps — spec §2.3. 8 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v03_07s_corte-o1-o1b.png` | 7 s | Corte O1 → O1b (oral, plano mais fechado) |
| `v03_18s_corte-b1-close-tronco.png` | 18 s | Corte para B1, close do tronco: peça entre os seios |
| `v03_37s_filetes-saliva-comecam.png` | 37 s | Filetes de saliva da boca para o peito começam a aparecer |
| `v03_61-1s_corte-b3-close-tronco.png` | 61,1 s | Corte para B3, close do tronco: peça entre os seios com filete de fluido |
| `v03_74-8s_p1-primeiro-pulso-jato.png` | 74,8 s | P1, início do clímax: 1º pulso de jato (arco sobre rosto/cabelo/laço/seios) |
| `v03_76-67s_p2-segundo-pulso-jato.png` | 76,67 s | P2, 2º pulso de jato, mais curto e fino |
| `v03_79-03s_p3-terceiro-pulso-jato.png` | 79,03 s | P3, 3º pulso de jato, forte |
| `v03_80-8s_p4-quarto-pulso-jato.png` | 80,8 s | P4, 4º pulso de jato; fim do evento de jato em 81,3 s |

### V4 — `9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4`
27,40 s, 800×590 @ 20 fps — spec §2.4. 8 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v04_01s_e1-inicio-maos-quadril.png` | 1 s | Início de E1: contato traseiro; mãos do parceiro segurando quadril/nádegas |
| `v04_16s_fase-final-olhos-semicerrados.png` | 16 s | Fase final de E1: olhos semicerrados a fechados, boca aberta, rubor forte |
| `v04_20-05s_flash-branco.png` | 20,05 s | Flash branco (pico ~20,05–20,10 s), pulso editorial |
| `v04_20-5s_fluido-no-contato.png` | 20,5 s | Fluido branco já presente junto ao ponto de contato |
| `v04_22-95s_retirada-completa-peca.png` | 22,95 s | Retirada completa da peça em ≤0,05 s (1 quadro) |
| `v04_23-8s_peca-retirada-maos-saem.png` | 23,8 s | Peça retirada; mãos do parceiro saem do quadro |
| `v04_24-5s_poca-no-lencol.png` | 24,5 s | Filete escorrendo entre as nádegas forma uma poça no lençol |
| `v04_27-15s_fade-escurecendo.png` | 27,15 s | Vídeo começa a escurecer (fade) |

### V5 — `e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4`
100,31 s, 2200×2200 @ 30 fps — spec §2.5. 8 frames. Personagem-referência do produto.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v05_01-5s_r0-insert-regua-40porcento.png` | 1,5 s | R0, 1º insert da régua: ponta a ~40% da régua |
| `v05_18-7s_fluido-aparece-primeira-vez.png` | 18,7 s | Fluido aparece pela primeira vez (último limpo 18,6 s) |
| `v05_30s_r1-insert-regua-65porcento.png` | 30 s | R1, 2º insert da régua: ponta a ~65% |
| `v05_33s_coracoes-rosa-cabeca.png` | 33 s | Coraçõezinhos rosa junto à cabeça (presentes de ~33 s em diante) |
| `v05_65-5s_r2-insert-regua-100porcento.png` | 65,5 s | R2, 3º insert da régua: ponta a ~100%; gotas de suor no rosto/cabelo |
| `v05_78s_fundo-muda-rosa-magenta.png` | 78 s | O fundo muda gradualmente para rosa/magenta (a partir de ~78 s) |
| `v05_84s_nadegas-limpas-inicio.png` | 84 s | Nádegas limpas (fluido some quase por completo, T5) |
| `v05_87-6s_fluido-volta-abrupto.png` | 87,6 s | Fluido branco volta abrupto, começando pela peça |

### V6 — `69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4`
457,54 s, 360×360 @ 50 fps — spec §2.6. 8 frames (compilação de 5 segmentos A–E).

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v06_14-17s_close-rosto-surpresa.png` | 14,17 s | Corte para o close do rosto (A1, surpresa): olhos bem abertos, balões "!!!?" / "IS THAT.." |
| `v06_154-7s_fade-a-para-b.png` | 154,7 s | Fade A → B (fade-out ~154,7–155,5 s) |
| `v06_208-1s_onset-fluido-b2.png` | 208,1 s | Onset do fluido em B2 (207,9 limpo → 208,2 filetes) |
| `v06_225s_tela-dividida-b3.png` | 225 s | Tela dividida B3: close do contato + rosto sorrindo |
| `v06_272s_onset-fluido-c1.png` | 272 s | Onset do fluido em C1 (271 limpo → 272 filetes) |
| `v06_358-6s_onset-fluido-d2.png` | 358,6 s | Onset do fluido em D2 (flash ~357,6 s); filetes escorrendo sobre as coxas internas |
| `v06_387-5s_onset-fluido-d4.png` | 387,5 s | Onset do fluido em D4 (387,0 limpo → 387,5 filetes) |
| `v06_440-2s_onset-fluido-facial-e2.png` | 440,2 s | Onset do fluido facial em E2 (filetes em voo 440,2–440,9 s) |

### V7 — `23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4`
66,90 s, 720×720 @ 30 fps — spec §2.7. 8 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v07_00s_abertura-sob-a-mesa.png` | 0 s | Abertura sob a mesa: teclado e mouse no topo; rosto espiando; peça vertical ao centro |
| `v07_06s_aproximacao-profunda.png` | 6 s | Aproximação profunda: só o topo da cabeça é visível (janela 6–7 s) |
| `v07_13s_entrada-da-mao-segura-haste.png` | 13 s | Entrada da mão: mão direita passa a segurar a haste abaixo da boca |
| `v07_24s_close-tronco-1.png` | 24 s | Close do tronco nº 1 (24–26 s): seio preenche o quadro; ponta da peça no topo |
| `v07_53-2s_batida-pre-climax.png` | 53,2 s | Batida pré-clímax (53,2–55,0 s): boca fora da peça, lábios fechados |
| `v07_55-07s_primeiro-quadro-fluido.png` | 55,07 s | Primeiro quadro com fluido: retorno da boca à ponta; estrias brancas no rosto/cabelo/peito |
| `v07_61s_abertura-ampla-boca.png` | 61 s | Abertura ampla breve da boca (~60,9–61,2 s): boca escancarada, língua visível |
| `v07_66-83s_ultimo-quadro.png` | 66,83 s | Último quadro: boca em "o" acima da ponta; olhos bem abertos; fluido ainda visível |

### V8 — `25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4`
52,50 s, 732×720 @ 24 fps — spec §2.8. 8 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v08_06-92s_dissolve-celular-traseira-espelho.png` | 6,92 s | Dissolve do celular para a vista traseira + espelho |
| `v08_18-25s_tapa-1-contato.png` | 18,25 s | Tapa 1 — contato (18,25–18,29 s): mão do parceiro sobre a nádega |
| `v08_19s_impacto-tapa-1-blur-coracoes.png` | 19 s | Impacto do tapa 1: blur na nádega; rosto no espelho (b)→(c); dois corações rosas surgem |
| `v08_19-04s_marca-mao-vermelha.png` | 19,04 s | Marca: impressão da mão em vermelho na nádega atingida |
| `v08_19-71s_tapa-2-contato.png` | 19,71 s | Tapa 2 — contato (19,71–19,75 s): mesma mão, mesma nádega |
| `v08_33-75s_flash-branco.png` | 33,75 s | Flash branco único (33,71–33,83 s); precede a transição do rosto (c)→(d) |
| `v08_41-67s_inicio-fluido-gota-fenda.png` | 41,67 s | Início do fluido: primeira gota branca na base da fenda entre as nádegas |
| `v08_43-17s_rosto-estado-g-boca-aberta.png` | 43,17 s | Estado (g) do rosto no espelho: boca bem aberta, olhos bem abertos |

### V9 — `c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4`
49,70 s, 720×720 @ 25 fps — spec §2.9. 8 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v09_00s_perfil-dedo-levantado.png` | 0 s | Perfil com dedo levantado (0–8 s); mão do parceiro sobre o topo da cabeça |
| `v09_09-4s_flash-preto.png` | 9,4 s | Flash preto (9,4–9,7 s): esconde a transição do dedo levantado para abaixado |
| `v09_18s_cabeca-recuada-saliva.png` | 18 s | Cabeça recuada (18–23 s): fios de saliva alongados entre boca e peça |
| `v09_30s_batida-pre-climax.png` | 30 s | Batida pré-clímax (30–33 s): boca aberta fora da peça, fio de saliva pendendo do queixo |
| `v09_34-08s_primeiro-quadro-fluido.png` | 34,08 s | Primeiro quadro com fluido: massa branca no ponto de contato boca↔ponta |
| `v09_38s_dissolve-perfil-frontal.png` | 38 s | Dissolve perfil→frontal: dupla exposição; corações rosas ao redor da cabeça |
| `v09_39s_close-frontal.png` | 39 s | Close frontal (39–46 s): rosto de frente, fluido por todo o rosto e peito |
| `v09_49s_reinicio-loop.png` | 49 s | Reinício do loop: quadro em perfil idêntico à abertura |

### V10 — `e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4`
128,73 s, 1280×720 @ 24 fps — spec §2.10. 8 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v10_01-5s_cartao-hey-hurry-up.png` | 1,5 s | Cartão de abertura "HEY, HURRY UP." (cartões sobre preto 0–4,6 s) |
| `v10_07s_entrada-da-peca.png` | 7 s | Entrada da peça (7–8 s): desliza da direita; boca aberta, língua para fora |
| `v10_45-83s_flash-brilho-mudanca-tamanho.png` | 45,83 s | Flash/brilho branco (45,83–46,17 s): instante da alteração de tamanho (peça volta maior) |
| `v10_52-08s_blink-preto.png` | 52,08 s | Blink preto (52,08–52,17 s): corte seco para preto no meio do loop |
| `v10_78s_lagrima-aparece.png` | 78 s | Lágrima aparece (~78 s): gotícula no canto do olho na peça grande |
| `v10_96-42s_flash-branco-transicao-fluido.png` | 96,42 s | Flash branco de quadro inteiro (96,42–96,54 s): transição para o fluido |
| `v10_96-92s_primeiro-quadro-fluido.png` | 96,92 s | Primeiro quadro com fluido (último limpo 96,83 s) |
| `v10_106s_loop-pos-fluido-escuro.png` | 106 s | Loop pós-fluido mais escuro (106–112 s): peça volta a engajar, com resíduo |

### V11 — `bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4`
41,62 s, 518×720 @ 60 fps — spec §2.11. 8 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v11_00-58s_desabotoar-primeiro-tempo.png` | 0,58 s | Desabotoar, 1º tempo (0,58–1,0 s): mãos flutuantes puxam as abas do pijama |
| `v11_01-3s_desabotoar-segundo-tempo.png` | 1,3 s | Desabotoar, 2º tempo (1,3–1,5 s): pijama abre por inteiro, sutiã rosa visível |
| `v11_04-3s_sutia-sai.png` | 4,3 s | Sutiã sai (4,3–4,5 s): desliza para baixo e some abaixo do quadro |
| `v11_06s_peca-entra.png` | 6 s | A peça entra (6–7 s): mão flutuante traz a peça e gira-a para a vertical entre os seios |
| `v11_12-4s_titjob-com-maos.png` | 12,4 s | Titjob com mãos: duas mãos flutuantes seguram/apertam os seios ao redor da peça |
| `v11_27-8s_flash-branco-1.png` | 27,8 s | Flash branco 1 (~27,80 s): marcador pré-fluido |
| `v11_28-5s_inicio-fluido.png` | 28,5 s | Início do fluido (~28,4–28,5 s): primeiro fio fino branco no pescoço/peito |
| `v11_31-75s_saida-por-corte.png` | 31,75 s | Saída por corte: peça e as duas mãos somem juntas (~0,1 s) |

### V12 — `7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4`
3,99 s, 1080×1424 @ 30 fps — spec §2.12. 8 frames (todos nos primeiros 2 s).

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v12_00s_onesie-fechado.png` | 0 s | Onesie fechado (0–0,17 s): mão esquerda levantada, dedos no cursor |
| `v12_00-33s_primeira-pele-visivel.png` | 0,33 s | Primeira pele visível (f11): cursor começa a descer; pequeno V de pele |
| `v12_00-67s_descida-rapida-cursor.png` | 0,67 s | Descida rápida do cursor (f21): V alarga; coleira/sino revelados |
| `v12_01s_cursor-chega-embaixo.png` | 1 s | Cursor chega embaixo (f31): V segue alargando; olhos quase fechados |
| `v12_01-5s_pop-seios-saltam.png` | 1,5 s | "Pop": os seios saltam para fora (1,50–1,57 s) |
| `v12_01-6s_squash-seios-comprimem.png` | 1,6 s | "Squash": os seios comprimem/sobem (1,60–1,63 s) |
| `v12_01-67s_snap-rosto-olhos-abrem.png` | 1,67 s | Snap do rosto (f51): olhos abrem bem de repente, olhando para a câmera |
| `v12_01-83s_maxima-abertura.png` | 1,83 s | Máxima abertura (1,67–1,90 s): pico do balanço |

### V13 — `da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4`
23,85 s, 720×1028 @ 30 fps — spec §2.13. 7 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v13_00s_peca-engajada-simbolo-rosa.png` | 0 s | Peça engajada, haste curta visível; símbolo rosa presente no alto do quadro |
| `v13_10s_trecho-vigoroso-inicio.png` | 10 s | Início do trecho mais vigoroso (~10–18 s) |
| `v13_18s_haste-curta-simbolo-cresce.png` | 18 s | Haste ainda curta; símbolo rosa começa a crescer |
| `v13_20s_haste-retirada-longa-limpa.png` | 20 s | Haste retirada longa, ainda limpa (sem filetes) |
| `v13_20-5s_onset-fluido-filetes-haste.png` | 20,5 s | Onset do fluido: filetes brancos na haste retirada |
| `v13_22s_filetes-ramificados-simbolo-maior.png` | 22 s | Filetes brancos ramificados na haste; símbolo rosa maior |
| `v13_23-85s_fim-parado-filetes-simbolo.png` | 23,85 s | Fim: parado, filetes na haste retirada, símbolo grande (extraído a 23,7 s — ver notas) |

### V14 — `32/32e249d9af3b0af8847dc42a0e73f05991355393df3f1a9512274ea60579b872.mp4`
42,19 s, 1920×1080 @ 60 fps — spec §2.14. 4 frames (estado único estacionário).

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v14_00s_inicio-estado-estacionario.png` | 0 s | Início do estado único estacionário: peito balançando ~1,75 Hz, sorriso leve |
| `v14_20s_meio-do-clipe.png` | 20 s | Meio do clipe: mesmo sorriso leve; balanço estacionário, sem evento |
| `v14_42s_fim-do-clipe.png` | 42 s | Fim do clipe: sorriso leve sem mudança |
| `v14_42-19s_ultimo-quadro-loop.png` | 42,19 s | Último quadro: mesma fase do balanço do início — o arquivo fecha um loop (extraído a 42,05 s — ver notas) |

### V15 — `a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4`
57,68 s, 1280×720 @ 30 fps — spec §2.15. 7 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v15_02s_olhar-para-tras-frontal.png` | 2 s | Olhar para trás (janela ~0–5 s); quadro mais frontal — cada nádega 0,51/0,49 |
| `v15_10s_de-costas-nuca.png` | 10 s | De costas (nuca); vaivém ~1,35–1,4 Hz |
| `v15_20s_olhar-para-tras-inicio.png` | 20 s | Início da janela de olhar para trás ~20–23 s; haste mais exposta |
| `v15_40s_olhar-para-tras-inicio.png` | 40 s | Início da janela de olhar para trás ~40–47 s; vaivém estacionário ~1,2 Hz |
| `v15_52s_onset-fluido.png` | 52 s | Onset do fluido: primeiros filetes brancos sobre a haste exposta |
| `v15_55s_olhar-final-fluido.png` | 55 s | Olhar final (janela ~53–57 s): rosto para a câmera, fluido presente, vaivém continua |
| `v15_57-68s_fim-olhando-para-tras.png` | 57,68 s | Fim: ela olhando para trás, fluido presente, sem fade |

### V16 — `f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4`
6,95 s, 360×640 @ 60 fps — spec §2.16. 6 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v16_00s_janela-raio-x-sentada-ereta.png` | 0 s | Janela raio-X presente desde o quadro 0; sentada ereta, olhos abertos |
| `v16_01-75s_recline-inicio.png` | 1,75 s | Início do recline: começa a deitar na cama |
| `v16_02s_recline-meio.png` | 2 s | Meio da transição (rosto no mesmo lugar do quadro) |
| `v16_02-5s_recline-fim-deitada.png` | 2,5 s | Fim do recline: deitada de costas, lençol branco atrás da cabeça |
| `v16_05s_olhos-abertos-boca-aberta.png` | 5 s | Olhos abertos com a boca levemente aberta (trecho 5–6,9 s) |
| `v16_06-95s_fim-deitada-engajada.png` | 6,95 s | Fim: deitada, peça engajada, janela visível |

### V17 — `ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4`
7,02 s, 360×640 @ 60 fps — spec §2.17. 7 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v17_00s_vaivem-rapido-3hz-inicio.png` | 0 s | Início do vaivém rápido ~3,0 Hz (abertura 0–2 s) |
| `v17_02-5s_janela-raio-x-ausente.png` | 2,5 s | Virilha só com vista externa — janela raio-X ausente |
| `v17_03-25s_janela-raio-x-surgindo.png` | 3,25 s | Janela raio-X surgindo (slot vermelho tênue) |
| `v17_03-75s_janela-raio-x-presente.png` | 3,75 s | Janela raio-X totalmente presente (mesma geometria do V16) |
| `v17_05s_sorriso-janela-presente.png` | 5 s | Sorriso (trecho ~3,5–5,5 s); janela presente com canal, haste e filetes |
| `v17_06-75s_olhos-abertos-fim.png` | 6,75 s | Olhos abertos (fim do clipe); janela presente |
| `v17_07-02s_fim-com-janela.png` | 7,02 s | Fim: com janela, olhos abertos |

### V18 — `c5/c59fa3e49cabe2855c5a87000c986512fd55cf9cc5f2a64e55f12f4e982c039b.mp4`
6,97 s, 640×438 @ 30 fps — spec §2.18. 6 frames.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v18_00s_janela-raio-x-oval-de-quatro.png` | 0 s | Janela raio-X oval presente desde o quadro 0; de quatro na cama; parceiro visível ajoelhado atrás |
| `v18_01s_olhos-meio-abertos.png` | 1 s | Olhos dela meio abertos; vaivém ~1,0 Hz estável |
| `v18_02s_meio-sem-fluido.png` | 2 s | Meio do clipe: sem fluido branco visível na janela |
| `v18_04s_sem-fluido-ciclo-estavel.png` | 4 s | Sem fluido branco visível; ciclo estável |
| `v18_06-5s_olhos-fechados-rubor-forte.png` | 6,5 s | Olhos fechados (apertados), rubor mais forte — rosto intensificado |
| `v18_06-97s_fim-engajada-janela.png` | 6,97 s | Fim: peça engajada, janela visível, sem fluido |

### V19 — `82/822b637c237706bf2bd1d3068917ba193d85eae1cea85b858b944e799eca5be4.mp4`
6,89 s, 640×362 @ 60 fps — spec §2.19 **pendente** (análise em andamento). 5 frames representativos.

| Frame | Tempo | O que mostra |
|---|---|---|
| `v19_00-5s_inicio-representativo.png` | 0,5 s | Início (representativo — refinar quando §2.19 sair) |
| `v19_01-75s_representativo.png` | 1,75 s | Representativo |
| `v19_03-45s_meio-representativo.png` | 3,45 s | Meio (representativo) |
| `v19_05-2s_representativo.png` | 5,2 s | Representativo |
| `v19_06-5s_fim-representativo.png` | 6,5 s | Fim (representativo) |

### V20 — `d8/d8854c0de73461b6733749cea27d24cd9f45d90728242af6b84c97f37641c9b3.mp4`
6,92 s, 640×362 @ 60 fps — spec §2.20 **pendente** (análise em andamento). 5 frames representativos.

| Frame | Tempo | O que mostra |
|---|---|---|
| `v20_00-5s_inicio-representativo.png` | 0,5 s | Início (representativo — refinar quando §2.20 sair) |
| `v20_01-75s_representativo.png` | 1,75 s | Representativo |
| `v20_03-45s_meio-representativo.png` | 3,45 s | Meio (representativo) |
| `v20_05-2s_representativo.png` | 5,2 s | Representativo |
| `v20_06-5s_fim-representativo.png` | 6,5 s | Fim (representativo) |

### V21 — `a5/a55bebcc26beef9d3096c0683774c6a2f653163176e6f562300b26ed9045c8d6.mp4`
6,88 s, 640×362 @ 60 fps — spec §2.21 **pendente** (análise em andamento). 5 frames representativos.

| Frame | Tempo | O que mostra |
|---|---|---|
| `v21_00-5s_inicio-representativo.png` | 0,5 s | Início (representativo — refinar quando §2.21 sair) |
| `v21_01-75s_representativo.png` | 1,75 s | Representativo |
| `v21_03-45s_meio-representativo.png` | 3,45 s | Meio (representativo) |
| `v21_05-2s_representativo.png` | 5,2 s | Representativo |
| `v21_06-5s_fim-representativo.png` | 6,5 s | Fim (representativo) |

### V22 — `7f/7fa6cd858f7932d28a64b64f8a56396aded324888de411e5e159647b08360629.mp4`
6,93 s, 640×362 @ 60 fps — spec §2.22 **pendente** (análise em andamento). 5 frames representativos.
Atenção: há outro arquivo no diretório `7f/` (`7ffa81e4…`, 1080×1424, 3,99 s) que é o **V12**, não este.

| Frame | Tempo | O que mostra |
|---|---|---|
| `v22_00-5s_inicio-representativo.png` | 0,5 s | Início (representativo — refinar quando §2.22 sair) |
| `v22_01-75s_representativo.png` | 1,75 s | Representativo |
| `v22_03-45s_meio-representativo.png` | 3,45 s | Meio (representativo) |
| `v22_05-2s_representativo.png` | 5,2 s | Representativo |
| `v22_06-5s_fim-representativo.png` | 6,5 s | Fim (representativo) |

### V23 — `d7/d760879a9c28a52227b8dc95f10659ac1dab0f0d0e63440148324ee2fab532cd.mp4`
6,96 s, 640×362 @ 24 fps — spec §2.23. Traseira em loop 1,6 Hz, olhar para trás. 5 frames em momentos medidos.

| Frame | Tempo | O que mostra |
|---|---|---|
| `v23_00s_inicio-olhos-abertos.png` | 0 s (q1) | Início, olhos abertos olhando para trás |
| `v23_00-33s_olhos-abertos.png` | 0,33 s (q8) | Olhos abertos |
| `v23_00-63s_olhos-abertos.png` | 0,63 s (q15) | Olhos abertos |
| `v23_00-92s_olhos-fechados-sorriso.png` | 0,92 s (q22) | Olhos fechados + sorriso (transição de expressão) |
| `v23_01-25s_loop-olhos-fechados.png` | 1,25 s (q30) | Loop com olhos fechados |

### V24 — `93/93a0c5cd9d5f694535405e73fde6a33e0fe46b5f9c694e57c294533cb3b7e884.mp4`
6,77 s, 640×360 @ 30 fps — spec §2.24. Oral em perfil, sucção com a bochecha. 5 frames em momentos medidos.

| Frame | Tempo | O que mostra |
|---|---|---|
| `v24_00-5s_bochecha-cheia-funda.png` | 0,5 s (q15) | Bochecha cheia, posição funda |
| `v24_01s_bochecha-cheia-funda.png` | 1,0 s (q30) | Bochecha cheia, posição funda |
| `v24_01-5s_bochecha-afundada-recuada.png` | 1,5 s (q45) | Bochecha afundada, posição recuada (sucção) |
| `v24_04-07s_bochecha-afundada-recuada.png` | 4,07 s (q122) | Bochecha afundada, posição recuada (sucção) |
| `v24_06-13s_bochecha-cheia-funda.png` | 6,13 s (q184) | Bochecha cheia, posição funda |

### V25 — `81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4`
6,83 s, 640×362 @ 24 fps — spec §2.25. Inserção em close-up: a vagina se abre. 5 frames em momentos medidos.

| Frame | Tempo | O que mostra |
|---|---|---|
| `v25_04-17s_abertura-fenda.png` | 4,17 s (q100) | Abertura como fenda estreita (~30–35 px), glande se aproximando |
| `v25_04-58s_abertura-oval.png` | 4,58 s (q110) | Abertura aberta em oval (~45–47 px) antes do contato |
| `v25_05s_abertura-glande.png` | 5,0 s (q120) | Glande entrando, abertura esticada (~60+ px) |
| `v25_05-42s_abertura-haste.png` | 5,42 s (q130) | Haste entrando, abertura conformada (~40 px) |
| `v25_05-83s_plano-aberto-peca-engajada.png` | 5,83 s (q140) | Plano aberto, peça engajada, olhos abertos |

### V26 — `63/63a5bad3fe1853cb265c3c2f106d49f5ed8dd93d0e8ca2272b35d6b9c167f558.mp4`
6,92 s, 640×360 @ 24 fps — spec §2.26. Oral, toon 3D, marca @Code_Arct. 5 frames em momentos medidos.

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v26_00s_inicio.png` | 0,04 s | Início (f1) |
| `v26_01-88s_ciclo-desacelerando.png` | 1,88 s | Ciclo desacelerando de ~1,4 Hz para ~1,0 Hz (f45) |
| `v26_04s_cabeca-para-antes-fluido.png` | 4 s | Cabeça para (f96-97) antes do fluido |
| `v26_05-42s_filete-fino.png` | 5,42 s | Filete fino de fluido (f130) |
| `v26_06-67s_jorro-grosso.png` | 6,67 s | Jorro grosso de fluido (f160); haste sem pulso (largura constante 74-76 px) |

### V27 — `b7/b7a7b1889d03faae955132aacdc2fb3d60fc00914b937979da319f6501bff083.mp4`
6,75 s, 640×360 @ 24 fps — spec §2.27. Traseira vaginal, toon 3D, marca @Code_Arct, legendas em espanhol. 5 frames em momentos medidos (inserções totais do ciclo 0,6 Hz).

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v27_00s_insercao-total-1.png` | 0,04 s | Inserção total nº 1 (f1) |
| `v27_01-71s_insercao-total-2.png` | 1,71 s | Inserção total nº 2 (f41) |
| `v27_03-38s_insercao-total-3.png` | 3,38 s | Inserção total nº 3 (f81) |
| `v27_05-04s_insercao-total-4.png` | 5,04 s | Inserção total nº 4 (f121) |
| `v27_06-71s_insercao-total-5.png` | 6,67 s | Inserção total nº 5 (f161; extraído a 6,67 s porque o vídeo tem 6,75 s) |

### V28 — `ad/ade0d95f8b864e620059f82d94eb33dffe106797ab78ae273aed28da4cc8cad6.mp4`
6,83 s, 368×368 @ 24 fps — spec §2.28. Oral num carro, toon 3D (loira de chifres e boné rosa). 5 frames em momentos medidos (três ondas de fluido).

| Frame | Tempo | O que mostra (spec) |
|---|---|---|
| `v28_00s_inicio.png` | 0,04 s | Início (f1) |
| `v28_02-38s_onda-1-onset.png` | 2,38 s | Onda 1, onset do fluido (f57) |
| `v28_03-33s_onda-1-recesso.png` | 3,33 s | Onda 1, recesso (f80) |
| `v28_04-33s_onda-2-pico.png` | 4,33 s | Onda 2, pico (f104) |
| `v28_06-13s_onda-3-pico.png` | 6,13 s | Onda 3, pico (f147); filetes engrossam em vez de alongar |

## Resumo

| Vídeo | Frames | Resolução | Duração |
|---|---|---|---|
| V1 | 8 | 546×720 | 136,94 s |
| V2 | 5 | 868×720 | 28,82 s |
| V3 | 8 | 720×720 | 93,59 s |
| V4 | 8 | 800×590 | 27,40 s |
| V5 | 8 | 2200×2200 | 100,31 s |
| V6 | 8 | 360×360 | 457,54 s |
| V7 | 8 | 720×720 | 66,90 s |
| V8 | 8 | 732×720 | 52,50 s |
| V9 | 8 | 720×720 | 49,70 s |
| V10 | 8 | 1280×720 | 128,73 s |
| V11 | 8 | 518×720 | 41,62 s |
| V12 | 8 | 1080×1424 | 3,99 s |
| V13 | 7 | 720×1028 | 23,85 s |
| V14 | 4 | 1920×1080 | 42,19 s |
| V15 | 7 | 1280×720 | 57,68 s |
| V16 | 6 | 360×640 | 6,95 s |
| V17 | 7 | 360×640 | 7,02 s |
| V18 | 6 | 640×438 | 6,97 s |
| V19 | 5 | 640×362 | 6,89 s |
| V20 | 5 | 640×362 | 6,92 s |
| V21 | 5 | 640×362 | 6,88 s |
| V22 | 5 | 640×362 | 6,93 s |
| V23 | 5 | 640×362 | 6,96 s |
| V24 | 5 | 640×360 | 6,77 s |
| V25 | 5 | 640×362 | 6,83 s |
| V26 | 5 | 640×360 | 6,92 s |
| V27 | 5 | 640×360 | 6,75 s |
| V28 | 5 | 368×368 | 6,83 s |
| **Total** | **180** | — | — |
