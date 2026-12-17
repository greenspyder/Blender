# Noite R6 GLM blow — selo labial na borda externa na fase funda (2026-12-17)

Agente: GLM/Cline. Base lida e ponto de partida: HEAD `08cbc45`
(`rose/menu-v2`). Sem commit e sem push — diff deixado na árvore para
revisão. Nada foi enviado ao Claude. Uma única rodada, sem loops
infinitos: baseline medido antes de editar, duas variantes medidas, a
que não ganhou foi revertida (§6), a que ganhou está na árvore.

## 1. Refs, guias e skills lidos (com caminhos) e como apliquei

### 1.1 Documentos de governança

| Ref | Caminho | Como apliquei |
|---|---|---|
| AGENTS.md | `/workspaces/Blender/AGENTS.md` | Escopo único, não tocar rosto/malha/H16/fonte, não empilhar campo analítico, não encolher a peça, dívida (banda ±14 mm e `deep_r` não repetidos cegamente), sem commit/push |
| GUIDELINE.md | `/workspaces/Blender/GUIDELINE.md` | Alvo de percepção: "lábio volumoso, que envolve", "boca com profundidade visível", "sem corte feio de pele"; Android decide (sem aparelho aqui — declarado) |
| VALIDATION.md | `/workspaces/Blender/VALIDATION.md` | Baseline antes de mudar; reproduzir o defeito antes de corrigir; medir o que aparece; mesmo gesto/câmera/relógio; reverter o que não ganhar; não afrouxar asserção |
| CHECKPOINT.md | `/workspaces/Blender/CHECKPOINT.md` | Estado publicado (1.4.10 `dc66ecb`) e contexto da fase 2.2; branch `rose/menu-v2` é a linha de palco |
| CONTINUACAO_NOITE.md | `docs/phase-2-2/malha-limpa/cline-glm-blow/CONTINUACAO_NOITE.md` | Fila (item 2 = esta rodada), residuais (lábios funda 12–14), disciplina das rodadas, armadilha de método (sufixo por tag nos bins), comandos exatos |
| AUDITORIA_01_CONTEXT_O.md | `docs/phase-2-2/malha-limpa/cline-glm-blow/AUDITORIA_01_CONTEXT_O.md` | §4 item 1 "selo na borda externa da funda (raio local da parede contra a coroa; a rota do `deep_r` morto aponta o caminho — usar o raio da peça na profundidade de chegada do vértice, não na origem)"; §5 instrumento não versionado (sondas seguem no scratch) |
| RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` | §3.2 clipping (foco: lábios t45 14 / t50 12), §6 rejeitadas (banda ±14 mm: 42/27 — não repetir; `deep_r` ramo morto), §7 residual (coroa ~68 mm estica a borda externa, pior 5,3–6,6 mm), §11 próxima leva |
| RELATORIO_CAMADA2_BLOW_ESSENCIA.md | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_CAMADA2_BLOW_ESSENCIA.md` | Selo GAP 4 (pálido, centro 0,68, projeção −7 mm na rasa) — estado de partida do selo, não reaberto |
| Sandbox boca v1 | `docs/phase-2-2/malha-limpa/blow-rosto/SANDBOX_BOCA_CLAUDE_2026-12-16.md` | Fronteiras vigentes: cavidade em meia do palco (`_blow_cavity`) é a rota; rosto sem pino (`8bc40b1`); mandíbula/deslize fora do escopo |
| Sandbox boca v2 | `docs/phase-2-2/malha-limpa/blow-rosto/SANDBOX_BOCA_V2_2026-12-16.md` | O anel labial é GEOMETRIA do palco (toro `_update_lip_ring`), raio pela haste real, sem tocar a malha — o selo visual não foi alterado nesta rodada |
| Sandbox boca v3 | `docs/phase-2-2/malha-limpa/blow-rosto/SANDBOX_BOCA_V3_2026-12-16.md` | Limite de olhar 16° não reaberto; disciplina de medida Godot real antes/depois |
| blow-rosto (pipeline) | `docs/phase-2-2/malha-limpa/blow-rosto/RELATORIO.md`, `blow_frame.gd`, `cross.py`, `CAVIDADE_BUCAL_2026-12-16.md`, `ROSTO_PRESERVADO_2026-12-16.md` | Método bins `.bin` + `cross.py` (triângulo×triângulo) reutilizado da R1 sem alteração; rosto preservado (0 vértice de face) |

