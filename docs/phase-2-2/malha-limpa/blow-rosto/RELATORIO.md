# Rosto da blow — medidas, sem folha

Script: `blow_frame.gd` (SceneTree, quadro real: drive + canal + dobra inserida). Cruzamento: `cross.py` (triângulo × triângulo, sem teto). Bins deste diretório são o estado integrado. Godot 4.7.2, pose `blow`, fases 0 / 0,25 / 0,5 / 0,75.

```
godot --path DynamicInteraction/game --script docs/phase-2-2/malha-limpa/blow-rosto/blow_frame.gd -- /tmp/out
python3 cross.py /tmp/out/peca_00.bin /tmp/out/cabeca_00_skin_face_003.bin peca_face_00
```

Pitch da cabeça não mudou: pescoço −0,20 + cabeça −0,30 = −0,50 rad.

## 1. Olho, sem peça e sem ele

Controle solo, mesmo pitch. Íris (`eyes.002`) não deforma: 0,0 mm nas quatro fases. Cadeia ORG da cabeça colada no DEF: 0 mm / 0°.

O borrão era o fechamento das pálpebras. `LID_*_CLOSE_RAD` 0,70 em cada um dos 4 segmentos. Contra a base, espaço da cabeça:

| | cílios pior | span Z cílios | branco pior |
|---|---|---|---|
| base | — | 11,6 mm | — |
| 0,70 rad, t=0,25 | 85,7 mm | 91,8 mm | — |
| 0,08 rad, t=0 | 2,3 | 12,9 | 2,3 |
| 0,08 rad, t=0,25 | 9,5 | 18,1 | 9,3 |
| 0,08 rad, t=0,5 | 6,5 | 15,8 | 6,4 |
| 0,08 rad, t=0,75 | 3,3 | 13,6 | 3,2 |

Ficou 0,08. O olho ainda fecha um pouco (9,5 mm no mergulho, ~11% do fechamento antigo). Ossos de bochecha não se movem na cabeça (0 mm / 0°). Verts rotulados de bochecha ainda andam (pior 87 mm em t=0) porque o peso dominante é pálpebra inferior / sobrancelha, não o osso da bochecha. Não rebindei.

Cabelo × face e cabelo × olhos: 0 cruzamentos. No espaço da cabeça, 0 verts de cabelo na frente de qualquer olho nas quatro fases. A lâmina não é a malha atravessando o olho.

## 2. Glande na malha, não na construção

`canal_state` lia a ponta de construção (`_piece_tip_w`) e dizia lateral 0. O centro da malha (centroide dos verts nos últimos 8 mm) não estava lá.

Antes: h0 0,55 (dobra mole ~10°) e `_apply_inserted_bend` girando a haste para o `deep_axis` da garganta, 59° fora do eixo da pele. O tubo na pele é reto: anéis a ≤17 mm de um eixo, raio 22–44 mm, comprimento ~230 mm.

| fase | lateral antes | lateral depois | prof. depois |
|---|---|---|---|
| 0 | 32,4 mm | 1,1 mm | 54,9 mm |
| 0,25 | 52,9 mm | 1,1 mm | 88,0 mm |
| 0,5 | 40,0 mm | 1,1 mm | 79,7 mm |
| 0,75 | 32,7 mm | 1,1 mm | 75,0 mm |

Depois: h0 da blow = 1 (tamanho duro, fator 1, sem encolher) e a garganta não recebe a curva do `deep_axis`. Dobra residual da rigidez: 5,2°. Canal 240 mm; a glande não sai pela nuca.

Tentativa que não era a causa: mirar o vértice extremo em vez do centro. Com a dobra mole, a lateral só caiu de 32,6 para 30,9 mm. O centroide ficou, porque com a haste reta ele é o que senta a 1,1 mm. Sem ele, a mira põe a borda do bulbo no eixo.

## 3. Peça × rosto, boca, garganta

Estado integrado (haste reta, boca aberta no autorado de 70 mm o ciclo inteiro). Cruzamentos / pior mm:

| fase | face | lábios | canal.garganta | braço dele × face |
|---|---|---|---|---|
| 0 | 241 / 11,9 | 18 / 4,2 | 103 / 14,7 | 0 / 0 |
| 0,25 | 271 / 13,0 | 33 / 6,2 | 155 / 13,0 | 0 / 0 |
| 0,5 | 288 / 13,2 | 30 / 3,3 | 140 / 13,0 | 0 / 0 |
| 0,75 | 283 / 12,9 | 44 / 5,0 | 125 / 12,5 | 0 / 0 |

Com a boca fechando no vaivém (vão da pele 11 mm em t=0, 65 mm no meio) a face já era 211 / 11,3 e 263 / 13,0. Segurar aberta não tirou o cruzamento. Alargar o drive de 70 para 96 mm (lábios 62/28 → 85/38) piorou o lábio (4,9 → 7,4 mm em t=0) e não moveu cílio nem canal. Revertido. A boca fica aberta no tamanho autorado porque a glande não sai (55–88 mm dentro); fechar em cima da haste não ajuda o número.

Travado, nomeado: a haste na boca tem raio p50 ~40 mm (no meio do eixo, p50 29 / p95 75) e o tubo da garganta tem raio 22–44 mm. A peça não foi encolhida. O cruzamento de ~13 mm na face e ~13–15 mm no canal é a haste mais grossa que o vão. Não é a lateral do centro (1,1 mm).

## 4. Braço e mão dele

Antes: osso da mão L a 142 mm da pele do rosto, R a 376 mm. Malha do braço a 179 mm. Cruzamento braço × face: 0. Não era a malha atravessando o rosto; era a mão no ar. O curl somava ~60° por frame (`_curl_fingers` em cima da rotação já curlada) e a garra dependia de quantos quadros a cena tinha ficado aberta. Agora a rotação dos dedos é a capturada uma vez.

Depois: pulso no alvo da nuca (L/R a 239/228 mm do osso da cabeça em t=0, que é o ponto da pele + 40 mm). Malha do braço mais perto da face: 46 mm em t=0. Cruzamento: 0 nas quatro fases. Não encosta.

Ponta do dedo médio, distância ao osso da cabeça, t=0: 323 mm sem giro (para fora), 135 mm com o giro cheio (dentro da cabeça), 293 mm com um passo de 0,45 a partir da rotação autorada. Parei no passo único. A mão não fecha na pele.

## O que entrou

- Pálpebra 0,08 rad. Pitch intacto.
- Blow dura desde o quadro (h0 1). Garganta sem a curva dos 59°.
- Centro da glande, só na blow, é o centroide dos últimos 8 mm.
- Boca aberta no autorado o ciclo inteiro.
- Curl da mão idempotente. Pulso na nuca por IK.

Malha dela não foi rebindada. Sem prova no S25.
