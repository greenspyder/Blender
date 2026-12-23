# Auditoria da boca na inserção

Ponta `f286b9d`. Pose `blow_grossa`. Godot 4.7.2. Nada desta auditoria mudou malha, canal, nádegas ou vagina. A alteração testada depois foi revertida.

## Medida do canal (inalterada)

| fase | t | depth | lateral | bend | contact | capacity |
|---|---|---|---|---|---|---|
| funda | 1.40 | 125.93 mm | 0.00 mm | 82.83° | contato | 150.0 mm |
| retirada | 0.95 | 45.91 mm | 0.00 mm | 2.48° | contato | 150.0 mm |

`no_limite` é `depth >= capacity - 5 mm` (`internal_anatomy.gd`, capacity garganta 150 mm). Nestes dois quadros o estado é `contato`, não `no_limite`. Raio da haste no plano labial: 23.8 mm funda, 24.2 mm retirada.

## Inventário que desenha

Fonte, nó `boca_fonte` (escondido na funda, visível na retirada):

- `skin.lips` 160 verts, 240 tris, 4 loops de 40
- `rosto.boca.bolsa` 281 verts, 520 tris
- morph `boca_abre` funda 0.851, retirada 0.758

Cabeça, nó `head_002` (sempre visível): `skin.lips` 656, `mouth` 2213, `tongue` 1009, `teeth.002` 1386, `canal.garganta` 749. `boca_abre` da pele fica em 0.220 (teto do mixer). `bochecha_contato` 0.848 funda, 0.455 retirada.

Runtime, filhos do palco:

| nó | funda | retirada | primitiva |
|---|---|---|---|
| LipSleeve | visível | visível | ArrayMesh |
| LipRing | visível | visível | ArrayMesh |
| LipSeal | visível | visível | SphereMesh |
| LipPadTop/Bottom | escondido | visível | SphereMesh |
| OralCavity | escondido | visível | SphereMesh |
| TongueTip | visível | visível | SphereMesh |
| Saliva0,2,3,4,5 + SalivaBridge | visível | visível | esfera / ImmediateMesh |
| Saliva1 | escondido | escondido | SphereMesh |
| SuckMark0/1 | visível | visível | SphereMesh |

`boca_fonte` some na funda porque `deep_contain` (`depth > 90 mm`) chama `set_source_visible(false)`.

## Dono de cada defeito

Folha `/tmp/audit-boca`, mesma câmera, um elemento escondido por vez.

| defeito | dono | prova |
|---|---|---|
| Oval rosa na funda, perfil | LipSleeve | `no_sleeve` tira o oval; `no_tongue` não tira |
| Donut da retirada, perfil | LipSleeve | `no_sleeve` tira o donut; `no_ring`, `no_seal`, `no_pads` não tiram |
| Bolinha rosa sob a haste | TongueTip | `no_tongue` tira a bolinha na funda e na retirada; a barra fica |
| Barra rosa na retirada, frente | LipPad | `no_pads` tira a barra; a bolinha fica |
| Espinho branco | Saliva0–5 + SalivaBridge | `no_saliva` tira o espinho. Esconder só as esferas deixa o espinho da ponte |
| Buraco preto ao lado da haste | abertura da cabeça (`mouth` / pele), não OralCavity | na funda a cavidade já nasce escondida; `no_sleeve` e `no_cavity` não fecham o buraco |
| Haste cortando a bochecha | parede da face sem lábio ao redor | aparece assim que a manga sai |
| Queixo em prateleira | silhueta da face | igual em todas as sondas; não é runtime |
| Lasca rosa com a fonte ligada na funda | `boca_fonte` | `runtime_off` e `src_on` mostram a lasca |

## Por que o lábio da fonte não serve aberto

Morph `boca_abre` no GLB, peso 1 = aberto. Arestas de `skin.lips`:

| peso | p99 | max | tris invertidos |
|---|---|---|---|
| 0.25 | — | — | 0 (limiar) |
| 0.30 | — | — | 2 |
| 0.851 (funda) | 5.05× | 11.96× | 39 / 240 |
| 1.0 | 5.87× | 13.94× | 53 / 240 |

O 12× está no loop 2 (anel interno). Loops 0 e 1 ficam em 1.67× e 2.75×. A bolsa não inverte triângulo (0 flips em 0.851) mas é um tubo de 139 mm em z (repouso já tem 128 mm). Por isso a contenção esconde o nó inteiro, e some o lábio junto com a bolsa.

## Rotas

1. Refazer loops na fonte. O esticamento é o repouso fechado contra o aberto do tamanho da haste. Abrir o repouso do loop interno muda a boca neutra. Custo: GLB, gate 0.22 nos dois sentidos, folha do rosto inteiro. Não executado.
2. Morph novo. Delta linear tem o mesmo esticamento se o repouso continuar uma fenda. Não executado.
3. Contato na `boca.fonte`, manga desligada. Executado e revertido. Morph da fonte preso em 0.22 (zero inversão), bolsa escondida, pino só nesses 160 verts com teto 26 mm (o teto geral de 11 mm não alcança o raio de 24 mm), manga/pads/esfera da língua/esferas de saliva fora. A folha saiu um nó rosa na funda e um anel solto na retirada. Não envolve a haste. Revertido. `pose_stage.gd` e o mixer voltaram ao que estavam.

O que a sonda permite sem repetir teto: a manga é o oval e o donut; tirá-la sem um lábio que já esteja no raio da haste devolve a haste na parede. O lábio atual não chega nesse raio sem rasgar.
