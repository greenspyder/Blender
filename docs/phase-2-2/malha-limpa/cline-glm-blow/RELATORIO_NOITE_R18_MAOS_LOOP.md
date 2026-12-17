# Relatório Noite R18 — mãos da opening: loop por passo (3 passos, medida)

| | |
|---|---|
| Agente | GLM/Cline (rodada 18) |
| Data | 2026-12-17 |
| Base | HEAD `2724644` (branch `rose/menu-v2`), confirmado com `git log -1`. Árvore ao fim com só 1 arquivo rastreado modificado (`pose_stage.gd`, 3 inserções / 3 remoções). |
| Escopo | **Só pose opening** (`_seat_opening_hands` em `pose_stage.gd`). Nada de H16, malha, fonte, rosto, peça, canal/ciclo. Sem commit, sem push, nada ao Claude. |
| Resultado | **Passo p1 APROVADO**: média ponta×pele (aberta) 68,3 → **50,6 mm** (−17,7 mm), sem clipping (sinal mínimo **+4,4 mm**, todas as pontas fora da pele), sem garra pior (dedos envolvem mais a banda), guardas idênticas. |
| Skills do Muse | **Não existem no repo nem no Codespace** (nada novo apareceu nesta sessão). Declaro e não invento. |
| Claude | Nada enviado ao Claude nesta rodada. |
| Prova no Android | Nenhuma — sem aparelho nesta sessão. |

## 1. O que foi lido (esta sessão)

1. `AGENTS.md` (escopo, branches, testes).
2. `RELATORIO_NOITE_R10_MAOS.md` — v3 aprovada (pontas 121,8/154,5 → 52,7/81,3 mm; sinal mín +9,7; residual 53–81 mm; conclusão: sentar de vez exige loop por passo com folha).
3. `RELATORIO_NOITE_R4_PATCH_ABERTURA.md` sec 6 — v1 (curl positivo + alvo baixo) e v2 (pitch invertido) rejeitadas e revertidas; conclusão medida: re-aim com folha por passo, não ajuste único.
4. `pose_stage.gd` — `_seat_opening_hands` (IK CCD 8 passos + re-aim v3 do `DEF-hand` com `wrap`) e `_aim_bone_skel`.
5. Sonda da R10/R4 `~/blow-scratch/r10/` (`medida_r4_v3.json`) — mesma métrica reusada sem alteração (`~/blow-scratch/r4/medida_r4.gd` + `render_r4.gd`, só `--tag/--outdir`).
6. Referência visual: **renders da R10** (`v3_aberta_palco.png`, copiado para o scratch como `p0_aberta_palco.png`). A `folha_opening.png` nomeada em pedidos antigos não existe — declaro, não invento.

Folha e crops desta rodada ficam **só no scratch** `~/blow-scratch/r18/`.

## 2. Passo 1 — remedida da base R10 (tag `p0`)

`~/blow-scratch/r18/medida_r4_p0.json` (mesma sonda, fases 0,10/0,325/0,55 do ciclo 0,25 Hz):

| Métrica | Base `p0` (= R10 v3) |
|---|---|
| Mãos × pele (aberta) | **média 68,3; min 52,7; max 81,3 mm; sinal mín +9,7** |
| Mãos × pele (fechada / abrindo) | 67,2 / 67,8 mm |
| Guardas ride/amazon/ass/boner | 111,3/24,4 · 65,6/72,1 · 84,2/35,5 · 56,2/26,1 mm |

Reproduz a R10 (`medida_r4_v3.json`) exatamente — sonda e base sãs.

## 3. Passo 2 — três passos de re-aim (loop com folha por passo)

Cada passo muda só o ponto `wrap` do re-aim (e passos/ganho), punho parado no alvo do IK, palma fora; `hibana_opening.gd` intocado. Um crop lido por passo (`crop_mao_p*.png`, recorte 25–60% × 30–72% do palco 960×720, aberta — igual ao da R10).

