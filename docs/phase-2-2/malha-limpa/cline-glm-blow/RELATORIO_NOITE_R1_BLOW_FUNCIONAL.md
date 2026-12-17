# Noite R1 GLM blow — funcional contra as refs novas d9988248 + 5edcd3fc (2026-12-17)

Agente: GLM/Cline. Base lida e ponto de partida: HEAD `a681f8b`
(`rose/menu-v2`, inclui a camada 2 do blow `2db84c1`). Sem commit e sem
push — diff deixado na árvore para revisão. Nada foi enviado ao Claude.
Uma única rodada, sem loops infinitos: a leva foi medida antes/depois e o
que não ganhou foi revertido (§6).

## 1. Refs, guias e skills lidos (com caminhos) e como apliquei

### 1.1 Referências versionadas

| Ref | Caminho | Como apliquei |
|---|---|---|
| README das refs novas | `docs/phase-2-2/reference_frames/blow_novas/README.md` | Definiu a lista funcional (selo, língua, saliva, garganta alargando, dobra só inserida, teto com engasgo, ritmo 1,0–1,2 Hz) e as regras (rosto intacto, veias só relevo) |
| Folha d9988248 + frames | `blow_novas/folha_d9988248.jpg`, `d9988248_t{0.9,1.5,1.7,2.8,3.4,5.0}s.jpg` | Lidas inteiras; fases mapeadas para o ciclo do jogo (funda t=0,9→t50; rasa c/língua t=1,5→t00/t75; retirada boca acompanhando t=3,4→sucção) |
| Folha 5edcd3fc + frames | `blow_novas/folha_5edcd3fc.jpg`, `5edcd3fc_t{0.5,1.4,2.4,3.4,4.4,5.0}s.jpg` | Lidas inteiras; "glande proporcional sem escada" e "garganta alarga por dentro curvando" viraram os itens 3 e 10 da leva |
| Plano GLM blow | `docs/phase-2-2/malha-limpa/cline-glm-blow/PLANO_GLM_BLOW_REFERENCIAS.md` | Guardas de canal (lateral; reverter se piorar), variantes a não repetir, aceite da língua (≤15 mm) e método de folha antes/depois |
| Relatório camada 2 + nota do planejador | `cline-glm-blow/RELATORIO_CAMADA2_BLOW_ESSENCIA.md` | Estado de partida (retrato fov 36, selo pálido, saliva, blush, língua 16 mm; paisagem revertida ao GAP1) e residuais declarados |
| Lista consolidada | `docs/phase-2-2/lista-consolidada-gaps-0.1.md` | Teto "tamanho normal duro, nunca encolhido"; dobra só inserida; canal dentro do corpo dela |
| Ref 5e (documento) | `docs/phase-2-2/REFERENCIA_BLOW_INTRODUCAO_5E.md` | Introdução: lábios selados perto da base, alargamento por dentro, teto com engasgo, nunca deformar o rosto |
| Análises | `docs/phase-2-2/video-analysis.md`, `video-state-analysis.md`, `VIDEO_REPRODUCTION_SPEC.md` | Saliva ≠ fluido; fio pende do queixo e termina no ar; projeção só na retirada |
| Blow-rosto | `malha-limpa/blow-rosto/RELATORIO.md`, `CAVIDADE_BUCAL_2026-12-16.md`, `ROSTO_PRESERVADO_2026-12-16.md`, `ANEL_LINGUA_MECHA_2026-12-16.md` | Pipeline de bins + `cross.py` (triângulo×triângulo) reutilizado; decisão vigente de rosto não pinado (`8bc40b1`); rotas descartadas não repetidas |
| Sandbox boca | `blow-rosto/SANDBOX_BOCA_CLAUDE_2026-12-16.md`, `SANDBOX_BOCA_V2_2026-12-16.md`, `SANDBOX_BOCA_V3_2026-12-16.md` | Continuidade por smoothstep da fase rasa (v2) mantida; limite de olhar 16° (v3) não reaberto |
| Índice de refs | `docs/phase-2-2/reference_frames/README.md` | Regime do que está fora do repo |
| Garganta/raio-X | `malha-limpa/blow-rosto/BLOW_GROSSA_RAIOX_2026-12-16.md`, `malha-limpa/garganta-centrar/RELATORIO.md` | Guardas de canal: profundidade/lateral nas 4 fases antes/depois |

