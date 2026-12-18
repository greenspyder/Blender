# malha55 — franja gaps/olho visível, blush macio, mecha longa, choker banda

Base `ef933cb9` (malha54), ponta conferida por `ls-remote`. Base reproduzida
por md5 (`971e9f4b...`) antes de mexer. Prints guardados pro pacote final
(ordem de Lucas); folha interna em scratch `malha55-2026-12-18/`.

## Leitura do quadro inteiro (base)
Ref `d9988248`: franja reta baixa com pontas, olho semicerrado visível,
blush rosa largo bochecha+nariz, choker preto grosso encostado no pescoço,
mechas laterais múltiplas até o ombro, bico pequeno pálido.
Jogo: franja domo/capacete cobrindo o olho em fenda, blush em círculo
localizado, choker arco fino flutuando quebrado, mecha lâmina única,
bico oval rosa adesivo, tronco diagonal leve, paisagem com ele dominando
a esquerda. Boca não lia solta; bochecha acompanha o selo.

## Pesquisa
M-bangs: clumps pontudos desiguais com gaps acima de cada olho mantêm a
expressão visível; clumps iguais leem pente/coroa (cv.cm/en/reference/
m-bangs). Cabelo anime = 3–5 massas grandes do crown, detalhe só nas
pontas/encontros, silhueta primeiro (biorust.com/tutorials/hair-flow-blocks).
Aplicado na forma assada (fonte), sem remendo novo; contato segue runtime.

## Variantes (Godot real, funda+rasa, mesma câmera)
- A franja/olho FRINGE_DROP 0,002→-0,004 (borda sobe 6 mm), NOTCH
  0,012→0,018 (gaps acima do olho), TIP 0,014→0,010, FRINGE_H
  0,112→0,106, FRINGE_FLAT 0,042→0,046, LAYER_HM 1,55→1,62, EYE_Y
  1,42→1,55, IRIS_S 1,26→1,32, EYE_CURVE 0,018→0,022: olho maior
  semicerrado visível nas duas fases, sem buraco de escalpo. Ganho.
- B blush/mecha/bico BLUSH_X 2,6→3,2, Y 1,35→1,15, A 0,24→0,18, POW
  0,85→0,5; LOCK_LEN 0,158→0,172, HALFW 0,044→0,048, TAPER 0,38→0,30,
  GAP 0,18→0,30, GAP2 0,12→0,22; AREOLA_R 0,072→0,078, NIP 0,80/0,44/
  0,52→0,86/0,56/0,60, NIP_GR 0,056→0,062: blush rosa largo macio,
  mecha longa split afunilando, bico mais pálido. Ganho modesto.
- C combo A+B: ganho limpo, nenhuma variante feia/engraçada.
- D final C + runtime: choker banda grossa encostada (raio 0,056→
  0,052/0,050, altura ±0,007→±0,011, offset frontal 0,035→0,018 — era
  arco fino flutuando, agora banda como a ref), TORSO_YAW 0,44→0,46,
  ORG-spine.003 0,40→0,42, comissura -0,082→-0,088, centro anel
  0,76→0,74 (espinho menor). Contato segue runtime (malha×remendo).

## Medidas/testes
Funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°.
Diff final×base >10: 79.384 px retrato funda / 78.072 px rasa /
60.682 px paisagem. PASS: blow_grossa_xray (FAILURES 0),
internal_anatomy, male_body_toggle, pose_registry_contract.
Defaults do bake = malha55; GLB sem envs md5 `04e27139...`, reproduzido.

## Residual honesto
Franja ainda domo alto vs ref (borda subiu, topo segue), olho desenho
planar na malha, blush largo ainda localizado, mecha split ponta fina,
bico oval rosa sem aréola legível na paisagem, tronco diagonal leve,
espinho rosa menor no contato (runtime), paisagem com corpo dele
dominando a esquerda. Diferença ref×jogo ainda reconhecível — cadeia
segue. Sem prova no S25, 0.1 aberto.
