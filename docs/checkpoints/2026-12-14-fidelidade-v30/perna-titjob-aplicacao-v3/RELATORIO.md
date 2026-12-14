# Perna titjob aplicação v3 / P5 — canela/pé/tornozelo + cauda da coxa (2026-12-14)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Estado: SCRATCH, sem integração/commit/push. Recuperação pós restart-drain: checkpoint
reconciliado (01_fontes/02_build hash confere, skip; 03_render estava órfão sem renders),
retomado via kit v3 plan/run sem refazer o válido. Correção na retomada: OUT_DIR do
render_perna.gd ainda apontava para renders da v2 — corrigido para v3 antes de renderizar
(senão sobrescrevia a base P4). H16 perfeito não iterado; tL rejeitado/vestido ok preservados.

Base: P4 verificado (RELATORIO 88085c44f3b43b844a4d096219410ad69e77e96d513294662a46118f37c3f2dd,
GLB 02add5e887729149a85982cf71c7f36b650a2f4adb3468d91831a40f56fceda7).

## Receita P5 (sobre P4)
- morph protoPerna_canela: expansão radial amp 0,16 (y0,30–0,56), profundidade ×1,15,
  viés posterior 4 mm, taper de tornozelo −8%.
- morph protoPerna_coxacauda: corrective-smooth posado na dobra posterior (y0,84–1,04,
  z<−0,01) + restauração radial de volume +3% (sem restauração o gate reabria: p99 1,658).
- AUX-knee extra +0,05 em faixa larga y0,50–0,84.
- Transferência de peso da cauda p/ ass/pelvis testada e descartada (p99 1,67–2,03).

## Números (gate max_local; refForma em out/metricas.json)
| dose | perna p99/max | virilha p99/max | coxa p99 | joelho p99/max | canela p99/max |
|---|---|---|---|---|---|
| P4 base | 1,648/3,035 | 2,146/2,579 | 1,931 | 1,302/1,422 | 1,451/1,535 |
| P5 canela1+cauda1 | 1,647/3,265 | 2,108/2,699 | 1,941 | 1,290/1,324 | 1,455/1,634 |
| P5 canela1+cauda0 | 1,648/3,035 | 2,146/2,579 | 1,946 | 1,290/1,324 | 1,455/1,634 |
| P5 canela1+cauda0,5 | 1,648/3,155 | 2,117/2,638 | 1,937 | 1,290/1,324 | 1,455/1,634 |
| P5+legfix1 | 1,655/3,513 ✗ | 2,104/2,830 | 1,935 | — | — |
| P5+stack0,5 / stack1 | 1,665/5,893 ✗ / 1,692/3,455 ✗ | — | — | — | — |
Portões P5 principal: perna p99 1,647 ≤1,65 ✓ (margem 0,0027), virilha max 2,699 <3 ✓,
nenhuma aresta perna >6 ✓, peito disp 0,0 mm ✓, fora-perna disp 0,0 ✓.
Canela extensão y0,35 0,111→0,132 m, y0,45 0,132→0,155 m; tornozelo y0,15 0,080→0,076 m.

Leitura honesta: canela é o ganho (forma, joelho max 1,422→1,324). Cauda1 troca max do
gate (3,035→3,265) por max refForma melhor (2,853) e virilha p99 melhor — dose aberta
para Lucas (cauda0/0,5/1 nos prints/métricas), não presumida. Rótula0 = mesmos números
de gate (rótula é forma, não stretch). legfix/stack reabrem o portão nesta base.

## Visual (folhas olhadas; julgamento em out/julgamento.md)
V30 f080 sem equivalente direto de perna inteira (close de tronco) — declarado na folha;
f080close é equivalente parcial. Canela mais cheia lê no zoom/perfil vs P4 e vs canela0;
joelho definido; rosto/peito intactos. Continua: pose sapo 1,163 m + pés virados (P3,
frente paralela — fundir por receita, não empilhar GLB), centro da virilha fundido,
braços atrás (frente própria).

## Fusão com P3
P3 mexe eixo/pose do quadril; P5 mexe pesos AUX + morphs sobre o GLB P4. Aplicar eixo P3
sobre o GLB P5, re-medir max_local gate+refForma antes de declarar portão (margem 0,0027),
re-renderizar sem roupa V30 lado a lado, re-julgar doses no print fundido.

## Hashes (integral em MANIFESTO.sha256)
- GLB proj/cage_perna_p5.glb 6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba
- out/metricas.json 71a3a719958d7bae8b3ce30ff0703821e365bd63a4ac8a0a69c96a4005293b62
- sheets/folha_v30_perna_p5.png e012290972a445dbee6d267e0daf58b4180440cbc59981c194946ef2aa7da1b3
- sheets/folha_perfil_canela_p5.png 6f97a577a6aa9308fdf8c8505753e9402efc81da3f045e9784ef2d8232b52c37
- sheets/folha_zoom_pernas_p5.png 2eb4e9cf56f94ff69489fed1392a8beac81c353260b62a723464a785860a8fbe

Aprendizado: (1) OUT_DIR herdado da frente anterior é armadilha de retomada — conferir
antes do render; (2) corrective-smooth sem restauração de volume reabre gate com margem
0,002; (3) canela fina era forma, não stretch (p99 já ok) — morph radial resolve sem
tocar pesos; (4) doses stack/legfix não compõem com margem fina.
