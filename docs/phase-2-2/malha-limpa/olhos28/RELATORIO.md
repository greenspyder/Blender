# Olhos28 — olho semicerrado, mecha cobre orelha, labio do selo (2026-12-17)

Base `6b9a8444` (olhos27). Lucas: nao parar enquanto a diferenca
ref x jogo for irreconhecivel; cuidado com o feio/engracado, so
ganho claro.

## Leitura ref x jogo
Na ref `d9988248` o olho e semicerrado (palpebra cobre o topo da
iris), a mecha lateral emoldura e cobre a orelha, e o labio
rosa-palido sela a haste. No jogo o olho lia aberto/redondo, a
orelha palida em crescente aparecia inteira e o arco labial era
fio fino.

## Variantes (Godot real, zoom rosto funda+rasa)
- A olho: amendoa 18,8 -> 15,4 mm de abertura (up 7,0->5,8,
  low 11,8->9,6), iris recortada pela palpebra, olho continua
  grande/visivel. Ficou.
- B mecha: lateral desce 132->152 mm e avanca 12 mm sobre a
  orelha; crescente palida some sob a mecha como a ref. Ficou.
- C franja transparente entre pontas: expos escalpo/triangulos,
  franja fantasma feia. Rejeitada e revertida.
- D boca: tubo do arco labial 0,078->0,096 e labio mais
  rosa-palido; selo le um pouco mais no contato, sem argola.
  Ficou (final A+B+D).

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. Diff final x base >10: 7.823 px funda /
7.194 px rasa. PASS: blow_grossa_xray (FAILURES 0),
internal_anatomy, male_body_toggle, pose_registry_contract.
0 SCRIPT ERROR.

## Residual
Franja domo liso, mecha massa unica, olho desenho planar,
arco labial fino so do lado da camera, bochecha massa com
gradiente. Sem S25; 0.1 aberto.
