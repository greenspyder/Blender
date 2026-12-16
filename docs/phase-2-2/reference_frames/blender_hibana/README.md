# Referência de forma — renders Blender da Hibana

Prints do Blender commitados a pedido de Lucas (2026-12-15) como referência de forma,
além dos vídeos (V30 @Code_Arct e amplected, as duas referências principais).
São a coluna "Blender" da prova V4 de 2026-12-15: o corpo bonito e redondo na fonte,
contra o qual julgar a tradução Blender→Godot.

## Origem

| Pose | Arquivo fonte | Frame |
|---|---|---|
| `base` | `hibana_base.blend` | 2 |
| `ride` | `hibana_ride.blend` | 231 (base neutro do ciclo) |
| `amazon` | `hibana_amazon.blend` | 686 |
| `ass` | `hibana_ass.blend` | 80 |
| `blow` | `hibana_blow.blend` | 660 (frame base; foco 630–775) |
| `boner` | `hibana_boner.blend` | 230 (neutro do ciclo) |
| `cum` | `hibana_cum.blend` | 760 (frame base, antes do fluido f779) |
| `titjob` | `hibana_titjob.blend` (rig autorado, retarget — ver abaixo) | 100 (frame base) |

56 PNGs, 640×800: 8 poses × 7 vistas
(`frontal`, `perfil`, `posterior`, `tresquartos`, `zperfil`, `zpost`, `ztres` —
prefixo `z` = zoom na região julgada).

## Método

- Render Eevee, sem roupa de verdade (só `body.011`, cabeça, decal e cabelo frontal visíveis).
- Câmera recentrada no centro avaliado do corpo, FOV 50°, fundo cinza do harness, sol simples.
- **Luz ≠ luz do jogo** e **sem equivalente de enquadramento** com o palco nem com os vídeos:
  servem como referência de forma/silhueta, não como paridade de quadro.

## blow/boner/cum/titjob (adicionados 2026-12-15)

Mesmo método dos 28 originais: Eevee, 640×800, sem roupa de verdade (só
`body.011`, `head.002`, `head.003`, `decal.001`, `hair.front.002/004/005` —
sem roupa, sem masculino, sem peça, sem fluido), fundo cinza do harness,
sol simples (luz ≠ jogo), FOV vertical 50°, câmeras do harness recentradas
na caixa do corpo sem reorientar. Nos `.blend` de pose ela está
deslocada/girada no mundo, então os nomes posterior/perfil/tresquartos/
frontal são direções da câmera do harness, não vistas anatômicas, e o
enquadramento não é equivalente ao do jogo. Variante `jogo` (com cabelo).

### Desvio declarado — titjob

O `hibana_titjob.blend` não tem malha do corpo (só rigs e `penis.001`).
Os prints foram gerados por retarget: append dos objetos KEEP do
`hibana_base.blend`, corpo/cabeça/decal retargetados para o rig autorado
(ação `titjob_her`, f100), loc zerada de `MCH-lip_arm.*.001`/
`MCH-eye_common.parent` (explodiam a cabeça) e cabelo transladado/girado
pelo delta da cabeça, sem modificador Armature. Câmera/luz/fundo/vistas
idênticos. Forma/pose do titjob é a do rig autorado sobre a malha da
base — não é render direto de `.blend` amplected como as outras 7 poses.
Fundo do titjob lê mais escuro (color management da cena autorada).

### Leitura (enquadramento)

- Nenhuma célula vazia ou explodida; sem roupa nas 28 novas.
- blow: corpo deitado/horizontal, faixa central; zooms cortam o corpo.
- boner/cum: poses compactas, corpo pequeno nas vistas largas; zooms
  legíveis; nomes das vistas não anatômicos (ex.: boner `perfil` mostra
  as costas). Rosto lavado/branco em cum frontal/zpost.
- titjob: ajoelhada ereta, nomes anatômicos corretos; braços/mãos quase
  não leem; cabelo lê como touca curta (só `hair.front.*`).
- Todas: pele toon chapada — prova forma/pose da fonte, não cor.
