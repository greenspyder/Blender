# Olhos30 - mecha separada, blush rosa, arco labial no selo (2026-12-17)

Base `62e90c5a` (olhos29). Lucas: nao parar enquanto a diferenca
ref x jogo for irreconhecivel; cuidado com o feio/engracado, so
ganho claro.

## Leitura ref x jogo
Na ref `d9988248` a franja tem separacao de mecha com pontas na
borda, a mecha lateral separa, o blush rosa largo cobre bochecha
cheia + nariz e o labio rosa sela a haste com a bochecha
acompanhando a boca. No jogo a franja lia domo liso, a mecha
massa unica, o blush palido e o arco labial fino.

## Variantes (Godot real, zoom rosto funda+rasa)
- A cabelo: contraste de mecha da franja (0,64+0,36), pontas da
  borda 19 mm, mecha lateral com contraste maior e 2a fenda
  parcial so embaixo (sem espinho). Ficou, sem nervura.
- B olho: base orbital menor/rosada (oval palido sob o olho
  menor), brilho maior, luz da iris, linha inferior legivel.
  Ficou.
- C bochecha/boca: blush alpha 0,56 -> 0,64 mais saturado,
  marca de succao 0,30 -> 0,36, labio mais rosa e tubo
  0,108 -> 0,114 encostado na haste. Ficou (final A+B+C).
- D brilho diagonal forte na franja: nao leu no material
  escuro. Revertido.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. Diff final x base >10: 9.448 px funda /
8.210 px rasa. PASS: blow_grossa_xray (FAILURES 0),
internal_anatomy, male_body_toggle, pose_registry_contract.
0 SCRIPT ERROR no render final.

## Residual
Franja ainda domo com separacao leve, mecha ainda massa com
fendas, olho desenho planar, arco labial so do lado da camera,
bochecha massa com gradiente rosa. Sem S25; 0.1 aberto.