| Passo | `wrap` (x / Δy / Δz rel. ao alvo) | passos·ganho | Aberta média / min / max (mm) | Sinal mín (3 fases) | Leitura do crop |
|---|---|---|---|---|---|
| p0 (base) | sx·0,095 / −0,055 / +0,030 | 4 · 0,6 | 68,3 / 52,7 / 81,3 | +9,7 | dedos pousam na banda, pontas ainda longe |
| **p1** | **sx·0,078 / −0,060 / +0,042** | **5 · 0,7** | **50,6 / 23,3 / 74,0** | **+4,4** | dedos envolvem mais a banda, sem afundar na malha; garra não piorou |
| p2 | sx·0,078 / −0,055 / +0,054 | 5 · 0,7 | 38,2 / 17,7 / 65,4 | **−11,8** | dedos afundam na borda da banda (unha atravessa a pele no crop) → **rejeitado** (clipping) |
| p3 | sx·0,078 / −0,058 / +0,047 | 5 · 0,7 | 45,0 / 18,6 / 70,4 | **−3,0** | dedos ainda roçam dentro na borda da banda (crop) → **rejeitado** (clipping) |

Por fase (mm, média ponta×pele):

| Fase | p0 | p1 | p2 | p3 |
|---|---|---|---|---|
| Fechada | 67,2 | 51,5 | 39,4 | 46,0 |
| Abrindo | 67,8 | 51,0 | 39,1 | 45,6 |
| Aberta | 68,3 | **50,6** | 38,2 | 45,0 |

Detalhe p1 aberta (pontas × pele): index 56,0/57,2 · middle 56,5/57,1 · ring 42,8/43,4 · pinky 23,3/23,4 · thumb 72,4/74,0 mm; sinais todos positivos (mín +4,4 no pinky).

Guardas ride/amazon/ass/boner idênticas em todos os passos (±0,1 mm de arredondamento) — nenhuma pose além da opening é tocada.

## 4. Passo 3 — decisão e estado final

- **p2 e p3 rejeitados**: reduzem a média mas o pinky cruza a pele (sinal negativo = clipping), violando o critério "sinal mínimo > 0".
- **p1 mantido** no código (estado final = `wrap` sx·0,078 / −0,060 / +0,042, 5 passos, ganho 0,7); p2/p3 não deixaram traço.
- Remedida final do estado do código (tags `final` e `final2`, `~/blow-scratch/r18/medida_r4_final*.json`, feita após render/leitura dos crops de p2/p3 e volta ao p1): **idêntica ao p1** — aberta média 50,6; min/max 23,3/74,0; sinal mín +4,4; guardas idênticas (única divergência entre as duas corridas: 0,1 mm de arredondamento na guarda ride). Ganho sobre a R10: **−17,7 mm de média**, mínimo 52,7 → 23,3 mm, sem clipping.
- Folha `folha_r18_maos_antes_depois.png` (ESQ p0, DIR final/p1) lida: a mão próxima envolve a banda com os dedos descendo pela face interna; nenhum spike de interpenetração novo vs p0; garra melhorou (dedos fecham sobre a banda em vez de leque aberto).
- `git diff`: só `pose_stage.gd`, 3 inserções / 3 remoções (uma linha de `wrap` + passos/ganho do loop). Sem commit, sem push.

## 5. Passo 4 — testes (Godot 4.7.2 headless, pós-mudança, um por vez)

| Suíte | Resultado |
|---|---|
| `tests/internal_anatomy_test.gd` | `RESULT PASS` |
| `tests/v4_contact_limit_test.gd` | `RESULT PASS` |

0 `SCRIPT ERROR` nas duas corridas.

## 6. Residual / limites

- Pontas ainda a 23–74 mm da pele (média 50,6); o dedo que mais chega é o pinky (23,3 mm, sinal +4,4 — quase encostando, é ele que define o teto do re-aim). Sentar index/middle/ring/thumb de vez esbarra no mesmo limite: girar mais clippinga o pinky — exigiria re-aim por dedo (dedo-a-dedo), fora do escopo bounded desta rodada.
- Polegar continua o mais longe (72–74 mm); o wrap mira `f_middle.01` e o polegar acompanha pouco.
- Sinal mínimo caiu de +9,7 (R10) para +4,4 — folga menor contra clipping; se algo à frente mexer no corpo/pele perto da banda, remedir.
- Só pose `opening` tocada; guardas das demais poses idênticas. Sem prova no Android (sem aparelho).
