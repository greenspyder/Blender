# Noite R14 GLM blow — GAP2 franja / GAP6 bochecha / GAP9 glande, só código seguro (2026-12-17)

Agente: GLM/Cline. Base: HEAD `c9260c6` (`rose/menu-v2`, "Rodada 13 noite:
paisagem blow var1…"). Uma rodada, sem loops: no máximo uma tentativa de
código por gap, medida antes/depois, revertida se não ganhar. **Sem commit
e sem push** — o diff deixado na árvore é só comentário (§2). Nada enviado
ao Claude.

Lidos nesta sessão: `AGENTS.md`,
`PLANO_GLM_BLOW_REFERENCIAS.md` (§GAP 2/6/9 e §4),
`AUDITORIA_01_CONTEXT_O.md`, `RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md`
(degrau 6,8→5,1 mm), `docs/phase-2-2/reference_frames/blow_novas/README.md`
+ `folha_d9988248.jpg` (lida inteira). **Skills do Muse: não existem no
repo nem no Codespace** (declarado, não inventado — mesmo resultado da
auditoria 01).

## 1. Diagnóstico por gap (evidência)

### GAP 2 — franja reta baixa + mecha

- Evidência: `pose_stage.gd:1259 _shape_blow_hair_front` — a única alavanca
  da franja na `blow_grossa` é **modelagem de vértice** da `hair_front_004`
  em runtime (janela y>1,62, queda 60 mm, stretch da mecha). A borda curva
  vem da malha do cabelo no GLB (`assets/hair11.glb`); o plano (§4.2) já
  nomeia a fundação: "borda reta da franja na fonte (corte de malha) —
  pesos não dobram a borda curva da folha".
- Crop fresco lido (scratch `r14/gap2_franja_evidencia.png`, retrato OFF
  t25, câmera do palco): a borda da franja lê **em arco** sobre a testa e
  a mecha desce em massa diagonal — igual ao residual de
  `cabelo-preto-franjinha/RELATORIO.md`.
- **Conclusão: bloqueado-por-malha.** Não há caminho de código seguro
  dentro das constraints desta rodada: material/cor já fechou (preto
  absoluto `hair.sam.007/009`, `cabelo-preto-franjinha`) e cobertura nova
  exigiria geometria; qualquer mudança de forma passa por vértice
  (proibido aqui: "nada de deformar"). Fundação: corte de borda em Blender
  na fonte do cabelo.

### GAP 6 — bochecha cheia

- Evidência: `hibana_blow_grossa.gd:75` `CHEEK_OUT_M := 0.048` (+0,7 em
  `DEF-cheek.T`), deslocamento **lateral por osso**; histórico
  (`blow-ref-max`, `ANEL_LINGUA_MECHA`) mostra teto prático ~50–55 mm/lado
  ("32 mm derretia o rosto" antes da régua atual). O volume que a ref
  (d9988248 t=2,8 s) mostra é **em profundidade, para a câmera** — o plano
  §GAP 6 e a auditoria §3 nomeiam a fundação: shape key de bochecha na
  fonte.
- Mecanismo por material/luz existente: o decal do blush
  (`pose_stage.gd:~2535`, ShaderMaterial unshaded ancorado em
  `DEF-cheek.B/T`) — único mecanismo de "sombra/cor sobre a bochecha sem
  tocar vértice" do palco.

### GAP 9 — glande proporcional sem escada

- Evidência: `pose_stage.gd:5085` pesos de diâmetro oral
  `[["DEF-Bone.002", 0.975], ["DEF-Bone.001", 0.93]]` (R1: degrau nas
  fundas 6,8→5,1 mm). Residual R1: "glande ainda lê banda distinta da
  haste" — causa nomeada: costura da textura baked (`piece_shaft/tip`),
  asset, não código (`loop-4ddd9fe`: geração em runtime descartada,
  >3 min).

## 2. Tentativas (1 por gap) e números antes/depois

Método: sonda `medida_noite1.gd` da R1 (scratch `r14/`, bins + métricas,
5 fases, corpo ON) e renders `render_noite1.gd` (retrato OFF 4 fases +
paisagem ON + raio-X, gl_compatibility via xvfb). Baseline "antes" medido
no HEAD `c9260c6`; "depois" com a variante. 0 `SCRIPT ERROR` nos 4 logs de
render/medida.

### GAP 9 — tentativa: pesos 0,975/0,93 → 0,98/0,95 (degraus 2%/3%)

| Fase | degrau antes → depois (mm) | prof. antes → depois (mm) | lateral (mm) |
|---|---|---|---|
| t00 | 4,0 → 4,1 | 31,4 → 31,4 | 0,5 → 0,5 |
| t25 | 5,4 → 5,4 | 44,7 → 44,7 | 0,2 → 0,2 |
| t45 | 5,1 → 5,2 | 57,3 → 57,3 | 0,0 → 0,0 |
| t50 | 5,1 → 5,2 | 57,9 → 57,9 | 0,0 → 0,0 |
| t75 | 5,5 → 5,6 | 44,9 → 44,9 | 0,1 → 0,1 |

- **Sem ganho**: o degrau não caiu (5,1 → 5,2 mm nas fundas; ruído
  ±0,1 nas outras fases) e os raios p98 da glande subiram ~+1,4 mm
  (63,8→65,4 na t50), afastando o "um pouco menor que a haste" da ref 5e.
- **Revertida.** O degrau residual não vem dos pesos de osso — é a
  costura de albedo/normal da textura baked na junção tip/shaft (asset
  versionado; gerar em runtime já foi descartado por performance).
  **Conclusão: bloqueado-por-asset/textura** para o que resta da banda
  (a proporção em si já está fechada desde a R1). O resultado negativo
  ficou registrado em comentário no bloco (`pose_stage.gd:~5082`) — única
  alteração de código da rodada na árvore (3 linhas de comentário, nenhum
  comportamento).

### GAP 6 — tentativa: realce de volume por material (mecanismo do blush)

- Implementação: par de decals `CheekLight` (SphereMesh + shader unshaded
  pálido 1,0/0,93/0,88, alpha pico 0,12, mesmo mecanismo/ancoragem
  `DEF-cheek.B/T` do blush), posicionado no bojo acima do blush. Três
  placements medidos (0,054/0,020·lerp 0,62 → 0,042/0,012·lerp 0,55 →
  ancorado no plano do blush 0,052/0,016·lerp 0,55, ±0,014 lateral).
- Medida (diff de pixels antes × depois, t50): o realce aterrissa no rosto
  (566 px com diff>5, Δ luminância +9,1 onde atua; pico de diff 134 só na
  borda da silhueta, x~21 — o decal passa da borda do rosto).
- Leitura visual (folha `r14/folha_gap6_zoom.png` +
  `folha_gap6_bochecha.png`, lidas inteiras, zoom t50 antes × depois):
  **antes e depois praticamente indistinguíveis** — o +9 de luminância é
  tão difuso que não lê como convexidade; a bochecha segue "menos cheia
  que a referência". Sem mancha dura (não reproduziu o "blob"), mas
  também sem ganho.
- **Revertida** (as três edições removidas; `git diff` final = só o
  comentário do GAP 9). **Conclusão: bloqueado-por-malha** — o volume em
  profundidade não se fakes com luz neste material; fundação é shape key
  de bochecha na fonte (§GAP 6 do plano).

### GAP 2 — sem tentativa (bloqueado, §1)

Crop de evidência gerado; nenhuma linha de código tocada.

## 3. Testes (estado final da árvore, Godot 4.7.2 headless)

| Suíte | Resultado |
|---|---|
| `internal_anatomy_test` | `RESULT PASS` |
| `v4_contact_limit_test` | `RESULT PASS` |

0 `SCRIPT ERROR` nos dois logs e nos 4 logs de render/medida. Canal
intacto em todas as fases (tabela §2 — prof./lateral idênticos ao antes: a
tentativa do GAP 9 foi a única que tocou a peça e foi revertida).

## 4. Custo

**Não exibido** — nenhum tick novo medido; a tentativa do GAP 6 criava 2
nós (revertidos); o estado final não adiciona nó, malha nem passe. Sem
qualquer execução no Galaxy S25 (sem aparelho nesta sessão) — nada
declarado como validação no aparelho.

## 5. Residual e próxima frente

- **GAP 2**: franja em arco + mecha longa → corte de borda da
  `hair_front_004` em Blender (fonte do cabelo); pesos/vértice em runtime
  já são a rota proibida ou esgotada (`loop-ddd3bcf` rejeitado, triângulo
  de testa).
- **GAP 6**: bochecha menos cheia → shape key de volume na fonte
  (Blender → GLB); osso lateral no teto ~48–55 mm/lado; realce por luz
  medido e insuficiente (esta rodada).
- **GAP 9**: banda da junção → gradiente de albedo/normal na costura
  tip/shaft da textura baked (asset versionado); pesos de osso medidos e
  esgotados (R1 + esta rodada).

## 6. Caminhos do scratch (fora do repo, nada versionado)

- Sondas: `/home/codespace/blow-scratch/r14/{medida_noite1,render_noite1}.gd`
  (cópias das da R1).
- Medidas: `r14/{antes,gap9}/medida_*.json` + logs `medida_*.log`.
- Renders: `r14/render_antes/`, `r14/render_gap6/`, `r14/render_gap6b/`,
  `r14/render_gap6c/` + logs.
- Folhas/crops: `r14/folha_gap6_bochecha.png`, `r14/folha_gap6_zoom.png`,
  `r14/gap2_franja_evidencia.png`; testes: `r14/teste_*.log`.

---

*Fim da R14. Sem commit, sem push, sem prova no Android. Nenhuma
referência inventada; skills do Muse ausentes, declarado.*
