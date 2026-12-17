# Auditoria 01 — contexto 0.1 (somente leitura)

| | |
|---|---|
| Agente | GLM/Cline (rodada noturna 2, auditoria grande do contexto 0.1) |
| Data | 2026-12-17 |
| Repositório | `greenspyder/Blender`, checkout `/workspaces/Blender` |
| Branch | `rose/menu-v2` |
| HEAD | `c2b9eb7` ("Noite R1 blow funcional: garganta por profundidade, selo, glande, lingua (clipping medido)") |
| Escopo | Somente leitura e este documento. **Nenhum código do jogo alterado, nenhum render executado, sem loops, sem commit, sem push. Nada enviado ao Claude.** |
| Verificação de árvore | `git status --short`: nenhum arquivo rastreado modificado; apenas não rastreados gerados (`DynamicInteraction/game/.godot/`, `*.uid` soltos, e 2 PNGs não commitados de patch: `assets/hibana_patch_vagina_anus.png` + variante `_5.png`, com `.import`) |

Método: tudo que está marcado **FATO** foi verificado por leitura direta de arquivo ou saída de comando nesta sessão (caminho citado). O que é **OPINIÃO** está dito como tal. Nenhuma referência ou medida foi inventada; onde a fonte é um relatório anterior (não re-verificado aqui), isso está dito. Skills do Muse: **não existem no repo nem no Codespace** — `find . -iname '*skill*'` (fora `.godot`) não retorna nada; o único arquivo com "Muse" no nome é o relatório `docs/phase-2-2/malha-limpa/blow-rosto/AJUSTE_MUSE_952361d.md`, que é relato, não skill. Declaro e não invento.

---

## 1. Mapa do projeto 0.1 hoje

### 1.1 Árvore de jogo (`DynamicInteraction/game`)

**FATO** (listagens desta sessão):

- **Poses** (`DynamicInteraction/game/poses/`): `hibana_base`, `hibana_ride`, `hibana_ass`, `hibana_amazon`, `hibana_amazon_limpa`, `hibana_boner`, `hibana_cum`, `hibana_blow` (1404 linhas), `hibana_blow_grossa` (311 linhas), `hibana_opening`, `hibana_titjob`, `male_base` — 11 poses de personagem + base masculina. Titjob e opening existem como arquivo e estão no menu (registro `58ae1f5` citado em `docs/phase-2-2/lista-consolidada-gaps-0.1.md` item 5; arquivos confirmados por `ls`).
- **Menu/palco** (`DynamicInteraction/game/ui/menu_v2/`): `pose_stage.gd` (**5848 linhas** — concentra câmera de palco, selo/anel labial, cavidade/garganta, saliva, blush, língua de palco, mãos, cama/mesa, escala de glande), `pose_registry.gd` (116), `internal_anatomy.gd` (151; linha 56: "60 mm = teto de engasgo"), `controles_02.gd` (238), `erection_model.gd`, `fluid_renderer.gd` + `fluid_{blow,cum,titjob}.json`, corretivos por pose em JSON (`buttock_corrective_*`, `chest_corrective_*`, `hair_front_corrective_*`), `menu_v2.tscn`, `affordance_layer.gd`, `realtime_lineart.gd`, `roupa_fix.gd`, `hybrid_controller.gd`.
- **Gameplay/adulto** (`DynamicInteraction/game/gameplay/`): `gameplay.gd`, `adult_interaction.gd`, `sex_positions.gd`, `contact_query.gd` (R5), `hip_contact.gd`, `observation.gd`. Estado detalhado dessa camada em `docs/phase-2-2/repo-audit.md` (auditoria de 2026-12-04, baseline `5802b16a` — antiga em relação à ponta atual, mas ainda a melhor descrição arquivo:linha da camada adulta).
- **Rig/motor**: `rig/active/active_body.gd`, `lab.gd`, `segment.gd`, `postural_memory.gd`, `postural_hold.gd`, `support_response.gd`, `foot_lock.gd` (R6 parte 2, default desligado). Descrito em `ARCHITECTURE.md` (cabeçalho se declara "em 1.4.9.3", ponta `b0f218c` — defasado, conforme já registrado em `docs/phase-2-2/repo-audit.md` §1.1).
- **Cloth**: `cloth/xpbd.gd`, `cloth/body_envelope.gd`, `cloth/controller.gd` — intocados pela linha atual (regra de `AGENTS.md`).
- **Assets**: `assets/hibana.glb` (malha limpa v2, sha `4cb1194b…`, 11.282.916 bytes — `docs/phase-2-2/malha-limpa/README.md`), `assets/dih.glb` (peça, reexportada uniforme da `Dih.blend11.blend`, `TIP_LENGTH 0,146` — `CHECKPOINT.md`), `hair11.glb`, `buburosto.glb`, texturas de rosto/olhos (`hibana_eyes_castanho_claro.png` etc.).
- **Testes** (`DynamicInteraction/game/tests/`): **104 suítes `.gd`** (contagem desta sessão). Relevantes à linha atual: `blow_grossa_xray_test.gd`, `internal_anatomy_test.gd`, `v4_contact_limit_test.gd`, `teste_controles_02.gd`, `male_body_toggle_test.gd`, `erection_model_test.gd` (2 falhas pré-existentes de `d6b9831` — blow nasce dura, teste espera murcho→duro; `PLANO_GLM_BLOW_REFERENCIAS.md` §4.3), mais as 14 suítes de regressão da fase 2.2 (`piece_initial_entry_test`, `piece_contact_test`, `postural_fidelity_test`, `buburosto_postural_fidelity_test`, `surface_deprecation_test`, `stability_hotfix_test`, etc.).
- **Empacote**: `DynamicInteraction/package_integration.py` (`git archive` de `DynamicInteraction/game`).

