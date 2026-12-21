# 0.0.5il — boca menos fenda na funda, rosto intacto

Base `10473d0c`. Um alvo apenas: abertura vertical da boca na
penetracao. Bico, placa, bochecha e fisica fora da dose.

## Hipotese e variante
O rim abre pouco na vertical mesmo com contato. Somente
`MOUTH_OPEN_S 0.78 -> 0.90` no morph `boca_abre`; repouso,
demais vertices, ossos e contato intactos. O GLB mudou somente
nos deltas do morph das duas primitivas de `boca.fonte`.

## A/B numerico (Godot real, mesma sequencia/camera)
Rim interno, `skin.lips`, loop 3; mm na malha desenhada.

| fase | medida | 005ik | 005il |
|---|---|---:|---:|
| funda t=1,40 | altura | 38,55 | **43,25 (+12,2%)** |
| | largura | 82,47 | 82,47 |
| | altura/largura | 0,468 | **0,524** |
| | profundidade / lateral | 125,93 / 0,00 | 125,93 / 0,00 |
| retirada t=0,95 | altura | 39,28 | **44,09 (+12,2%)** |
| | largura | 83,36 | 83,36 |
| | profundidade / lateral | 45,90 / 0,00 | 45,90 / 0,00 |

Morph na funda 0,7908 nos dois; na retirada 0,8094 nos dois.
Rosto neutro A/B: SHA-256 identico, **0 pixels alterados**.

## Veredito da folha
[FOLHA_005IL_AB.jpg](FOLHA_005IL_AB.jpg): ganho claro e pequeno;
a abertura le menos achatada e os labios ficam mais legiveis na
funda/retirada. Sem quebra nova no recorte; rosto neutro identico.

## Testes
PASS, exit 0, `FAILURES 0`/`RESULT PASS`: contact_physics,
blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact.
`package_integration.py --ref HEAD`: 403 arquivos, 133334540 bytes,
SHA-256 `dc9cb802f5ec1582288cfc32783a63c1457fcc7d303f4af9df4ba189fb0da290`.
Extracao, `project.godot` na raiz, exclusoes, import e boot 300: PASS;
BUBUROSTO repetiu `queda_labio_mm -15.8` e `verts_boca 435`.
ZIP local de validacao, sem release e sem prova no Android.

## Residual e proximo passo
Boca ainda estreita; bico grande/fundo pequeno, placa lateral,
bochecha plana longa e 29,8 mm fora seguem (nao atacados nem
remedidos). Proximo: medir a cobertura da haste pelo rim, sem
aumentar outra vez a abertura por palpite. Sem S25; 0.1/0.0.5 abertos.
