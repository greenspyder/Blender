# Validação do fix dos braços deformados — d71f882

**Data:** 2026-12-09 ~23:15 (America/Sao_Paulo)
**Validado em:** commit `d71f882` (cópia limpa, `~/workspace/verify_arms_val/`), branch `rose/menu-v2`
**Método:** caminho real do palco (PoseRegistry → PoseStage), roupa OFF, mesma câmera
(lateral (2,6; 0,8; 0) e frontal (0; 0,8; 2,6), olhar (0; 0,45; 0), 960×720),
12 renders (6 poses × lateral + frontal) + sonda numérica independente dos
comprimentos dos segmentos do braço vs dumps do Blender (`dump_pose_frame.py`).
**Critério:** estrito (Lucas, 2026-12-09 21:59) — qualquer falta de semelhança,
por mínima que seja, é defeito.

## Veredito geral: PASS — o fix funciona e está exato

Os braços estão com comprimento e proporções naturais nas 6 poses, cotovelos e
mãos no lugar certo, sem regressão. A verificação numérica independente
**confirma** a alegação do agente dos braços (erro ≤ 0,1 mm vs Blender):
resíduos de **≤ 0,12 mm** nos 12 segmentos (6 poses × 2 lados × 2 segmentos),
após descontar a calibração de repouso de +2,05% do GLB (pré-existente, não
introduzida pelo fix). O `blow` — que o agente dos braços não conseguiu
renderizar (falha de Xvfb) — **foi renderizado com sucesso** nesta validação
(lacuna fechada).

## PASS/FAIL por pose

| Pose | Veredito | Discrepâncias nos braços |
|---|---|---|
| `amazon` | **PASS** | nenhuma discrepância encontrada |
| `ride` | **PASS** | nenhuma discrepância encontrada |
| `blow` | **PASS** | nenhuma discrepância encontrada |
| `ass` | **PASS** | nenhuma discrepância encontrada |
| `boner` | **PASS** | nenhuma discrepância encontrada |
| `cum` | **PASS** | nenhuma discrepância encontrada |

## Renders (cópia limpa d71f882, roupa OFF)

`~/workspace/rose-1.4.10/phase-2-2/pose_render_check/`:

- `val_arms_amazon_side.png`, `val_arms_amazon_front.png`
- `val_arms_ride_side.png`, `val_arms_ride_front.png`
- `val_arms_blow_side.png`, `val_arms_blow_front.png`
- `val_arms_ass_side.png`, `val_arms_ass_front.png`
- `val_arms_boner_side.png`, `val_arms_boner_front.png`
- `val_arms_cum_side.png`, `val_arms_cum_front.png`

Scripts (não são arquivos do jogo; só ferramentas de validação):

- `~/workspace/rose-1.4.10/phase-2-2/delta-tools/render_arms_val.gd`
- `~/workspace/rose-1.4.10/phase-2-2/delta-tools/probe_arms_val.gd`

## Observação visual por pose (braços)

- **amazon** — braço direito estendido para o lado, mão aberta, cotovelo natural;
  braço esquerdo junto ao tronco. Comprimento e espessura naturais; nada de
  braço longo/fino/torto. O braço estendido na vista frontal é a pose
  (apoio), não defeito — o segmento bate o Blender (ver abaixo).
- **ride** — braços dobrados ao lado do corpo, mãos junto ao peito/cintura
  (a posição da pose). Preservada a `ride` confirmada no PC: mesma postura,
  mesmos braços do render do agente dos braços; o fix só corrigiu +17 mm.
- **blow** — um braço estendido para frente/baixo em direção ao chão, outro
  dobrado junto ao peito; mão aberta, cotovelo natural. **Primeiro render
  do `blow` com o fix** (o agente dos braços falhou no Xvfb duas vezes).
- **ass** — braços pendurados à frente, mãos junto às coxas/joelhos, naturais.
  Era a pior antes (antebraços +78–82 mm compridos); agora exatos.
- **boner** — braços dobrados ao lado do corpo, mãos junto aos quadris/peito,
  cotovelos naturais.
- **cum** — braços dobrados, mãos junto aos quadris (lateral) e ao peito
  (frontal). Era a outra pior antes; agora exatos.

## Verificação numérica independente (segmentos vs Blender)