### 1.2 Guias e skills

- Lidos e aplicados: `AGENTS.md`, `GUIDELINE.md`, `VALIDATION.md`,
  `CHECKPOINT.md`, `ARCHITECTURE.md` (consulta), `TECHNICAL_DEBT.md`
  (consulta); padrão de folha `docs/phase-2-2/malha-limpa/folha_base.py`
  (PIL, colunas rotuladas, "SEM RENDER" quando falta) — replicado no
  montador desta rodada.
- **Skills do Muse: não existem no repo nem no Codespace** (nenhum
  arquivo de skill encontrado; os relatórios sandbox boca v1–v3 são
  relatos, não skills). Declaro e não invento.

## 2. O que mudou (arquivos alterados)

Só camada de palco/pose — **nenhum vértice de rosto, nenhuma malha,
nenhum osso H16, nenhuma fonte, nenhuma peça encolhida em geral**:

1. `DynamicInteraction/game/ui/menu_v2/pose_stage.gd`
   - **Garganta alarga por dentro com a profundidade (item 3):** folga do
     tubo `widen` deixou de ser quase fixa (`0,6 + 1,4·frac` mm) e agora
     abre com a profundidade do engasgo: `0,8 + 5,0·frac^1,15` mm — rasa
     ~2,4 mm, funda do teto ~5,8 mm (ref 5e: "a garganta alarga por
     dentro curvando").
   - **Folga da parede da cavidade com a profundidade (item 3):**
     `seal_off` da parede `0,010` → `0,010 + 0,003·(prof/60)` m — o fundo
     da cavidade atrás da glande abre junto com a inserção.
   - **Selo acompanha a retirada/sucção (item 6):** novo termo `suction`
     (segunda metade do ciclo, `sin(TAU·(fase−0,5))`, a mesma regra do
     `SUCTION_HOLD`): no pico de sucção o anel projeta mais 4 mm para
     frente, o centro puxa 10% mais para a haste (`lerp 0,68→0,78`) e o
     raio fecha 2% — sem círculo solto (a projeção continua dominada
     pela fase rasa: +4,0 mm dentro na funda, −7,0 mm fora na rasa).
   - **Selo labial — banda de mapeamento (itens 1/2/6):** banda ativa dos
     lábios ao longo do eixo `±6` → `±9` mm; a borda externa do anel,
     que a haste cruzava na rasa (48/46 cruzamentos), passou a ser pinada.
   - **Glande sem escada (item 10):** pesos de diametro `DEF-Bone.002
     0,97 → 0,975` e `DEF-Bone.001 0,90 → 0,93` — degraus de 2,5%/4,5%
     em vez de 3%/7% na junção ponta→haste; a glande segue "um pouco
     menor que a haste" (raio p98 da ponta +2,1 mm), sem banda distinta.
   - **Língua por baixo (item 7):** pressão de palco `-0,018/-0,010` →
     `-0,022/-0,012` (avança a ponta e desce ao lábio inferior).
2. `DynamicInteraction/game/poses/hibana_blow_grossa.gd`
   - **Língua por osso (item 7):** `TONGUE_FWD_MM 16 → 20`.

`git diff --stat`: 2 arquivos, 41 inserções, 15 remoções.


## 3. Medidas antes × depois (Godot 4.7.2 real, mesmo método)

Sonda `medida_noite1.gd` (scratch, adaptada do pipeline
`blow-rosto/blow_frame.gd`): fases t00/t25/t45(funda)/t50/t75 do ciclo,
corpo dele ON, bins `.bin` de peça/cabeça/braço + `cross.py`
(triângulo×triângulo, o mesmo da rodada CAVIDADE_BUCAL).

### 3.1 Canal: profundidade, lateral, dobra (mira intacta)

| Fase | Prof. antes → depois (mm) | Lateral antes → depois (mm) | Dobra antes → depois (alvo) |
|---|---|---|---|
| t00 (rasa) | 31,4 → 31,4 | 0,5 → 0,5 | 4,3° → 4,4° (1,1°) |
| t25 | 44,7 → 44,7 | 0,2 → 0,2 | 4,4° → 4,4° (7,1°) |
| t45 (funda) | 57,3 → 57,3 | 0,0 → 0,0 | 11,1° → 11,1° (11,8°) |
| t50 (funda) | 57,9 → 57,8 | 0,0 → 0,0 | 11,2° → 11,2° (11,9°) |
| t75 (retirada) | 44,9 → 44,9 | 0,1 → 0,1 | 4,5° → 4,5° (7,2°) |

Diferença de canal: **0,0 mm** — a mira/profundidade não regrediu. A
dobra confirma o item 4: fora/rasa fica na rigidez da ereção (4,3–4,4°,
alvo ~1°), inserida curva até 11,2° seguindo a garganta (alvo 11,9°), e
a peça volta reta ao sair (t75 de volta a 4,5°).

### 3.2 Clipping triângulo × triângulo por fase (peça × superfície)

| Fase | face antes → depois | lábios antes → depois | canal antes → depois |
|---|---|---|---|
| t00 | 85 → 84 | **48 → 18** | 43 → 43 |
| t25 | 116 → 114 | **46 → 41** | 52 → 56 |
| t45 | 180 → 179 | 7 → 14 | 61 → 62 |
| t50 | 182 → 182 | 7 → 12 | 61 → 62 |
| t75 | 146 → 141 | 14 → 21 | 52 → 56 |

- `braco × face`: **0 em todas as fases**, antes e depois.
- **Face:** os cruzamentos são o interior do casco fechado do rosto —
  decisão vigente do dono (`8bc40b1`, `ROSTO_PRESERVADO_2026-12-16.md`:
  "face (skin.face.003) não pinada na blow_grossa"). A silhueta externa
  não cruza (folha lida, §5); pior vértice interior 14,3 → 13,8 mm.
- **Lábios:** a fase rasa/visível caiu **48→18 (−62%) e 46→41**; na funda
  subiu 7→12/14 (a coroa estica o anel na borda externa) — soma das 5
  fases 122 → 106 (−13%).
- **Canal:** ±1..+4 cruzamentos (a folga nova aproxima o tubo da haste —
  é o alargamento pedido); pior vértice 5,4–5,9 → 4,4–6,1 mm.

### 3.3 Garganta alargando por dentro (item 3)

Folga do tubo mapeado sobre a haste a 55 mm da entrada (mm):

| Fase | antes | depois |
|---|---:|---:|
| t00 | 8,6 | 9,0 |
| t25 | 15,1 | 16,7 |
| t45 | 18,3 | **20,2** |
| t50 | 18,2 | **19,7** |
| t75 | 15,2 | 16,7 |

O alargamento cresce com a profundidade (+0,4..+1,9 mm contra a base) e
a folga da parede atrás da glande abre até +3 mm na funda.

### 3.4 Glande sem escada (item 10)

Maior passo de raio entre fatias de 6 mm nos últimos 60 mm (mm):

| Fase | antes | depois |
|---|---:|---:|
| t00 | 3,9 | 4,0 |
| t25 | 5,2 | 5,4 |
| t45 | **6,8** | **5,1** |
| t50 | **6,8** | **5,1** |
| t75 | 5,3 | 5,5 |

Nas fases fundas (onde a junção entra na boca) o degrau caiu 1,7 mm;
rasa fica em ruído (±0,2). A glande segue proporcional (raio p98 da
ponta +2,1 mm, ainda menor que a haste).

### 3.5 Selo/projeção na retirada (item 6)

Log `[anel]` (mesma câmera/luz), projeção frontal do selo por fase:
rasa cheia −7,0 → −7,0 mm; **meio da retirada (rasa 0,5) −1,5 → −5,5 mm**
(a sucção puxa o selo para a frente); funda +4,0 → +4,0 mm (recolhido).
O raio do anel fecha 2% no pico de sucção e o centro acompanha a haste
(+10% de `lerp` para a boca).

### 3.6 Língua por baixo (item 7)

Ponta do osso `DEF-tongue.002` → vértice de lábio mais baixo (mm):

| Fase | antes | depois |
|---|---:|---:|
| t00 | 27,0 | 26,0 |
| t25 | 24,1 | **21,3** |
| t45 | 26,2 | 23,7 |
| t50 | 26,3 | 23,7 |
| t75 | 26,8 | 24,5 |

−1,0..−2,8 mm. **Não fechou o aceite do plano (≤15 mm na rasa)** —
residual declarado (§7).

### 3.7 Limite anatômico 60 mm com engasgo/retração (item 5)

- Ciclo: profundidade máxima **57,9 mm ≤ 60 mm**; contato `no_limite`
  nas fases fundas — o teto é respeitado sem engasgar no loop.
- Forçado além do teto (slider manual no máximo, sonda `--gag=1`): o
  engasgo dispara (log `[PoseStage] limite garganta: retracao de 25 mm`,
  2–5 vezes por ensaio), a peça **retraí 25 mm sozinha** e a
  profundidade volta para o ciclo (traço medido 74,4/75,2 → 27,6/44,5 mm).
- Rosto: sem pino de face por desenho (`8bc40b1`); no fundo forçado os
  cruzamentos (144 face/34 lábios) são do mesmo tipo e magnitude da fase
  funda normal (179/14) e a retração devolve o estado — pior vértice
  8,1 mm, silhueta limpa na folha.

### 3.8 Ritmo (item 9)

**1,10 Hz** (18 frames @ 19,8 fps), loop contínuo sem parada — o
engajamento varre 0→1 nos 3 ciclos medidos, `is_frozen()` sempre falso
(`blow_grossa_xray_test` PASS).

### 3.9 Saliva (item 8) e penetração legível (item 2)

- Saliva: brilho longo na haste + fio/gota no lábio + fio do queixo,
  presentes nas duas variantes (visual, §5); sem métrica nova — a leva
  de saliva foi da camada 2 e não regrediu.
- Penetração legível: lateral ≤ 0,5 mm em todas as fases; lábios −62%
  de cruzamento na rasa; a haste entra e sai sem atravessar bochecha
  visível (folha lida).


## 4. Renders (Godot real via xvfb-run, gl_compatibility)

- Sonda `render_noite1.gd`: retrato corpo OFF t00/t25/t50/t75,
  paisagem corpo ON t25, **raio-X t25/t50** (garganta por dentro) —
  mesma câmera/luz nas duas variantes; renders da base com o diff em
  `git stash` e restaurado depois (`pop` confirmado).
- 0 `SCRIPT ERROR` nos dois logs de render.
- Folha montada no padrão `folha_base.py` (refs novas em cima).

## 5. Leitura visual da folha (lida inteira antes de concluir)

Folha: **`/home/codespace/blow-scratch/noite1/folha_noite1_antes_depois.png`**
(1344×4337; REF d9988248 e REF 5edcd3fc em cima; ANTES `a681f8b` à
esquerda, DEPOIS r1 à direita; 7 linhas).

- Retrato t00–t75: nenhuma regressão — rosto/olho/blush/saliva
  intactos, corte na cintura mantido; a junção glande→haste lê um
  pouco mais cheia e contínua no DEPOIS (pesos novos).
- Paisagem ON t25: composição idêntica, ele em massa à esquerda,
  haste entrando na boca — sem regressão.
- Raio-X t25/t50: o tubo da garganta segue a peça curvada; a diferença
  de alargamento (+2..+3 mm) não lê a esta distância de câmera — o
  número da §3.3 é a prova desta leva; zoom de garganta fica para a
  próxima leva (câmera só se for para medir).

## 6. Variantes rejeitadas (medidas e revertidas)

- **Banda do selo ±14 mm (iter3):** visava a borda externa do anel na
  fase funda; mediu **42** cruzamentos de lábio em t00 (contra 18–20 do
  ±9 mm) e **27** em t45 (contra 14) — pior em todas as fases. Revertida
  para ±9 mm; o histórico das três larguras ficou no comentário do código.
- **Raio final no ramo profundo da cavidade (`deep_r`):** implementado
  contra a hipótese da coroa atravessar a parede mapeada; inspeção +
  medição mostraram o ramo **morto** (a cavidade só é chamada para
  lábio/língua, que sempre tomam o ramo radial). Removido para não deixar
  código sem efeito; a hipótese da coroa segue aberta para o canal (§7).
- Estado final = estado medido em `final`/`depois` (medição re-executada
  após o revert: valores idênticos).

## 7. Limites, residual e prova no aparelho

- **Sem prova no Galaxy S25** (não há aparelho nesta sessão) — critério
  final continua sendo o do Lucas no aparelho (`VALIDATION.md`).
- Língua: 21,3–26,0 mm do lábio — **aceite do plano (≤15 mm na rasa) não
  fechado**; exigiria +6..11 mm de avanço sem prova visual de "aba"
  (risco registrado no plano GAP 5).
- Lábios na fase funda: 12–14 cruzamentos com pior 5,3–6,6 mm — a coroa
  (raio ~68 mm) estica o anel na borda externa; a rota do `deep_r` morto
  sugere atacar o raio local da parede, não a banda.
- Canal: +1..+4 cruzamentos nas fases fundas — efeito colateral do
  alargamento pedido; acompanhar na próxima leva.
- Face: cruzamentos internos por desenho (`8bc40b1`); se o Lucas quiser
  rosto "zerado" de novo, é decisão de produto (reabrir `8bc40b1`).
- Zoom de garganta no raio-X não legível na câmera do palco — a prova do
  alargamento é numérica; um close de garganta (só para medir) ficou
  para a próxima leva.
- Prints de entrega para o Lucas: do Muse depois; esta folha é de
  verificação e ficou **só no scratch**.

## 8. Custo

Nenhum nó, malha ou passe novo: a leva mexe só em constantes/termos de
cálculo que já existiam no quadro do palco (`widen`, `seal_off`,
`suction` no `_update_lip_ring`, pesos de escala da glande, pressão da
língua). Tick novo não foi medido; suítes e renders no mesmo tempo das
rodadas anteriores.

## 9. Testes (Godot 4.7.2 headless, pós-mudança, 2 rodadas)

| Suíte | Resultado |
|---|---|
| `blow_grossa_xray_test` | PASS, `FAILURES 0` (nas 2 rodadas) |
| `internal_anatomy_test` | `RESULT PASS` (blow glande 60 mm, lateral 0 mm) |
| `v4_contact_limit_test` | `RESULT PASS` (garganta teto 60 mm) |
| `teste_controles_02` | PASS, 0 falhas |
| `male_body_toggle_test` | `RESULT PASS` |

## 10. Caminhos do scratch (fora do repo, nada versionado)

- Folha: `/home/codespace/blow-scratch/noite1/folha_noite1_antes_depois.png`
- Sondas: `noite1/medida_noite1.gd` (bins+métricas+engasgo),
  `noite1/render_noite1.gd`, `noite1/localiza.py` (localização dos
  cruzamentos), `noite1/monta_folha_noite1.py`
- Bins e JSONs: `noite1/{antes,depois,final,gag2}/` +
  `cross_antes.txt`, `cross_depois.txt`, `localiza_t45.txt`
- Renders: `noite1/render_antes/` (base) e `noite1/render_depois/` (r1)
- Logs: `noite1/medida_*.log`, `render_*.log`, `testes_depois.log`,
  `run_*.out`

## 11. Próxima leva sugerida

1. **Selo na borda externa (funda):** atacar o raio local da parede do
   anel contra a coroa (a rota `deep_r` morta aponta o caminho: usar o
   raio da peça na profundidade de chegada do vértice, não na origem).
2. **Língua ≤15 mm na rasa** com folha de perfil por passo (+2 mm) para
   não recriar a "aba".
3. **Cauda da garganta** (balão/aba atrás do pescoço no perfil, residual
   de `loop-cbb1072`/`garganta-centrar`) — reesculpir `canal.garganta` na
   fonte é a fundação nomeada.
4. **Close de garganta no raio-X** (câmera só para medir) para dar prova
   visual ao alargamento por dentro.
5. **Velocidade de sucção do fio de saliva** acompanhando a retirada
   (hoje o comprimento segue `shallow`, não a velocidade).

