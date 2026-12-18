# malha64 — titjob: tronco reclinado, joelho dobrado, câmera perto (2026-12-18 noite)

Base `3727eda1` (malha63). Prints guardados pro pacote final (ordem de Lucas).

## Leitura da base (quadro inteiro, retrato 720×1280)
Titjob: ele massa curvada gigante sobre ela, perna reta longa no centro,
peça entre os seios não lê, rosto dela atrás do cabelo/tronco dele, par
pequeno com topo vazio. Ride: ele massa reclinada, peça não lê. Amazon:
mãos apontando, massa dele embaixo. Blow: franja domo em clumps, olho
semicerrado visível, blush largo.

## Pesquisa
Staging de dois personagens: zonas de tela e silhuetas distintas, sobrepor
só formas secundárias sobre zonas primárias (rosto/mãos) com parcimônia,
separação por profundidade (magicboat.net; sarahclaritystudios.com —
staging/silhueta, já citados na malha63). Aplicado: reclinar o tronco
dele pra fora da zona primária dela e dobrar o joelho pra perna não
bisectar o quadro; câmera lateral mais perto (par maior, menos vazio).

## Variantes (Godot real, retrato, mesma câmera por vista)
- A reclina coluna 0,20→0,30 ×3: tronco sai de cima dela, cabeça na
  borda — direção certa, forte demais.
- B joelho pra frente (canela +0,55): perna diagonal cruzando ela —
  rejeitada, cuidado com o feio.
- C joelho pra trás forte (−0,55): diagonal oposta sob a plataforma —
  rejeitada.
- D câmera perto (−2,0/1,65/0,75): par maior, perna diagonal domina.
- E frontal +z: encosto da cadeira bloqueia — rejeitada.
- F costas dela −z: bunda/costas, sem contato — rejeitada.
- G POV dele (−0,45/1,95/1,35): tronco dele + encosto bloqueiam —
  rejeitada (POV do ato 5 segue inviável nesta geometria).
- H final: reclina 0,26×3 + joelho −0,35 (pé no apoio) + câmera
  (−2,30/1,75/0,85 → 0/1,08/0) + bake olho/franja/blush
  (EYE_Y 1,88, NOTCH 0,046, FRINGE_DROP −0,038, BLUSH_A 0,36).
  Par maior, tronco diagonal afastado, perna dobrada, mão dele na
  cintura dela sem aperto, perfil/seio dela legíveis. Ganho modesto
  e limpo; nenhuma variante feia/engraçada entrou; contato runtime.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10:
titjob 333.326 px (câmera/encenação), blow funda 6.985 / rasa 7.048,
ride 323, amazon 1.851, opening 0. Defaults do `bake_rosto_glb.py`
= malha64; GLB sem envs reproduz por md5 `b7d431c0...`.
PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`.

## Residual honesto
Titjob: tronco dele ainda massa diagonal, peça entre os seios ainda
não lê de perfil, rosto dela atrás do cabelo dele. Ride: ele massa
reclinada sem rosto/braço legível, peça não lê. Amazon: mãos
apontando, massa dele embaixo. Franja domo alto, olho planar na
malha, blush localizado. Diferença ref×jogo ainda reconhecível —
cadeia da noite segue sem parar, próximo agente na peça/rosto da
titjob ou franja/olho. Sem prova no S25; 0.1 aberto.
