# 0.0.5ii — garganta entorta gelatinosa / labios visiveis

Base `1727808d`. Lucas: peca saindo na nuca em vez de
entortar; consistencia gelatinosa, dobra suave distribuida
sem quebrar o rosto; raio-X da peca na garganta; boca
destruida na penetracao, labios invisiveis.

## Causa provada
Dobra reportada 10,4 graus, mas aplicada so x0,45 num osso
distal (DEF-Bone.001): ~4,7 graus reais, haste reta pela
cabeca. Tubo raio-X ancorado no labio com queda 70 mm e
raio largo lia placa rosa ate a nuca, descolado da peca.

## Variantes (Godot real, folha xray + zoom)
- A dobra total 10,4 distribuida meio 0,35; B 17,7/0,40;
  C 25,0/0,45: osso distal desce 6/11/18 mm na funda.
- D B + tubo queda 95 mm raio 0,60 topo 0,55; E C + tubo
  queda 110 mm raio 0,60 topo 0,50: tubo estreito desce
  pelo pescoco, placa da nuca some no raio-X.
- F E + bake bico/bochecha/placa/bolsa moderado.
- G massa labial PAD_H1.6 CAM0.22 AXIS1.8: labio inferior
  visivel selando na retirada, superior na funda.
- H PAD_H2.2 CAM0.35: aba rosa no queixo, rejeitada.
Final E+F+G nos defaults duraveis; rebake md5 523a67b0
estavel (2 bakes); Blender importa 14 objetos.

## Ganho/residual
Dobra funda 25,0 graus distribuida (meio 0,45 + ponta),
peca curva p/ baixo na garganta em vez de reta p/ nuca;
raio-X tubo estreito descendo o pescoco; labios visiveis
no selo funda/retirada; rosto sem quebra nova. Ganho
claro no raio-X/selo, sutil no perfil: bico ainda le,
fundo pequeno, placa lateral, bochecha plana longa,
29,8 mm fora.

## Medidas/testes
Funda 150,9 mm no_limite, lateral 0,0, dobra 25,0;
retirada 45,9 mm, dobra 2,6. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract,
blow_opening_contact. Sem S25; 0.1/0.0.5 abertos.
