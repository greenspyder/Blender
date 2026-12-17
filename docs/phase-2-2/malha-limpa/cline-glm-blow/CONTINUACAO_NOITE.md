# Continuação da noite — estado consolidado e fila das próximas rodadas (2026-12-17)

| | |
|---|---|
| Agente | GLM/Cline (rodada noturna 5, documentação de continuação) |
| Data | 2026-12-17 |
| Repositório | `greenspyder/Blender`, checkout `/workspaces/Blender` |
| Branch | `rose/menu-v2` |
| HEAD final | `0c914c5` ("Noite R4 patch/abertura: interior menos escuro (medido), maos revertidas documentadas") |
| Escopo | **SOMENTE documento.** Nenhum código do jogo alterado, nenhum render executado, sem loops, **sem commit e sem push**. Nada enviado ao Claude. |
| Verificação de árvore | `git status --porcelain` desta sessão: **nenhum arquivo rastreado modificado** (`git diff` vazio); apenas não rastreados gerados por import — `DynamicInteraction/game/.godot/`, `*.uid` soltos, 2 PNGs de patch não commitados (`assets/hibana_patch_vagina_anus.png` + `_5.png`, com `.import`) e `.import` de PNGs de diagnóstico. Igual ao registro da auditoria. |
| Skills do Muse | **Não existem no repo nem no Codespace** (confirmado pelas rodadas anteriores com `find`, e nada novo apareceu). Os relatórios `SANDBOX_BOCA_{CLAUDE,V2,V3}_2026-12-16.md` são relatos, não skills. Declaro e não invento. |
| Claude | Nada foi enviado ao Claude nesta rodada nem nas anteriores da noite (declarado em cada relatório). |

Método: tudo marcado **FATO** foi verificado por leitura direta dos arquivos citados nesta sessão, ou reproduce números impressos nesses relatórios (com o caminho citado — relatos de rodada anterior não re-executados aqui, nenhum render rodou nesta sessão). O que é **OPINIÃO** está dito como tal. Nenhuma referência ou medida inventada; onde a fonte é relatório anterior, isso está dito. Custo, quando não medido, está escrito **não exibido**.

Fontes lidas inteiras nesta rodada (caminhos):

1. `/workspaces/Blender/AGENTS.md`
2. `/workspaces/Blender/GUIDELINE.md`
3. `/workspaces/Blender/VALIDATION.md`
4. `/workspaces/Blender/CHECKPOINT.md`
5. `/workspaces/Blender/docs/phase-2-2/malha-limpa/cline-glm-blow/AUDITORIA_01_CONTEXT_O.md` (inteira)
6. `/workspaces/Blender/docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md`
7. `/workspaces/Blender/docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_NOITE_R3_CANAL_GARGANTA.md`
8. `/workspaces/Blender/docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_NOITE_R4_PATCH_ABERTURA.md`
9. `/workspaces/Blender/docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_CAMADA2_BLOW_ESSENCIA.md`
10. `/workspaces/Blender/docs/phase-2-2/malha-limpa/cline-glm-blow/PLANO_GLM_BLOW_REFERENCIAS.md`
11. `/workspaces/Blender/docs/phase-2-2/lista-consolidada-gaps-0.1.md`
12. `git log --oneline -15`, `git status --porcelain`, `git diff --stat`, `git branch --show-current`, `git rev-parse HEAD` (esta sessão)

---

## 1. Onde paramos

### 1.1 HEAD final e cadeia da noite

**FATO** (`git log --oneline -15` desta sessão, branch `rose/menu-v2`, HEAD `0c914c5`):

```
0c914c5 Noite R4 patch/abertura: interior menos escuro (medido), maos revertidas documentadas
40e5bba Noite R3 canal vaginal real: mira no tubo medido da malha (raio-X legivel)
64f6303 Fuller opening hands, contact shadow, softer diagonal
5c56036 Pale patch points, smaller opening hands and wing
fcf2ef8 Narrow patch tail lobes, smaller opening hands
bac7ac5 Fuller opening hands, softer lower diagonal
0e08dff Fuller opening hands on crown side
6b91db5 Auditoria 0.1: mapa, estado por sistema, opiniao honesta e plano
1560e1c Hands on opening crown, smaller wing, softer diagonal
6d4418a Fuller opening hands, smaller wing, softer diagonal
45d5683 Fuller opening hands, smaller wing, softer diagonal
c2b9eb7 Noite R1 blow funcional: garganta por profundidade, selo, glande, lingua (clipping medido)
452b934 Fuller opening hands, rounder sides, softer diagonal
851bfe0 Rounder opening sides, smaller hands, softer diagonal
258e259 Smaller opening hands, smaller wing, paler patch
```

**FATO**: a noite foi, em ordem — camada 2 do blow (commitada antes, inclusive em `2db84c1`/`a681f8b` citados pelos relatórios) → **Noite R1** (`c2b9eb7`) → série de ~12 commits de iteração de mãos/patch da `opening` (`258e259`…`64f6303`, os `loop-*` citados pelo R4) → **auditoria 0.1** (`6b91db5`) → mais iteração de mãos → **Noite R3** (`40e5bba`) → **Noite R4** (`0c914c5`).

