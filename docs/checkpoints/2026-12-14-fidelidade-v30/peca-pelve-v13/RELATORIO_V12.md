# Protótipo v12 peça×pelve — canal honesto (patch na consulta + raio subtraído) — 2026-12-14 (scratch, sem commit/push/integração/decidir avanço/curl/lat/ax/Pareto; protegidos intocados; ROSE 0.0.10 rumo 0.1, não 0.2; Godot 4.7.2)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Hide normativo somente `dress_001*` + `panties_001*`, contados por JSON: `dress_001*`=1, `panties_001*`=0, `body_010*`=1 mantido no normativo (16 combos hidden=[dress_001]; ressalva idem v6–v11: `body_010` cobre tronco/pelve, "sem roupa" normativo = dress/panties ocultos com `body_010` por regra). DIAG separado e rotulado, nunca validação normativa: 9 combos diagT hidden=[body_010,dress_001] (pele `body_011*`+patch translúcidos, masculino oculto, marcadores sem depth test) e 2 diagC corte sagital (hidden só dress_001, `body_010` roxo cortado visível). Peça `penis.001` forma/diâmetro/cor da animação, haste/pele dele escuras (regra Lucas; divergência do V30 haste branca declarada), sem pulso/contração. Conexão = base × pelve dele; engajamento = ponta × âncora dela. Peito grande/forte aprovado é de outra frente — não tocado aqui. Titjob ausente nesta linhagem, declarado.

Base v11 conferida por hash antes de construir: REPORT `c4f9e129a52df8fe0ba4bb43ade2bdce7c792ce8d8b0eaf0b6f2eb1306b982a9` (cópia `REPORT_V11.md`), folha amazon parte1 `62bc9574a24d1e4957cdbd621a0ba90eebfbe2b9a405a53845cb2abc452c2a39` (olhada), `pose_stage.gd` v11 `2f06811f65108ccedbe469aecdc2e56c869be351ee21318009c6610b547613e8`; diff v12×v11 em `pose_stage_v12_vs_v11.diff` (317 linhas: só consulta pseudonormal/perfil/raio; nenhum caminho de pose/dose alterado — regressões abaixo exatas). Nenhum GLB novo/alterado, logo sem reimport `.scn`×GLB a fazer (importados copiados da v11). Um Godot por vez neste projeto via /proc (exe+cwd, sem pkill).

Coordenação pelve v13/costura v13/panties v9: às 15:18 as três rodavam em paralelo sem relatório final; panties v9 fechou relatório às 15:43 (sha `5ba46f435f6fe1237898f5df7c818344f8ddd6bedccb3372eb80c5b16061033f`, não fecha normativo, dose não decidida), pelve v13 e costura v13 ainda em execução às 16:39 sem relatório final. Nenhum GLB dessas frentes foi empilhado aqui — base é a v11, para o canal ser comparável; empilhar patch/costura/panties novos é passo posterior com os relatórios fechados, declarado.

## 1. Canal honesto: definição (o que mudou vs v11)
V11: perfil pseudonormal só sobre `body_011`, patch fora da consulta, raio não subtraído; leitura = centro negativo (signed<0). V12:
- **Patch na consulta**: todos os triângulos do patch da pose entram na consulta pseudonormal junto com os 3000 da pele — amazon `pussy` 944/944 tris, ride `Plane_001` 1432/1432 (cap 1500 não corta nenhum). Fonte do triângulo vencedor exportada por ponto (`src`). **Ass não tem patch na fonte** (só ride/amazon/cum têm; loader declara) — consulta ass continua só pele, declarado na folha, não inventado. Global do patch na captura pode estar stale (BoneAttachment, dist_capture 510/709mm) mas como todos os tris entram a seleção não é afetada; `src`/cp na consulta provam o patch no lugar.
- **Raio medido e subtraído**: seção raw da malha `penis.001` por osso dominante (DEF-Bone/.002/.001, plano x/z em torno do centroide raw do grupo, balls excluído, n=469/848/1381) × escala mundo (armature 0,4158 × escalas de pose compostas root→DEF, x/z médio). Raio varia por pose (escala root da pose): ass r95 18–21mm (mediana 11,6–11,8), ride 25–28 (med 16,2–16,6), amazon 25–29 (med 16,3–16,7). Método declarado com incerteza: vértice posado pela fórmula de skinning dispersa (bbox 216×314×116mm, eixo do osso ≠ eixo da malha), por isso seção raw × escala é a medida reproduzível do diâmetro; r95 é conservador (centroide do grupo inclui deriva do eixo), mediana exportada como sensibilidade (`state_med`).
- **Estados por ponto** (perfil raiz→ponta 5 + ponta→distal 4): `canal_sem_clip` = signed+r≤0 (centro dentro e parede mais próxima a ≥r: haste envolvida sem cruzar a parede); `cruza_pele_clip_ou_contato` = signed−r<0 sem canal (superfície cruza a pele: clip ou contato, **não** é canal); `fora_sem_clip` = signed≥r. Neg (signed<0, métrica v11) continua reportado para comparar. Sinal continua local em pele aberta/patch desenho, não dentro/fora global; flips ≥2 denunciam isso.

