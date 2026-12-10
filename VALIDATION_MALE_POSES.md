# Validação — Masculino nas poses (commit `b76b533`)

**Validado:** remoto `b76b533` (6 commits sobre `63e8846`: `98c7553` ride, `cab04c4` ass, `78d4d79` blow, `0aa5180` boner, `7c85af2` cum, `b76b533` amazon), a partir de cópia limpa por `git archive` (`~/workspace/verify_male/`, import Godot 4.7.2 exit 0), pelo caminho real do palco (PoseRegistry → PoseStage, `delta-tools/render_male_pose_check.gd`), 24 renders (6 poses × 4 vistas: posecam, lado, frente, trás), todos `err=0`, lidos um a um. Nenhum arquivo do jogo foi modificado. Renders com prefixo `valmale_` em `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/`.

**Nota sobre o remoto:** o remoto já avançou (`b76b533` → `5aa2a29` N2 → `68dde6b` câmera). Os arquivos mudados entre `b76b533` e `68dde6b` são só `pose_stage.gd` e `pose_stage.tscn` (enquadramento N2 e modos de câmera); os arquivos de pose e o `penis_hibana.glb` não mudaram. Esta validação do masculino vale para o remoto atual.

**Referência:** vídeo completo da Hibana (V30) + renders Blender. Critério estrito (Lucas, 2026-12-09 21:59): defeito = qualquer falta de semelhança, por mínima que seja.

## Veredito geral: FAIL pelo critério estrito

O masculino está presente e coerente nas 6 poses, a peça está engajada em `ride`/`boner`/`blow`/`cum`/`amazon`, não há haste nem preto em nenhuma pose, e não há regressão. Mas a `ass` tem duas discrepâncias vivas (D-ASS-1, D-ASS-2).

## Veredito por pose

| Pose | Veredito |
|---|---|
| `ride` | **PASS** — nenhuma discrepância encontrada |
| `ass` | **FAIL** — D-ASS-1 (lâmina do vestido) + D-ASS-2 (peça não engajada no quadro base) |
| `blow` | **PASS** — nenhuma discrepância encontrada (peça confirmada por números + render do agente; escondida pelo cabelo nos meus ângulos) |
| `boner` | **PASS** — nenhuma discrepância encontrada |
| `cum` | **PASS** — nenhuma discrepância encontrada |
| `amazon` | **PASS** — nenhuma discrepância encontrada |

## Medidas — posições dos ossos no palco (espaço do palco, m)

| Pose | Pelve dela | Cabeça dela | Pelve dele | Cabeça dele | Raiz da peça | Meio da peça |
|---|---|---|---|---|---|---|
| `ride` | (0,008; 0,428; 0,011) | (-0,451; 0,780; 0,036) | (-0,104; 0,016; 0,003) | (-0,651; 0,731; -0,042) | (-0,030; 0,302; -0,039) | (0,111; 0,302; 0,014) |
| `ass` | (0,023; 0,684; -0,510) | (-0,206; 0,995; -0,102) | (0,477; 0,489; -0,348) | (-0,315; 0,314; -0,213) | (0,335; 0,245; -0,366) | (0,309; 0,116; -0,415) |
| `blow` | (0,028; 0,370; 0,010) | (0,428; 0,621; -0,469) | (0,247; 0,147; -0,519) | (-0,302; 0,860; -0,564) | (0,352; 0,410; -0,534) | (0,461; 0,589; -0,483) |
| `boner` | (-0,070; 0,469; 0,012) | (-0,605; 0,737; 0,035) | (-0,065; 0,037; -0,010) | (-0,680; 0,548; 0,018) | (-0,021; 0,292; -0,038) | (0,117; 0,292; 0,014) |
| `cum` | (0,306; 0,228; 0,031) | (0,443; 0,797; -0,015) | (0,171; 0,019; 0,015) | (-0,623; 0,075; 0,092) | (0,116; 0,257; -0,015) | (0,167; 0,417; 0,028) |
| `amazon` | (0,127; 0,480; 0,028) | (-0,418; 0,823; 0,098) | (0,189; 0,038; 0,040) | (-0,629; 0,324; 0,222) | (0,162; 0,288; 0,030) | (0,075; 0,507; 0,093) |

