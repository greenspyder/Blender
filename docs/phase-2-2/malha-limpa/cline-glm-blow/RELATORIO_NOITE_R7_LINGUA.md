# Noite R7 GLM blow — língua por baixo a ≤ 15 mm na fase rasa (2026-12-17)

Agente: GLM/Cline. Base lida e ponto de partida: HEAD `9cfb0e4`
(`rose/menu-v2`, inclui a R6 selo funda). Sem commit e sem push — diff
deixado na árvore para revisão. Nada foi enviado ao Claude. Uma única
rodada, sem loops infinitos: baseline medido antes de editar, duas
sondas de sensibilidade medidas (uma refutada e revertida), leva final
em escada de −2 mm por passo com crop por passo.

## 1. Refs, guias e skills lidos (com caminhos) e como apliquei

### 1.1 Documentos de governança

| Ref | Caminho | Como apliquei |
|---|---|---|
| AGENTS.md | `/workspaces/Blender/AGENTS.md` | Escopo único, sem commit/push, não versionar `.godot`/`*.uid`/folha, não tocar rosto/malha/H16/fonte, não encolher a peça, reverter o que não ganhar |
| GUIDELINE.md | `/workspaces/Blender/GUIDELINE.md` | "Lábio volumoso, que envolve… boca com profundidade visível"; Android decide (sem aparelho aqui — declarado) |
| VALIDATION.md | `/workspaces/Blender/VALIDATION.md` | Baseline antes de mudar; reproduzir o defeito; medir o que aparece; folha lida inteira antes de concluir; não afrouxar asserção |
| CHECKPOINT.md | `/workspaces/Blender/CHECKPOINT.md` | Estado publicado (1.4.10 `dc66ecb`); branch `rose/menu-v2` é a linha de palco |
| CONTINUACAO_NOITE.md | `docs/phase-2-2/malha-limpa/cline-glm-blow/CONTINUACAO_NOITE.md` | Fila §3 item 3 (esta rodada); disciplina §4.2; armadilha de método (sufixo por tag nos bins); NÃO repetir "avanço grande da língua de uma vez" |
| AUDITORIA_01_CONTEXT_O.md | `docs/phase-2-2/malha-limpa/cline-glm-blow/AUDITORIA_01_CONTEXT_O.md` | §4 item 2 = aceite ("ponta do osso `DEF-tongue.002` → vértice de lábio ≤ 15 mm na rasa, medida; print perfil por passo; cruzamentos sem regressão"); §5 instrumento não versionado |
| RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md | `…/cline-glm-blow/RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` | §3.6 tabela da língua (26,0/21,3/23,7/23,7/24,5 mm) — métrica reproduzida; §7 aceite ≤ 15 mm não fechado; §11.2 método da escada; instrumento reusado sem alteração |
| RELATORIO_NOITE_R6_SELO_FUNDA.md | `…/cline-glm-blow/RELATORIO_NOITE_R6_SELO_FUNDA.md` | Guarda de não-regressão do selo (lábios funda 0/0); §10 próxima leva = esta rodada |
| Sandbox boca v2 | `docs/phase-2-2/malha-limpa/blow-rosto/SANDBOX_BOCA_V2_2026-12-16.md` | Curva da língua: avanço/pressão **contínuos por smoothstep da fase rasa, sem waypoint** — respeitado: a alavanca é multiplicada pelo `shallow` smoothstep que já existia |
| Sandbox boca v3 | `docs/phase-2-2/malha-limpa/blow-rosto/SANDBOX_BOCA_V3_2026-12-16.md` | Limite de olhar 16° não reaberto; disciplina de medida Godot real antes/depois |
| Sandbox boca v1 | `docs/phase-2-2/malha-limpa/blow-rosto/SANDBOX_BOCA_CLAUDE_2026-12-16.md` | Fronteiras: cavidade em meia do palco é a rota; rosto sem pino (`8bc40b1`) |
| blow-rosto (pipeline) | `docs/phase-2-2/malha-limpa/blow-rosto/RELATORIO.md`, `blow_frame.gd`, `cross.py`, `ROSTO_PRESERVADO_2026-12-16.md` | Método bins `.bin` + `cross.py` (triângulo×triângulo) reusado da R1/R6 sem alteração; rosto preservado |

### 1.2 Referências visuais da fase rasa (lidas como imagem)

