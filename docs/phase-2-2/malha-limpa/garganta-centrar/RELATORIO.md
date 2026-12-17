# Garganta centrada, fina e curvando com a peça — 2026-12-16

Pedido do Lucas: ponta lateral de 23 mm no máximo do ciclo; centrar o
tubo, tubo fino acompanhando a peça; garganta alarga e curva, peça
curva junto ao aprofundar até o teto; ao sair volta normal, reta e
dura — dobra só inserida. Prints em raio-X por fase.

## Causa

O tubo `canal.garganta` autorado no GLB é uma placa diagonal grossa
descendo até o peito; o pin antigo só empurrava vértice para fora do
anel da haste, nunca puxava o tubo para o centro. A medida usava o
eixo inclinado da pele autorada: no máximo (t=0,410) profundidade
25,7 mm e lateral 23,3 mm, contra 66,0 mm da ponta além dos lábios.

## Mudança (`pose_stage.gd`, `internal_anatomy.gd`)

- Tubo remapeado por quadro: cada vértice vai para o anel ao redor
  da linha central real da haste (curvada inserida), na profundidade
  de repouso dele; raio = raio local da haste + folga fina que
  cresce ao aprofundar (2→5 mm, alarga), afinando depois da ponta
  até 12 mm. Depois da ponta a linha central curva para baixo pelo
  pescoço. Ângulo do anel preservado da topologia de repouso.
- Peça curva junto só inserida: rasa/saindo (≤25 mm da entrada
  interna) reta e dura; aprofundando até o teto de 60 mm a metade
  distal desce até 12° seguindo a curva do tubo.
- Medida no eixo de contato que o tubo segue (entrada = centro dos
  lábios + 12 mm, eixo quase horizontal, ponta curvada), não no
  eixo inclinado da pele autorada. Perfil de raio da garganta perto
  do raio da haste + folga, afinando no fundo.
- Raio-X mais translúcido (alpha 0,55→0,38) para ler a peça dentro.

## Medidas (Godot real, blow_grossa, raio-X ON, corpo dele OFF)

| fase | profundidade | lateral | dobra medida |
|---|---|---|---|
| t=0,000 | 29,7 mm | 0,6 mm | 5,0° |
| t=0,250 | 46,3 mm | 0,2 mm | 5,3° |
| t=0,410 (máximo) | 54,0 mm | 0,0 mm | 9,8° |
| t=0,750 (rasa) | 31,0 mm | 0,5 mm | 4,5° |

Teto anatômico/engasgo de 60 mm respeitado no ciclo inteiro.
Folha lida antes de entregar:
`scratch/garganta-centrar-2026-12-16/folha_ref_antes_depois.jpg`.

## Testes

PASS: `blow_grossa_xray_test`, `internal_anatomy_test` (blow 60 mm,
lateral 0 mm; ride 93 mm, lateral 9 mm), `v4_contact_limit_test`,
`teste_controles_02`, `male_body_toggle_test`. 0 `SCRIPT ERROR` nos
renders. Sem prova no S25; 0.1 segue aberto.

## Residual honesto

Melhorou, não fechou: em perfil o tubo ainda lê balão/aba pontuda
atrás do pescoço (topologia do tubo autorado), e o topo do anel
sobe perto do olho no raio-X porque o raio acompanha a haste grossa.
A dobra medida oscila com o track do ciclo (1,0° em t=0,625).
