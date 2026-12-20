# 0.0.5fj — rosto: ponta da mecha, bochecha, boca frontal, fragmento rosa

Base `3e33fffe` (0.0.5fi) autorizada por Lucas. Foco total no rosto,
melhorar independente da referência. Plano fj executado na ordem.
Folha/zoom/variantes em `~/workspace/scratch/fisica005fj-2026-12-20/`.

## Variantes lidas no Godot real

- A ponta mecha `MINT_TIP_TAPER0.65` — sutil. A2 `0.85/Y0 1.52` —
  ponta aponta, menos fita rombuda. Final moderado `0.75/Y0 1.50`
  (taper só no terço final, em direção ao eixo da mecha).
- B manto `MINT_GROOVE0.010 + BACK_FLAT0.55` — sulcos invisíveis no
  perfil, manto idêntico: **rejeitada** (parâmetro experimental
  default 0; manto segue rota fonte).
- C bochecha medida antes: largura na boca 131 mm = 0,63·HW
  (tabela pesquisa 0,55–0,70, dentro); terço inferior longo.
  `JAW_TAPER0.09` quase igual, C2 `0.13` estreita. Final `0.10`.
- D boca frontal `MOUTH_UP_SY1.50` sozinho quase igual; D2
  `REST_SY0.38/UP1.50` — lábio superior lê, sem carranca/sorriso.
  Final moderado `REST_SY0.34/UP_SY1.42`, `SX0.68` mantido.
- E fragmento rosa: dessaturar `skin.lips` não moveu. Sonda verde
  provou dono = primitiva `tongue` do GLB saturada (0,93/0,37/0,49)
  furando o selo na funda. E2 `TONGUE_S0.72` + cor
  `0,72/0,42/0,42` — fragmento some. Língua runtime menor/menos
  saturada (pontinho rosa da retirada menor).

Defaults do bake atualizados; rebake A0.22 reproduz o GLB por
md5 `d65ab92c`.

## Medidas/testes

Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,6/62,3. PASS: `contact_physics`,
`blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract`, `blow_opening_contact`. Outras poses
(base/ride/titjob/amazon) sem quebra nova.

## Residual honesto

Rosto ainda falta muito — mechas ainda fitas (ponta apontada),
massa traseira manto liso, bochecha plana longa, boca frontal
pequena, língua rosa menor na retirada, amazon rosto distorcido.
Diferença ref×jogo ainda reconhecível; 0.1/0.0.5 abertos, sem
prova no S25.
