# malha63 — titjob: mãos dele baixas, par inteiro (2026-12-18 noite)

Base `c3740f26` (malha62). Prints guardados pro pacote final (ordem de Lucas).

## Leitura da base (quadro inteiro, retrato 720×1280)
Titjob: ele fundido sobre ela — tronco/braço/perna marrons cobrindo rosto e
seio dela, peça não lê, cabeça cortada no topo. Ride: ele massa reclinada,
peça não lê no contato. Amazon: mãos dela apontando, massa dele embaixo.
Blow: franja domo em clumps, olho semicerrado visível, blush largo.

## Pesquisa
Staging de dois personagens: zonas de tela e silhuetas distintas, sobrepor
só formas secundárias sobre zonas primárias (rosto/mãos) com parcimônia,
separação por profundidade (magicboat.net; sarahclaritystudios.com;
3dsense.edu.sg — staging/silhueta). Aplicado: tirar o braço dele da zona
primária (rosto/seio dela) em repouso; aperto deliberado leva ao contato.

## Causa
Mãos dele nasciam largas na altura do seio (±300 mm, y 1,42) mesmo sem
aperto inicial — o braço cruzava sobre ela. Regra vigente: titjob começa
sem aperto; aperto é deliberado pelo jogador com as mãos dele.

## Variantes (Godot real, retrato, mesma câmera por vista)
- A titjob câmera lado oposto: só espelha a fusão — rejeitada.
- B titjob frontal z−: costas dela, braços dele abertos — rejeitada.
- C titjob frontal z+: encosto da cadeira bloqueia — rejeitada.
- D mãos dele baixas (±0,27/1,22/0,22) + offset do aperto sobe +210 mm
  até o contato (±105 mm/y 1,445): seio aparece, braço desce ao lado,
  mão na cintura — ganho claro.
- E D + câmera titjob longe/alta (-2,70/1,85/0,95 → 0/1,05/0): par
  inteiro, cabeça no quadro, menos corte — ganho claro.
- F E + bake olho/franja/blush (EYE_Y 1,82, NOTCH 0,042,
  FRINGE_DROP -0,034, BLUSH_A 0,34).
- G final F + ride câmera perto (1,25/0,88/-0,72) + amazon longe
  (1,95/0,98/0,85): ride par maior, amazon inteira no quadro.
Nenhuma variante feia/engraçada entrou; contato segue runtime.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°;
ride 92,5 mm / lateral 9,4 mm inalteradas. Defaults do
`bake_rosto_glb.py` = malha63; GLB sem envs reproduz por md5.
Testes mínimos no relatório da rodada (scratch).

## Residual honesto
Titjob: tronco dele ainda massa curvada sobre ela, perna longa reta,
peça entre os seios ainda não lê de perfil; rosto dela atrás do cabelo/
tronco dele. Ride: ele massa reclinada sem rosto/braço legível, peça não
lê. Amazon: mãos apontando, massa dele embaixo. Franja domo alto, olho
planar na malha, blush localizado. Diferença ref×jogo ainda reconhecível
— próximo agente na forma/encenação dele (tronco/perna titjob) ou
franja/olho. Sem prova no S25; 0.1 aberto.
