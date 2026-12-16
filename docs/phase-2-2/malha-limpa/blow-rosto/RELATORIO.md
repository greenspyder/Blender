# Boca do blow — depois de d6b9831

Medido em SceneTree, Godot 4.7.2 headless, sem folha. Script: `selo/medida.gd`. Cruzamento: `cross.py` (triângulo×triângulo). Bins em `selo/`.

Os quatro tempos t=0/0,25/0,5/0,75 de d6b9831 são os frames 630/636/642/648 (o relógio antigo era 24 fps). Com FPS 19,8 esses frames continuam os mesmos; a fase do loop neles é 0 / 0,38 / 0,75 / 0,11, não 0/0,25/0,5/0,75. A fase de verdade do ciclo de 18 frames (f646–f664) está na segunda tabela.

## O que entrou

- `lip_fraction` não devolve mais 1. Abre no mergulho e segura sucção na retirada. Nos frames acima: fração 0 / 0,85 / 0,85 / 0,12.
- FPS 19,8. O ciclo de 18 frames dura 0,91 s, 1,10 Hz. O primeiro ciclo tem 16 frames (1,24 Hz). A cabeça não foi virada para baixo. A peça não foi encolhida. A pálpebra continua em 0,08 rad; o pino recusa vértice com peso de olho, cílio ou sobrancelha.
- Anel: vértices de lábio dentro do raio local (p95 do setor, com vizinhos) são reescritos no osso da cabeça, 1,2 mm fora da haste. O vão de vértice nesse plano deu +1,2 mm nas oito amostras. Isso não é o cruzamento de triângulo.

## Tabela contra d6b9831 (mesmos frames)

Cruzamentos / pior mm. Antes = boca presa aberta (fração 1).

| frame | fração | face antes | face agora | lábios antes | lábios agora | canal antes | canal agora |
|---|---|---|---|---|---|---|---|
| 630 | 0 | 241 / 11,9 | 232 / 11,7 | 18 / 4,2 | 0 / 0 | 103 / 14,7 | 103 / 14,7 |
| 636 | 0,85 | 271 / 13,0 | 267 / 13,0 | 33 / 6,2 | 103 / 8,7 | 155 / 13,0 | 155 / 13,0 |
| 642 | 0,85 | 288 / 13,2 | 278 / 13,2 | 30 / 3,3 | 65 / 10,4 | 140 / 13,0 | 140 / 13,0 |
| 648 | 0,12 | 283 / 12,9 | 245 / 14,4 | 44 / 5,0 | 0 / 0 | 125 / 12,5 | 125 / 12,5 |

Glande na malha, mesmo frame. Profundidade quase igual. Lateral pior.

| frame | prof antes | prof agora | lat antes | lat agora |
|---|---|---|---|---|
| 630 | 54,9 | 54,5 | 1,1 | 5,2 |
| 636 | 88,0 | 87,6 | 1,1 | 5,2 |
| 642 | 79,7 | 79,3 | 1,1 | 5,2 |
| 648 | 75,0 | 74,6 | 1,1 | 5,2 |

Dobra residual da haste: 5,2°. Mão (malha do braço até a pele dela, vértices): 45 / 58 / 55 / 51 mm. Em d6b9831, t=0 era 46 mm e o cruzamento braço×face era 0. O cruzamento do braço não foi recontado: o IK da nuca não chegou (pulso acima de 80 mm) e o quadro medido usa o alvo antigo, do lado da câmera (`para_cam` +74 a +281 mm).

Língua, ponta do osso até o vértice de lábio mais baixo: 36 / 16 / 16 / 37 mm. Na fase rasa continua a 36 mm. Não está junto do lábio inferior.

## Ciclo de 18 frames (fases 0 / 0,25 / 0,5 / 0,75)

| fase | frame | fração | lábios | canal | glande prof / lat | língua |
|---|---|---|---|---|---|---|
| 0 | 646 | 0 | 0 / 0 | 103 / 14,7 | 54,5 / 5,2 | 36 mm |
| 0,25 | 650,5 | 0,5 | 0 / 0 | 151 / 12,5 | 85,4 / 5,2 | 24 mm |
| 0,5 | 655 | 1,0 | 135 / 13,2 | 154 / 13,2 | 88,1 / 5,2 | 15 mm |
| 0,75 | 659,5 | 0,85 | 65 / 10,4 | 140 / 13,0 | 79,3 / 5,2 | 16 mm |

## Travado, com número

- Pico da boca, fase 0,5, fração 1: lábios 135 cruzamentos, 13,2 mm. O pino empurra o anel para o p95 e o triângulo até o lábio de dentro, que não foi preso, fura mais do que os 3–6 mm da boca presa aberta. Nas fases fechadas (fração 0 e 0,12, e fração 0,5 na fase 0,25) o triângulo dos lábios chega a 0. Não é o ciclo inteiro. Parei aqui.
- Face: 11,7 a 14,4 mm. Em f648 o pior subiu de 12,9 para 14,4. O anel dos lábios não tira a haste da bochecha.
- Canal: os quatro números de d6b9831 repetiram exatamente. Pior 14,7 mm. O tubo não foi alargado. A casca do pescoço medida na rodada anterior é p10 32 mm; a haste neste plano deu p50 58–61 mm (p90 71–77). Esticar o anel de entrada/meio da garganta já deslocou a glande. Não repeti.
- Glande: lateral 5,2 mm nas quatro fases, era 1,1. A profundidade não saiu. A boca não está mais travada aberta, o maxilar muda o eixo da pele, e o centro da malha fica 5,2 mm ao lado. Não dobrei a peça de novo.
- Língua na fase rasa: 36 mm. Um deslocamento de osso (30 mm para a frente, 14 mm para baixo, sem rotação) não chegou. Sem girar a língua.
- Mão na nuca: o IK não fica a menos de 80 mm do alvo de trás no ciclo. Volta o alvo do d6b9831. Malha a 45–58 mm da pele, do lado da câmera. Não encosta e cobre a boca.
- Cabelo na frente da boca: a contagem de pixels não foi refeita. Headless, sem X11.

Fora desta rodada, como pedido: clipping das outras poses, canal vaginal, titjob, ass, sola, garra.

---

# Rodada d6b9831 (arquivo anterior)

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