### 1.2 Duas linhas de trabalho coexistindo no histórico

**FATO** (leitura de `git log --oneline -40` e `CHECKPOINT.md`):

- `CHECKPOINT.md` documenta até a **Fase 2.2 · R6 parte 2** (`ee14240`, branch `rose/buburosto-phase-2-2-refinement`): postura/contato/peça via Active Body, 14 suítes × 2, **12 falhas/corrida** como baseline da parte 2. Essa linha não gerou pacote nem validação no Galaxy S25.
- A branch atual `rose/menu-v2` (HEAD `c2b9eb7`) tem nas últimas 40 mensagens **só trabalho de pose/palco/geometria**: blow_grossa (câmera, selo, saliva, língua, glande, garganta), opening (patch, mãos, bandas), nádega/bunda (massa redonda, bandas), folhas de referência novas (`6a101f3`). Não há nessas 40 mensagens commit da linha postural. **OPINIÃO**: são duas frentes que compartilham o mesmo arquivo de palco (`pose_stage.gd`) mas quase não se tocam no motor; risco de conflito baixo hoje, cresce se a frente postural retomar.

### 1.3 Pipeline de render/medição existente

**FATO** (arquivos lidos nesta sessão):

| Ferramenta | Caminho | O que faz |
|---|---|---|
| Render de poses no palco real | `render_measure2.gd` (raiz, 108 linhas, `extends SceneTree`) | Palco real via `PoseRegistry → pose_stage.tscn`, motion OFF, câmeras miradas na pelve (frente/traseira/lado/close), roupa ON/OFF; saída em `measure2-out/renders/<pose>_{front,rear,side,rearclose}_{on,off}.png`; uso no cabeçalho: `xvfb-run -a <godot> --script …` dentro de `DynamicInteraction/game/`. Variante antiga em `measure2-out-12a75ce/` (HEAD `12a75ce`). |
| Motion check | `render_motion_check.gd` (raiz, 89 linhas) | Verificação de movimento. |
| Medição de rasgo | `measure_tear.py` (raiz, 110 linhas) | Medida de tecido. |
| Frame/blow + clipping | `docs/phase-2-2/malha-limpa/blow-rosto/blow_frame.gd` (217 linhas) + `cross.py` | Render de fase do ciclo + bins `.bin` de malha (peça/cabeça/braço/lábios/canal) e clipping triângulo×triângulo — o método das rodadas `CAVIDADE_BUCAL` e `NOITE R1`. Bins prontos em `docs/phase-2-2/malha-limpa/blow-rosto/*.bin`. |
| Montagem de folha | `docs/phase-2-2/malha-limpa/folha_base.py` (35 linhas, PIL) | Colunas rotuladas, célula "SEM RENDER" quando falta — padrão das folhas antes/depois. |
| Sondas das rodadas GLM | Fora do repo: `/home/codespace/blow-scratch/` (`medida_canal.gd`, `medida_noite1.gd`, `render_noite1.gd`, folhas montadas) | Registradas em `RELATORIO_CAMADA2_BLOW_ESSENCIA.md` §10 e `RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` §10. **Não versionadas** — ver §5. |

### 1.4 Referências versionadas (nenhuma inventada)

**FATO** (conferido por `ls`/leitura nesta sessão):

