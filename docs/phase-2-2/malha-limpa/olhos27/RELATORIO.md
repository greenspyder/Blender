# Olhos27 — blush rosa da ref + linha inferior do olho (2026-12-17)

Base `0acdbceb` (olhos26). Lucas: não parar enquanto a diferença ref×jogo
for irreconhecível; cuidado com o feio/engraçado, só ganho claro.

## Leitura ref×jogo
Na ref `d9988248` o blush rosa cobre bochechas+nariz e a bochecha cheia
acompanha a boca; no jogo a bochecha lia pálida/enorme e o olho adesivo.

## Variantes (Godot real, zoom rosto funda+rasa)
- A blush alpha 0,31→0,50, cor mais rosa, queda mais larga: ganho claro,
  bochecha rosa como a ref sem mancha dura. Ficou.
- B A + sombra de pálpebra rosada maior + linha inferior do olho mais
  grossa/escura: olho menos adesivo. Ficou (final).
- C brilho diagonal da franja 0,30→0,85: neutro/invisível na folha.
  Revertido — só ganho claro entra.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas.
Diff final×base >10: 11.714 px funda / 10.685 px rasa.
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy, male_body_toggle,
pose_registry_contract. 0 SCRIPT ERROR.

## Residual
Franja domo liso, mecha massa única, olho desenho planar, orelha em
crescente pálida, arco labial fino só do lado da câmera. Sem S25; 0.1 aberto.
