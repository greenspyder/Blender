# Validação do affordance (Menu V2) — commit `63e8846`

**Veredito geral: FAIL pelo critério estrito.** A camada visual funciona (bolinhas no lugar certo, linha com a direção certa, interruptor funciona), mas **o clique real na bolinha não faz nada no jogo** (D1) — a interação central da feature não está ligada. Mais duas discrepâncias visuais vivas: a bolinha da boca no `blow` quase toda oculta pelo cabelo (D2) e a linha do quadril na `base` invisível sobre o vestido branco (D3).

**Validado:** o affordance como entregue em `63e8846` ("Add Menu V2 affordance layer: blue ball + white direction line"), em cópia limpa (`~/workspace/verify_affordance`, todos os arquivos rastreados byte-idênticos ao `63e8846`, sem trabalho não commitado de outros agentes). Método: sonda no caminho real do palco (`PoseRegistry` → `PoseStage`) sob Xvfb, nas 7 poses, com renders lidos um a um. **Nenhum arquivo do jogo foi modificado.**

## Nota crítica — o remoto andou desde o `63e8846`

O remoto atual é `68dde6b` (o masculino pousou em `b76b533`, a melhoria do N2 em `5aa2a29`, os modos de câmera em `68dde6b`). Duas coisas mudaram depois do `63e8846` e afetam este relatório:

- O `_unhandled_input` do `b76b533` (controle da peça) **não** chama `handle_click` — o D1 persiste no remoto atual (verificado por leitura do `b76b533:pose_stage.gd`, linhas 877–902: só o arraste da peça).
- A peça agora existe no palco (`b76b533`, `_load_penis`) — a bolinha da peça (L1) precisa ser **revalidada no remoto atual**, não no `63e8846`.

## Veredito por check

| Check | Veredito |
|---|---|
| Bolinhas existem, visíveis, no osso (0,0 px de desvio) | **PASS** (7 poses) |
| Bolinhas renderizam azul e visíveis | **PASS**, exceto `blow` — **FAIL D2** |
| Linha aparece ao selecionar (lógica, `handle_click` direto) | **PASS** |
| Linha renderiza branca e visível | **PASS** em 6/7; **FAIL D3** (`base` quadril) |
| Direção da linha (V1: lateral quadril, vertical peito, frente boca) | **PASS** |
| Clicar fora dispensa e a bolinha volta (direto) | **PASS** |
| Interruptor esconde/mostra a camada + texto ON/OFF | **PASS** (visual confirmado) |
| Botão "Affordances: ON" abaixo do "Olhar", sem sobrepor | **PASS** |
| Peça tem bolinha | Ausente — **limitação conhecida L1** |
| **Clique REAL de mouse na bolinha seleciona (caminho do jogo)** | **FAIL D1 (7 poses)** |
| Olhar manual (poses traseiras) | **PASS** |
| Sem regressão (poses, câmera AABB) | **PASS** |

## Medidas

- **Bolinhas (posição):** 0,0 px de desvio do esperado (osso + offset + `fwd`) em todas as poses. Esqueleto com `global_transform` identidade em todas (âncora == mundo).
- **Bolinhas (pixels azuis no render, caixa 61×61):** `base` quadril 378 / peito 468; `ride` quadril 1397; `blow` boca **72**; `amazon` quadril 844–865; `ass` quadril 1295; `boner` quadril 1580; `cum` quadril 1417. Com a camada desligada: 0 px em todas.
- **Linhas (comprimento):** quadril 0,160 m (lateral, ±0,08); boca 0,090 m (`facing`); peito 0,12 m (`up`). Pixels brancos no segmento (pose congelada): `ride` 203, `blow` 203, `amazon` 167, `ass` 168, `boner` 197, `cum` 204; `base` quadril 205 — **confundido** (ver D3).
- **Botões (960×720):** Roupa (744,16)–(944,56); Olhar (744,64)–(944,104); Affordances (744,112)–(944,152). Sem sobreposição; visíveis no canto superior direito em todos os renders.
- **Olhar manual:** `ride` câmera (−0,32; 0,50; −1,35) → (−1,30; 0,66; −0,24), `in_cut=true`, volta ao normal; `ass` e `boner` idem.

## Discrepâncias encontradas (critério estrito)

