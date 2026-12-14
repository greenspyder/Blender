# Protótipo v9 peça×pelve — ass distal pseudonormal + variantes boner — 2026-12-14 (scratch novo, sem commit/push/integração/decidir dose; protegidos intocados; ROSE 0.0.10, Godot 4.7.2)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Hide normativo somente `dress_001*` + `panties_001*` (na prática só `dress_001` existe; nunca `body_010*` no normativo — linha DIAGNÓSTICO separada oculta `body_010*`, rotulada, nunca validação normativa). Ressalva idem v6–v8: `body_010` é a malha vestido/saia que cobre tronco/pelve, então "sem roupa" aqui = dress/panties ocultos com `body_010` mantido por regra; o corpo nu só aparece no diagnóstico. Haste/pele dele escuras (regra Lucas); divergência do V30 (haste branca no vídeo) declarada.

Base v8 conferida por hash antes de construir: REPORT `3b73435062762cc57db27251d0a830d3d700c88a73475d5f8767f99ea9856cf1` (cópia `REPORT_V8.md`), `pose_stage.gd` v8 `2326a7d4bd78b3e161af040e8d8ac6cc89d06f52924ae6e681afc5be23a2d78e`; diff v9×v8 em `pose_stage_v9_vs_v8.diff` (39 linhas: metas `v9_curl_ass`/`v9_anchor_off_ass_mm` + exposição nas métricas; nenhum caminho amazon/ride/boner alterado).

## 1. Ass distal: curl resolve, âncora paga (doses diagnóstico k0..k3, `out_doses_ass/`, 11 combos)
Extremidade distal (`.001`) por pseudonormal de feature, como na v8. Baseline curl55 reproduz a v8 exata: end **[+10,2; +11,6; +13,6; +5,0] face** (fora local), `max_local` 0,3, axial [−7,1,+3,6], base 1,4, pelve dele 53,4, cabeça 10,4, distal 78,0 mm.
| dose ass | end pseudonormal k0..k3 | custo |
|---|---|---|
| curl40 | +17,8 / +19,2 / +23,8 / +12,2 (face) | piora |
| curl55 (v8) | +10,2 / +11,6 / +13,6 / +5,0 (face) | fora local |
| curl70 | −0,7 / +1,0 / +0,5 / +2,9 (face/face/face/edge) | ~zero; k3 ainda +2,9 |
| **curl85 (variante)** | **−3,9 / −3,9 / −6,9 / −6,3 (face)** | dobra forte; zero custo axial/`max_local`/base/cabeça/comprimento |
| curl100 | −8,4 / −8,6 / −9,8 / −9,0 (face/edge) | dobra extrema, ganho marginal |
| âncora n−10 mm | +3,4 / +4,9 / +6,3 / −1,8 | `lat_orig` 7,4–7,8 (contra âncora original) e ponta pseudo piora p/ +25,7..+30,6 |
| âncora e2−10 / e1−10 | +2,3..+10,7 / +3,1..+11,8 | `lat_orig` 6,9–7,3 / 9,2–9,8 |
| âncora n+10 / e2+10 / e1+10 | +11,8..+20,9 / +7,9..+16,5 / +7,0..+15,4 | piora + `lat_orig` 6,4–10,1 |
Em todas as doses de curl: `max_local` 0,3, axial [−7,1,+3,6], base 1,4, cabeça 10,4, pés/mãos 0/0, seg 0, distal 78,0 mm, ponta pseudo [+22,4; +22,5; −20,7; +24,2] inalterada (curl só gira o segmento distal). Offset de âncora compra sinal pagando `lat_orig` (mesma armadilha da v8 no boner) e nenhum zera — eixo rejeitado. **Nenhuma dose decidida**: curl70 (~zero, dobra menor), curl85 (sinal negativo em todos os k) e curl55 (v8) vão como variantes normativo+diagnóstico na folha para o Lucas julgar; o padrão do código continua curl55 ass (meta sobrescreve, nada integrado).
**Print não distingue dose na ass:** o distal está totalmente ocluso no close diagnóstico e no normativo — hash do close k0..k3 curl70 é byte-idêntico ao da v8 curl55 (ex.: k2 `702a0f8b…`), embora a extremidade se mova ~19 mm. Quem distingue é a métrica pseudonormal (rótulo na folha); oclusão ≠ dentro, e sinal negativo local ≠ canal/abertura autorada (pele aberta, sem canal, sem raio da haste/glande — limites da v8 mantidos).