**FATO**: não existe `RELATORIO_NOITE_R2.md` na pasta `cline-glm-blow/` (listagem desta sessão: só `RELATORIO_NOITE_R1/R3/R4`, `RELATORIO_CAMADA2`, `PLANO`, `AUDITORIA`). A numeração salta de R1 para R3; o vão não tem relatório próprio nesta pasta — declaro, não invento conteúdo para ele.

**FATO (observação honesta sobre commits)**: cada relatório da noite declara, no cabeçalho, "sem commit e sem push — diff deixado na árvore para revisão". O log acima mostra que os diffs da R1, R3 e R4 **hoje estão commitados** (`c2b9eb7`, `40e5bba`, `0c914c5`) — ou seja, o commit aconteceu depois da escrita de cada relatório, no fluxo de revisão. Os relatórios descrevem os diffs; os commits existem no histórico. Árvore rastreada limpa agora (`git diff` vazio nesta sessão).

### 1.2 O que cada rodada fez (arquivos e números-chave)

#### Camada 2 do blow — essência e arte (`RELATORIO_CAMADA2_BLOW_ESSENCIA.md`, base `6a101f3`, diff 2 arquivos, 45+/29−)

- **FATO** — arquivos: `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (câmera retrato fov 45→36; selo pálido `lip 0,92/0,66/0,62 → 0,91/0,72/0,68`, roughness 0,48→0,58, specular 0,55→0,35, centro 0,60→0,68; saliva: brilho longo `gloss_len 0,060+0,035s → 0,085+0,045s`, fio/gota refeitos, regra V9 mantida; blush alpha 0,32→0,45, 60×38 mm, decal em `DEF-cheek.B/T`; língua de palco maior/à frente) e `DynamicInteraction/game/poses/hibana_blow_grossa.gd` (`TONGUE_FWD_MM 8→16`).
- **FATO** — números: diferença de canal **0,0 mm em todas as 4 fases** (prof 31,5/44,7/58,0/44,9 mm; lateral ≤ 0,5 mm); diferença de pixels base×camada2 41,4–56,0%; ritmo 1,10 Hz intacto.
- **FATO** — rejeitado na rodada: câmera v1 (mostrava mais corpo/patch), v3-retrato e v4-paisagem (cortavam o topo da cabeça). **Revisão do planejador** (rodapé do relatório): a paisagem fov 34 cortava a cabeça em ON t25/t50 — paisagem **revertida aos valores GAP 1** (fov 50/alvo 0,72); retrato fov 36 e os ganhos de leitura mantidos.
- **FATO** — limites declarados: canal vaginal não entrou (sem fôlego — exigia rodada própria, depois cumprida pela R3); sem prova no Galaxy S25.

#### Noite R1 — blow funcional contra refs novas d9988248 + 5edcd3fc (`RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md`, base `a681f8b`, diff 2 arquivos, 41+/15−)

- **FATO** — arquivos: `pose_stage.gd` (folga do tubo `widen` abre com a profundidade `0,8 + 5,0·frac^1,15` mm; `seal_off` da parede `+0,003·(prof/60)` m; termo novo `suction` no selo na segunda metade do ciclo; banda do selo ±6→±9 mm; pesos da glande `DEF-Bone.002 0,97→0,975` e `DEF-Bone.001 0,90→0,93`; pressão da língua `−0,022/−0,012`) e `hibana_blow_grossa.gd` (`TONGUE_FWD_MM 16→20`).
- **FATO** — números: canal **0,0 mm de diferença** (prof 31,4→57,9 mm, lateral ≤ 0,5, dobra rasa 4,3–4,4°/funda 11,2°/volta 4,5°); folga do tubo a 55 mm 8,6→**20,2 mm** na funda; degrau da glande 6,8→**5,1 mm** nas fundas; lábios na rasa **48→18 cruzamentos (−62%)**, soma 5 fases 122→106; língua 21,3–26,0 mm — **aceite ≤ 15 mm da rasa NÃO fechado**; engasgo forçado retrai 25 mm sozinha; ritmo 1,10 Hz; 5 suítes PASS/0 falhas.
- **FATO** — rejeitado e revertido: banda do selo ±14 mm (mediu **42** cruzamentos em t00 contra 18–20 do ±9 mm — pior em todas as fases); `deep_r` no ramo profundo da cavidade (ramo **morto**, removido para não deixar código sem efeito; a hipótese da coroa×parede ficou aberta).
- **FATO** — residuais: lábios na funda 12–14 cruzamentos (coroa estica a borda externa — caminho apontado: raio local da parede); zoom de garganta no raio-X não legível (prova da leva é numérica); folha só no scratch.

#### Série de loops da `opening` (`258e259`…`64f6303`, ~12 commits)

**FATO** (log + relatório R4 §1): iteração de mãos de abertura, bandas, asa e patch entre a R1 e a R3/R4; cada passo tem `loop-*/RELATORIO.md` (R4 cita `loop-{7299540,b26b9ab,bac7ac5a,fcf2ef84,5c56036a,0e08dff2}`). Não há relatório-síntese dessa série — a auditoria §2.2 já marcava isso; continua sem síntese.

#### Auditoria 0.1 (`AUDITORIA_01_CONTEXT_O.md`, HEAD da época `c2b9eb7`, commit `6b91db5`)

**FATO** — somente leitura; mapa do projeto (§1), estado por sistema vs refs (§2), opinião honesta (§3), plano priorizado (§4), lista do que versionar (§5), dicas/comandos (§6), custo (§7 — "não exibido" para runtime novo e S25), próxima rodada sugerida (§8). É a fonte da fila da seção 3 deste documento.

#### Noite R3 — canal vaginal real (`RELATORIO_NOITE_R3_CANAL_GARGANTA.md`, base `6b91db5`, diff 1 arquivo, 15+/5−)

- **FATO** — arquivo único: `DynamicInteraction/game/ui/menu_v2/internal_anatomy.gd`, `CANALS["vaginal"]` realinhado ao prim `canal.vaginal` do `hibana.glb` **medido na sessão** (48 anéis × 24 segmentos): `entry (0, 0.9575, 0.047)`, `axis (0, 0.9962, −0.0874)`, `length 0.140`, `deep_axis (0, 0.9966, −0.0827)`, `radius [[0,.0333],[.31,.0432],[.64,.0348],[1,.0282]]`; `friction`, `bone` e `CAPACITY_M` 115 mm intactos; `garganta` intocado.
- **FATO** — defeito corrigido (medido): a declaração antiga descrevia o tubo pré-adaptação; `_collect_canal_skin("vaginal")` não classificava anel de entrada (0/157 verts reproduzidos) e toda a mira vaginal caía no fallback `DEF-spine`, ~95 mm abaixo da boca real. Depois: coleção de pele funciona (556/161 verts ride; 552/183 amazon e ass).
- **FATO** — números decisivos (ride): vértices da peça **dentro do furo** 7/4445 (t00) → **461/4445**; t25 2→**578**; t50 0→**483**; t75 6→**299**. Ponta along/radial t00 79,1/87,6 → 146,1/58,8 mm. Antes a "penetração" era medida contra um canal fantasma. `squeeze_mm` 1,5→~9,5; fricção de palco 0,2→1,6–1,9.
- **FATO** — clipping peça×canal: antes 0 cruzamentos **porque a peça estava fora do canal** (não é mérito); depois 439–853 cruzamentos/fase — o furo real (33–45 mm) é mais estreito que a peça (raio 48–55 mm); reduzir exige alargar o prim no GLB (malha/fonte, fora da rodada).
- **FATO** — guardas: amazon radial 108,3→72,9 mm (t00); ass 136,1→103,1 (t00) e 151,7→82,2 (t50, com 135 verts dentro); boner lat 41,0→7,3. Nenhuma regressão contra o tubo real; amazon/ass ainda fora do furo (track/sep afinado contra o fantasma).
- **FATO** — teto vaginal: pela primeira vez o V4 barrou na vaginal ("limite vaginal: retracao de 25 mm", 1 disparo; na base, 0).
- **FATO** — garganta: zero mudança de código; números idênticos antes/depois (§3.4 do relatório).
- **FATO** — armadilha de método registrada: a 1ª corrida "depois" sobrescreveu os bins da base (mesmos nomes) — refeito com sufixo por tag; `cross.py` lento (~10 min/fase) com a peça dentro do canal.
- **FATO** — testes: 5 suítes PASS; `erection_model_test` mantém 2 falhas pré-existentes de `d6b9831` (fora do escopo, pré-condição do 0.2).

#### Noite R4 — patch vagina/ânus e abertura (`RELATORIO_NOITE_R4_PATCH_ABERTURA.md`, base `40e5bba`, diff 2 arquivos, 9+/4−)

- **FATO** — arquivos: `pose_stage.gd` (`canal.vaginal` na opening: albedo (0,78/0,70/0,74)→**(1,02/0,90/0,94)**; `patch.mesh.anatomica`: (2,05/1,88/1,88)→**(1,80/1,72/1,76)**) e `DynamicInteraction/game/ui/menu_v2/buttock_sulco.gd` (sombra interna lerp 0,96→**0,72**, cor →(0,30/0,09/0,10); AO central k 0,55→**0,35**). `hibana_opening.gd` byte-idêntico.
- **FATO** — diagnóstico da base: mãos em garra com número (pontas 122–155 mm **fora** da pele, sinal +); blob marrom do interior = `patch.mesh.anatomica` com vertex colors assados no GLB escurecidos pelo AO do `buttock_sulco` e luz da cavidade (isolamento em 4 renders); o override `skin.patch.interior` (linha 5401) **não existe** na `body_011` (superfícies reais listadas no relatório); lóbulos vermelhos = saturação de albedo da opening na cauda do patch.
- **FATO** — números: guardas idênticas (cola do patch 7,0/7,1/7,1 mm; lábios 27,1→35,9 mm; spread 70,0/60,4/53,6 mm; mãos 121,8–154,5 mm fora; ritmo 0,25 Hz). Ganho do interior: luminância 0,705→**0,716** (+1,6%), pixels escuros 16,56→16,01%, marrom 2,82→2,72%, sem retorno dos "pontos brancos". **Ganho real porém PEQUENO — não fecha o item 12 da lista consolidada** (declaração do próprio relatório).
- **FATO** — rejeitado e revertido: mãos v1 (curl positivo + alvo mais baixo: médio 146,0→153,5 mm — pior); mãos v2 (pitch invertido `DEF-hand` x −0,18→+0,15: 146,0→159,5 mm — pior). Conclusão medida: sentar as pontas exige re-aim com folha por passo, não ajuste único. Alavanca só de albedo ficou dentro da leva, mas o diagnóstico mostra que o escuro é vcol×AO×luz, não albedo.
- **FATO** — ausências declaradas: **frames b1/81 não existem no repo** (`b1dbcb3e`/`81209057` só como citação; `find` sem resultado); **não há suíte específica da pose `opening` nem do patch** (grep em `tests/` sem resultado); sem prova no Galaxy S25.

### 1.3 O que foi rejeitado na noite (consolidado, com porquê)

**FATO** (todos medidos, dos relatórios citados acima):

| Variante | Por que foi rejeitada | Fonte |
|---|---|---|
| Câmera v1 (retrato fov 43/alvo alto; paisagem fov 44) | Mostrava mais corpo/patch no retrato; cabeça no limite na paisagem | Camada 2 §4/§7 |
| Câmera v3-retrato (fov 40/dy 0,20) e v4-paisagem (fov 31) | Cortavam o topo da cabeça | Camada 2 §4/§7 |
| Paisagem fov 34 da camada 2 | Cortava a cabeça em ON t25/t50 — revertida pelo planejador aos valores GAP 1 (fov 50/alvo 0,72) | Camada 2, revisão do planejador |
| Banda do selo ±14 mm | 42 cruzamentos de lábio em t00 (contra 18–20 do ±9 mm) — pior em todas as fases | R1 §6 |
| `deep_r` no ramo profundo da cavidade | Ramo morto (cavidade só é chamada para lábio/língua, ramo radial) — removido | R1 §6 |
| Mãos da opening v1 (curl positivo + alvo baixo) | Pontas ficaram mais longe (146,0→153,5 mm) | R4 §6 |
| Mãos da opening v2 (pitch invertido) | Pior ainda (146,0→159,5 mm) | R4 §6 |
| Manter a declaração antiga de `CANALS["vaginal"]` | Era o defeito: mira ~95 mm abaixo da boca real do tubo (medido) | R3 §2 |

## 2. Estado consolidado por sistema (fato × opinião)

### 2.1 Blow (`blow_grossa`)

**FATO** (relatos camada 2 + R1; números acima):
- Canal/garganta fechado com guarda intacta: prof 31,4→57,9 mm (teto 60 mm, `internal_anatomy.gd:56`), lateral ≤ 0,5 mm, diferença 0,0 mm em todas as fases nas duas levas; dobra só inserida (11,2° funda, 4,5° ao sair); ritmo 1,10 Hz; engasgo/retração de 25 mm funcionando; rosto sem pino por decisão `8bc40b1` (0 vértice de rosto).
- Folga do tubo alarga com a profundidade (8,6→20,2 mm na funda); glande sem escada melhorou (degrau 6,8→5,1 mm); selo pálido com banda ±9 mm e sucção na retirada; lábios −62% na rasa; saliva com brilho longo + fio/gota (regra V9); blush largo; retrato fov 36 corta na cintura.
- Residuais factuais: língua 21,3–26,0 mm (aceite ≤ 15 mm na rasa não fechado); lábios 12–14 cruzamentos na funda (borda externa); costura da glande ainda lê banda no zoom (exige asset de textura); silhueta "balão/aba atrás do pescoço" do tubo (topologia do prim); zoom de garganta do raio-X não legível; paisagem no estado GAP 1; bochecha cheia (GAP 6) e franja (GAP 2) abertos — fundação de malha.

**OPINIÃO** (auditoria §3, mantenho): a `blow_grossa` é a pose mais próxima das refs novas em item funcional; faltam 2–4 rodadas de "leitura" (selo na borda externa da funda, língua ≤ 15 mm com folha por passo, sucção do fio, paisagem) para um estado justo de julgamento; "confundível com animação polida" do `GUIDELINE.md` depende de fundação de malha.

### 2.2 Canal vaginal

**FATO** (R3): antes da R3 não havia relatório de fechamento do canal vaginal contra ref (auditoria §2.2); a R3 mediu o prim real no GLB e realinhou `CANALS["vaginal"]`; a peça agora ocupa o tubo (299–578 verts dentro por fase na ride) e a mira usa o eixo de pele real; o teto vaginal de 115 mm barrou pela primeira vez. Guardas de amazon/ass/boner/cum melhoraram contra o tubo real.
**FATO** (residual): 439–853 cruzamentos peça×parede por fase — o furo (33–45 mm) é mais estreito que a peça (48–55 mm); amazon/ass continuam com o par fora do furo (radial 72–137 mm). Não há raio-X vaginal no pipeline (o botão cobre só a garganta, por decisão do doc da raio-X); o raio-X vaginal da folha R3 é override só na sonda.

### 2.3 Garganta

**FATO** (R1 + R3): métrica fechada e intocada desde a R1 — prof 31,4→57,9 mm, lateral ≤ 0,5 mm, folga 8,9→20,2 mm entre rasa e funda, dobra 11,1–11,2° funda, engasgo com retração de 25 mm, 0 mudança de código na R3 (medido idêntico). A cauda "balão/aba atrás do pescoço" é topologia do prim autorado — dívida de `garganta-centrar`/`loop-cbb1072`, só resolve na fonte.

### 2.4 Patch/abertura (`opening`)

**FATO** (R4 + loops): pose no menu; folha versionada (`reference_frames/folha_opening.png`); o interior do disco lê menos escuro após a R4 (luminância +1,6%), com guardas do ciclo/canal idênticas; mãos em garra **permanecem** (pontas 122–155 mm fora da pele, duas variantes rejeitadas); disco interno ainda mais escuro que a ref 81; lóbulos/cauda do patch, diagonal da face inferior, asa/slab e fio preto são topologia/geom da casca ou vertex color do GLB. Os 2 PNGs `assets/hibana_patch_vagina_anus*.png` seguem não commitados e sem relatório que os meça (estado ambíguo — auditoria §5.7, R4 §10.5). Não existe suíte da `opening`.

### 2.5 Outras poses (base, ride, amazon, ass, boner, cum, titjob)

**FATO** (auditoria §2.3): a folha por pose (`folhas_poses/RELATORIO.md`) tem a ressalva de renders antigos; a leva de nádega/abertura posterior a ela não tem relatório-síntese nem render fresco multi-pose. A postura física dessas poses está na linha da fase 2.2 (`CHECKPOINT.md` R6 parte 2: rear/chair/stand_lean re-mirados ~5–7°, baseline 12 falhas/corrida em 14 suítes × 2) — sem capturas novas e sem Galaxy S25 em nenhuma etapa.
**FATO** (R3): ride entrou no canal real; amazon/ass seguem fora do furo.

### 2.6 Menu/UI

**FATO** (auditoria §2.4 + CHECKPOINT): `pose_registry.gd` + `pose_stage.tscn`; titjob e opening no menu (`58ae1f5`); Surface depreciada com botão desabilitado (D5); `chair_lean` N3 parcial (tronco 38,9°, spec 0±10° inalcançável sem mudar limite de junta — decisão do Lucas pendente); câmeras de estação re-miradas na R6 parte 2.

### 2.7 Controles

**FATO** (auditoria §2.5 + relatórios): `controles_02.gd` + `teste_controles_02.gd` PASS nas levas da noite (R1 §9, R3 §6, R4 §7); `male_body_toggle_test` PASS; `erection_model_test` mantém 2 falhas pré-existentes de `d6b9831` (blow nasce dura, teste espera murcho→duro) — pré-condição do 0.2, não afrouxar. Toque/abrir/apertar/ereção por atrito são 0.2. Regra do pênis vigente (Lucas, 2026-12-16): tamanho normal duro é teto, nunca encolher; dobra só inserida; mecanismo único — respeitada (canal 0,0 mm de diferença).

### 2.8 O que nenhuma rodada da noite provou

**FATO**: **zero execução no Galaxy S25** em todas as levas (cada relatório declara "Sem prova no Galaxy S25"); tick novo do palco nunca medido (§9/§8 de custo de cada relatório); sem captura fresca multi-pose posterior à leva de nádega/abertura. O critério final (`VALIDATION.md`) continua pendente do aparelho e do usuário.

## 3. Fila ordenada das próximas rodadas (a partir da auditoria §4, atualizada pelo que R3/R4 já cumpriram)

**FATO**: da lista de 7 itens "agora" da auditoria §4, o item 6 (canal vaginal — rodada própria) foi cumprido pela R3 e o item 12 do patch teve ganho parcial medido na R4 (não fecha). A fila abaixo reordena o resto; critérios de aceite são número + print (folha/render lidos), como o método exige.

1. **Versionar o instrumento das rodadas GLM** (auditoria §5.1–5.2; R3 §10.4; R1 §10). Copiar as sondas (`medida_noite1.gd`, `medida_r3.gd`, `medida_r4.gd`, `render_*`, montadores de folha), as folhas (`folha_noite1_antes_depois.png`, `folha_r3_antes_depois.png`, `folha_r4_antes_depois.png`, `folha_camada2_antes_depois.png`, `folha_cam_sweep.png`) e os JSONs/bins de medida para `docs/phase-2-2/malha-limpa/cline-glm-blow/sondas/` (ou `tools/`). Aceite: os arquivos existem versionados e uma rodada seguinte roda a sonda versionada sem reescrever nada. **É barato e destrava todo o resto.** Não repetir: folha só no scratch (as últimas levas ficaram sem evidência anexa).
2. **Blow — selo na borda externa da funda** (auditoria §4.1; R1 §11.1). Atacar o raio local da parede do anel contra a coroa (a rota do `deep_r` morto aponta o caminho: raio da peça na profundidade de chegada do vértice, não na origem). Aceite: cruzamentos de lábio na funda abaixo dos atuais (12–14), sem subir os 18–20 da rasa; print zoom 3/4 e perfil antes/depois com guarda de canal 0,0 mm.
3. **Blow — língua ≤ 15 mm na rasa** (auditoria §4.2; R1 §11.2; plano GAP 5). Avanço por passos de +2 mm com folha de perfil por passo para não recriar a "aba". Aceite: ponta do osso `DEF-tongue.002` → vértice de lábio ≤ 15 mm na rasa, medida; print perfil por passo; cruzamentos lábios/língua sem regressão. Não repetir: avanço grande de uma vez (risco "aba" registrado no plano).
4. **Blow — paisagem** (auditoria §4.3). Nova varredura dy/fov **medindo o crop da cabeça antes de assar** (v3/v4 cortaram o topo; a revisão da camada 2 reverteu o fov 34). Aceite: cabeça inteira medida (crop conferido) + composição da ref d9988248; print ON t25/t50; guarda de canal.
5. **Blow — sucção do fio de saliva** (auditoria §4.4; R1 §11.5). O fio hoje segue `shallow`, não a velocidade de retirada. Aceite: fio/gota acompanham a retirada (leitura por fase t50→t75); print.
6. **Render fresco multi-pose + folha-síntese** (auditoria §4.5). As 9 poses da folha diagnóstica, padrão `render_measure2.gd`; versionar a folha-síntese em `reference_frames/`. Aceite: folha nova existindo, substituindo o estado "renders antigos" de `folhas_poses/RELATORIO.md`; print = a própria folha. Destrava a leitura honesta das poses não-blow.
7. **Re-aim de amazon/ass contra o tubo real** (R3 §10.2). Guarda: radial < 35 mm; folha ON por passo. Aceite: radial medido < 35 mm por fase + verts dentro do furo > 0; print raio-X/zoom.
8. **Mãos da `opening`** (R4 §10.1). Varredura de alvo/orientação COM folha por passo (molde dos loops), ou decisão de produto "mão pousada na banda alta" como estado. Aceite: pontas ≤ ~30 mm da pele com sinal correto, ou decisão registrada do Lucas; print zoom posterior.
9. **Canal vaginal — cruzamentos peça×parede** (R3 §10.1). O código de palco já está no limite; a fundação é alargar o raio do prim `canal.vaginal` no GLB (malha/fonte — pedir ao Lucas/Muse, §5 abaixo). Se antes disso houver rodada de palco, só re-medir e registrar.

**Deixar para 0.2** (ordem registrada, auditoria §4 "0.2"): ereção por atrito + lubrificação (mecanismo único), correção das 2 falhas do `erection_model_test` sem afrouxar asserção, aperto/sucção tocável (N5, decisão pendente), evento de fluido no relógio linear vs loop, continuação da fase 2.2 (R7+) e o primeiro pacote + S25 dessa linha.

**O que NÃO repetir** (consolidado; fontes: `AGENTS.md` §Arquitetura, plano §4.4, auditoria §4, relatórios):

- Correção só de borda e difusão por vizinhos do contato têxtil sem medição nova (`AGENTS.md`).
- Empilhar campo analítico na pele do rosto (rotas descartadas em `blow-rosto/CAVIDADE_BUCAL_2026-12-16.md`); encolher a peça; tocar H16/`EyeBone_*_A01`; chamar `_lift_pelvis`/`_lean_along`/`_lean_chest`/`_open_thighs`; afrouxar asserção para ficar verde (`VALIDATION.md`).
- Banda do selo ±14 mm; `deep_r` em ramo morto; curl positivo e pitch invertido das mãos da opening; paisagem fov 34 sem guarda de cabeça; avanço grande da língua de uma vez.
- Sobrescrever bins/JSONs da base com os do "depois" (armadilha de método da R3 — usar sufixo por tag).
- Commitar PNGs de patch órfãos sem relatório que os meça, ou deixá-los ambiguamente na árvore (auditoria §5.7).

## 4. Como continuar na prática

### 4.1 Ordem de leitura (15–20 min)

1. `AGENTS.md` → `CHECKPOINT.md` → `docs/phase-2-2/lista-consolidada-gaps-0.1.md` (o pedido do Lucas, com as adições de 09:07).
2. `docs/phase-2-2/reference_frames/blow_novas/README.md` + as duas folhas (`folha_d9988248.jpg`, `folha_5edcd3fc.jpg`) — o alvo vigente do blow.
3. `docs/phase-2-2/malha-limpa/cline-glm-blow/PLANO_GLM_BLOW_REFERENCIAS.md` (§2 status, §4 priorização) → `RELATORIO_CAMADA2_BLOW_ESSENCIA.md` (§8 limites) → `RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` (§7 residuais, §11 próxima leva) → `AUDITORIA_01_CONTEXT_O.md` (§2 estado, §4 plano) → `RELATORIO_NOITE_R3_CANAL_GARGANTA.md` e `RELATORIO_NOITE_R4_PATCH_ABERTURA.md` (o que a noite já fechou) → este documento.
4. `docs/phase-2-2/reference_frames/README.md` — o que pode ser alvo e o que não está no repo.

### 4.2 Comandos exatos usados hoje (Godot 4.7.2; **um processo por vez no mesmo projeto**; teste de `SceneTree` encerra sozinho — não passar `--quit-after 1` nesses scripts)

```bash
# Import/limpeza da ponte (o import da BUBUROSTO deve repetir `queda_labio_mm -15.8` e `verts_boca 435`;
# `Malformed message!` no adaptador de debug é inofensivo):
godot --path DynamicInteraction/game --import --quit