| Ref | Caminho | Como apliquei |
|---|---|---|
| Frame rasa d9988248 t1.5s | `docs/phase-2-2/reference_frames/blow_novas/d9988248_t1.5s.jpg` | O alvo desta rodada: língua por baixo da haste com a ponta **visível** rente ao lábio inferior na fase rasa |
| Frame rasa 5edcd3fc t1.4s | `…/blow_novas/5edcd3fc_t1.4s.jpg` | Mesma leitura na introdução: lábios selando, língua sob a haste |
| Folha d9988248 (zoom boca) | `…/blow_novas/folha_d9988248.jpg` | Zoom rosto/boca: língua/saliva na rasa e retirada; usada no topo da folha da rodada |
| Folha 5edcd3fc | `…/blow_novas/folha_5edcd3fc.jpg` | Idem, introdução |
| README das refs novas | `…/blow_novas/README.md` | "Língua por baixo da haste, ponta visível na fase rasa/retirada"; regras vigentes (rosto intacto, sem deformar) |

### 1.3 Guias e skills

- Lidos e aplicados: `AGENTS.md`, `GUIDELINE.md`, `VALIDATION.md`,
  `CHECKPOINT.md`; padrão de folha
  `docs/phase-2-2/malha-limpa/folha_base.py` (PIL, colunas rotuladas)
  e crops no padrão `r6/crops_boca.py` — replicados em
  `r7/crops_folha_r7.py` (no scratch).
- **Skills do Muse: não existem no repo nem no Codespace** (nenhum
  arquivo de skill encontrado; os relatórios sandbox boca v1–v3 são
  relatos, não skills). Declaro e não invento.

## 2. Diagnóstico medido (reproduzir o defeito antes de corrigir)

Na base `9cfb0e4`, com o instrumento intacto da R1
(`/home/codespace/blow-scratch/noite1/medida_noite1.gd`, bins +
`cross.py`), o baseline REPRODUZIU os números da R1/R6:

- Língua (`lingua_labio_mm`, ponta do osso `DEF-tongue.002` → vértice
  de lábio mais baixo): **26,0 / 21,3 / 23,7 / 23,7 / 24,5 mm**
  (t00/t25/t45/t50/t75) — o aceite ≤ 15 mm na rasa está aberto na base.
- Clipping: t00 84/18/43, t25 114/41/56, t45 179/**0**/62, t50
  182/**0**/62, t75 141/21/56 (face/lábios/canal) — o selo funda da R6
  (0/0) está na base.
- Profundidade 31,4/44,7/57,3/57,9/44,9 mm; lateral ≤ 0,5; dobra
  4,3/4,4/11,1/11,2/4,5°; folga do tubo 8,9/16,8/20,2/19,7/16,7 mm;
  glande passo 4,0/5,4/5,1/5,1/5,5 mm; ritmo 1,10 Hz.

## 3. O que mudou (arquivos alterados)

**Um arquivo, uma constante** — só camada de pose; **nenhum vértice de
rosto, nenhuma malha, nenhum osso H16, nenhuma fonte, nenhuma peça
encolhida, selo/garganta/canal/vaginal intocados**:

1. `DynamicInteraction/game/poses/hibana_blow_grossa.gd`
   - `TONGUE_FWD_MM` 20,0 → **4,0** (avanço da ponta da língua na fase
     rasa, multiplicado pelo `shallow` smoothstep já existente — curva
     contínua do sandbox v2, sem waypoint).

`git diff --stat`: 1 arquivo, +1/−1 (comentário de método no código,
citando as sondas A/B desta rodada).

## 4. Sondas de sensibilidade (medidas; a refutada foi revertida)

- **Sonda A — `TONGUE_FWD_MM` 32 (avanço "para frente" na convenção
  antiga):** t00 26,0 → **37,1 mm** (PIOR), t25 21,3 → 26,1. **Refutou
  o sinal implícito na leitura da R1** ("16→20 melhorou"): nesta malha,
  aumentar `TONGUE_FWD` RECOLHE a ponta; o ganho da R1 veio da pressão
  de palco (`_press_blow_tongue`), que mudou junto naquela leva.
  Revertida. Evidência: `r7/sondaA/medida_sondaA_tongue32.json`.
- **Sonda B — `TONGUE_FWD_MM` 8:** t00 26,0 → **16,3**; t25 → 17,2;
  t75 → 23,8; fundas 23,7/23,7 intactas (o termo é × `shallow`, zero na
  funda). Sensibilidade ≈ −0,8 mm por −1 mm. Evidência:
  `r7/sondaB/medida_sondaB_tongue8.json`.