**D1 — O clique real na bolinha NÃO faz nada no jogo (todas as 7 poses).** Não existe nenhum chamador de `_affordances.handle_click()` no jogo em `63e8846`: o `pose_stage.gd` não tem `_input`, `_unhandled_input`, `_gui_input` nem `Input.` — a única entrada é o `pressed` dos botões. Prova por execução: empurrei um `InputEventMouseButton` real na posição exata da bolinha (pose congelada) via `SubViewport.push_input()` e o `selected_id()` ficou `""` nas 7 poses. A lógica da camada funciona quando chamada diretamente (`handle_click` seleciona, a bolinha some, a linha aparece) — mas o jogo nunca a chama. **A afirmação do agente ("0 falhas… clique seleciona; linha aparece; clique fora dispensa") veio de chamar `handle_click` direto na sonda, o que não prova o caminho do jogo.** É a interação central da feature (clicar na bolinha → some ela, aparece a linha) e ela não existe no jogo. Persiste no remoto atual: o `_unhandled_input` do `b76b533` só trata o arraste da peça (`_piece_grab_at`), nunca chama `handle_click`.

**D2 — A bolinha da boca no `blow` está ~85% oculta pelo cabelo.** Só 72 px azuis (vs 378–1580 em todos os outros locais). No render, só uma pequena tampa azul aparece no topo do cabelo; o resto da bolinha (raio 0,035 m, ~25 px de diâmetro a 2,3 m) fica atrás da massa do cabelo a partir da câmera principal. O offset de 0,20 m acima da cabeça não tira a bolinha do cabelo nesse ângulo. O usuário não descobre a interação da boca. O limiar do agente (>20 px) é frouxo demais — 72 px passa no número e falha no olho.

**D3 — A linha do quadril na `base` é invisível (branca sobre o vestido branco).** A linha é desenhada (`Line2D.visible=true`, pontos certos), mas o vestido é branco puro (255,255,255) na região do segmento (454,8–505,2; y 355,5). Comparação pixel a pixel entre o render com bolinhas e o render com a linha: diferença **0 em todos os 9 pontos amostrados** — a linha não muda nenhum pixel. O "205 px brancos" da sonda (a minha e a do agente) é o vestido, não a linha — a medida é confundida. Quem seleciona o quadril na `base` vê a bolinha sumir e nenhuma linha aparecer.

## Limitação conhecida (não é defeito do affordance)

**L1 — A peça não tem bolinha em HEAD.** O palco não carrega o pênis no `63e8846` (`_load_penis` é trabalho não commitado do masculino); a camada procura o esqueleto da peça por conta própria nos 3 primeiros segundos e o local fica fora até ele existir. Confirmado: `has_ball("piece") == false` nas 6 poses com peça. **Revalidar no remoto atual** (`b76b533` pousou o `_load_penis`).

## Observações (não são defeitos)

**O1 — Nas poses traseiras a linha do quadril vira um traço curto (~14–20 px na tela).** O eixo lateral aponta quase para/para longe da câmera traseira, então 0,16 m projetam pouco. É visível (diferença de pixel 91–586 ao longo do segmento) e na direção certa (lateral, como o exemplo 2 da V1), mas sutil.

**O2 — Na `ass` (debruçada) a bolinha do quadril lê sobre o meio das costas, não sobre as nádegas.** O offset é mundo-acima (+Y) + para a câmera; na pose debruçada "acima" lê subindo as costas. É visível e está no offset definido; é consequência da pose, não erro de posição.

**O3 — Sem texto de instrução junto à linha.** A V1 (`docs/AFFORDANCES.md` §4) diz [FIXO] "uma linha curta de texto, em pt-BR, junto à linha, dizendo o que o gesto faz naquela forma". O desenho do Menu V2 como passado pelo Lucas não menciona o texto — é questão de desenho para o pai decidir, não defeito contra o desenho passado.

**O4 — Metodologia: `set_process(false)` ANTES do `add_child` é perdido.** Medido em `delta-tools/test_set_process.gd`: antes do `add_child` `is_processing=false`; depois, `is_processing=true` e o `_time` avança (entrar na árvore re-liga o `_process`). Só um segundo `set_process(false)` DEPOIS do `add_child` congela (`_time` parado em 0,42). **A sonda do agente (e a minha primeira run) rodou com a pose ANIMANDO sem saber** — foi a causa do artefato da `amazon` (a bolinha andou 77 px entre a captura e o clique, com deltas de ~0,13 s do render por software) e dos 0 px brancos na linha de `ride`/`ass`/`boner` (a linha andou ~1 s de pose durante os 8 quadros do `_shot`). Os números finais usam a pose congelada (`set_process(false)` depois do `add_child`). Sondas futuras têm de fazer o mesmo.

