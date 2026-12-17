# Rosto rodada 13 (2026-12-17)

Base `9d9ebd68` (olhos12), refs blow_novas d9988248/5edcd3fc.
Lucas: prosseguir melhorando, ainda bem ruim. Local, sem GLM/Kimi.
Residuais atacados: triangulo do escalpo, mecha massa unica,
cunha preta no canto do olho, olho desenho, nariz em gancho.

## Sondas
- Sem sobrancelha desenhada/base: cunha preta persiste e cresce --
  e buraco da malha da face atras da base, nao a sobrancelha nem
  o canto da folha da franja.

## Variantes renderizadas e lidas (Godot real, zoom rosto funda+rasa)
- A folha mais alta/larga + canto sem mergulho + mecha no tom da
  franja: capacete maior, cunha persiste, mancha cinza na orelha
  (alpha da mecha). Altura/largura revertidas.
- B bases orbital/sobrancelha maiores e a frente + olho mais
  aberto (abertura 11,6->13,4 mm, iris 19,2->20,4 mm, cilio
  4,6->5,2 mm) + nariz curto (27->19 mm): cunha quase some,
  olho/nariz melhores, bases leem oval rosa.
- C fios por cor de vertice na folha/mecha + tons de pele nas
  bases + topo recolhido: escalpo de pele exposto. Recuo revertido.
- D fios sutis + bases deslocadas p/ fora: triangulo do escalpo
  some, cunha vira ponto, mecha cinza com fios.
- E final: base da sobrancelha maior p/ fora, sobrancelha
  inclinada, nariz sem gancho (18 mm).

## Aplicado (so blow_grossa)
- Folha da franja mais densa (18x49) com fios sutis por vertice,
  canto sem mergulho no olho.
- Mecha lateral no mesmo material/tom da franja (nao massa preta),
  mais curta/fora, fios por vertice, sem desvanecer em mancha.
- Bases orbital/sobrancelha maiores, tom de pele, deslocadas p/
  fora cobrindo o buraco da malha; olho mais aberto, cilio grosso,
  sobrancelha inclinada fina; nariz curto sem gancho.

## Medidas (mesma camera)
- Preto na caixa da cunha: funda 3.500 -> 1.876 px, rasa
  5.102 -> 3.103 px. Iris visivel: funda 4.590 -> 4.744 px,
  rasa 1.471 -> 1.736 px.
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm,
  dobra 6 graus: inalteradas. 0 SCRIPT ERROR.

Testes PASS: `blow_grossa_xray_test` (FAILURES 0),
`internal_anatomy_test`, `male_body_toggle_test`,
`pose_registry_contract_test`.

Residual honesto: cunha virou ponto preto pequeno no canto externo,
mecha lateral ainda le placa cinza unica com fios sutis, folha da
franja ainda capacete liso, olho segue desenho planar, nariz e
lineart sem depth, orelha em crescente. Sem prova no Galaxy S25;
0.1 aberto.