- Índice: `docs/phase-2-2/reference_frames/README.md` (regime do que está fora do repo).
- **Refs novas do blow (principais para `blow_grossa`)**: `docs/phase-2-2/reference_frames/blow_novas/README.md` + `folha_d9988248.jpg`, `folha_5edcd3fc.jpg` e 12 frames individuais `d9988248_t*.jpg` / `5edcd3fc_t*.jpg`. **Correção de estado**: o `PLANO_GLM_BLOW_REFERENCIAS.md` §1.2 dizia que d9988248/5e não estavam versionadas; isso mudou — entraram no repo no commit `6a101f3` ("Add new blow reference sheets d9988248 and 5edcd3fc"), confirmado por `git log` e `ls` nesta sessão. Os **vídeos `.mp4` de origem** continuam fora (só hashes no README).
- Folha diagnóstica 9 poses: `docs/phase-2-2/reference_frames/folha_diagnostica_9poses_53b148d.jpg` (459.754 bytes, `ls -la`).
- Folha opening: `docs/phase-2-2/reference_frames/folha_opening.png`.
- Folhas por pose (8): `docs/phase-2-2/reference_frames/folhas_poses/folha_{base,ride,blow,amazon,ass,boner,cum,titjob}.png` + `RELATORIO.md` (ressalva: quadros de jogo reutilizados de renders antigos).
- Prints Blender dela: `docs/phase-2-2/reference_frames/blender_hibana/` — 56 PNGs, 8 poses × 7 vistas, incluindo `blow_{frontal,perfil,posterior,tresquartos,zperfil,zpost,ztres}.png`.
- Documentos de leitura: `docs/phase-2-2/REFERENCIA_BLOW_INTRODUCAO_5E.md`, `docs/phase-2-2/VIDEO_REPRODUCTION_SPEC.md`, `docs/phase-2-2/video-analysis.md`, `docs/phase-2-2/video-state-analysis.md`, `docs/phase-2-2/lista-consolidada-gaps-0.1.md`.
- **Fora do repo** (declarado, não inventar): frames densos dos vídeos (~344 MB locais, `reference_frames/README.md` §final), V10 "Hurry up already" (sem arquivo; só citações em `pose_stage.gd:4933`, `hibana_blow_grossa.gd:286`, `sex_positions.gd:20-21`), os `.mp4` de d9988248/5edcd3fc, os scratch das rodadas, e as skills do Muse (ver cabeçalho).

### 1.5 Documentos de governança lidos

`AGENTS.md`, `CHECKPOINT.md`, `GUIDELINE.md`, `VALIDATION.md`, `TECHNICAL_DEBT.md`, `ARCHITECTURE.md` (cabeçalho + consulta), `docs/phase-2-2/repo-audit.md`, `docs/phase-2-2/DECISIONS_D1_D5.md`, `docs/phase-2-2/DIAGNOSIS_2_2.md`, `docs/phase-2-2/lista-consolidada-gaps-0.1.md`, `docs/phase-2-2/malha-limpa/cline-glm-blow/PLANO_GLM_BLOW_REFERENCIAS.md`, `…/RELATORIO_CAMADA2_BLOW_ESSENCIA.md`, `…/RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md`, `docs/phase-2-2/malha-limpa/README.md`, `…/blow-rosto/SANDBOX_BOCA_V3_2026-12-16.md`, `…/blow-rosto/RELATORIO.md` (via citações), `docs/phase-2-2/reference_frames/README.md`, `…/blow_novas/README.md`, `…/folhas_poses/RELATORIO.md`. Estado git: `git log -40`, `git status`, `git show --stat c2b9eb7`.

## 2. Estado por sistema vs referências versionadas

Legendas: **FECHADO** = fechado contra ref com medição/leitura de folha registrada; **PARCIAL** = avançou com residual nomeado; **ABERTO** = gap sem fechamento. Toda medida citada vem dos relatórios listados (relatos de rodada anterior, não re-executados nesta auditoria — nenhum render rodou aqui).

### 2.1 Blow (`blow_grossa`) vs refs novas d9988248 + 5edcd3fc

**FATO** (relatos `RELATORIO_CAMADA2_BLOW_ESSENCIA.md` e `RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md`, ambos commitados até `c2b9eb7`):

