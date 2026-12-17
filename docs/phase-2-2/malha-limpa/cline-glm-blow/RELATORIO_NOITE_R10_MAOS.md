# Relatório Noite R10 — mãos da opening: re-aim curto e limitado (v3, medida)

| | |
|---|---|
| Agente | GLM/Cline (rodada noturna 10) |
| Data | 2026-12-17 |
| Base | HEAD `d250205` (branch `rose/menu-v2`), árvore com só 1 arquivo rastreado modificado ao fim (`pose_stage.gd`, 8 inserções / 0 remoções) |
| Escopo | **Só pose opening** (`_seat_opening_hands` em `pose_stage.gd`). Nada de H16, malha, fonte, rosto, peça, canal/ciclo. Sem commit, sem push, nada ao Claude. |
| Resultado | **Variante v3 APROVADA**: média ponta×pele (aberta) 141,3 → **68,3 mm** (−73,0 mm), sem clipping novo (sinal mínimo +9,7 mm, todas as pontas fora da pele), sem garra pior (dedos pousam na banda em vez de flutuar), guardas idênticas. |
| Custo | Não medido nesta rodada (4 chamadas extras de `_aim_bone_skel` por frame na pose opening) — **não exibido**. |
| Skills do Muse | **Não existem no repo nem no Codespace** (nada novo apareceu nesta sessão; confirmado nas rodadas anteriores com `find`). Declaro e não invento. |
| Claude | Nada enviado ao Claude nesta rodada. |

## 1. O que foi lido (esta sessão)

1. `/workspaces/Blender/AGENTS.md` (escopo, branches, testes).
2. `RELATORIO_NOITE_R4_PATCH_ABERTURA.md` — secs 5.1 e 6: pontas a 121,8–154,5 mm fora (aberta); v1 (curl positivo + alvo mais baixo) e v2 (pitch invertido) **rejeitadas e revertidas**; conclusão medida: "sentar as pontas exige re-aim com folha por passo, não ajuste único".
3. `CONTINUACAO_NOITE.md` — fila das mãos (residual "mãos em garra flutuante").
4. `pose_stage.gd` — `_seat_opening_hands` (IK CCD 8 passos, alvo `Vector3(sx*(0.128+0.008*amt), 1.020-0.004*amt, -0.115-0.006*amt)`) e `_aim_bone_skel` (rotação do osso para o filho mirar o alvo, ganho, teto 0,35 rad/call).
5. `poses/hibana_opening.gd` — curl de sample (−0,04/−0,05/−0,04; sinal igual ao da base_pose), intocado.
6. Sonda da R4 `~/blow-scratch/r4/medida_r4.gd` + `render_r4.gd` (reusados sem alteração, só `--tag/--outdir`). R4 mediu `medida_r4_base.json` (base `40e5bba`).

**Referência visual**: a `folha_opening.png` nomeada no pedido **não existe** em `~/blow-scratch/r4/` (listagem desta sessão: só `folha_r4_antes_depois.png` + crops) — declaro, não invento; a referência da R4 usada aqui é `folha_r4_antes_depois.png` e os crops `crop_zoom_*` da R4. Folha e crops da R10 ficam **só no scratch** `~/blow-scratch/r10/`.

## 2. Passo 1 — medida da base (`d250205`, sonda R4, tag `base10`)

`~/blow-scratch/r10/medida_r4_base10.json` (mesma sonda da R4, mesmas fases 0,10/0,325/0,55 do ciclo 0,25 Hz):

| Métrica | Base `d250205` |
|---|---|
| Fenda/cola do patch (fechada/abrindo/aberta) | 7,0 / 7,1 / 7,1 mm |
| Spread do interior | 70,0 / 60,4 / 53,6 mm |
| **Mãos × pele (aberta)** | **média 141,3; min 121,8; max 154,5 mm; sinal mínimo +62,9 (fora)** |
| Mãos × pele (fechada / abrindo) | média 143,3 / 142,7 mm |
| Guardas ride/amazon/ass/boner (t=0,5) | 111,3/24,4 · 65,6/72,1 · 84,2/35,5 · 56,2/26,1 mm |

