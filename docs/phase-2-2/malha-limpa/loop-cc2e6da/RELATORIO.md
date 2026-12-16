# Loop cc2e6da — opening: vagina, anus e bunda (prioridade maxima)

Lucas insatisfeito com vagina/anus/bunda. Refs b1 1,17s, 81 2,50s, V30.

## Diagnostico medido

- Patch rosa fechado 12,8 mm de largura -> aberto (morph 0,88) 30,0 mm
  em ~46 mm de segmento vaginal: razao 1,5 contra ~2,5-3 da ref 81.
  Cor uniforme saturada pela escala do palco (0,90/0,58/0,68).
- Morph opening da casca: dx medio ~80 mm na posterior — bandas partem
  demais, face inferior vira plano reto e o patch espalha em coracao.
- Campo buttock_sulco so alcancava z<-0,02: a face inferior das bandas
  (o plano reto da folha) estava fora do campo.
- Dobra inferior era gaussiana reta: linha horizontal atravessando.

## Mudancas

- `editar_patch_v2.py` (one-shot, marca patchV2): base do patch em folha
  vertical (estreita rosa, alonga vagina), morph estreita mais, relevo
  crista/fenda e anel/centro do anus, cor palida fora, rosa dentro,
  fenda escura fina, anus anel palido + centro escuro pequeno.
  Medido aberto 0,62: rosa vaginal 13,1 x 51,5 mm, anus 5,8 x 9,4 mm.
- `hibana_opening.gd`: teto do morph 0,88 -> 0,62, tilt da pelve
  17 -> 22 graus, camera mais baixa/perto, puxao das maos e curl
  compensados pelo teto menor.
- `buttock_sulco.gd` (so opening): esfera por banda com perfil
  sqrt(1-r2), campo alcancando a face inferior dentro da esfera,
  fundo pendendo/arredondando, dobra curva sob cada esfera, sulco
  longo/estreito conectando ao anus, normais radiais por banda.
- `pose_stage.gd`: escalas do patch/interior dessaturadas na opening;
  canal vaginal escuro na opening (centro nao le dente palido).

## Verificacao

Prints nossos no Godot real (antes/depois mesma camera, folha lida):
patch mais estreito e palido no palco, coracao reduzido. Testes PASS:
blow_grossa_xray, v4_contact_limit, internal_anatomy, teste_controles_02,
male_body_toggle. Sem prova no S25; 0.1 segue aberto.

## Residual honesto

Melhorou, nao fechou. No zoom traseiro o patch ainda le dois lobos em
coracao com centro palido, anus em triangulo pequeno acima, sulco
desconectado em fenda escura, bunda ainda slab com face inferior plana
e maos flutuando ao lado sem agarrar as bandas. Fundacao: geometria do
mound do patch e da face inferior da malha/pose, nao so campo/cor.