- **Escada até o aceite (fila §3.3 / R1 §11.2, sem "avanço grande de
  uma vez"):** passo 2 (`6`) = **15,0** mm t00 (limítrofe); passo 3
  (`4`) = **13,9** mm t00 — abaixo do aceite com margem. Cada passo
  medido; o passo 3 só foi assado depois do crop ler sem "aba".


## 5. Medidas antes × depois (Godot 4.7.2 real, mesmo método da R1)

Sonda `medida_noite1.gd` intacta, fases t00/t25/t45/t50/t75, corpo dele
ON, bins com sufixo por tag (armadilha R3 respeitada): `r7/antes/`
(base `9cfb0e4`) e `r7/passo3/` (r7).

### 5.1 Língua — métrica da R1, ponta → lábio (mm)

| Fase | antes (9cfb0e4) | depois (r7) | Δ |
|---|---:|---:|---:|
| t00 (rasa) | 26,0 | **13,9** | −12,1 |
| t25 (meio) | 21,3 | 16,1 | −5,2 |
| t45 (funda) | 23,7 | 23,7 | 0,0 |
| t50 (funda) | 23,7 | 23,7 | 0,0 |
| t75 (retirada) | 24,5 | 23,6 | −0,9 |

**Aceite da rodada (t00 ≤ 15 mm): FECHADO — 13,9 mm**, medido com a
mesma métrica da R1 (mesma sonda, byte-idêntica). Fundas inalteradas
(a ponta fica oculta pela profundidade, como o pedido admite); t75
(retirada) também melhorou — é onde a ref d9988248 t1.7s mostra
língua/saliva.

### 5.2 Guardas: canal, dobra, glande, selo, ritmo (antes → depois)

| Guarda | antes → depois |
|---|---|
| Profundidade (mm) | 31,4/44,7/57,3/57,9/44,9 → idêntico (teto 60 mm intacto) |
| Lateral (mm) | 0,5/0,2/0,0/0,0/0,1 → idêntico |
| Dobra (graus) | 4,3/4,4/11,1/11,2/4,5 → idêntico |
| Folga do tubo 55 mm (mm) | 8,9/16,8/20,2/19,7/16,7 → idêntico (garganta alarga por dentro, intacto) |
| Glande passo máx (mm) | 4,0/5,4/5,1/5,1/5,5 → idêntico |
| Contato | `contato`/`no_limite` idênticos por fase |
| Ritmo | 1,10 Hz → idêntico; engajamento 3 ciclos idêntico valor a valor |
| Selo (toro/anel, `_update_lip_ring`) | intocado — ver §5.3 |

Diferença de canal em todas as fases: **0,0 mm**.

### 5.3 Clipping triângulo × triângulo (peça × superfície), antes → depois

| Fase | face | lábios | canal |
|---|---|---|---|
| t00 | 84 → 84 | **18 → 18** | 43 → 43 |
| t25 | 114 → 114 | **41 → 41** | 56 → 56 |
| t45 | 179 → 179 | **0 → 0** | 62 → 62 |
| t50 | 182 → 182 | **0 → 0** | 62 → 62 |
| t75 | 141 → 141 | **21 → 21** | 56 → 56 |

**15/15 células idênticas** (mesmos "onde"/pior/centro, `r7/cross_*.txt`)
— o selo funda da R6 (0/0) não regrediu; face/canal idênticos; a língua
avançou **sem** criar cruzamento novo peça×lábios.

## 6. Renders e leitura visual (lidos inteiros antes de concluir)

- Godot real via `xvfb-run` (`gl_compatibility`), sonda
  `render_noite1.gd` da R1 sem alteração: `r7/render_base/` (base
  `9cfb0e4`) e `r7/render_p3/` (r7), 7 quadros cada, **0
  `SCRIPT ERROR`** nos dois logs.
- Folha: **`/home/codespace/blow-scratch/r7/folha_r7_antes_depois.png`**
  (1344×4337; refs novas em cima; ANTES `9cfb0e4` à esquerda, DEPOIS r7
  à direita; 7 linhas) — lida inteira.
- Crops da boca (4 fases, base × r7):
  **`/home/codespace/blow-scratch/r7/crops_boca_r7.png`** — lido. Na
  **t00 rasa** a ponta da língua (tom avermelhado) aparece **por baixo
  da haste, rente ao lábio inferior** — a leitura da ref d9988248
  t1.5s — sem "aba", sem espinho, sem círculo; rosto/olho/blush/saliva
  intactos. Em t25/t75 a ponta também lê um pouco mais presente sob a
  haste (consistente com a ref de retirada t1.7s). Em t50 (funda) a
  boca lê igual (pontal oculto pela profundidade).
- Diff de pixels por quadro (mesma câmera/luz, `r7/diff_px_r7.py`):
  t00 **47 px** (0,005% do quadro), t25 158, t50 23, t75 237, paisagem
  23, raio-X t25 23, **raio-X t50 0 px** — todas as diferenças confinadas
  à bbox da boca (y 173–444); nenhum cambio fora da boca.
- Prints de entrega para o Lucas: do Muse depois; esta folha é de
  verificação e ficou **só no scratch** (nada versionado dela).

## 7. Testes (Godot 4.7.2 headless, pós-mudança)

| Suíte | Resultado |
|---|---|
| `blow_grossa_xray_test` | **FAILURES 0** (exit 0) |
| `internal_anatomy_test` | `RESULT PASS` |
| `v4_contact_limit_test` | `RESULT PASS` |
| `teste_controles_02` | PASS, `0 falhas` |
| `male_body_toggle_test` | `RESULT PASS` |

Logs: `/home/codespace/blow-scratch/r7/teste_*.log` (5× exit 0, 0
`SCRIPT ERROR`). Nenhuma asserção afrouxada.

## 8. Custo

Nenhum nó, malha ou passe novo: a leva muda **uma constante** que já
existia (`TONGUE_FWD_MM`, aplicada ao osso `DEF-tongue` no quadro da
pose). Tick novo do palco não foi medido (padrão das rodadas da noite
declarado: não exibido). `cross.py` foi o passo mais longo
(~1 min/célula nas fundas).


## 9. Limites, residual e prova no aparelho

- **Sem prova no Galaxy S25** (não há aparelho nesta sessão) — critério
  final continua sendo o do Lucas no aparelho (`VALIDATION.md`).
- **t25 ficou em 16,1 mm** — o aceite do plano é a rasa (t00); se o
  Lucas quiser ≤ 15 mm também no meio do ciclo, a alavanca é a mesma
  constante com um degrau a mais (sensibilidade medida ≈ −0,8 mm/mm).
- A esfera de palco `_tongue_tip` (geometria decorativa sob a haste,
  `pose_stage.gd`) não foi mexida — a ponta visível no crop vem da
  superfície real da língua (skinned), que é o que a métrica mede.
- Sinal do `TONGUE_FWD` documentado no comentário do código: se uma
  leva futura quiser RECOLHER a ponta, aumentar o valor (sonda A).
- Residual herdado: cauda "balão/aba atrás do pescoço" (topologia do
  prim); zoom de garganta no raio-X não legível; paisagem no estado
  GAP 1; bochecha cheia (GAP 6) e franja (GAP 2) = fundação de malha.

## 10. Caminhos do scratch (fora do repo, nada versionado)

- Folha: `/home/codespace/blow-scratch/r7/folha_r7_antes_depois.png`
- Crops da boca: `/home/codespace/blow-scratch/r7/crops_boca_r7.png`
- Sondas/scripts novos: `r7/run_medida.sh`, `r7/run_render.sh`,
  `r7/run_testes.sh`, `r7/cross.sh`, `r7/crops_folha_r7.py`,
  `r7/diff_px_r7.py`
- Instrumento reusado da R1 (intacto):
  `/home/codespace/blow-scratch/noite1/medida_noite1.gd`,
  `render_noite1.gd`; `cross.py` versionado em
  `docs/phase-2-2/malha-limpa/blow-rosto/cross.py`
- Bins/JSONs: `r7/antes/` (base `9cfb0e4`), `r7/sondaA/`,
  `r7/sondaB/`, `r7/passo2/`, `r7/passo3/` (variantes, tags separadas
  por sufixo — armadilha R3 evitada)
- Cross: `r7/cross_antes.txt`, `r7/cross_depois.txt`
- Renders: `r7/render_base/` (base), `r7/render_p3/` (r7)
- Logs: `r7/medida_*.log`, `r7/render_*.log`, `r7/teste_*.log`,
  `r7/testes.log`

## 11. Variantes rejeitadas (medidas e revertidas)

- **Sonda A (`TONGUE_FWD_MM` 32):** piorou t00 26,0 → 37,1 mm e t25
  21,3 → 26,1 mm — refutou o sinal da convenção antiga; revertida.
- **Passo 2 (`TONGUE_FWD_MM` 6):** t00 15,0 mm — cumpre o ≤ 15 por
  0,1 mm, sem margem; substituído pelo passo 3 (4) após o crop ler sem
  "aba". Números preservados em `r7/passo2/medida_passo2_tongue6.json`.

## 12. Próxima leva sugerida

1. **t25 ≤ 15 mm** (opcional, decisão do Lucas): degrau extra de −2 mm
   com folha por passo, aproveitando o instrumento montado.
2. **Paisagem** (fila item 4) e **sucção do fio** (item 5) — rota
   própria com guarda de cabeça.
3. **Versionar o instrumento** (fila item 1, auditoria §5) — as sondas
   das rodadas R1–R7 seguem só no scratch; é o item barato que destrava
   o resto.

---
*Fim do relatório. Nada foi commitado nem pushado — o diff está na
árvore para revisão (1 arquivo, +1/−1). Nada enviado ao Claude. Sem
prova no Galaxy S25.*