| Item (refs novas) | Estado | Evidência medida |
|---|---|---|
| Canal/garganta: profundidade, mira, lateral | **FECHADO (guarda intacta)** | 4–5 fases: prof. 31,4→57,9 mm (teto 60 mm, `internal_anatomy.gd:56`), lateral ≤ 0,5 mm, diferença de canal 0,0 mm entre antes/depois nas duas últimas levas |
| Dobra só inserida, reta ao sair | **FECHADO** | rasa 4,3–4,4° (alvo ~1°), funda 11,2° (alvo 11,9°), volta a 4,5° em t75 |
| Garganta alarga por dentro | **PARCIAL** | folga do tubo 8,6→20,2 mm na funda (medido); silhueta "balão/aba atrás do pescoço" persiste — topologia do tubo autorado (residual de `garganta-centrar`/`loop-cbb1072`); zoom de garganta no raio-X não legível |
| Glande sem escada | **PARCIAL** | degrau nas fundas 6,8→5,1 mm (pesos `DEF-Bone.002/001`); costura ainda lê banda no zoom — exige asset de textura |
| Selo labial | **PARCIAL** | pálido, centro 0,68, banda ±9 mm; cruzamentos de lábios na rasa 48→18 (−62%), soma 5 fases 122→106; residual: 12–14 cruzamentos na funda (coroa estica a borda externa) |
| Língua por baixo | **ABERTO (aceite não fechado)** | ponta→lábio 21,3–26,0 mm; aceite do plano era ≤ 15 mm na rasa; `TONGUE_FWD_MM` 8→16→20 |
| Saliva | **PARCIAL (melhorou)** | camada 2: brilho longo na haste, fio/gota rente; sem métrica nova na R1; regra V9 (fio termina no ar) mantida |
| Blush | **PARCIAL** | camada 2 ampliou e centralizou (decal em `DEF-cheek.B/T`, 0 vértice tocado); sem métrica — leitura visual |
| Composição/câmera | **PARCIAL** | retrato fov 36 corta na cintura (v4), cabeça inteira; **paisagem revertida ao estado GAP 1** (fov 50/alvo 0,72) pela revisão do planejador porque o fov 34 cortava a cabeça em ON t25/t50 |
| Bochecha cheia (GAP 6) | **ABERTO** | não tocado na camada 2/R1 (era rosto); teto por osso ~50–55 mm/lado já alcançado antes; fundação = shape key na fonte |
| Franja reta baixa + mecha (GAP 2) | **ABERTO** | não tocado (malha de cabelo); preto já fechado (`cabelo-preto-franjinha`) |
| Tronco ereto/cintura (GAP 11) | **ABERTO** | acoplado ao enquadramento; `STRAIGHTEN_PITCH −0,32`; pacote antigo −0,21/0,20/0,76 rejeitado por regressar canal |
| Corpo dele cortado à esquerda (GAP 12) | **ABERTO** | giro −60° fecha a haste, pernas/mão ainda estranhas com corpo ON; IK da mão de trás não alcança a nuca (erro 48 mm, `blow-rosto/RELATORIO.md`) |
| Ritmo 1,0–1,2 Hz, loop sem parada | **FECHADO** | 1,10 Hz (18 frames @ 19,8 fps), `is_frozen()` sempre falso |
| Teto anatômico com engasgo/retração | **FECHADO** | forçado além do teto: retrai 25 mm sozinha e retorna ao ciclo; rosto sem pino por decisão `8bc40b1` (`ROSTO_PRESERVADO_2026-12-16.md`) |
| Rosto intacto | **FECHADO (regra vigente)** | face 2370→0 cruzamentos em 8 fases (CAVIDADE_BUCAL); cruzamentos internos atuais são do casco fechado por desenho |

Leitura honesta das duas folhas das últimas levas (`folha_camada2_antes_depois.png`, `folha_noite1_antes_depois.png` — **no scratch, fora do repo**): o retrato deu salto visível (enquadramento, selo abraçando, blush, fio+gota de saliva, língua mais visível); a paisagem está no estado da camada 1. **OPINIÃO**: a `blow_grossa` é hoje a pose mais próxima das refs novas em item funcional; o que falta divide-se entre "constante/leitura" (selo funda, língua, sucção do fio) e "fundação de malha" (tubo da garganta, bochecha, franja).

### 2.2 Canal vaginal e abertura/patch (`opening` e patch por pose)

**FATO**:

- **Canal vaginal do blow não entrou** na camada 2 — declarado em `RELATORIO_CAMADA2_BLOW_ESSENCIA.md` §8 ("não sobrou fôlego isolado; exigiria rodada própria com medição de canal vaginal antes/depois"). Nenhum relatório posterior fecha esse item.
- A pose `opening` existe (`poses/hibana_opening.gd`, no menu) e tem folha versionada (`reference_frames/folha_opening.png`); o gap "patch da vagina ainda não igual às referências no corpo" segue aberto (`lista-consolidada-gaps-0.1.md`, adições de 09:07). A anatomia interna (`internal_anatomy.gd`, portais/cavidade) cobre oral; a âncora vaginal da BUBUROSTO foi medida na fase 2.2 (osso `vag`, Fase 1) mas **não há relatório de fechamento visual do canal vaginal contra ref**.
- Na árvore há 2 PNGs não commitados (`assets/hibana_patch_vagina_anus.png` e `_5.png`) — **FATO** de `git status`; sem relatório que os associe a uma medida, não devem ser tomados como estado aprovado.
- Histórico de patch: série de loops versionados (`loop-b26b9ab` "narrow opening patch", `loop-530b717` "patch_opening_v6", `nadega-patch`, `costas-patch`, `loop-b715df4e` cor, `anus-vagina-ref`…), com abertura de mãos/bandas iterada em ~15 commits (`452b934`…`7299540` no log). É a frente mais iterada do momento, atrás do blow. **FATO**: não existe relatório-síntese atualizado do patch; os residuais estão espalhados nos 49 `loop-*/RELATORIO.md` contados nesta sessão.

### 2.3 Outras poses (base, ride, amazon, ass, boner, cum, titjob)

**FATO** (relato `docs/phase-2-2/reference_frames/folhas_poses/RELATORIO.md`, com ressalva de renders antigos):

- Defeitos globais priorizados lá: masculino/pair ilegível em todas as poses com homem; nádegas/quadril fundidos com a coxa (base/amazon/titjob); ride/boner "duas bolhas"; patch inconsistente entre poses; cabelo em lâminas; enquadramento sem a parte julgada (blow/cum/titjob); mãos em garra.
- A linha menu-v2 atacou parte disso **depois** dessa folha: massa redonda de nádega (`296a66f`, `a681f8b`), bandas redondas, mãos de abertura maiores/agrupadas (série até `452b934`), rosto da blow recolado (`28a062f`). **Não existe relatório-síntese "estado por pose após essa leva"** — a folha diagnóstica (`53b148d`) é anterior. **OPINIÃO**: qualquer rodada futura em pose não-blow deve primeiro re-renderizar fresco (o próprio RELATORIO das folhas pede isso) antes de julgar.
- A postura física dessas poses na câmera de jogo está na linha da fase 2.2 (CHECKPOINT R6 parte 2: prone/rear/chair/stand_lean re-mirados, 12 falhas/corrida de baseline) — sem capturas novas e **sem Galaxy S25 em nenhuma etapa**.

### 2.4 Menu / UI

**FATO**:

- `menu_v2` com `pose_registry.gd` + `pose_stage.tscn`/`menu_v2.tscn`; titjob e opening no menu (item 5 da lista consolidada, FEITO em `58ae1f5`).
- Surface depreciada com botão desabilitado (decisão D5, R1 — `CHECKPOINT.md`, `TECHNICAL_DEBT.md`); `chair_lean_deprecation_test.gd` existe (N3 parcial: tronco 38,9°, spec 0±10° inalcançável sem mudar limite de junta — decisão do Lucas pendente, `TECHNICAL_DEBT.md` §R6 N3).
- Câmeras de estação re-miradas na R6 parte 2 (rear/chair/stand_lean ~5–7° de erro, lateral 5–7 mm, BUBUROSTO-only).

### 2.5 Controles e interação

**FATO**:

- `controles_02.gd` (238 linhas) + `teste_controles_02.gd`: PASS nas duas últimas levas (entrada+grossura, mão dele, toque manual).
- `male_body_toggle_test` PASS; `erection_model_test` com 2 falhas pré-existentes (`d6b9831`), pré-condição declarada do 0.2 (`PLANO_GLM_BLOW_REFERENCIAS.md` §4.3).
- Toque/abrir/apertar/controle do pênis e ereção por atrito/lubrificação: **0.2** (em andamento), não bloqueiam o 0.1 (`lista-consolidada-gaps-0.1.md` §"Não bloqueia o 0.1").
- Regra do pênis (Lucas, 2026-12-16): tamanho normal duro é teto, nunca encolher; dobra só inserida; mecanismo único em todas as poses — registrada na mesma lista e respeitada nas levas (canal com 0,0 mm de diferença).

### 2.6 O que nenhuma rodada recente provou

**FATO**: **Zero execução no Galaxy S25** em tudo que foi lido (CHECKPOINT, TECHNICAL_DEBT, relatórios malha-limpa: "Sem prova no Galaxy S25" em todas as levas). O critério final (`VALIDATION.md`) está pendente do aparelho e do usuário. Também não há captura fresca multi-pose posterior à leva de nádega/abertura (as folhas por pose usam renders antigos).