## 2. Boner variantes +40/+55/+70 para o Lucas (normativo + diagnóstico, `out_v9/`)
| variante | end pseudonormal k0..k3 | leitura no print diagnóstico k2 (olhado) |
|---|---|---|
| curl+40 | −15,6 / −14,6 / −17,6 / −14,6 | bola rosa da glande exposta sob a nádega |
| curl+55 (v8) | −33,5 / −33,9 / −36,2 / −33,9 (face) | recolhida à junção coxa/nádega, parcialmente visível |
| curl+70 | −51,0 / −53,5 / −54,8 / −53,5 | quase oclusa (só ponta rosa), dobra extrema |
`max_local` 0,7, axial [−2,0,0], base 0,7, pelve dele 42,4, cabeça 4,2, distal 78,4 mm idênticos nas três (e à v8). Wide normativo k2 sem bola rosa nas três. Sem equivalente direto V30 neste enquadramento (declarado na folha). Dose não decidida nesta frente.

## 3. Regressão amazon/ride (exata vs v8)
| pose | max_local | axial | base×dele | pelve dele | cabeça | seg coluna | curl | stretch |
|---|---|---|---|---|---|---|---|---|
| amazon A | 2,4 | [−11,0,+12,1] | 4,2 | 118 cap | 19,7 | 6,46 | 61,7–73,7 | +3,7 |
| amazon B budget 1,02 | 2,4 | [−11,0,+12,1] | 4,2 | 118 cap | 28,8 | 4,31 | 61,7–73,7 | +3,7 |
| amazon C cap fundo 100 | 2,3 | [−7,0,+12,1] | 3,3 | 118 cap | 25,8 | 6,46 | 61,7–76,0 | +3,7 |
| ride | 0,8 | [−0,2,+2,8] | 0,1 | 34,8 | 3,9 | 0 | — | 0 |
Pés/mãos 0/0 e seg perna/braço 0. Pareto amazon idêntico à v7/v8 — Lucas continua julgando A/B/C; nada escolhido por ele aqui.

## 4. V30 e titjob
Folha em 3 partes legíveis (2560×2056 cada, 12 linhas, sem folha gigante): doses ass diagnóstico com end no rótulo, variantes ass/boner normativo+diagnóstico, regressão amazon/ride. V30: ass f_001 lado a lado (sem enquadramento exato), ride f_018 (família igual, jogo mais aberto); amazon/boner **sem equivalente direto** declarado. Titjob ausente nesta linhagem (sem `hibana_titjob.gd`), declarado na folha — não importada/inventada.

## 5. Cláusula literal
Linha única sem wrap neste REPORT (topo), no `MANIFESTO.md` e em `make_sheet_v9.py` (constante CLAUSE); grep da cláusula inteira = 1 ocorrência por superfície de decisão (verificado).

## Visual (3 partes olhadas + prints-chave)
- Boner diagnóstico k2: +40 bola rosa exposta → +55 recolhida parcial → +70 quase oclusa; progressão visível e coerente com o sinal.
- Ass: doses indistinguíveis no print (oclusão total do distal, hash idêntico v8×curl70 no close); normativo idem entre curl55/70/85. A folha rotula o end de cada célula para o julgamento não depender do print.
- Amazon A/B/C e ride idem v8 (regressão numérica exata + prints na folha).

