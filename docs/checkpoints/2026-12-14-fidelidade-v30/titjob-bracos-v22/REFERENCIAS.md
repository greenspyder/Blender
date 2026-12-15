# Referências profissionais (v22, 2026-12-15)

## V30 f080/f083 olhados (equivalência PARCIAL declarada)
- Mão de cima/baixo empilhadas: dorso como plano amplo p/ câmera,
  dedos agrupados descendo juntos na diagonal, as duas leem massa
  larga contínua. v21 BE/BF/BG (palma1+juntaY0,02+zR-0,005 sobre
  BB/BC/BD): contato 200/182/188, dentro 1/0/0, max_local
  2,937/2,940/2,935, união y 213/207/202mm; frontal afastada
  indistinguível, close mãos mais juntas/empilhadas palma larga,
  mas segue feixe de dedos longos/finos entrelaçados — dorso
  plano amplo do V30 NÃO lê. Aprendizado v21: o limite segue
  orientação/rotação da mão (dorso p/ câmera) e forma dos
  dedos/pesos, não largura/espessura da palma isolada.
  NÃO mais largura palma nesta frente (palma=1 fixo).
- Eixo v22 único: orientação/rotação da mão dorso p/ câmera
  (roll = giro em torno do eixo dos dedos; back = dedos p/ trás
  empilhando palma; medial = direção diagonal dos dedos; tilt;
  twist = pronação antebraço compensada no punho), um sub-eixo
  por vez na sonda sobre BE, combos nas 3 bases. Controles
  AY/AZ/BA BB/BC/BD BE/BF/BG reproduzidos hash; opções novas
  BH/BI/BJ rotuladas separadas sobre BE/BF/BG, sem presumir
  Q31/comb/saddleW, sem escolher por Lucas.
- Interface: mãos22 sem DONE+hash+folha na coleta = mãos21
  fechada rotulada (veredito não fecha), sem empilhar formaA/B.
  Grip dele = 0.2. H16 estacionado, não iterado.

## Mão: dorso plano amplo e empilhamento (herdado v17-v21)
- Dedos agrupados leem como forma retangular de borda arredondada
  (bloco único); arco dos nós (médio mais alto) dá o ritmo do
  dorso: https://www.adobe.com/uk/creativecloud/illustration/discover/how-to-draw-hands.html
- Adução/abdução é movimento da articulação MCP — agrupar = adução
  no MCP, não entortar falanges:
  https://ouhsc.edu/bserdac/dthompso/web/namics/hand.htm
- Cascata de flexão em repouso preservada; girar o dorso p/
  câmera não pode virar pá nem apagar a cascata:
  https://musculoskeletalkey.com/the-wrist-and-hand-7/
- Pronação/supinação é do antebraço (rádio sobre ulna), punho
  compensa; twist não muda direção dos dedos, muda pele/interface:
  https://ouhsc.edu/bserdac/dthompso/web/namics/hand.htm
- Medir: contato por dedo, dentro, max_local sem morph
  (comparável v21) E com morph (arestas posadas/rest, braço/mão),
  palma-so bbox/absz (dorso sem dedos), dorso bbox/absz/área
  projetada, bbox por mão e união, tipSpread/fanMax, palma×peça,
  cen L/R (empilhamento), ângulo direção dedos vs vertical.

## Aplicação v22 (um eixo, três bases rotuladas)
Sonda (`sonda_v22.py`/`sonda_v22b.py`) um sub-eixo por vez sobre
BE/BF/BG: roll ±, roll_off, tilt, medial, back, twist, combos.
Dose escolhida pela sonda = maior leitura de dorso plano amplo
p/ câmera (absz palma/dorso maior, direção dedos mais vertical
tipo V30, área dorso projetada maior) sem perder
contato/distribuição nem cobrar max_local além do controle
declarado e sem dentro novo relevante; aplicada igual às três
bases como opções separadas BH/BI/BJ, controles AY/AZ/BA
BB/BC/BD BE/BF/BG reproduzidos. Sem roupa verdade: `body_010*`
oculto exceção rotulada + hide `dress_001*`+`panties_001*`.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto;
print isolado não basta; portão `max_local`; Lucas/PC/S25
portão final.

## Achado sonda (logs/sonda_v22.txt, logs/sonda_v22b.txt)
- Rodada 1 sobre BE (cont200 dentro1 max_local2,937 união
  148,7×213,4 dirDeg L/R 68,3/54,4): roll+ piora absz/contato;
  roll-0,15 palmaAbsz 0,995/0,966 cont202 dir65,8/49,0 mas
  união x157,7; backL0,3 dorsoAbszL0,997 dirL56,2 cont199
  união y203,8; medial-0,15 dir62,7/47,5 área sobe mas
  cont189 união y219,8; tilt fraco; twist_l-70 max_local
  2,629/2,651 sem mudar direção dedos, twist_l-130 piora 3,109.
- Rodada 2 combos nas 3 bases: ver logs/sonda_v22b.txt e dose
  declarada no RELATORIO/finalize_v22.py.
