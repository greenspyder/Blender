# Olhos31 - rosto estreito, mandibula afunilada (2026-12-17)

Base `30cff168` (olhos30). Lucas: rosto muito largo, prioridade
estreitar rosto/mandibula/bochecha; nao parar enquanto a
diferenca ref x jogo for irreconhecivel; cuidado com o feio.

## Leitura ref x jogo
Na ref `d9988248` o rosto e estreito, mandibula afunila em
diagonal ate o queixo, bochecha cheia so ao redor da boca e
cabelo preto com reflexo quente. No jogo a bochecha/mandibula
lia massa larga ate a orelha (bulge 26 mm empurrando p/ fora).

## Variantes (Godot real, zoom rosto funda+rasa)
- A cabelo: reflexo quente nas mechas (franja/lateral) + relevo
  de mecha na franja. Ficou, sem nervura.
- B estreito: bulge 26->14 mm, taper lateral 16 mm, franja
  133->124 mm, mecha p/ dentro. Orelha palida exposta grande:
  mecha p/ dentro revertida.
- C bulge 8 mm, taper 30 mm, blush 68->56 mm, olho semicerrado
  (abertura menor). Mandibula afunila, orelha ainda exposta.
- D final: taper 45 mm + teto face 42 mm, mecha restaurada
  cobrindo a orelha. Silhueta da mandibula diagonal estreita,
  bochecha cheia so no selo, boca acompanhando sem soltar.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. Diff final x base >10: 7.416 px funda /
10.820 px rasa. PASS: blow_grossa_xray (FAILURES 0),
internal_anatomy, male_body_toggle, pose_registry_contract.
0 SCRIPT ERROR no render final.

## Residual
Franja ainda domo com mecha quente, mecha massa com fendas,
olho desenho planar, arco labial so do lado da camera,
bochecha ainda larga no zoom maximo. Sem S25; 0.1 aberto.