Sonda `probe_arms_val.gd` (palco real, pose neutra, processo desligado):
distância ombro→cotovelo (`DEF-upper_arm` → `DEF-forearm`) e
cotovelo→punho (`DEF-forearm` → `DEF-hand`), em mm, por lado.
Referência: dumps `dump_pose_frame.py` do frame base de cada pose
(`amazon_f686`, `ride_f231`, `blow660`, `ass_f80`, `boner230`, `cum760`,
`base_f2`).

**Achado metodológico:** o Godot mede sistematicamente ~2,05% maior que o
Blender em TODAS as poses — inclusive na `base` (repouso, que o fix não
tocou). É a calibração de repouso de +2% do GLB, pré-existente e conhecida
(o agente dos braços: "base sem fix, só +2% de calibração de repouso").
Descontado esse fator (Godot ÷ 1,0205), os resíduos são:

| Pose | L sup. | L ant. | R sup. | R ant. |
|---|---|---|---|---|
| amazon | +0,05 | −0,02 | +0,06 | +0,01 |
| ride | −0,03 | −0,03 | −0,03 | +0,01 |
| blow | +0,12 | 0,00 | +0,08 | +0,02 |
| ass | −0,07 | +0,05 | 0,00 | +0,06 |
| boner | −0,03 | +0,03 | +0,05 | +0,08 |
| cum | −0,04 | +0,06 | +0,04 | −0,02 |

Resíduos em mm, após ÷1,0205. **Todos ≤ 0,12 mm** — confirma a alegação do
agente (≤ 0,1 mm, dentro do arredondamento da minha estimativa da escala).
Sem descontar a escala, as diferenças brutas são +3,3 a +4,7 mm, mas são
100% explicadas pelo fator de escala uniforme (2,05%), não por erro do fix:
a razão Godot/Blender é 1,020–1,021 em todos os 24 segmentos medidos.

Valores brutos Godot (mm) para referência: base L 231,3/183,5 R 231,4/183,6;
amazon L 161,6/195,3 R 180,9/163,8; ride L 186,2/164,2 R 183,8/164,2;
blow L 222,9/228,8 R 165,2/163,2; ass L 227,6/206,5 R 223,8/206,1;
boner L 180,2/163,9 R 219,9/172,7; cum L 215,4/246,5 R 219,1/172,2.
(A variação entre poses é real no Blender — o cisalhamento encurta/estende
os segmentos por pose; o fix reproduz os valores do Blender, não o repouso.)

## Sem regressão

- Poses coerentes nas 6, sem deformação, sem corpo quadrado.
- `ride` preservada (igual ao estado confirmado no PC; o fix só corrigiu
  +17 mm nela).
- `base` intacta (o fix não a tocou; segmentos no repouso com a calibração
  +2% pré-existente).
- Meus renders reproduzem os renders do agente dos braços (mesmo
  enquadramento, mesmas poses) — o resultado é reproduzível.
- Nenhum arquivo do jogo foi modificado nesta validação (só leitura +
  renders/sonda numa cópia limpa).

## Comparação com o vídeo (V30 / frames da Hibana)

Frames `f_010` (traseira) e `f_085` (titjob) conferidos: no vídeo ela usa o
uniforme escuro (braços cobertos pelas mangas), então o vídeo não é
referência direta da geometria nua do braço — o Blender é. O vídeo confirma
o desenho da personagem (esbelta, cabelo lilás); os braços nos renders
têm a esbeltez da personagem e os comprimentos exatos do Blender. Nenhuma
divergência de proporção visível entre os renders e o vídeo.

## Itens observados fora do escopo (não são defeitos dos braços)

- D4 (mãos da `ride` enormes no close-up do N2): é enquadramento da câmera
  de close-up + posição das mãos na pose — já está com o agente de melhoria
  do N2. Não é geometria do braço.
- Barriga/cintura: não tocada, conforme a tarefa (0,0 mm Godot vs Blender
  frame 2 — decisão de reshape do Lucas).
- O remoto andou depois desta validação (`63e8846` affordance,
  `b76b533` masculino nas poses). Esta validação é do fix dos braços em
  `d71f882`, conforme a tarefa; o masculino/affordance não alteram a
  geometria dos braços.

## Conclusão

**PASS nas 6 poses. Nenhuma discrepância encontrada nos braços.**
O fix "walking" está correto e exato (≤ 0,12 mm vs Blender, após a escala de
repouso conhecida). Não há agente de melhoria a ativar para os braços.
O próximo passo é o julgamento do Lucas no PC/S25.
