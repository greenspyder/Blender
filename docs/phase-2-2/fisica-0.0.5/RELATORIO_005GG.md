# 0.0.5gg — franja sombra, bochecha/boca, massa placa/orelha

Base `55894de4` (0.0.5gf), permissao permanente de Lucas
(inspecionar/executar sem pedir autorizacao a cada ponta).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Externo nao usado;
chave exposta nao usada.

Classificacao: faixa de sombra da franja = pintura de escalpo no
bake (superficie); bochecha/boca = vertices da fonte; massa
lateral placa = locks do cabelo assado; orelha palida = tint de
superficie. Contato/selo segue fisica runtime, nao forma.

## Variantes lidas no Godot real (folha base/final + zoom)

- A escalpo sobe/clareia (`SCALP_Y0=1.668 YW=0.030`,
  cor `0.17/0.14/0.21`): quase igual a base — faixa de sombra
  sobre os olhos persiste; nao e dose de escalpo, e leitura da
  franja/luz. Honesto: sem ganho claro isolado.
- B bochecha/boca (`CHEEK_VOL=0.058 Y=1.552 FACE_STRUCT=1.55`,
  boca `SX=0.90 REST=0.24 LIP_SY=2.05`): boca frontal
  sutilmente mais larga/legivel, bochecha cheia sutil, olho livre.
- C locks/orelha (`0.94/stagger0.14/out0.030 SIDE_WAVE=0.44`,
  `EAR_TINT=0.70`): pontas separam mais, massa lateral segue
  placa, orelha segue palida na retirada.

## Final moderado A+B+C nos defaults do bake

`SCALP_Y0=1.662 YW=0.035` cor `0.15/0.12/0.185`,
`CHEEK_VOL=0.056 Y=1.555 FACE_STRUCT=1.45`, boca
`SX=0.88 REST=0.23 LIP_SY=2.0`, locks
`0.92/stagger0.135/out0.029 SIDE_WAVE=0.42`, `EAR_TINT=0.60`.
Rebake A0.22 reproduz o GLB por md5 `0824c85a`. Blender 4.0.2
headless importa sem erro (14 objetos, `head.002` 25.810 verts),
export de conferencia OK.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4;
retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,6/62,3. PASS FAILURES 0:
`contact_physics`, `blow_grossa_xray`, `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses (base/ride/titjob/amazon)
lidas sem quebra nova.

## Residual honesto

Ganho sutil, rosto ainda feio: franja reta pesada com faixa de
sombra, bochecha plana longa, boca frontal fenda pequena, massa
lateral/traseira placa, orelha palida na retirada/ride, lingua
rosa menor, amazon rosto distorcido e ele blob. Diferenca
ref x jogo ainda reconhecivel — cadeia segue agente atras de
agente, sem pedir autorizacao (permissao permanente).
