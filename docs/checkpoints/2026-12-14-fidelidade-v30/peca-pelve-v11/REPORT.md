# Protótipo v11 peça×pelve — folha decisão legível + redução preço amazon/canal local — 2026-12-14 (scratch novo, sem commit/push/integração/decidir dose/Pareto; protegidos intocados; ROSE 0.0.10 rumo 0.1, não 0.2; Godot 4.7.2)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Hide normativo somente `dress_001*` + `panties_001*` (só `dress_001` existe; nunca `body_010*` no normativo — ressalva idem v6–v10: `body_010` cobre tronco/pelve, "sem roupa" normativo = dress/panties ocultos com `body_010` mantido por regra). DIAG separado e rotulado, nunca validação normativa: `diagT` oculta `body_010*`+masculino, pele `body_011*` translúcida azul (raio-X, alpha 0,45, sem depth test) + marcadores sem depth test (raiz branca, ponta `.002` vermelha, distal `.001` magenta, âncora ciano, pele mais próxima da ponta amarela/do distal laranja); `diagC` corte sagital por shader (`body_010*` roxo + pele azul cortados, masculino oculto). Peça `penis.001` forma/diâmetro/cor da animação, haste/pele dele escuras (regra Lucas; divergência do V30 haste branca declarada), sem pulso/contração. Conexão = base × pelve dele; engajamento = ponta × âncora dela. Peito grande/forte H14 aprovado é de outra frente — não tocado aqui. Titjob ausente nesta linhagem, declarado.

Base v10 conferida por hash antes de construir: REPORT `16d069a4c7241dc816096ca2eac8ebd25d0f888d216fc80ec0fccf3107c1d3f5` (cópia `REPORT_V10.md`), `pose_stage.gd` v10 `3dac5df1b18e999b23a99046e1fd8ee8a3c704b972c2f904e1d34c9e12775edf`; diff v11×v10 em `pose_stage_v11_vs_v10.diff` (134 linhas: metas só-amazon cap raso/bend_gain/male_lat/male_ax/slide_gain/head_w/distribuição do stretch da coluna + perfil de canal local; nenhum caminho ass/ride/boner alterado — regressões abaixo exatas).

## 1. Folha de decisão legível (o defeito da v10 atacado)
Folha v10: fonte padrão PIL ~10px em célula 640, cláusula cortada/sobreposta na célula, DIAG-T das doses sem pele (só peça+marcadores no preto), preço só no REPORT. Folha v11 (9 partes, 2480px de largura, olhadas uma a uma): título 40px, cláusula literal em linha única 23px (2314px medidos, cabe), regras 26px, rótulos 27px bold, cartão de preço 27–29px na própria folha ao lado de normativo × DIAG-T no mesmo k. Variantes-chave ass (6) normativo k2 | DIAG-T k2 lado | preço (tipA/endA k0..k3, `max_local`, axial_orig, male/cabeça/base, canal k2/k3, leitura); DIAG-CORTE ass85 × adv+15curl100 k2; V30 f_001 × jogo ass WIDE (sem enquadramento exato, declarado) e V30 f_018 × ride WIDE (família igual, jogo mais aberto); amazon A–R normativo k3 fundo | k1 raso | preço; DIAG-T amazon A × H k3. Normativo ass segue ocluso pelo `body_010`/masculino e não distingue dose — quem prova posição é DIAG-T/DIAG-C + métrica no cartão, declarado na folha. Amazon/boner sem equivalente direto V30 neste enquadramento, declarado.