- `ride`: pelve/cabeça dele batem o Blender ao milímetro (Blender: pelve (-0,104; 0,016; 0,003), cabeça (-0,651; 0,731; -0,042) — D1). Peça na horizontal a y 0,302, na altura da abertura (pelve dela a 0,428, abertura na base da pelve).
- "Meio da peça" = osso `DEF-Bone.001` (meio da haste); a ponta (glande, malha) fica além dele na mesma direção.

## O que passou sem discrepância

- **Masculino presente e coerente nas 6 poses:** `ride` reclinado sob ela, cabeça levantada à esquerda, pelve no chão; `ass` ajoelhado atrás/abaixo dela; `blow` em pé atrás dela; `boner` deitado ao lado dela; `cum` deitado de costas, ela por cima; `amazon` deitado sob ela. Nenhum corpo emaranhado, flutuando ou deformado.
- **Peça engajada, proporção certa, haste clara, glande rosa:** `ride` — glande rosa visível abaixo do vestido na vista lateral; `boner` — glande rosa visível abaixo da barra do vestido na vista lateral (idêntica ao render do agente); `blow` — ponta no nível da boca dela (0,461; 0,589; -0,483 vs cabeça 0,428; 0,621; -0,469) e o render lateral do agente mostra a peça vertical com glande rosa na boca dela; `cum`/`amazon` — peça apontando para cima, para dentro dela (ossos), oculta pelo corpo/vestido.
- **Sem haste em nenhuma pose.** Sem peça preta em nenhuma pose.
- **Sem regressão:** poses dela certas, sem deformação nova, sem corpo quadrado; braços naturais (fix `d71f882` — a validação dos braços já deu PASS); botões "Roupa: ON", "Olhar: OFF", "Affordances: ON" visíveis; bolinhas azuis do affordance visíveis; slider "Peça" visível.
- **Blob escuro no topo-centro das posecams** (limite conhecido do agente): presente nos meus renders também — é o cabelo/uniforme dela em close, não um objeto separado.

## Discrepâncias encontradas (critério estrito)

### D-ASS-1 — Lâmina do vestido na `ass` (vista lateral, roupa ON) — CONFIRMADO

Com roupa ON, o vestido branco se deforma numa **lâmina longa e fina (~0,6 m pela minha estimativa) estendendo-se para trás dela (direção -Z)**, claramente visível na vista lateral (`valmale_ass_side.png`). É uma forma cinza-clara/branca, achatada, afunilando para uma ponta — não corresponde a nenhuma parte do corpo.

**Prova por hide test** (`render_hide_test_ass.gd`, vista lateral da `ass`):
- Peça escondida → a lâmina **continua** (`hidetest_ass_penis_side.png`).
- Masculino escondido → a lâmina **continua** (`hidetest_ass_male_side.png`).
- Hibana escondida → a lâmina **some** (`hidetest_ass_hibana_side.png`).
- Roupa OFF → a lâmina **some** (`nudetest_ass_side.png`, "Roupa: OFF").

Ou seja: a lâmina é o **vestido dela** (`dress_001`), não a peça nem o masculino. É o vestido rígido que não acompanha a pose curvada da `ass` e se estica para trás como uma lâmina.

**Por que o agente não viu:** os renders do agente são via `.scn` e dominados pela posecam, e a lâmina aponta para a câmera da pose (direção -Z), ficando encurtada/invisível nesses ângulos. Na vista lateral (câmera em +X) ela aparece em toda a extensão. O render lateral do agente (`male_ass_v2_side.png`) não mostra a lâmina — os dois caminhos de render divergem nesse ponto (a investigar: `.scn` vs `.tscn`).

**Origem:** provavelmente pré-existente (rigidez do vestido, não tocado pela entrega do masculino), mas visível no estado atual e defeito vs a referência. Não é a "haste" da peça (que era o bug antigo) — é o vestido.