## 3. OPINIÃO HONESTA — chegaremos à semelhança das refs?

**OPINIÃO (tudo desta seção é julgamento, não medição):**

**Sim para a `blow_grossa` no 0.1; parcialmente para o resto.** O blow é o único sistema com alvo versionado, método de prova e métrica fechada; a tendência das últimas três levas (câmera v4, camada 2, noite R1) é de ganho por leva sem regressão de canal. Com 2–4 rodadas no padrão atual, o blow fecha os itens de "leitura" que restam (selo na borda externa da funda, língua ≤ 15 mm com folha por passo, sucção do fio, paisagem com composição nova) e chega a um estado em que o julgamento no S25 é justo. Não chega a "confundível com animação polida" do `GUIDELINE.md` — isso depende de fundação de malha.

**O que é código (rodadas normais):** selo/anel (raio local da parede), língua, sucção do fio, blush, câmera paisagem (nova varredura com guarda de cabeça inteira), perna dele fora do quadro, pitch de tronco pós-enquadramento — gaps 4/5/7/3/1/12/11 do plano, 1–2 rodadas cada, com guardas de canal já estabelecidas.

**O que depende de malha/fonte (Blender → GLB, outra frente):**
1. **Tubo da garganta** — a "aba/balão atrás do pescoço" é topologia do prim autorado; remapeamento já foi ao limite. Reesculpir `canal.garganta` no GLB (`interna/RELATORIO.md` documenta o prim).
2. **Bochecha cheia** — o bulge que falta é em profundidade; osso lateral já no teto (~50–55 mm/lado). Shape key autorada na fonte.
3. **Franja reta/mecha** — a borda da malha do cabelo é curva na fonte; pesos não dobram borda.
4. **Costura da glande** — gradient de albedo/normal na borda tip/shaft (asset de textura versionado; geração em runtime "descartada por performance >3 min", `loop-4ddd9fe`).
5. **Volume/quadril/nádega, saia derretida, babado ride/boner, cabelo longo ondulado** — defeitos da folha integrada (`malha-limpa/README.md`), geometria/textura da fonte, não palco.
6. **Masculino legível (gap 6 global)** — malha dele é frente própria; dentro do blow só dá para compor (cortar/posicionar).

**O que está travado em evidência faltante:**
- **Estado por pose pós-leva de nádega/abertura**: sem render fresco multi-pose ninguém pode dizer se os defeitos da folha por pose ainda valem. Trava a priorização honesta fora do blow.
- **Canal vaginal**: sem medição antes/depois contra ref, qualquer mudança seria palpite — proibido pelo método.
- **S25**: tudo é headless/PC; a experiência final não foi julgada nunca nesta linha. Até haver rodada no aparelho, "semelhança" é opinião de folha, não produto.
- **Rosto 3D novo**: a fundação facial `d8c1236` não se reabre (`TECHNICAL_DEBT.md` §Postura); o rosto da blow tem teto no que osso/decal/cavidade dão. O "rosto derretido/olhos" do gap 8 da lista consolidada não fecha sem fonte nova de rosto.

**Maiores riscos:**
1. **Rosto** — a regra "nunca deformar o rosto" está correta e funcionando (0 cruzamentos), mas põe teto duro na semelhança de boca/bochecha; a pressão por "bochecha cheia" já derreteu o rosto ("32 mm derretia o rosto", `blow-ref-max`). Risco de repetir isso ignorando a fundação.
2. **Clipping profundo** — o alargamento pedido custa +1..+4 cruzamentos de canal nas fundas (medido na R1); cada ganho visual de "engole mais" briga com o teto de 60 mm e com a parede. Guardar a métrica por fase é o que impede regressão silenciosa.
3. **Desempenho no aparelho** — tick novo do palco nunca medido; `pose_stage.gd` tem 5848 linhas e cresce a cada leva; o G6 da peça já tem margem fina (119,8–137,7 µs quieto, `TECHNICAL_DEBT.md` §R6 G6) e o S25 nunca viu nenhuma leva. **Risco de produto maior**: acumular semelhança em PC que o aparelho não sustenta.
4. **Custo de rodada** — cada leva consome variants + folha + bins + suíte; as recentes já mostram fôlego curto (a camada 2 abriu mão do canal vaginal por falta de fôlego). Sem versionar sondas/folhas (§5), cada rodada reconstrói instrumento do zero.

## 4. Plano priorizado para o 0.1

