# Rosto/cabelo rodada 10 (2026-12-17)

Base `c5fd0ed1` (olhos9), refs blow_novas d9988248/5edcd3fc.
Lucas julgou o rosto ainda bem ruim.

## Diagnostico por sondas (Godot real, zoom rosto funda)

- Sem `hair_back`: capacete cinza e lamina diagonal sobre a
  mandibula continuam.
- Sem `hair_front_004`: capacete e lamina somem, orelha aparece,
  rosto limpo; sobram triangulos pretos da testa (buracos da pele)
  e o escalpo cinza. A fonte era o problema, nao a folha.

## Variantes renderizadas e lidas

- A fonte colapsada + folha curta: testa enorme exposta. Rejeitada.
- B folha alta seguindo o cranio + mechas laterais: faixa preta
  no meio da testa (folha dentro da cabeca no topo).
- C z seguindo o cranio: franja cobre, cunha palida da tempora
  grande entre folha e escalpo.
- D folha mais larga/baixa nas laterais: cunha igual; escurecer
  albedo nao pegou (override posterior + especular largo).
- E folha larga com recuo z forte: cunha igual (borda dentro da
  pele da tempora).
- F borda da folha a frente da tempora + especular do cabelo
  baixo (0,45 -> 0,12, roughness 0,86): cabelo preto unificado,
  cunha quase sumiu, lamina diagonal sumiu. Ficou.
- G olho menor/mais alto, iris maior, cilio grosso, franja mais
  baixa: olho mais legivel; fade lateral lia retangulo cinza,
  revertido na final.

## Aplicado (so blow_grossa)

- Fonte `hair_front_004` colapsada atras da cabeca nesta pose;
  franja desenhada skinned larga (248 mm) e alta seguindo o
  cranio, borda reta baixa sobre a sobrancelha, cobrindo os
  triangulos da testa e a tempora.
- Mechas laterais do bob em fitas skinned afunilando ate a
  mandibula, emoldurando orelha/bochecha sem lamina diagonal.
- Especular do cabelo baixo: escalpo/franja/mechas leem preto
  unificado como a ref, nao capacete cinza.
- Olho: amendoa 42x14 mm, iris 22,4 mm, cilio 3,3 mm.

## Medidas (mesma camera)

- Preto na caixa do cabelo: funda 94.923 -> 96.945 px,
  rasa 96.787 -> 107.042 px.
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral
  0,0/0,2 mm, dobra 6 graus: inalteradas. 0 SCRIPT ERROR.

Testes PASS: `blow_grossa_xray_test` (FAILURES 0),
`internal_anatomy_test`, `male_body_toggle_test`,
`pose_registry_contract_test`.

Residual honesto: canto retangular da folha na tempora direita,
entalhe preto pequeno sob a franja no centro, faixa de pele da
tempora e orelha exposta maiores que a ref, olho segue desenho
planar inclinado, sem nariz desenhado. Sem prova no Galaxy S25;
0.1 aberto.