### 1.2 Referencias visuais da fase funda (lidas como imagem)

| Ref | Caminho | Como apliquei |
|---|---|---|
| Frame funda d9988248 t3.4s | `docs/phase-2-2/reference_frames/blow_novas/d9988248_t3.4s.jpg` | Boca acompanhando a haste na saida: labios esticados colados ao cilindro, sem circulo flutuante |
| Frame funda d9988248 t2.8s | `.../blow_novas/d9988248_t2.8s.jpg` | Funda com bochecha cheia: boca aberta larga ao redor da haste, labios finos contra a pele |
| Frame funda d9988248 t5.0s | `.../blow_novas/d9988248_t5.0s.jpg` | Composicao/peitos: quadro corta na cintura, sem mesa — enquadramento intacto |
| Frames funda 5edcd3fc t3.4/t4.4/t5.0s | `.../blow_novas/5edcd3fc_t{3.4,4.4,5.0}s.jpg` | Introducao funda: quase tudo dentro, boca esticada larga na base grossa, saliva/brilho; labios abracam o diametro local |
| Folha d9988248 (zoom boca) | `.../blow_novas/folha_d9988248.jpg` | Zoom rosto/boca: labios palidos selando, blush largo, franja reta — alvo do selo |
| Folha 5edcd3fc (zoom boca) | `.../blow_novas/folha_5edcd3fc.jpg` | Idem, introducao — glande menor que a haste sem escada |
| README das refs novas | `.../blow_novas/README.md` | Regras vigentes: labios palidos selando sem circulo estranho; projecao so na retirada; rosto intacto; garganta alarga por dentro |

### 1.3 Guias e skills

- Lidos e aplicados: `AGENTS.md`, `GUIDELINE.md`, `VALIDATION.md`,
  `CHECKPOINT.md`; padrao de folha
  `docs/phase-2-2/malha-limpa/folha_base.py` (PIL, colunas rotuladas,
  celula "SEM RENDER" quando falta) — replicado no montador desta
  rodada (`monta_folha_r6.py`, no scratch).
- **Skills do Muse: nao existem no repo nem no Codespace** (nenhum
  arquivo de skill encontrado; os relatorios sandbox boca v1-v3 sao
  relatos, nao skills). Declaro e nao invento.

## 2. Diagnostico medido (reproduzir o defeito antes de corrigir)

Na base `08cbc45`, com o instrumento intacto da R1
(`/home/codespace/blow-scratch/noite1/medida_noite1.gd` + `cross.py`),
o baseline REPRODUZIU os numeros da R1 (t00 84/18/43, t25 114/41/56,
t45 179/14/62, t50 182/12/62; face/labios/canal) — o defeito esta na
base e o metodo mede ele.

Diagnostico geometrico novo desta rodada (sondas no scratch
`r6/diag_lips2.py`, `probe_selo.gd`, `probe_cross.gd`):

- Na funda o plato da coroa (raio ~68 mm medido) ocupa along +6..+36 mm
  do plano da boca — e avanca tambem para FORA (along -14..-3, raio
  local da peca 64-70 mm medido in-game).
- A banda ativa do labio na cavidade e +/-9 mm: os vertices de labio
  fora dela (dentro, along +9..+33, raio 22-48 mm; e fora, alem de
  -9 mm) nao sao pinados — a coroa atravessa essa pele (12-14
  triangulos, pior 5,3-6,6 mm, mesmo "onde" da R1).
