# 0.0.5 — poses do 0.1 para a física do motor

Ordem de Lucas (2026-12-18): antes de qualquer alteração, considerar
se é papel da física do motor ou se é pose. Parecer a referência
adaptando pro nosso 3D, não copiar o 2D literal. Boca no blow não
lia aberta; olho grande/visível/semicerrado, franja sem cobrir.

## Sistema

`ui/menu_v2/contact_physics.gd`: canais mola-amortecedor
(semi-implicit Euler, passo fixo 240 Hz com acumulador, limites
anatômicos projetados — restrição geométrica estilo PBD/Jakobsen).
Alvos derivados do contato medido: profundidade, diâmetro local,
lateral, velocidade assinada, lubrificação, fricção, controles do
jogador por lado, velocidade do corpo. Pose continua alvo autorado;
contato decide abertura, selo, massa, lag e reação.

Canais: boca aberta, bochecha, língua, saliva, pálpebra (teto
0,72 — olho nunca apaga), nádega L/R (partem lateral pelo
diâmetro + controle, nunca afundam), seio L/R (aperto deliberado;
titjob sem aperto inicial forçado), cabelo/roupa (lag contra a
velocidade do corpo), apoio, mão-massa (agarre), fluido
(gravidade), reação (magnitude comprimento+grossura, não tempo).

Já existiam e seguem: parede vaginal/garganta por contato
(`canal_wall.gd`, garganta/canal esticando), ereção por
atrito+lubrificação (`erection_model.gd`), peça em linha reta com
limite/resistência e entrada desalinhada bloqueada (desliza sobre
a pele até a entrada), híbrido de apoio (`hybrid_controller.gd`).

## Aplicação nesta rodada

- Mandíbula/lábios/língua/bochecha do blow dirigidos pelos canais
  físicos, não pela fase autorada; massas labiais superior/inferior
  e cavidade oral escura seguindo a haste real (abertura lendo no
  perfil 3D, sem fio rosa solto do anel sozinho).
- Pálpebra semicerrada pela reação física; olho maior e franja sem
  cobrir na forma da malha (bake).
- Nádega/seio/abertura: rolamento, giro, escala e morph dirigidos
  pelos valores físicos (mola de contato), controles por lado.
- Saliva/fluido/ereção/reação alimentados pelo mesmo estado.

## Fontes

- Position Based Dynamics (Müller et al.): restrição geométrica
  projetada, estável sem passo minúsculo —
  https://www.mysimulator.uk/content/articles/pbd-cloth.html
- Verlet + constraint relaxation (Jakobsen) p/ cabelo/roupa —
  https://www.mysimulator.uk/content/articles/cloth-simulation.html
- Semi-implicit Euler + acumulador de passo fixo (Fiedler) —
  https://graphics.taosengine.com/30_physics.html

## Resultado lido na folha (Godot real, retrato 720x1280)

- Olho maior/visível/semicerrado, franja sem cobrir e sem buraco de
  escalpo (bake EYE_X1.85/EYE_Y1.65, FRINGE_DROP-0.035, NOTCH0.016,
  A=0.13; reimport necessário — cache .godot segurava GLB velho).
- Câmera blow retrato orbita 3/4 e recua: cabeça inteira, boca no
  quadro, patch fora do rodapé.
- Variantes rejeitadas: massas labiais/cavidade (oval rosa na
  bochecha, cogumelo, pétala branca, fenda escura) — abertura lê na
  mandíbula/lábios/bochecha físicos, sem geometria solta.
- Residual honesto: fio rosa do selo ainda lê mais que lábio aberto
  no perfil; profundidade blow 139,9/61,5 mm, lateral 3,2/3,4 mm
  (base 142,0/63,4, lateral 0,0/0,2) — entrada move com a abertura
  física, compensação de mira é a próxima frente. Ride 92,4/9,4.
- Testes: contact_physics (novo) + blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract PASS.