## Veredito honesto
Fechou: defeito ass distal quantificado e corrigido no alvo — extremidade pseudonormal de +5,0..+13,6 (fora, face) para −3,9..−6,9 com curl85 (ou ~zero com curl70), sem custo em `max_local` (0,3), axial ([−7,1,+3,6]), base (1,4), cabeça (10,4) nem comprimento distal (78,0 mm); offset de âncora medido e rejeitado com custo `lat_orig` explícito; variantes boner +40/+55/+70 entregues normativo+diagnóstico com números idênticos à v8; regressão amazon/ride exata. Não fechou: dose ass e boner não decididas (Lucas julga na folha — curl85 é dobra forte de compensação, não canal autorado); print da ass não prova nada visualmente (oclusão; só a métrica distingue); sinal continua local, não SDF/penetração exata; ponta pseudo da ass segue +22,4..+24,2 fora local em k0/k1/k3 (centro da ponta métrica além da superfície local, sem canal — frente da malha); amazon continua pagando um dos três preços. Nada integrado; não anunciar pronto; PC/S25 portão final.

Pesquisa: pseudonormal ponderado por ângulo decide o sinal pela feature mais próxima (face/aresta/vértice), exato para malha fechada e consistentemente orientada — aqui a pele é aberta, então o sinal é local https://loumalouomega.github.io/meshioplusplus/sdf.html ; prova e algoritmo originais do sinal por pseudonormal https://www2.compute.dtu.dk/pubdb/edoc/imm3578.pdf ; formulação face/aresta/vértice e cone normal da feature https://docs.rs/ogeom-algo/latest/ogeom_algo/distance/index.html ; override global de osso no Godot exige pose global (inversa do nó × mundo), como o curl distal já faz https://docs.godotengine.org/en/4.3/classes/class_skeleton3d.html

## Aprendizado / armadilhas
- Curl é o único eixo limpo nas duas poses (ass e boner): gira só o segmento distal, custo zero em `max_local`/axial/base/comprimento; âncora/retreat/escala sempre pagam em `lat_orig`/axial/comprimento.
- Na ass o print é inútil para dose (oclusão total, hash idêntico entre doses): sem a métrica pseudonormal no rótulo, a folha mentiria por omissão — rotular end/feature em cada célula.
- k3 da ass é o k crítico do curl70 (+2,9, feature edge): julgar dose pelo pior k, não pela média.
- Um Godot por vez neste projeto via /proc (nunca pkill); a bateria final foi morta externamente (SIGTERM) no meio do boner70_diag e retomada só com os combos restantes — logs `run_final.log`/`run_final2.log`, 0 SCRIPT ERROR em todos.
- Filtro de modos do harness inclui o combo diagnóstico quando o modo base é pedido (boner55_diag veio junto) — contar combos pelo log, não pelo pedido.

## Arquivos / hashes
- Folha em partes: `out_v9/folha_parte1.png` `bd2705eb3356894cd0cc6c5c893b54bf1506723808ceef577cd61a816abbdcb5`, `out_v9/folha_parte2.png` `6f2ed9921aaac66e1e2d89ba5fde2ba3878aac336d531321a09508e82d853fbe`, `out_v9/folha_parte3.png` `14e2517dddc339ca36dbe26629b68a567632a6e2a5c3d40374b0053987a59380` (2560×2056 cada)
- Prints/medições: `out_v9/` (112 prints + 3 folhas, 14 json), doses `out_doses_ass/` (88 png, 11 json), resumos `out_v9/resumo.txt` `d0226a3473f2e5e2ecbc34deab8f80d826928c46142b8d7f993c3814a45663ed`, `out_doses_ass/resumo_doses.txt` `b2e7493aa0c80ecee355a0c798c9e3c1a88ee0a7639004fc8926605eaf72da43`
- Código: `game/ui/menu_v2/pose_stage.gd` `8d168da478ed4d4d39775b3edf18b20b108d0e070cbb065e511ead9fbe38b0e0` (diff `pose_stage_v9_vs_v8.diff` `d0a6867fe8496ca52c25c45fecdc2a5fc6e1df74ce1fe1a6db4b9ea6810654d2`), harness `game/tools_proto9/harness.gd` `e2dde3db72c7412177315a6d17b62b345808c6d6cb7aaa6e33af1ace35da88d3`, folha `make_sheet_v9.py` `61f11974f3b42c63199b5438409e94f3e3dfd3714329bfaa7ba246b346e98938`, runner `run_v9.sh` `8ccaabd2eedc32f8ab8635a946cbfd811ac7aee7f4b6a80a4ece4baf51722b93`. Logs test1/doses/final/final2: 0 SCRIPT ERROR.