### D-ASS-2 — Peça não engajada na `ass` no quadro base (t=0, f80) — CONFIRMADO no quadro base

No quadro base, a peça na `ass` **aponta para baixo, com o meio da haste a y 0,116 m (perto do chão), ~0,57 m abaixo da pelve dela (y 0,684 m)**. A distância pelve-a-pelve é ~0,52 m; a peça tem 0,124 m — não alcança. No render com roupa OFF (`nudetest_ass_side.png`, crop `/tmp/ass_nude_piece.png`), a peça aparece como uma forma fina e curva pendurada abaixo da pelve dela, **não dentro dela**.

Isso contradiz a afirmação do agente ("`ass` — engajada, oculta pelo ângulo"). O agente **não verificou a ponta da `ass`** ("sem ground truth confiável") — a afirmação era suposição, não verificação.

**Ressalva importante:** a `ass` tem movimento (0,6 Hz, dois pulsos por ciclo) e o quadro base (f80) pode ser um momento de retirada — a pelve dela se move em direção a ele no pico do impulso. O movimento **não foi renderizado** nesta validação, então não posso afirmar que a peça nunca engaja na `ass` — só que **no quadro base ela não está engajada**. É preciso um check de movimento (render da `ass` no pico do impulso) para determinar se a peça engaja durante o ciclo ou nunca engaja.

## Observações (não são defeitos desta entrega)

- **O1 — Peça do `blow` não visível nos meus ângulos fixos.** A ponta está na boca dela pelos números e o render lateral do agente mostra a peça vertical com glande rosa na boca. Nos meus 4 ângulos fixos ela fica escondida pelo cabelo dela. Limitação dos meus ângulos, não defeito da entrega.
- **O2 — Masculino oculto em alguns ângulos.** Na vista lateral da `amazon` o masculino fica escondido atrás do vestido dela; na `ass` ele fica parcialmente oculto. É enquadramento, não ausência — ele aparece na posecam/frente/trás.
- **O3 — `cum` com o corpo parado.** Correto pela fonte (o corpo é congelado no `.blend` da `cum`); o movimento da `cum` é o fluido, que não faz parte desta entrega (trabalho separado, desbloqueado pelo `_load_penis`).
- **O4 — Peça v5 não revalidada.** Conforme a tarefa: a v5 foi tentada e REJEITADA pelo agente (overshoot +50 a +94 mm); validei só a v2 que está no remoto.

## Recomendação para o agente de melhoria

1. **D-ASS-1 (vestido-lâmina):** investigar por que o vestido se estica na `ass` (pesos/ossos do vestido na pose curvada) e por que o caminho `.scn` do agente não reproduz — o `.tscn` (o jogo real) é o que vale. O fix é de vestido/pose, não do masculino.
2. **D-ASS-2 (peça na `ass`):** renderizar a `ass` em movimento (pico do impulso) e medir se a peça engaja durante o ciclo. Se engajar no pico, o quadro base é só a fase de retirada (documentar, não é defeito). Se nunca engajar, o masculino/peça da `ass` precisa de reposicionamento.
3. O resto da entrega (masculino + peça nas 6 poses) **deve ficar** — não há motivo para reverter.

## Renders da validação (prefixo `valmale_`, em `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/`)

- `valmale_ride_{posecam,side,front,rear}.png`, `valmale_ass_{posecam,side,front,rear}.png`, `valmale_blow_{posecam,side,front,rear}.png`, `valmale_boner_{posecam,side,front,rear}.png`, `valmale_cum_{posecam,side,front,rear}.png`, `valmale_amazon_{posecam,side,front,rear}.png` — todos `err=0`.
- Hide tests: `hidetest_ass_{penis,male,hibana}_side.png`; roupa OFF: `nudetest_ass_side.png`.
- Scripts: `delta-tools/render_hide_test_ass.gd`, `delta-tools/render_nude_test_ass.gd` (novos, não versionados no jogo).
- Cópia limpa: `~/workspace/verify_male/` (mantida).