## 2. Canal local: perfil amostrado (sinal local sem canal, agora legível por variante)
Novo: perfil pseudonormal no osso renderizado, 5 pontos raiz→ponta (haste) + 4 ponta→distal, exportado em `pseudo_actual_profile` de cada JSON; leitura = haste neg x/5, distal neg x/4, flips de sinal ao longo do perfil, parede = distância mediana à pele dos pontos negativos. Limites mantidos e declarados na folha: pele aberta sem canal autorado (sinal local, não dentro/fora global), pseudonormal só sobre `body_011` (patch de pelve fora da consulta), raio da haste não subtraído (sem raio medido).
| ass | tipA k0..k3 | endA k0..k3 | max_local | axial_orig | male/cabeça/base | canal k2 | canal k3 |
|---|---|---|---|---|---|---|---|
| curl85 | +22,4/+22,4/+22,1/+23,0 | −3,9/−4,3/+0,1/−6,0 | 0,34 | −0/+1/−7/+4 | 53/10/1,4 | h0/5 d2/4 f2 p20 | h0/5 d1/4 f1 p6 |
| curl70 | idem | −0,7/+0,9/+1,5/+0,2 | 0,34 | idem | 53/10/1,4 | h0/5 d3/4 f2 p11 | h0/5 d0/4 f0 |
| avanço+15 curl85 | −17,0/−16,0/−12,5/−22,3 | −3,4/−2,0/+0,5/−2,0 | 0,34 | −15/−14/−22/−11 | 39/9/1,4 | h1/5 d3/4 f2 p8 | h1/5 d3/4 f3 p18 |
| avanço+15 curl100 | idem | −3,3/−3,3/−0,3/−5,7 | 0,34 | idem | 39/9/1,4 | h1/5 d3/4 f3 p13 | h1/5 d2/4 f3 p22 |
| lat/ax 1,0 | +22,4 const | −3,9/−3,5/−8,2/−5,7 | 0,00 | 0 | 65/15/0,0 | h0/5 d1/4 f1 p8 | h0/5 d1/4 f1 p6 |
| lat/ax 1,0+avanço+15 | −17,0/−15,1/−17,3/−19,9 | −3,4/−0,4/−1,9/−0,5 | 0,00 | −15 const | 51/13/0,0 | h1/5 d3/4 f3 p16 | h1/5 d4/4 f1 p11 |
Leitura nova que o perfil dá (sem decidir avanço/curl/lat/ax): baseline haste neg 0/5 em todo k (haste fora, só distal parcial 1–3/4); avanço leva haste a 1/5 e distal a 3–4/4 — coerência de canal sobe junto com tipA/endA; curl100 fecha endA mas piora a coerência (flips 3 em todo k, distal cai no k3) vs curl85 com mesmo avanço; lat/ax1,0+avanço+15 é o perfil mais coerente (distal 4/4 e flips 1, exceto k2). Em nenhuma variante a haste passa de 1/5 — não há canal envolvendo a haste, continua sinal local em pele aberta. Ride canal: distal neg 0/4, tipA +30,6..+54,6 (patch fora da consulta pseudo, declarado). Amazon canal k3: flips 5 em A–H/O/Q (sinal alterna ao longo da peça — leitura dentro/fora global inválida), flips 3 em J/K/P/R.

