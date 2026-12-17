# Olhos e franja rodada 8 (2026-12-17)

Base `33f2a12c` (Kimi), refs blow_novas d9988248/5edcd3fc. Lucas julgou
a franja do Kimi placa/retangulo preto e o olho esquerdo fechando em
linha. A rodada 7 tinha ganho real (triangulos da testa sumiram,
sobrancelha visivel) e ele foi mantido.

## Variantes renderizadas e lidas (Godot real, zoom rosto funda+rasa)

- A sem placa, olho 10,5 mm: olhos visiveis, mas o triangulo preto
  central da testa volta. Rejeitada.
- B folha curva 6x33 abraçando a testa, olho 10,5 mm: triangulo
  coberto, faixa visivel preta demais contra a franja fonte cinza.
- C folha mais curta/ondulada, olho 12 mm, base orbital menor: olho
  visivel, faixa ainda preta e cacos expostos pela base menor.
- D folha unshaded no tom da franja fonte, base orbital restaurada:
  faixa funde como camada inferior da franja.
- E final: faixa 3 mm mais alta e um tom mais clara, olho 11,5 mm
  (7,0+4,5), cilio 2,4 mm. Ficou.

## Aplicado

- Ponte plana 190x95 mm em z constante vira folha curva skinned
  160 mm de largura, laterais recuando 48 mm em z, topo afunilando
  sob a franja fonte, borda inferior com ondulacao leve de mechas.
  Material unshaded no tom da franja fonte no palco.
- Amendoa do olho abre de 7,0 para 11,5 mm de altura; iris/pupila
  continuam recortadas pela palpebra. Bases de orbita/sobrancelha da
  rodada 7 mantidas (triangulos nao voltam, sobrancelha visivel).

## Medidas (mesma camera, zoom rosto)

- Preto na caixa da testa: funda 27.865 -> 3.862 px; rasa
  32.776 -> 2.424 px.
- Preto na regiao da franja/placa: funda 200.163 -> 83.118 px;
  rasa 174.249 -> 50.680 px.
- Caixa do olho esquerdo: iris funda 2.146 -> 2.579 px, rasa
  2.596 -> 3.074 px; esclera funda 915 -> 1.642 px.
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm,
  dobra 6 graus: inalteradas.

Testes PASS: `blow_grossa_xray_test` (FAILURES 0),
`internal_anatomy_test`, `male_body_toggle_test`,
`pose_registry_contract_test`; 0 SCRIPT ERROR nos renders.

Residual honesto: faixa inferior da franja ainda le camada escura
sob a franja fonte, cunha de pele na lateral direita e caco no canto
externo continuam; olho segue desenho planar. Sem prova no Galaxy
S25; 0.1 aberto.
