# Cavidade bucal da blow_grossa — rosto zerado (2026-12-16)

Base `aabb8a0`. Ordem do Lucas: foco total em semelhança com as
referências e cumprimento das regras; cavidade bucal para a grossura
zerando o rosto, selo/anel, língua, mão sem garra, queixo sem espinho.

## Diagnóstico

A haste dentro da malha fechada do rosto cruzava o interior em toda
fase: **2370 cruzamentos** peça × `skin.face.003` somando 8 fases
(t00–t75, c00–c75, triângulo×triângulo, mesmos bins/`medida.gd` da
rodada anterior). Lábios 20, canal 605, braço×face 0.

Rotas medidas e descartadas nesta rodada:
- Empurrar vértice solto ao anel radial (só bochecha ou face inteira):
  2410–2543 cruzamentos. A parede atrás da boca é um disco; vértice
  perto do eixo empurrado radial vira espinho e o triângulo esticado
  cruza a haste em outro lugar.
- Tubo reto ao redor do eixo reto: cruza no fundo, onde a haste
  dobrada já desviou do eixo.
- Excluir vértices de olho/pálpebra do campo: teto de ~1215
  cruzamentos — os triângulos entre pálpebra parada e bochecha
  deslocada atravessavam a haste. Sem a exclusão, zerou; o olho
  continua íntegro no print (ciano visível em perfil).

## O que entrou (`pose_stage.gd`, só `blow_grossa`)

- **Cavidade em meia** (`_blow_cavity`): disco → tubo. Vértice de
  face/boca/dentes dentro do cilindro da haste vai para a parede do
  tubo (raio = p98 da fatia da linha central curva + 10 mm) e
  aprofunda `3,0 × (selo − r)`: o centro da parede vira fundo da
  cavidade atrás da glande, linhas radiais do disco viram linhas ao
  longo do tubo. Vértice mapeado pinado; vizinho livre difunde pela
  adjacência (40 iterações) — bochecha enche como massa (ref
  `d9988248`), sem espinho de queixo. Normais recalculadas.
- **Linha central curva** da haste por fatia (`_blow_centerline`):
  centroide + raio p98 por fatia de 20 mm; o tubo segue a dobra
  inserida em vez do eixo reto.
- **Lábios no mesmo campo** (radial, selo ao redor da haste) e
  **língua radial** pressionando sob a haste, ponta mais para
  frente/baixo na fase rasa (`_press_blow_tongue` mais forte).
- **Centro do anel estável**: lábios lidos do snapshot da malha
  original; ler do override fazia `lip_c` oscilar (y 0,43–0,89 entre
  quadros) e explodia vértices de lábio (y −41 m medido). Guarda de
  deslocamento máximo no pino lábio/canal.
- **Mão dele sem garra flutuando**: nuca inalcançável para o IK
  (pulso a 105 mm do alvo antigo) agora desce para a própria coxa,
  como a mão do lado da câmera. Sem mão cobrindo a boca.
- Raio do selo circular único (maior setor) em vez de por setor:
  setor subestimava e o triângulo vizinho furava.

## Medidas depois (mesmos bins/fases)

| | antes `aabb8a0` | depois |
|---|---|---|
| face | 2370 | **0 em todas as 8 fases** |
| lábios | 20 | 69 (só c25, 16 triângulos do lábio superior) |
| canal | 605 | 166 (só t00/c00, 6 triângulos no fundo da garganta) |
| braço×face | 0 | 0 |
| glande | prof. 54,5–90,1 mm, lat. 5,2 mm | igual (mira não regrediu) |
| língua ponta→lábio | 17,8 mm c25 | 14,4 mm c50, 11,2 mm c75 |

## Leitura visual (prints nossos, sem roupa, mesma câmera/tempo/luz)

Melhorou: espinho de queixo sumiu, bochecha/orelha lisas, olho
visível, garra flutuando sumiu do quadro, rosto em perfil legível.
Não fechou contra a referência `d9988248`: anel labial ainda não lê
como anel (haste funde na bochecha), língua lê como aba rosa abaixo
da haste em vez de ponta pressionando, câmera frontal dentro da
massa dele. É fechamento de clipping do rosto, não de semelhança da
boca — selo legível e língua são a próxima frente.

## Testes

- `blow_grossa_xray_test` PASS (0 falhas), `internal_anatomy_test`
  PASS, `teste_controles_02` PASS.
- `erection_model_test` FAIL pré-existente de `d6b9831` (blow nasce
  duro; teste espera murcho→duro) — não afrouxado.
- Renders 0 `SCRIPT ERROR`. Sem prova no S25; 0.1 segue aberto.