## 2. Resposta: haste passa de 1/5 sem clipar/cratera? Não.
| variante | haste neg (v11) | haste canal_sem_clip r95 | idem r_med | haste cruza | distal canal r95 |
|---|---|---|---|---|---|
| ass baseline 85/70, lat/ax1,0 | 0/5 todo k | 0/5 | 0/5 | 0/5 (fora 5/5) | 0–2/4 |
| ass avanço+15 (85/100/lat) | 1/5 todo k | 0/5, exceto k3 1/5 | 1/5 todo k | 1/5 (0 no k3) | 0–2/4 |
| amazon A/E | 1/5 | 0/5 | 0/5 | 2–5/5 | 0–1/4 |
| amazon F/H/O/Q/R k3 | **2/5** | **0/5** | 0/5 (Q k1/k2 1/5) | 4–5/5 | 0/4 |
| ride | 0–1/5 | 0/5 | 0/5 | 2–4/5 | 0/4 |
Leitura sem decidir dose: (1) o único ">1/5" que aparece é **neg na amazon F/H/O/Q/R k3 (2/5) com canal 0/5 e cruza 5/5** — centro dentro do sinal local cruzando a parede, ou seja clip/contato, não canal envolvendo a haste; contar neg como canal era o erro que a v11 já declarava e a v12 quantifica. (2) Canal sem clip da haste nunca passa de 1/5 em nenhuma pose/variante/k, nem com r_med (sensibilidade) — não há canal autorado envolvendo a haste, continua sinal local. (3) Ass avanço leva o distal a neg 3–4/4 mas canal distal 0–2/4 e cruza 2–4/4: distal cruza a pele (contato/clip), não desliza em canal. (4) Patch na consulta muda o distal amazon (endA A k2 −78,6→+12,9, k3 −72,8→+27,6, src=pussy; tipA segue body_011) — a v11 lia o distal contra pele distante atrás do patch; com patch, distal está fora do plano do desenho (+13..+28) ou cruzando. Na ride o patch nunca vence a consulta (src=body_011 em todo o perfil, tipA +31..+55, endA +87..+126): engajamento ride continua longe, patch incluído mas não é a superfície mais próxima — declarado, não escondido. Flips 0–4 por perfil: sinal não é dentro/fora global em nenhuma variante.

## 3. Pareto amazon comparável (sem decidir)
Mesmos pontos de fronteira da v11 (A/E/F/H/O/Q/R; B/C/D/G/I/J/K/L/M/N/P omitidos declarados, valores v11 no REPORT_V11), preço idêntico à v11 em todos (regressão exata abaixo), cartão de preço na folha:
| var | max_local | axial k1/k3 | base | male k1/k3 | cabeça | seg mm/% | bend/curl k3 | canal k3 haste |
|---|---|---|---|---|---|---|---|---|
| A v11 | 2,44 | +12,1/−11,0 | 4,2 | 118/92 | 19,7 | 6,46/3,00 | 51/72 | neg1 canal0 cruza5 |
| E even_mm | 2,44 | idem A | 4,2 | 118/92 | 19,7 | 4,57/4,30 | 51/72 | idem A |
| F | 2,31 | +12,1/−7,0 | 3,3 | 118/100 | 34,9 | 3,05/2,87 | 46/76 | neg2 canal0 cruza5 |
| H | 2,31 | +11,6/−7,0 | 3,3 | 119/100 | 34,9 | 3,05/2,87 | 46/76 | neg2 canal0 cruza5 |
| O | 2,31 | +12,1/−7,0 | 3,3 | 118/100 | 30,3 | 3,81/3,58 | 46/76 | neg2 canal0 cruza5 |
| Q | 2,43 | +12,4/−4,9 | 3,2 | 118/100 | 28,5 | 3,81/3,58 | 48/76 | neg2 canal0 cruza5 |
| R | 2,30 | +10,9/−4,0 | 6,9 | 118/100 | 30,3 | 3,81/3,58 | 45/76 | neg2 canal0 cruza4 |
Nenhum domina o A (cabeça 19,7 continua o menor preço de cabeça); canal não distingue os pontos Pareto (todos canal haste 0/5 no k3) — quem decide é o Lucas na folha, nada decidido aqui.

## 4. Regressão exata
Amazon A/E/F/H/O/Q/R idênticos à v11 em `max_local`/axial/base/male/cabeça/seg/bend/curl (tabela acima, conferido por script). Ass baseline/avanço/lat+avanço idênticos em tipA/endA/`max_local` (22,4/−3,9..−6,0/0,34; avanço −17,0/−3,4/0,34; lat+avanço −17,0/−3,4/0,00). Ride idêntico (tipA +45,2/+54,6/+42,8/+30,6, endA +109,8/+125,7/+110,0/+86,6, `max_local` 0,75) — patch na consulta não mudou ride porque nunca vence. 25 combos, 0 SCRIPT ERROR (probe1–8 + batch_ass 14 + batch_amazon_ride 11).