- Localizacao exata in-game (`probe_cross.gd`, tri x tri no frame do
  jogo): 10 dos 14 cruzamentos em along -14..-3 (lado de fora), raio
  7-42 mm contra peca 64-70 mm — o "penhasco" do pino na borda da banda.

## 3. O que mudou (arquivos alterados)

So camada de palco — **nenhum vertice de rosto, nenhuma malha, nenhum
osso H16, nenhuma fonte, nenhuma peca encolhida, canal/garganta/vaginal
intocados**:

1. `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` — so dentro de
   `_blow_cavity` (mapeamento da cavidade, que ja so atinge
   `skin.lips`/`tongue`):
   - **Gate de profundidade novo:** `deep_gate = smoothstep(0.050,
     0.058, depth)` — so abre na fase funda (t45/t50, depth 57,3/57,9
     mm). Em t00/t25/t75 o gate e 0 e o codigo e identico ao da base
     (provado: diff dos bins de labios = 0 vertice acima de 0,05 mm;
     diff de pixels dos renders t00/t25/t75 <= 8 px).
   - **Banda do labio estendida so na funda:** `along_min -0,009 -
     0,030*gate` (cobre ate -39 mm, onde a pele do labio termina) e
     `along_max 0,009 + 0,029*gate` (cobre o plato da coroa ate +38 mm).
   - **Selo pelo envelope local da coroa:** `corona_env` = raio p98 da
     peca na janela along -6..+42 mm (uma passada por pino, so com o
     gate aberto); `seal_r = max(raio_local + 1,5 mm, corona_env +
     1,5 mm)` para `skin.lips` — o selo nunca fica abaixo do envelope
     da coroa (a rota "raio da peca na profundidade de chegada do
     vertice" apontada pela auditoria/R1).
   - Nada mais: nenhum termo do canal (`widen`/`seal_off` de parede),
     da lingua, do toro do selo (`_update_lip_ring` intacto), da
     saliva, do blush ou da camera foi alterado.

`git diff --stat`: 1 arquivo, +32/-2 linhas (comentario de metodo
incluido no codigo, citando R1 s7 e a rejeicao da banda +/-14 mm sem
gate).

## 4. Medidas antes x depois (Godot 4.7.2 real, mesmo metodo da R1)

Sonda: `medida_noite1.gd` (scratch R1, intacta), fases
t00/t25/t45/t50/t75, corpo dele ON, bins + `cross.py`
(triangulo x triangulo). `ANTES` = base `08cbc45`; `DEPOIS` = variante 2
(na arvore). Bins/JSONs com sufixo por tag (armadilha de metodo da R3
respeitada): `r6/antes/`, `r6/depois/` (variante 1), `r6/depois2/`
(variante 2).

### 4.1 Clipping triangulo x triangulo por fase (peca x superficie)

| Fase | face antes -> depois | labios antes -> depois | canal antes -> depois |
|---|---|---|---|
| t00 (rasa) | 84 -> 84 | **18 -> 18** | 43 -> 43 |
| t25 (meio) | 114 -> 114 | **41 -> 41** | 56 -> 56 |
| t45 (funda) | 179 -> 179 | **14 -> 0** | 62 -> 62 |
| t50 (funda) | 182 -> 182 | **12 -> 0** | 62 -> 62 |
| t75 (retirada) | 141 -> 141 | **21 -> 21** | 56 -> 56 |

- **Labios na funda: 14->0 (t45) e 12->0 (t50)** — o aceite da rodada
  (cruzamentos na funda abaixo dos 12-14) fechou em zero.
- **Rasa/meio/retirada sem regressao: 18/41/21 identicos** (os bins de
  labios dessas fases sao geometricamente identicos, diff 0 vertice
  acima de 0,05 mm).
- **Face byte-identica em todas as fases** (hash SHA-256 dos bins
  igual) — rosto preservado por construcao, cruzamentos internos do
  casco fechado por desenho (`8bc40b1`).
- **Canal: identico em todas as fases** (43/56/62/62/56 ->
  43/56/62/62/56, mesmos "onde"/pior) — canal/garganta intocados.

### 4.2 Guardas de canal, dobra, glande e ritmo (sonda, antes -> depois)

| Guarda | antes -> depois |
|---|---|
| Profundidade (mm) | 31,4/44,7/57,3/57,9/44,9 -> identico (teto 60 mm intacto, `no_limite` so na funda) |
| Lateral (mm) | 0,5/0,2/0,0/0,0/0,1 -> identico |
| Dobra (graus/alvo) | 4,3/4,4/11,1/11,2/4,5 -> identico (alvo 11,8/11,9 na funda) |
| Folga do tubo 55 mm (mm) | 8,9/16,8/20,2/19,7/16,7 -> identico (garganta alarga por dentro, intacto) |
| Glande passo max (mm) | 4,0/5,4/5,1/5,1/5,5 -> identico |
| Lingua->labio (mm) | 26,0/21,3/23,7/23,7/24,5 -> identico |
| Ritmo | 1,10 Hz -> identico, loop continuo |
| Contato | `contato`/`no_limite` identicos por fase |

Diferenca de canal em todas as fases: **0,0 mm**.

## 5. Renders e leitura visual (folha lida inteira antes de concluir)

- Renders no Godot real via `xvfb-run` (`gl_compatibility`), sonda
  `render_noite1.gd` da R1 sem alteracao (mesmas cameras/luz):
  `r6/render_antes/` (base) e `r6/render_depois2/` (r6v2), 7 quadros
  cada — 0 `SCRIPT ERROR` nos logs.
- Folha: **`/home/codespace/blow-scratch/r6/folha_r6_antes_depois.png`**
  (1344x4337; refs novas em cima; ANTES `08cbc45` a esquerda, DEPOIS
  r6 a direita; 7 linhas) — lida inteira.
- Crop ampliado da boca (4 fases, base x r6v2):
  `/home/codespace/blow-scratch/r6/crops_boca_r6.png` — lido.
- Leitura: t00/t25/t75 e paisagem/raio-X identicos celula a celula
  (diff de pixels <= 8 px); em t50 a unica mudanca e na boca (1282 px,
  0,14% do quadro, bbox confinada a regiao da boca): o selo acompanha a
  coroa esticada, **sem circulo estranho, sem espinho, silhueta limpa**;
  a projecao do anel segue a regra (recolhido no avanco, so na
  retirada). No crop t50 o labio le a borda esticada acompanhando o
  diametro local — mais perto do "boca acompanhando" das refs fundas
  (d9988248 t3.4 / 5edcd3fc t3.4).
- O ganho principal desta leva e NUMERICO (14/12 -> 0/0): a esta camera
  a diferenca e sutil — os cruzamentos eliminados eram internos (pele
  do labio contra a coroa), nao visiveis como furo no quadro.

## 6. Variantes rejeitadas (medidas e revertidas)

- **Variante 1 — so banda estendida para dentro + envelope (sem o lado
  de fora):** mediu **t45 labios 14 (igual a base) e t50 labios 13
  (base 12, +1)** — sem ganho; o cross in-game mostrou que os
  cruzamentos estavam do lado DE FORA da banda (along -14..-3).
  Revertida (o lado de dentro sozinho so levantava o penhasco do pino).
  Evidencia: `r6/cross_depois.txt`, `r6/probe_cross.log` (10 hits em
  along negativo).
- **Banda +/-14 mm simetrica sem gate (R1 s6):** NAO repetida — a regra
  da divida foi respeitada; a extensao desta rodada e assimetrica por
  lado, maior (+/-39 mm), e gated pela profundidade, uma rota diferente
  medida do zero.

## 7. Testes (Godot 4.7.2 headless, pos-mudanca)

| Suite | Resultado |
|---|---|
| `blow_grossa_xray_test` | **FAILURES 0** (exit 0) |
| `internal_anatomy_test` | `RESULT PASS` |
| `v4_contact_limit_test` | `RESULT PASS` |
| `teste_controles_02` | PASS, `0 falhas` |
| `male_body_toggle_test` | `RESULT PASS` |

Logs: `/home/codespace/blow-scratch/r6/teste_*.log`. Nenhuma assercao
afrouxada.

## 8. Limites, residual e prova no aparelho

- **Sem prova no Galaxy S25** (nao ha aparelho nesta sessao) — criterio
  final continua sendo o do Lucas no aparelho (`VALIDATION.md`).
- **Custo:** a leva nao cria no/malha/passe novo. O custo novo e o
  `corona_env` (uma passada pelos ~4,4k vertices da peca por pino de
  labio, so com o gate aberto = fases fundas). Tick novo do palco nao
  foi medido (padrao das rodadas da noite declarado: nao exibido).
- **Residual herdado:** lingua 21,3-26,0 mm (aceite <= 15 mm na rasa
  segue aberto); cauda "balao/aba atras do pescoco" (topologia do prim);
  zoom de garganta no raio-X nao legivel; paisagem no estado GAP 1.
- **Residual novo (pequeno):** no crop t50 a borda do labio esticado le
  uma linha fina acima da haste (a borda vermelha do labio levado ao
  envelope) — leitura de labio esticado, nao de circulo; se o Lucas
  quiser mais macio, a alavanca e a difusao (peso do vizinho) na borda
  da banda estendida, com folha por passo.
- Prints de entrega para o Lucas: do Muse depois; esta folha e de
  verificacao e ficou **so no scratch** (nada versionado dela).

## 9. Caminhos do scratch (fora do repo, nada versionado)

- Folha: `/home/codespace/blow-scratch/r6/folha_r6_antes_depois.png`
- Crops da boca: `/home/codespace/blow-scratch/r6/crops_boca_r6.png`
- Sondas novas: `r6/diag_lips.py`, `r6/diag_lips2.py`,
  `r6/probe_selo.gd`, `r6/probe_cross.gd`, `r6/diff_lips.py`,
  `r6/diff_px.py`, `r6/hash_bins.py`, `r6/monta_folha_r6.py`,
  `r6/crops_boca.py`
- Bins/JSONs: `r6/antes/` (base `08cbc45`), `r6/depois/` (variante 1
  rejeitada), `r6/depois2/` (variante 2, na arvore) — tags separadas
  por sufixo (armadilha R3 evitada)
- Cross: `r6/cross_antes.txt`, `r6/cross_depois.txt` (v1),
  `r6/cross_depois2.txt` (v2)
- Renders: `r6/render_antes/` (base), `r6/render_depois/` (v1),
  `r6/render_depois2/` (v2)
- Logs: `r6/medida_*.log`, `r6/render_*.log`, `r6/teste_*.log`,
  `r6/probe_*.log`
- Instrumento reutilizado da R1 (intacto):
  `/home/codespace/blow-scratch/noite1/medida_noite1.gd`,
  `render_noite1.gd`

## 10. Proxima leva sugerida

1. **Lingua <= 15 mm na rasa** com folha de perfil por passo (+2 mm) —
   item 3 da fila (`CONTINUACAO_NOITE.md` s3), agora sem o ruido do
   clipping de labios na funda.
2. **Borda do labio esticado na funda** (residual novo): suavizar a
   borda da banda estendida por passos, com folha de zoom por passo, se
   o Lucas quiser ler menos "linha" no labio esticado.
3. **Paisagem** (item 4 da fila) e **sucao do fio** (item 5) — rota
   propria com guarda de cabeca.
4. **Versionar o instrumento** (item 1 da fila, auditoria s5) — as
   sondas desta rodada (`probe_cross.gd` etc.) sao candidatas; hoje so
   existem no scratch.

---
*Fim do relatorio. Nada foi commitado nem pushado — o diff esta na
arvore para revisao. Nada enviado ao Claude.*