**Agora (próximas rodadas, código de palco/pose, padrão de folha antes/depois com guarda de canal):**
1. **Blow — selo na borda externa da funda** (raio local da parede contra a coroa; a rota do `deep_r` morto aponta o caminho — `RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` §11).
2. **Blow — língua ≤ 15 mm na rasa** com folha de perfil por passo (+2 mm) para não recriar a "aba".
3. **Blow — paisagem**: nova varredura de câmera com guarda "cabeça inteira" medida (v3/v4 cortaram o topo; varrer dy/fov medindo o crop antes de assar).
4. **Blow — sucção do fio de saliva** acompanhando a retirada (hoje segue `shallow`, não a velocidade).
5. **Render fresco multi-pose** (as 9 poses da folha diagnóstica, padrão `render_measure2.gd`) + folha-síntese nova — destrava a leitura das outras poses.
6. **Canal vaginal — rodada própria** com medição antes/depois nas fases (o item que a camada 2 não isolou).
7. **Versionar instrumento** (§5) — barato e destrava todo o resto.

**Deixar para 0.2 (motor/toque, por ordem registrada):**
- Ereção por atrito + lubrificação mudando brilho/saliva ao longo do ciclo (mecanismo único por pose — regra do Lucas).
- Correção do `erection_model_test` (2 falhas de `d6b9831`), sem afrouxar asserção.
- Aperto/sucção tocável, mão ativa na peça/cabeça (N5, `VIDEO_REPRODUCTION_SPEC.md` §0.3 — decisão pendente).
- Evento de fluido no relógio linear vs loop (`blow-grossa-loop/RELATORIO.md`).
- Continuação da fase 2.2 (R7+: oscilação lenta do rear, hotfix, isolamento do foot lock) e o primeiro pacote + S25 dessa linha.

**Só resolve com fonte/malha nova (pedir ao Lucas/Muse, fora do palco):**
- Tubo da garganta reesculpido; bochecha (shape key); franja/mecha (corte de malha); costura da glande (textura); volume de quadril/nádega e saia; masculino; e, se o Lucas quiser rosto além do teto atual, fundação facial nova (reabrir `d8c1236` é decisão dele).

**Não repetir (dívida):** correção só de borda e difusão por vizinhos do contato têxtil sem medição nova (`AGENTS.md`); empilhar campo analítico na pele do rosto (rotas descartadas em `CAVIDADE_BUCAL_2026-12-16.md`); encolher a peça; tocar H16/`EyeBone_*_A01`; chamar `_lift_pelvis`/`_lean_along`/`_lean_chest`/`_open_thighs`; afrouxar asserção para ficar verde.

## 5. O que versionar que falta (para não depender de memória)

**FATO** — tudo abaixo existe hoje só fora do repo ou só como citação:

1. **Sondas das rodadas GLM** (`/home/codespace/blow-scratch/`): `medida_canal.gd`, `medida_noite1.gd`, `render_noite1.gd`, `render_c2_probe.gd`, `render_blow_cam.gd`, `localiza.py`, montadores de folha — citados em `RELATORIO_CAMADA2_BLOW_ESSENCIA.md` §10 e `RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` §10. Versionar em `docs/phase-2-2/malha-limpa/cline-glm-blow/sondas/` (ou `tools/`): sem eles, a próxima rodada reescreve o instrumento e perde comparabilidade byte-a-byte.
2. **Folhas montadas das levas** (`folha_camada2_antes_depois.png`, `folha_cam_sweep.png`, `folha_noite1_antes_depois.png`) e os **JSONs de medida** (`medida_depois.json`, `medida_camada2.json`, bins/`cross_*.txt`) — hoje só scratch. São a "raio-X" da família blow; sem eles os números dos relatórios ficam sem prova anexa.
3. **Prints de raio-X do blow** (`BLOW_GROSSA_RAIOX_2026-12-16.md` referencia imagens fora do repo) — ao menos o raio-X t25/t50 da fase funda.
4. **b1/81 e frames pedidos pelo Lucas que não estão nas folhas** — conforme `reference_frames/README.md` §final, pedir ao Lucas/Muse; não extrair dos vídeos localmente como se fossem alvo.
5. **Renders frescos multi-pose** (item 5 do plano) — versionar a folha-síntese resultante em `reference_frames/`.
6. **Relatório-síntese por pose** pós-leva de nádega/abertura (substituir/atualizar `folhas_poses/RELATORIO.md`, que carrega a ressalva de renders antigos).
7. **Os 2 PNGs de patch não commitados** (`assets/hibana_patch_vagina_anus*.png`): ou commitar com relatório que os meça, ou remover da árvore — estado ambíguo engana o próximo agente (regra de não versionar sonda temporária na árvore, `AGENTS.md`).

