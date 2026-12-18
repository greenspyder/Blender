# Malha56 — opening/bunda (portão do 0.1), 2026-12-18

Base `c404b857` (malha55). Giro de pose: opening fechada (t0) e
aberta (t2,0 s, fase segura do ciclo), base frontal e blow
funda/rasa na mesma câmera, folha ref/base/final lida inteira.

## Leitura da base
Manchas marrons enormes nas laterais das nádegas/coxas na opening
(sombra de contato sob os dedos larga demais: gaussiana
0,055x0,070 m escurecendo 38% — lia sujeira, não pressão da mão);
entrada aberta lia badge oval de contorno escuro e ânimo-alvo;
mãos pálidas em garra cobrindo a entrada; mancha escura na coxa
interna direita; base frontal com badge escuro e discos de blush
flutuando ao lado da cabeça; franja domo na blow.

## Variantes (Godot real, opening aberta)
- A sombra de contato estreita/suave (0,034x0,044 m, 13%):
  manchas laterais somem, pressão sutil fica. Ganho claro.
- B entrada/ânimo suaves: interior rosado, lineart fina/pálida,
  ânimo menor com anel fino, abertura do interior/fenda menor
  (1,05/1,8 em vez de 1,6/3,0). Badge/alvo enfraquecem. Ganho.
- C puxão das mãos mais lateral (upper 0,20->0,30, forearm
  0,18->0,26): mão quase não move, garra igual. Rejeitada.
- D final = A+B. Nenhuma variante feia/engraçada entrou.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra
6° inalteradas; diff final×base >10: opening fechada 50.217 px,
aberta 28.994 px, base 0 px, blow funda 3 px. PASS:
blow_grossa_xray (FAILURES 0), internal_anatomy, male_body_toggle,
pose_registry_contract. 0 SCRIPT ERROR.

## Residual honesto
Mãos garra pálidas/fragmentadas cobrindo a entrada (forma da mão/
dedos, não puxão), mancha escura na coxa interna, entrada ainda
badge procedural no zoom, badge escuro frontal na base, discos de
blush, franja domo alto. Diferença ref×jogo ainda reconhecível;
cadeia segue. Sem prova no S25, 0.1 aberto.