## 3. Preço amazon A–R (redução sem decidir Pareto)
Preço decomposto: só o k3 fundo paga coluna/cabeça (segmentos da coluna dele 155,9/215,4/175,6/106,4/118,4/142,7 mm, total 914,4; stretch total (scale−1)×914,4 repartido pelo FABRIK, que preserva os comprimentos dados — o preço é a distribuição que escolhemos dar ao alongamento). Seg reportado em mm E % (máximos podem ser segmentos diferentes). Metas novas só-amazon via meta; padrão do código intacto.
| var | max_local | axial k1/k3 | base | male k1/k3 | cabeça | seg mm/% | bend/curl k3 | leitura |
|---|---|---|---|---|---|---|---|---|
| A v10 | 2,44 | +12,1/−11,0 | 4,2 | 118/92 | 19,7 | 6,46/3,00 | 51/72 | referência Pareto |
| B budget1,02 | 2,44 | idem | 4,2 | 118/92 | 28,8 | 4,31/2,00 | 51/72 | seg↓ cabeça↑ |
| C cap fundo100 | 2,31 | +12,1/−7,0 | 3,3 | 118/100 | 25,8 | 6,46/3,00 | 46/76 | axial/base/max↓ cabeça↑ |
| D = B+C | 2,31 | +12,1/−7,0 | 3,3 | 118/100 | 34,9 | 4,31/2,00 | 46/76 | soma os preços |
| E = A+even_mm | 2,44 | idem A | 4,2 | 118/92 | 19,7 | **4,57/4,30** | 51/72 | seg mm −29% sem custo peça/cabeça; seg % piora |
| F = D+even_mm | 2,31 | +12,1/−7,0 | 3,3 | 118/100 | 34,9 | **3,05/2,87** | 46/76 | melhor seg mm+% e axial/base/max; cabeça é o preço |
| G cap raso130 | 2,44 | +11,6/−11,0 | 4,2 | 119/92 | 19,7 | 6,46/3,00 | 51/72 | cap raso não é gargalo (male k1 118→118,8) |
| H combo G+F | 2,31 | +11,6/−7,0 | 3,3 | 119/100 | 34,9 | 3,05/2,87 | 46/76 | F + axial k1 −0,5 |
| I bend_gain1,5 | **7,32** | +12,0/−11,2 | 4,2 | 118/92 | 19,7 | 6,46/3,00 | 55/72 | REJEITADO: overshoot k1/k2 |
| J male_lat0,6 | 1,92 | +11,5/−20,7 | 4,7 | 118/92 | 26,8 | 6,46/3,00 | 45/70 | max_local↓ axial k3/cabeça↑ |
| K slide0,25 | 2,43 | +10,9/−8,0 | **8,0** | 118/92 | 19,7 | 6,46/3,00 | 49/75 | axial↓↓ base no cap |
| L = A+sqrt | 2,44 | idem A | 4,2 | 118/92 | 19,7 | 5,47/3,62 | 51/72 | meio-termo mm/% |
| M = A+lumbar | 2,44 | idem A | 4,2 | 118/92 | 19,7 | 11,76/7,54 | 51/72 | REJEITADO: concentrar piora |
| N head_w0,12 | 2,44 | idem A | 4,2 | 118/92 | 20,8 | 6,46/3,00 | 51/72 | REJEITADO: fronteira cabeça×seg |
| O bud1,025+C+even | 2,31 | +12,1/−7,0 | 3,3 | 118/100 | 30,3 | 3,81/3,58 | 46/76 | meio-termo F |
| P male_ax1,0 | 2,56 | +12,4/−9,0 | 4,2 | 118/92 | 18,1 | 6,46/3,00 | 52/73 | axial k3/cabeça↓ max_local↑ |
| Q = P+O | 2,43 | +12,4/−4,9 | 3,2 | 118/100 | 28,5 | 3,81/3,58 | 48/76 | axial k3 forte |
| R = K+O | **2,30** | **+10,9/−4,0** | 6,9 | 118/100 | 30,3 | 3,81/3,58 | 45/76 | melhor axial+max_local; base/cabeça preço |
Redução provada sem decidir: (1) even_mm corta o seg máximo em mm de 6,46→4,57 (−29%) com peça/cabeça/base/`max_local` idênticos ao A — o preço migra para seg % do segmento curto (3,00→4,30%), declarado, não escondido; sqrt é o meio-termo (5,47/3,62), lumbar rejeitado. (2) Combos F/H/O/Q/R reduzem seg+axial+base/`max_local` juntos, pagando cabeça 28,5–34,9 (e base 6,9 no R) — nenhum domina o A em tudo; fronteira Pareto mais rica para o Lucas julgar na folha, nada decidido. (3) Gargalos provados: cap raso não limita o k1 (G), bend_gain maior explode `max_local` (I), head_w maior não compra seg (N).

## 4. Regressão exata
Amazon A/B/C e ride idênticos à v10 em `max_local`/axial/base/male/cabeça/seg/curl/tipA/endA (A 2,44/[−11,0,+12,1]/4,2/118/19,7/6,46; ride 0,75/[−0,2,+2,8]/0,1/34,8/3,9, tipA +45,2/+54,6/+42,8/+30,6). Ass variantes-chave idênticas à v10 (tipA/endA/`max_local`/male/cabeça acima). 36 combos, 0 SCRIPT ERROR (probe+ass+amazon+rest+ride; batch_amazon interrompido por reinício da VM após N/A_diagT e retomado só com os restantes H_diagT/O/P/Q/R+ride).

## 5. Cláusula literal
Linha única sem wrap neste REPORT (topo), no `MANIFESTO.md`, em `make_sheet_v11.py`/`analyze_v11.py`/`game/tools_proto11/harness.gd` (constante), no cabeçalho de cada folha (23px, 1 linha) e no campo `clause` de cada um dos 36 JSONs + primeira linha do `resumo.txt`; grep da cláusula inteira = 1 ocorrência por superfície de decisão (verificado).

