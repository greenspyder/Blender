# Costura nádegas v9 — subdiv local domo/flap (scratch, sem commit/push/integração)

Frente Fidelidade V30 / Corpo Redondo, Godot 4.7.2. Recuperação da v9
anterior (errored restart drain, não era entrega): auditado o parcial em
`~/workspace/scratch/nadegas-costura-v9-2026-12-14/` (canal_v9.py, logs
run0–run9+var1, specs 6 configs, renders ass/ride, fairA/fairB não
renderizados) e continuado até fechar folha/relatório. Um Godot por
projeto conferido via `/proc` (exe+cmdline game9) antes de cada render.
Projeto principal/protegidos intocados.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

V30 f077 na folha **sem equivalente direto de enquadramento** (rótulo na
célula); nada homologado no aparelho. Hide normativo só
`dress_001*`+`panties_001*`, nunca `body_010*` fora do DIAG rotulado:
logs ass/ride/fairA/var2 `hidden=["dress_001"]
hide_counts={"dress_001*":1,"panties_001*":0,"body_010*":0}`.

## Método v9 (sobre v8)

1. **Subdivisão local conformante red-green** (1→4/1→3/1→2, PN alpha
   0,75) na região domo/flap/canal: ass 2037–2046 tris sel. →
   3265–3278 midpoints, ride 2912–2921 → 4677–4686; tris totais
   ass ~59,3k, ride ~62,3k; boundary midpoints 188–300 (chanfro de
   borda possível onde a v8 não tinha vértice).
2. **Shaping pós-subdiv**: domo push/lat/lift + flap pinch/tuck/lift +
   chanfro boundary 4 mm, suavizado no grafo, teto 14 mm
   (shaping_max 9,4–9,9 mm), cadeia/seam intocados.
3. **Normais autoradas**: blend p/ normal analítica do elipsoide do
   domo (bw máx 0,13–0,44) + flap.
4. Variantes desta recuperação: **fairA/fairB** (fairing Taubin
   pós-spec, `fair_test.py`, teto 2,5 mm, cadeia/strip fixos) e
   **var2** (flap forte: pinch2 14/tuck2 16/chanfro 8/lift2 10 mm,
   ass d55, max_local 0,388, shaping 9,14 mm) — renders close olhados.

## Números (`out/stats_v9.json`, 6 configs)

| config | max_local all/p95 | outer | parede | gap central mm | gap/D | banda mm |
|---|---|---|---|---|---|---|
| ass d40 | **0,373**/0,246 | 0,373 | 0,240 | 38,0 | 0,95 | 22,4 |
| ass d55 | **0,376**/0,258 | 0,376 | 0,160 | 52,2 | 0,95 | 31,2 |
| ass d70 | **0,388**/0,277 | 0,388 | 0,076 | 66,4 | 0,95 | 40,0 |
| ride d40 | **0,443**/0,229 | 0,360 | 0,443 | 36,7 | 0,92 | 18,9 |
| ride d55 | **0,370**/0,241 | 0,370 | 0,287 | 50,4 | 0,92 | 25,5 |
| ride d70 | **0,404**/0,252 | 0,404 | 0,211 | 64,2 | 0,92 | 32,2 |

- **max_local ≤0,5 nos 6/6** (pior ride d40 0,443, igual à v8;
  pre-subdiv idêntico à v8 — subdiv não degradou o portão).
- **Canal: desvio medido, não preservado.** Gap central = 0,92–0,95×D,
  abaixo do critério sandbox 1,17–1,20×D (déficit ~0,22–0,28×D;
  em mm: faltam ~9–19 mm de largura). Logo **zero interpenetração
  NÃO se sustenta** para peça de diâmetro D centrada: sobreposição
  radial por lado (D−gap)/2 = ass 1,0/1,4/1,8 mm, ride 1,7/2,3/2,9 mm
  (d40/55/70). A nádega abre lateralmente (sem cratera: min_dz é do
  tuck do flap, rim_z central estável 105–116 mm), mas abre menos
  que o critério — herdado da v7/v8, subdiv não mexeu no rim.
- Espinho: dark px caixa fixa ride close v8 1204 → v9 1218 (caixa
  inclui casaco/linhas; visual: espinho ausente, stub do ápice resta).
- Regressão: rosto antes×v9 média 0,466 ass / 1,194 ride; blend0
  costas média 1,196 ass (frac>8 0,0128 — vazamento do shaping no
  blend0 ass, pior que v8 0,235/0,0027) / 0,135 ride.
- Close v8×v9 diff média 5,47 ass / 4,26 ride, frac>8 ~0,09 — mudou
  de verdade, não é re-render idêntico.

## Leitura visual (folha + closes/costas/perfil/DIAG olhados)

Folha `out/folha_costura_v9.png` (1760×3204, 29 células: V30 f077 sem
equivalente, fairA/fairB/var2 close, v8×v9 ass/ride
costas+close+perfil, sweep d40/d70, DIAG rotulado, blend0, rosto).

- **Não resolveu (veredito):** domos continuam lendo como placas bege
  angulares e o flap como trapézio/quadrado pálido facetado no ass
  close/costas, vs os dois domos redondos do V30. Subdiv+shaping+
  normais elipsoide suavizaram highlights (ride close um pouco mais
  redondo), mas o contorno segue sendo interseção com o casaco
  `body_010` + boundary reta do shell `body_011`; DIAG sem casaco
  mostra o mesmo flap — o flap é da própria malha, não oclusão.
- fairA/fairB e var2 (flap forte) **sem ganho visual perceptível**
  nos closes — dose/topologia local esgotou; não é parâmetro.
- **Teto da malha velha confirmado com topologia local**: a v8 dizia
  "precisa malha limpa"; a v9 prova que subdiv local + shaping +
  fairing sobre o shell velho também não basta. Resíduo real =
  reconstrução limpa (topologia de deformação domo/flap desde a fonte)
  e/ou decisão sobre o casaco; canal precisa abrir +0,22–0,28×D para
  o critério 1,17–1,20×D sem cratera.

## Artefatos

Manifesto integral em `MANIFEST.sha256` (canal_v9.py, folha.py,
fair_test.py, harness.gd, stats, folha, 6 specs, prints principais,
fairA/fairB/var2). Reproduz: `WRITE=1 python3 -u canal_v9.py`
(logs `canal_v9_run*.log`, final run8+run9 ride d70; var2 em
`canal_v9_var2_ass55.log`, spec em `out/var2/`; specs finais
restaurados de `out/final1/` após var2). Renders exit 0 DONE
(`out/render_*_v9.log`, `render_ass_fairA/fairB/var2.log`), 24 PNGs
em `out/`.

## Aprendizado

1. Subdiv red-green + PN preserva max_local e rim, mas não cria
   contorno redondo onde o shell tem boundary reta e o casaco corta
   a silhueta — topologia local ≠ topologia de deformação.
2. Fairing pós-spec com teto pequeno e shaping forte do flap mudam
   números sem mudar leitura: parar de dosar nesta malha.
3. Blend0 ass vazou (shaping entra na base): qualquer porte futuro
   precisa shaping só no delta aberto, não na base.
4. Canal 0,92–0,95×D é o desvio quantitativo a atacar na malha
   limpa junto do domo/flap — abrir lateral até 1,17–1,20×D mantendo
   max_local ≤0,5 é o critério de aceitação, não só o print.