## 5. Cláusula literal
Linha única sem wrap neste RELATORIO (topo), no `MANIFESTO.md`, em `make_sheet_v12.py`/`analyze_v12.py`/`game/tools_proto12/harness.gd` (constante), no cabeçalho de cada folha (25px, 2515px medidos em folha 2800px, 1 linha) e no campo `clause` de cada um dos 25 JSONs + primeira linha do `resumo.txt`; grep da cláusula inteira = 1 ocorrência por superfície de decisão (verificado no manifesto).

## Visual (6 folhas olhadas, quadros 880×660 maiores que v11)
- Ass parte1/2: normativo ocluso pelo `body_010`/masculino indistinguível entre doses (declarado); DIAG-T pele translúcida + marcadores legíveis no mesmo k2, cartão com signed/raio/src por ponto.
- DIAG-CORTE ass85×adv+15c100: haste escura+glande contra metade azul/roxa, marcadores idem. V30 f_001 × jogo ass WIDE sem enquadramento exato declarado; V30 f_018 × ride WIDE família igual, jogo mais aberto; amazon sem equivalente direto V30 neste enquadramento, declarado.
- Amazon parte1/2: peça visível entre as pernas no normativo k1/k3, haste escura, variantes visualmente próximas — julgamento é cartão+métrica, declarado. DIAG-T amazon A×H e ride: pele translúcida + marcadores, peça tênue atrás na amazon, visível na ride.

## Veredito honesto
Fechou: (1) canal local honesto com patch na consulta (944/944 amazon, 1432/1432 ride, src por ponto; ass sem patch declarado) e raio medido subtraído (r95 18–29mm por pose, mediana como sensibilidade), perfil raiz→ponta→distal com estados canal/cruza/fora; (2) resposta quantificada à pergunta da v11: **haste não passa de 1/5 em canal sem clip em nenhuma variante** (neg 2/5 na amazon k3 é cruza 5/5, clip/contato, não canal); (3) Pareto amazon comparável mantido com regressão exata e preço na folha, sem decidir. Não fechou: nenhuma dose avanço/curl/lat/ax nem ponto Pareto decididos (Lucas julga na folha); sinal continua local em pele aberta + patch desenho, sem canal autorado — canal de verdade exige geometria interna (frente pelve) e abertura guiada por grossura, não só métrica; ride engajamento continua longe (tipA +31..+55); normativo ass segue sem distinguir dose. Nada integrado; não anunciar pronto; PC/S25 portão final.

Pesquisa: cápsula = distância ao segmento menos raio, clearance negativo = clash, subtrair raio engrossa a forma https://raviselvathiruvenkatesan.in/learn/csg/signed-distance/ ; pseudonormal ponderado por ângulo decide o sinal pela feature mais próxima, exato só para malha fechada/orientada — aqui pele aberta+patch, sinal local https://loumalouomega.github.io/meshioplusplus/sdf.html ; cápsula×triângulo por esfera no ponto mais próximo do eixo, profundidade = raio − distância https://wickedengine.net/category/devblog/2020/04/26/capsule-collision-detection/index.html

## Aprendizado / armadilhas
- Neg ≠ canal: centro dentro do sinal local com parede a menos de um raio é clip/contato. Sem subtrair o raio, amazon k3 lia "haste 2/5 dentro" e parecia avanço; com raio é cruza 5/5, canal 0/5.
- Patch fora da consulta distorce o distal amazon em ~90mm (endA −79→+13); patch dentro muda a leitura mas não cria canal — desenho de superfície não é geometria interna.
- Raio da peça varia por pose (escala root da pose base): ass ~18–21mm r95, amazon/ride ~25–29mm. Raio único global estaria errado; medir por pose/grupo de osso.
- Vértice posado pela fórmula de skinning não serve para medir a peça (bbox 216×314mm, eixo do osso ≠ eixo da malha, bind scale 2,405 da armature 0,4158): seção raw × escala composta é reproduzível e declara a incerteza (r95 conservador × mediana).
- Global do patch na captura pode estar stale (BoneAttachment): incluir todos os tris do patch (≤1432 < cap) elimina o viés de seleção; provar patch no lugar pelo src/cp da consulta, não pela distância de captura.
- Um Godot por vez neste projeto via /proc (exe+cwd, nunca pkill). Carga alta da VM (load 17–25) alonga batch; checkpoint em disco antes de batch longo.

## Arquivos / hashes
Ver `MANIFESTO.md` (hashes de RELATORIO/código/folhas/resumo, contagens, cláusula). Prints/medições: `out_v12/` (244 prints + 6 folhas, 25 json), resumo `out_v12/resumo.txt`. Código: `game/ui/menu_v2/pose_stage.gd` (diff `pose_stage_v12_vs_v11.diff`), harness `game/tools_proto12/harness.gd`, folha `make_sheet_v12.py`, análise `analyze_v12.py`, runner `run_v12.sh`. Logs probe1–8/batch_ass/batch_amazon_ride: 0 SCRIPT ERROR. Checkpoint não commitado em `CHECKPOINT.md`.