# Suítes da frente blow (padrão das rodadas; 0 SCRIPT ERROR é pré-condição de entrega):
godot --headless --path DynamicInteraction/game --script res://tests/blow_grossa_xray_test.gd
godot --headless --path DynamicInteraction/game --script res://tests/internal_anatomy_test.gd
godot --headless --path DynamicInteraction/game --script res://tests/v4_contact_limit_test.gd
godot --headless --path DynamicInteraction/game --script res://tests/teste_controles_02.gd
godot --headless --path DynamicInteraction/game --script res://tests/male_body_toggle_test.gd

# Render de palco (da raiz do repo):
xvfb-run -a godot --path DynamicInteraction/game --script render_measure2.gd -- <pose_id>
# saída em measure2-out/renders/

# Medida de canal por fase: pipeline docs/phase-2-2/malha-limpa/blow-rosto/blow_frame.gd + cross.py
# (bins versionados nessa pasta) — ou as sondas do scratch, se versionadas (item 1 da fila).

# Folha antes/depois: docs/phase-2-2/malha-limpa/folha_base.py (PIL, colunas rotuladas,
# célula "SEM RENDER" quando falta); ler a folha INTEIRA antes de declarar melhora.
```

Disciplina das rodadas (validada na noite): baseline medido antes de editar; mesma câmera/luz antes/depois; canal medido nas mesmas fases com diferença registrada; reverter o que não ganhar; suítes no fim; sem S25 sem aparelho.

### 4.3 Scratch e o que é descartável

**FATO** (listagem desta sessão): o scratch vive em `/home/codespace/blow-scratch/` — `noite1/`, `r3/`, `r4/`, `c2/`, `camada2/`, `antes*`/`depois*`, mais sondas `.gd`, JSONs, bins, logs e folhas. Nada disso está versionado.

- **Descartável** (regenerável): logs (`*.log`, `run_*.out`), crops de diagnóstico (`crop_*.png`, `zoomblob.png`, `crops_blob.png`, `iso_*`, `hide_*`), renders intermediários por variante rejeitada.
- **Vale preservar/versionar** (prova das levas, hoje sem cópia no repo): as folhas montadas (`folha_noite1_antes_depois.png`, `folha_r3_antes_depois.png`, `folha_r4_antes_depois.png`, `folha_camada2_antes_depois.png`, `folha_cam_sweep.png`), os JSONs de medida (`medida_antes*.json`, `medida_depois*.json`, `medida_camada2.json`, `medida_r4_*.json`), os bins com sufixo por tag e as sondas `.gd`. **OPINIÃO** (auditoria §5): itens de maior retorno por custo.
- O scratch é efêmero (Codespace): se a máquina for reciclada, o instrumento e a evidência anexa se perdem — daí o item 1 da fila.

### 4.4 Commitar/pushar com rebase limpo

**FATO** (regras de `AGENTS.md`): commits pequenos, mensagem no imperativo em inglês; autor sem `git config`, prefixo só no primeiro comando da linha:

```bash
GIT_AUTHOR_NAME=ROSE GIT_AUTHOR_EMAIL=dev@local \
GIT_COMMITTER_NAME=ROSE GIT_COMMITTER_EMAIL=dev@local \
git commit -m "mensagem"
```

- Uma branch nova por edição, a partir da ponta publicada que o pedido nomear (a noite toda trabalhou em `rose/menu-v2`).
- Antes de commitar: conferir `git status` — não versionar `.godot`, `__pycache__`, `*.uid` solto, sonda temporária nem ferramenta de auditoria deixada na árvore (os `*.uid` e PNGs órfãos atuais ficam fora do commit).
- Push com rebase limpo: `git fetch` → `git rebase origin/rose/menu-v2` (resolver conflitos commit a commit, rodar as suítes depois do rebase) → `git push`. Sem force-push em branch publicada.
- Atualizar o `CHECKPOINT.md` quando mudar o que está publicado ou medido; hash de ZIP entra depois do pacote, num commit que não altere o jogo.
- **Nesta rodada nada foi commitado nem pushado** — o documento é o único artefato, e a árvore rastreada segue limpa.

## 5. Dicas presente/futuro — o que só anda com malha/fonte nova ou decisão do Lucas

**FATO** — só resolve com Blender → GLB (malha/fonte; pedir ao Lucas/Muse; fora do palco):

1. **Tubo da garganta** — cauda "balão/aba atrás do pescoço" é topologia do prim autorado; remapeamento já foi ao limite (R1 §7, plano GAP 8 fundação).
2. **Bochecha cheia** (GAP 6) — o bulge é em profundidade; osso lateral já no teto ~50–55 mm/lado; shape key autorada na fonte ("32 mm derretia o rosto" — histórico no plano GAP 6).
3. **Franja reta/mecha** (GAP 2) — a borda da malha do cabelo é curva na fonte; pesos não dobram borda.
4. **Costura da glande** (GAP 9) — gradient de albedo/normal na borda tip/shaft; asset de textura versionado (geração em runtime "descartada por performance >3 min", `loop-4ddd9fe`).
5. **Furo do `canal.vaginal`** — alargar o raio do prim para o calibre da peça (R3 §10.1); os cruzamentos 439–853/fase não fecham por parâmetro.
6. **Disco interno do patch** — repintar o vertex color do patch aberto no GLB (pipeline `editar_patch_*.py`; os parâmetros de palco estão no limite, R4 §10.2).
7. **Volume/quadril/nádega, saia derretida, babado ride/boner, cabelo longo ondulado, masculino legível** — defeitos da folha integrada/malha; geometria/textura da fonte, não palco.
8. **Rosto além do teto atual** — a fundação facial `d8c1236` não se reabre sem decisão do Lucas (regra vigente; o "rosto derretido/olhos" da lista consolidada não fecha sem fonte nova de rosto).

**FATO** — evidência que precisa ser versionada e hoje não existe no repo (pedir ao Lucas/Muse ou gerar com relatório):

- **Raio-X em imagem**: não existe **nenhuma** imagem de raio-X versionada — `find` por `*xray*`/`*raio*` retorna só o documento `blow-rosto/BLOW_GROSSA_RAIOX_2026-12-16.md`, o teste e `.uid`s (R3 §1.2). Ao menos o raio-X t25/t50 da fase funda da garganta e o raio-X interno vaginal da R3 (override de sonda) deveriam virar imagem versionada com o relatório que os mede.
- **Frames b1/81**: os vídeos `b1dbcb3e` (1,17 s fechada) e `81209057` (2,50 s mão / 4,33 s interior aberto) citados pela frente `opening` **não têm frames nem folhas no repo** (`find` sem resultado, R4 §1.2); só `folha_opening.png` traz 3 frames rotulados. Pedir ao Lucas/Muse; não extrair dos vídeos localmente como se fossem alvo.
- Frames densos dos vídeos (~344 MB locais) e os `.mp4` de d9988248/5edcd3fc seguem fora, no regime do `reference_frames/README.md`.

**OPINIÃO**: o teto de semelhança do 0.1 sem malha nova é alto no blow (itens de leitura) e médio no resto; o que destrava a próxima leva mais barata é versionar o instrumento (fila item 1), não mais um ajuste de constante.

---

## 6. Residuais honestos e riscos

**FATO** (residuais medidos, com fonte):

- Língua 21,3–26,0 mm — aceite ≤ 15 mm na rasa não fechado (R1 §3.6/§7).
- Lábios na funda 12–14 cruzamentos, pior 5,3–6,6 mm — coroa estica a borda externa (R1 §7).
- Canal: +1..+4 cruzamentos nas fundas — efeito colateral do alargamento pedido; acompanhar (R1 §7).
- Peça×parede vaginal 439–853 cruzamentos/fase; furo 33–45 mm vs peça 48–55 mm (R3 §3.2/§7).
- Amazon/ass fora do furo (radial 72–137 mm contra o tubo real) (R3 §3.3/§7).
- Mãos da opening: pontas 122–155 mm fora da pele; duas variantes pioraram (R4 §3/§6/§10).
- Disco interno ainda mais escuro que a ref 81; lóbulos/cauda, diagonal, asa/slab, fio preto = geom/vcol (R4 §8/§10).
- `pior_mm` do `cross.py` lê profundo demais em tubo aberto — o número primário é a contagem de cruzamentos + verts dentro do furo (R3 §7.5).
- 2 PNGs de patch órfãos na árvore sem medição; sem suíte da `opening`; `erection_model_test` 2 falhas pré-existentes.
- Governança: relatório-síntese por pose pós-leva de nádega/abertura não existe; folhas por pose usam renders antigos (auditoria §2.2/§2.3).

**FATO** (riscos):

1. **Desempenho no aparelho nunca medido** — zero execução no Galaxy S25 em toda a linha (cada relatório declara); o critério final é do Lucas no aparelho (`VALIDATION.md`). Risco de produto maior: acumular semelhança em PC que o aparelho não sustenta (auditoria §3, risco 3).
2. **Tick** — o tick novo do palco nunca foi medido em nenhuma leva da noite (cada §de custo: "Tick novo não foi medido"); `pose_stage.gd` tem 5848 linhas e cresce a cada leva; o G6 da peça tem margem fina (119,8–137,7 µs/tick quieto, `CHECKPOINT.md` §R6 G6); tick do tecido P95 25,86 ms / P99 29,46 ms na 1.4.10 (`CHECKPOINT.md`).
3. **Custo de rodada** — cada leva consome variants + folha + bins + suíte; a camada 2 já abriu mão do canal vaginal por falta de fôlego; as sondas/folhas não versionadas fazem cada rodada reconstruir instrumento do zero (auditoria §3, risco 4). `cross.py` leva ~10 min/fase com a peça dentro do canal (R3 §7).
4. **Rosto** — a regra "nunca deformar o rosto" funciona (0 cruzamentos), mas põe teto duro em boca/bochecha; a pressão por "bochecha cheia" já derreteu o rosto uma vez (plano GAP 6).
5. **Clipping profundo** — cada ganho visual de "engole mais" briga com o teto de 60 mm e com a parede; a métrica por fase é o que impede regressão silenciosa (auditoria §3, risco 2).

---

## 7. Custo

- **Custo de runtime novo das levas da noite: não exibido** — "Tick novo não foi medido" em `RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` §8, `RELATORIO_NOITE_R3_CANAL_GARGANTA.md` §8, `RELATORIO_NOITE_R4_PATCH_ABERTURA.md` §9 e `RELATORIO_CAMADA2_BLOW_ESSENCIA.md` §9; nenhuma das levas cria nó/malha/passe novo.
- Custo existente medido, herdado de outras linhas: resolvedor de contato da peça 119,8–137,7 µs/tick quieto (`CHECKPOINT.md` §R6 G6); tick do tecido P95 25,86 ms / P99 29,46 ms na 1.4.10 (`CHECKPOINT.md`).
- **Custo no Galaxy S25: não exibido** — nenhum aparelho executou qualquer uma dessas pontes (`VALIDATION.md`: não apresentar estimativa como medição).

---

*Fim do documento de continuação. Nada foi commitado nem pushado; o documento é o único artefato desta rodada. Nada enviado ao Claude.*