**OPINIÃO**: itens 1–2 são os de maior retorno por custo; a regra informal das rodadas ("folha só no scratch, prints de entrega depois do Muse") deixou as últimas três levas sem evidência versionada.

## 6. Dicas práticas para o Lucas (continuar de onde paramos)

**Ordem de leitura (15–20 min):**
1. `AGENTS.md` → `CHECKPOINT.md` (estado publicado + branch de trabalho) → `docs/phase-2-2/lista-consolidada-gaps-0.1.md` (o pedido dele mesmo, com as adições de 09:07).
2. `docs/phase-2-2/reference_frames/blow_novas/README.md` + as duas folhas — o alvo vigente do blow.
3. `docs/phase-2-2/malha-limpa/cline-glm-blow/PLANO_GLM_BLOW_REFERENCIAS.md` (§2 tabela de status e §4 priorização) → os dois relatórios GLM (camada 2 §8 limites, noite R1 §7 residuais + §11 próxima leva).
4. `docs/phase-2-2/reference_frames/README.md` — o que pode ser usado como alvo e o que não está no repo.

**Comandos (Godot 4.7.2; um processo por vez no mesmo projeto; teste `SceneTree` encerra sozinho, sem `--quit-after 1`):**
- Import/limpeza da ponta: `godot --path DynamicInteraction/game --import --quit` (o import da BUBUROSTO deve repetir `queda_labio_mm -15.8` e `verts_boca 435`; `Malformed message!` no adaptador de debug é inofensivo).
- Suítes da frente blow (padrão das rodadas): `godot --headless --path DynamicInteraction/game --script res://tests/blow_grossa_xray_test.gd` e idem `internal_anatomy_test`, `v4_contact_limit_test`, `teste_controles_02`, `male_body_toggle_test` — 0 `SCRIPT ERROR` é pré-condição de entrega.
- Render de palco: `xvfb-run -a godot --path DynamicInteraction/game --script render_measure2.gd -- <pose_id>` (raiz do repo), saída em `measure2-out/renders/`.
- Medida de canal por fase: usar `docs/phase-2-2/malha-limpa/blow-rosto/blow_frame.gd` + `cross.py` como base (bins já versionados nessa pasta) — ou as sondas da §5, se versionadas.
- Folha antes/depois: montar no padrão `docs/phase-2-2/malha-limpa/folha_base.py`; ler inteira antes de declarar melhora.
- Pacote (só quando houver aceite): `python3 DynamicInteraction/package_integration.py` de commit limpo, sem `.godot`/`tests`/`tools`; informar commit, tamanho, SHA-256 e URL; nunca regravar ZIP de release antiga.

**Regras que o Lucas cobrou e valem para qualquer agente:** rosto intocado (0 vértice de rosto; só osso/câmera/anéis), peça nunca encolhida (teto = tamanho normal duro), dobra só inserida, teto 60 mm com engasgo, folha antes/depois com mesma câmera/luz, canal medido nas fases antes/depois, reverter o que não ganhar, nada no S25 declarado sem aparelho.

---

## 7. Custo

- **Custo de runtime novo das últimas levas de blow: não exibido** — "Tick novo não foi medido" (`RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` §8) e "Nenhum custo de runtime novo medido" (`RELATORIO_CAMADA2_BLOW_ESSENCIA.md` §9); a leva não cria nó/malha/passe novo.
- Custo existente medido na linha da peça (fase 2.2, headless): resolvedor de contato 119,8–137,7 µs/tick quieto (`TECHNICAL_DEBT.md` §R6 G6); tick do tecido P95 25,86 ms / P99 29,46 ms na 1.4.10 (`CHECKPOINT.md`).
- **Custo no Galaxy S25: não exibido** — nenhum aparelho executou qualquer uma dessas pontas (`VALIDATION.md`: não apresentar estimativa como medição).

## 8. Próxima rodada sugerida

**Rodada única e curta, só palco, nesta ordem:** (1) versionar as sondas + folhas + JSONs das levas GLM (§5.1–5.2); (2) selo na borda externa da funda com o método do raio local; (3) língua com folha de perfil por passo até ≤ 15 mm; (4) varredura de câmera paisagem com guarda de cabeça inteira medida. Suítes blow obrigatórias no fim; reversão imediata do que não ganhar. Deixar canal vaginal e render fresco multi-pose para a rodada seguinte (são rodadas próprias, não migalhas do blow).

---

*Fim da auditoria. Nada foi commitado; o documento é o único artefato desta rodada.*