**O5 — A cópia de validação precisou dos PNGs `hibana_emit_*.png` (não versionados) para carregar a Hibana.** Sem eles o palco falha ("Não consegui carregar a Hibana"). As imagens do `hibana.glb` são embutidas e o `hibana.tres` do `63e8846` não referencia os PNGs — provavelmente dependência do cache `.godot/imported` copiado da árvore suja, não defeito do commit. Registrado para constar.

## O que passou sem discrepância

- Bolinhas nos 7 poses: existem, visíveis, a 0,0 px do osso, azuis e legíveis (exceto D2).
- Linha: aparece ao selecionar, some ao dispensar, comprimento e direção certos (lateral quadril, vertical peito, frente boca — os exemplos 1–3 da V1), branca e visível em 6/7 poses (exceto D3).
- Interruptor: esconde/mostra a camada, texto ON/OFF, render confirma (0 px azuis desligado).
- Botão no lugar certo, sem sobrepor o "Olhar" nem a "Roupa".
- Olhar manual funciona nas 3 traseiras; sem regressão nas poses nem na câmera.

## Renders da validação (prefixo `val_afford_`, em `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/`)

21 PNGs (7 poses × bolinhas/linha/escondida), todos com `err=0`, todos lidos:

- `val_afford_base_balls.png`, `val_afford_base_line.png`, `val_afford_base_hidden.png`
- `val_afford_ride_balls.png`, `val_afford_ride_line.png`, `val_afford_ride_hidden.png`
- `val_afford_blow_balls.png`, `val_afford_blow_line.png`, `val_afford_blow_hidden.png`
- `val_afford_amazon_balls.png`, `val_afford_amazon_line.png`, `val_afford_amazon_hidden.png`
- `val_afford_ass_balls.png`, `val_afford_ass_line.png`, `val_afford_ass_hidden.png`
- `val_afford_boner_balls.png`, `val_afford_boner_line.png`, `val_afford_boner_hidden.png`
- `val_afford_cum_balls.png`, `val_afford_cum_line.png`, `val_afford_cum_hidden.png`

## Recomendação para o agente de melhoria

1. **D1 (principal):** ligar o clique no `pose_stage.gd` — um `_unhandled_input` (ou `_input`) que encaminhe o clique esquerdo para `_affordances.handle_click()`, sem quebrar o arraste da peça (que já usa `_unhandled_input` no remoto atual — a peça tem prioridade quando agarrada; o clique na bolinha só vale quando não agarrou a peça). Validar com clique real, não só `handle_click` direto.
2. **D2:** tirar a bolinha da boca do cabelo no `blow` — mais offset, `fwd` para a câmera como quadril/peito, ou outra âncora que não fique atrás do cabelo a partir da câmera principal.
3. **D3:** dar contraste à linha sobre o vestido branco — contorno/outline escuro, sombra, ou outra cor que se leia sobre branco (a V1 diz "linha branca", então é decisão de desenho: manter branco com contorno ou trocar a cor).
4. Revalidar a bolinha da peça no remoto atual (`b76b533`), agora que `_load_penis` pousou.

## Notas de execução

- Sondas novas (não versionadas no jogo): `delta-tools/validate_affordance.gd` (7 poses, pose animando — com os artefatos da O4), `delta-tools/validate_affordance2.gd` (1 pose por run, pose congelada — os números finais), `delta-tools/test_set_process.gd` (prova da O4).
- Cópia de verificação em `~/workspace/verify_affordance` (arquivos rastreados byte-idênticos ao `63e8846`; os PNGs `hibana_emit_*` foram restaurados — ver O5).
- A primeira run (7 poses, pose animando) foi cortada pelo timeout de 280 s no `boner`; as runs por pose com a pose congelada completaram as 7 poses.
- Logs: `/tmp/val_afford2.log` (1ª run), `/tmp/val_afford_amazon3.log`, `/tmp/val_afford_boner2.log`, `/tmp/val_afford_cum.log`, `/tmp/val_afford_ride2.log`, `/tmp/val_afford_ass2.log` (runs congeladas).