Reproduz a R4 exatamente (121,8–154,5 mm; guardas idênticas) — sonda e base sãs.


## 3. Passo 2 — UMA variante (v3): re-aim da mão após o IK

`pose_stage.gd` `_seat_opening_hands` — após o loop CCD existente (intocado), por lado:

```gdscript
var wrap := Vector3(sx * 0.095, target.y - 0.055, target.z + 0.030)
for _step2 in 4:
    _aim_bone_skel(_skeleton, "DEF-hand." + side, "DEF-f_middle.01." + side, wrap, 0.6)
```

Diagnóstico que motiva: o punho fica no alvo (coroa externa da banda), mas as pontas medem x ±102–113 / y 851–873 / z −232–236 mm contra alvo y ~1020 / z −115…−121 — os dedos apontam **baixo-trás** e passam ~130 mm por trás da superfície. O v3 gira `DEF-hand` (punho parado, palma fora) para o `f_middle.01` mirar um ponto **medial e a frente da coroa** (x ±95, y −55, z +30 mm relativos ao alvo): dedos envolvem a banda. Diferente de v1/v2 (que mexeram curl no `hibana_opening.gd` e alvo/pitch do IK); aqui nada do sample da pose é tocado.

## 4. Passo 3 — remedição + render (mesma sonda, mesmo palco)

`~/blow-scratch/r10/medida_r4_v3.json`, renders `base10_*` / `v3_*` e folha `folha_r10_maos_antes_depois.png` (crops `crop_mao_base10.png` / `crop_mao_v3.png`, recorte igual 25–60% × 30–72% do palco 960×720, aberta):

| Pontas × pele (mm) | Base `base10` | v3 | Δ |
|---|---|---|---|
| Aberta — média | 141,3 | **68,3** | −73,0 |
| Aberta — min/max | 121,8 / 154,5 | **52,7 / 81,3** | −69,1 / −73,2 |
| Fechada — média | 143,3 | **67,2** | −76,1 |
| Abrindo — média | 142,7 | **67,8** | −74,9 |
| Sinal mínimo (3 fases, 30 pontas) | +62,9 | **+9,7** | sem clipping (nenhuma ponta dentro) |
| Fenda/cola do patch (fechada/abrindo/aberta) | 7,0 / 7,1 / 7,1 | idêntico | guarda ok |
| Spread do interior | 70,0 / 60,4 / 53,6 | idêntico | guarda ok |
| Guardas ride/amazon/ass/boner | 111,3/24,4 · 65,6/72,1 · 84,2/35,5 · 56,2/26,1 | idênticas | guarda ok |

## 5. Leitura visual (folha + palcos lidos por mim antes de concluir)

- `folha_r10_maos_antes_depois.png` (lida inteira): na base a mão próxima é uma garra pendurada com dedos em triângulos abertos longe da pele; no v3 os dedos **pousam e envolvem a banda** rumo à opening, palma fora, sem afundar na malha.
- Palcos completos `base10_aberta_palco.png` / `v3_aberta_palco.png` (lidos): mão próxima deita na banda; mão distante agarra por trás da banda (antes espiava como garra ao lado do quadril). Nenhum spike de interpenetração novo vs base. Garra: **melhorou** (não piorou).

## 6. Passo 4 — testes (Godot 4.7.2 headless, pós-mudança, um por vez)

| Suíte | Resultado |
|---|---|
| `tests/internal_anatomy_test.gd` | `RESULT PASS` |
| `tests/v4_contact_limit_test.gd` | `RESULT PASS` |

0 `SCRIPT ERROR` nas duas corridas.

## 7. Residual / limites

- Pontas ainda a 53–81 mm da pele (não encostam de fato); sentar de vez exigiria o loop por passo com folha que a R4 já prescreveu — fora do escopo bounded desta rodada.
- Dedos ficam abertos em leque sobre a banda (leitura de "mão espalmada"); o encaixe dedo-a-dedo é item do loop futuro.
- Só pose `opening` tocada; `hibana_opening.gd` byte-idêntico à base (`git diff`: só `pose_stage.gd`, +8/−0). Sem commit/push — árvore deixa a mudança pronta para revisão.
