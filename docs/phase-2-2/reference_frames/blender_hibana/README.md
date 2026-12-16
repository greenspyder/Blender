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

28 PNGs, 640×800: 4 poses × 7 vistas
(`frontal`, `perfil`, `posterior`, `tresquartos`, `zperfil`, `zpost`, `ztres` —
prefixo `z` = zoom na região julgada).

## Método

- Render Eevee, sem roupa de verdade (só `body.011`, cabeça, decal e cabelo frontal visíveis).
- Câmera recentrada no centro avaliado do corpo, FOV 50°, fundo cinza do harness, sol simples.
- **Luz ≠ luz do jogo** e **sem equivalente de enquadramento** com o palco nem com os vídeos:
  servem como referência de forma/silhueta, não como paridade de quadro.

## Pendências nomeadas

- Poses `blow`, `boner`, `cum` e `titjob` ainda não renderizadas neste estilo;
  fonte `.blend` existe. Renderizar e adicionar aqui quando a frente da malha permitir.
