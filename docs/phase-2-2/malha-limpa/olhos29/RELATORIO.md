# Olhos29 - olho maior, mecha separada, labio/bochecha no selo (2026-12-17)

Base `c4acf8e5` (olhos28). Lucas: nao parar enquanto a diferenca
ref x jogo for irreconhecivel; cuidado com o feio/engracado, so
ganho claro.

## Leitura ref x jogo
Na ref `d9988248` o olho semicerrado continua grande/legivel, a
mecha lateral tem separacao e o labio rosa sela a haste com a
bochecha cheia acompanhando. No jogo o olho ainda lia pequeno,
a mecha massa unica e o arco labial fino.

## Variantes (Godot real, zoom rosto funda+rasa)
- A cabelo forte: pontas da franja mais baixas cobriram o olho
  na rasa. Rejeitada e revertida.
- B olho curvo: curvatura maior criou faixa branca e iris
  segmentada. Rejeitada; curvatura revertida.
- C olho tamanho: amendoa 55 -> 58 mm, abertura 15,4 -> 16,6 mm,
  iris 29,2 -> 30,8 mm, sobrancelha mais legivel. Ficou.
- D boca: tubo labial 0,096 -> 0,108, labio mais rosa, bochecha
  segue 4 mm mais e bulge 22 -> 26 mm, blush 0,50 -> 0,56. Ficou.
- E cabelo seguro: brilho diagonal da franja e contraste da
  mecha lateral, sem baixar pontas sobre o olho. Ficou (final C+D+E).

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. Diff final x base >10: 1.869 px funda /
2.341 px rasa. PASS: blow_grossa_xray (FAILURES 0),
internal_anatomy, male_body_toggle, pose_registry_contract.
0 SCRIPT ERROR no render final.

## Residual
Franja ainda domo liso, mecha ainda massa com separacao leve,
olho desenho planar, arco labial so do lado da camera,
bochecha massa com gradiente. Sem S25; 0.1 aberto.