## Visual (9 folhas olhadas)
- Ass parte1/2: normativo ocluso indistinguível entre doses (declarado); DIAG-T pele translúcida presente em todas as variantes-chave (a falha DIAG-T sem pele da v10 não se repete), marcadores legíveis, cartão de preço legível sem zoom.
- Amazon parte1–5: peça visível entre as pernas no normativo k1/k3, haste escura, `body_010` cobrindo tronco; variantes visualmente próximas — julgamento é cartão+métrica, declarado.
- DIAG-CORTE: haste escura+glande expostas contra metade azul/roxa, marcadores idem. V30 lado a lado com ressalvas de enquadramento no cartão. DIAG-T amazon A×H: pele translúcida + marcadores, peça tênue atrás.

## Veredito honesto
Fechou: (1) folha de decisão legível com normativo+DIAG lado a lado no mesmo k e preço na folha (cláusula 1 linha, fonte 23–40px, DIAG-T com pele em todas as variantes-chave); (2) canal local virou perfil legível por variante (haste/distal neg, flips, parede) — avanço sobe a coerência, curl100 fecha endA pagando coerência, haste nunca passa de 1/5 (sem canal, declarado); (3) preço amazon reduzido onde dava sem decidir Pareto: even_mm seg mm −29% sem custo de peça/cabeça (preço migra p/ seg %, declarado), combos F/H/O/Q/R com seg 3,05–3,81 e axial até [−4,0,+10,9] pagando cabeça/base; gargalos cap raso/bend/head_w provados e rejeitados com número. Não fechou: nenhuma dose avanço/curl/lat/ax nem ponto Pareto decididos (Lucas julga na folha); sinal continua local em pele aberta sem canal/raio da haste/patch na consulta; normativo ass segue sem distinguir dose; cabeça 19,7 do A continua o menor preço de cabeça — quem quer seg/axial menores paga cabeça. Nada integrado; não anunciar pronto; PC/S25 portão final.

Pesquisa: FABRIK preserva os comprimentos de segmento dados e só redistribui posições — por isso o stretch da coluna é escolha de distribuição, não do solver https://docs.vulkan.org/tutorial/latest/Advanced_glTF/Procedural_Animation_IK/03_fabrik.html ; pseudonormal ponderado por ângulo decide o sinal pela feature mais próxima, exato só para malha fechada/orientada — aqui pele aberta, sinal local https://loumalouomega.github.io/meshioplusplus/sdf.html ; render_priority/depth_test_disabled fazem o raio-X DIAG https://docs.godotengine.org/en/4.3/classes/class_basematerial3d.html

## Aprendizado / armadilhas
- Folha de decisão precisa de fonte grande + preço na folha: v10 com fonte padrão PIL e preço só no REPORT não era julgável; célula de cláusula separada corta — cláusula vai no cabeçalho em 1 linha medida (textlength) antes de desenhar.
- Seg da coluna em mm e % são preços diferentes (segmentos 106–215 mm): reportar os dois máximos separados; even_mm ganha mm e perde %, % uniforme ganha % e perde mm, sqrt meio-termo, concentrar (lumbar) perde nos dois.
- Cap raso amazon não era gargalo (alvo a 118,8 do cap 118): axial k1 é ganho/slide/stretch, não cap. Bend_gain maior overshoota nos k rasos antes de ajudar o fundo.
- Perfil de canal distingue o que tipA/endA sozinhos escondem (curl100 fecha endA com flips 3; avanço sobe distal neg). Flips ≥3 = sinal não é dentro/fora.
- Um Godot por vez neste projeto via /proc (exe+cwd, nunca pkill; checagem por cmdline casa o próprio shell pai). Reinício da VM mata batch, não o disco: retomar só combos restantes pelo log/JSONs.

## Arquivos / hashes
Ver `MANIFESTO.md` (hashes de REPORT/código/folhas/resumo, contagens, cláusula). Prints/medições: `out_v11/` (332 prints + 9 folhas, 36 json), resumo `out_v11/resumo.txt`. Código: `game/ui/menu_v2/pose_stage.gd` (diff `pose_stage_v11_vs_v10.diff`), harness `game/tools_proto11/harness.gd`, folha `make_sheet_v11.py`, análise `analyze_v11.py`, runner `run_v11.sh`. Logs probe1/batch_ass/batch_amazon/batch_rest/batch_ride: 0 SCRIPT ERROR.
