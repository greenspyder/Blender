# R0 — Instrumentação (branch + sondas de leitura)

Status: **medição apenas.** Nada foi corrigido, commitado ou alterado no
repositório. Nenhuma validação no Android. Fonte detalhada:
`R0_PROBE_RESULTS.md` (neste diretório) e logs brutos `r0-probe-*.log`.

## 1. Branch de produto criada

| | |
|---|---|
| Branch | `rose/buburosto-phase-2-2-refinement` — **local apenas, sem push** |
| Base | `5802b16a6c809e783c8920ce2d5dcc06bd31a9b3` ("Align ROSE 1.4.10 Phase 2.1.1 with the measured posture") |
| Checkout | `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`, HEAD verificado em 5802b16a, branch ativa |
| Estado | Nenhum commit; nenhuma modificação em arquivo rastreado (`git status` só mostra `??`: `.godot/` e `.uid` gerados pelo import, mesma classe dos já existentes) |

## 2. Condições das medições

- Godot `4.7.2.stable.official.ed1daf0bf`, `--headless --fixed-fps 60`,
  um processo por vez, HOME limpo `/tmp/rose-home-r0`.
- Personagem `buburosto`, perna 0,846 m (confirmado nas 3 corridas).
- Sondas `SceneTree` em `phase-2-2/` (fora do repo), sem `--quit-after`;
  3 corridas, todas exit 0.
- Sondas: `r0_probe_neck_drag_attach.gd`, `r0_probe_yaw2.gd`,
  `r0_probe_prone.gd` (cópia de `probe_buburosto.gd` + série do joelho).
- Aviso recorrente, não-erro: `WARNING: Velocidade excepcional` em
  `rig/active/segment.gd:21`, uma ocorrência por corrida.

## 3. (a) Yaw cervical — N7

**Limite estático (código):** `head_limit = (28, 40, 15)` graus
(`rig/character_profile.gd:67`); `buburosto.tres` não o sobrescreve —
o limite é o mesmo da Rosé. Junta `Generic6DOF` da cabeça: x ±28°,
y ±40°, z ±15° (lido em runtime). `clamp_angles("head", (0,90,0))` →
`(0, 40, 0)`. Pescoço BUBUROSTO: `max_torque` 18 N·m. O jogo só comanda
20° de yaw, e só em prone (`gameplay/gameplay.gd:515`).

**Máximo medido em runtime (pose ereta, comando 90°, adulto
desligado, 600 quadros):** cabeça-vs-peito físico **+51,05°**
(referência +48,92°). Orçamento total da cadeia (pelve 32° + lombar
24° + peito 32° + cabeça 40°) ≈ **128°**, contra ~180° necessários.

**Rosto em rear assentado (600 quadros):** com o adulto desligado,
cabeça a 6,63° do peito e rosto a **173°** da câmera traseira
(praticamente de costas). Com o adulto ligado, os grips torcem a
cabeça (14–37°, conforme a corrida) e o rosto chega a 149–163° da
câmera — ainda longe de visível.

**Ressalva:** os números de yaw em prone não são yaw válido — com o
tronco horizontal, o componente Y do Euler age em torno de um eixo
horizontal (os "20° de yaw" de prone são rolamento no mundo). A
medida válida de máximo é a de pose ereta.

**Implicação para N7:** o rosto **não** pode ficar visível numa vista
traseira por yaw cervical no rig atual. A pergunta N7 existe — o
fallback (face-cam ou corte, N2) é necessário.

## 4. (b) Ganho do arraste da peça

**Código:** `adult_interaction.gd:1175-1204` (`drag_penis`):
`gain = _max_insert() / view_h`; `view_h = max(viewport_y * 0,22, 90)`;
`manual_insert` persegue o alvo com `lerp(dt * GRAB_EASE)`,
`GRAB_EASE = 14`. Headless: viewport 400×400 → `view_h = 90` (piso).

**Medido (arraste de 80 px, 28 passos; arraste rápido de 220 px num
passo, 30 ticks amostrados):**

| Posição | ganho analítico | ganho medido (alvo) | passo máx. do tip | ticks > 37/42 mm |
|---|---|---|---|---|
| rear | 1,756 mm/px | 1,755 mm/px (100%) | 20,1 mm | 0 |
| oral | 1,367 mm/px | 0,921 mm/px (**67%**) | 17,1 mm | 0 |

Oral realiza 67% do analítico porque o eixo de profundidade gira na
tela durante o arraste (peça perto da câmera, zoom 0,62). O tip
move-se mais que o avanço inserido (|Δtip| 0,170 m vs Δmanual 0,128 m
em rear) porque acompanha também estação/câmera e corpo. Sem
tunelamento por este critério: o limitador é o lerp de `GRAB_EASE`,
não o ganho. Caveat: o ganho é `1/view_h`; no S25 os mm/px serão
menores.

**Implicação:** nenhuma decisão D1/D5/N7 depende deste número; ele
serve a R4/R5 (o ganho efetivo de oral depende da geometria do quadro,
não só da fórmula) e à sonda §8.5 do diagnóstico.

## 5. (c) Prone da BUBUROSTO + série do joelho — D1

**Reprodução dos números-base (780 quadros por pose direta, 600 antes
de cada transição):** a assinatura reproduz — pelve das transições
para prone **0,466–0,468 m** (diagnóstico: 0,446–0,459), peito virado
para baixo (`peito_up` −0,269 / −0,288), deriva de rear ~4–5 cm em z.
Prone direta: tronco 0,139, pelve 0,193, `pelve_up` 0,352,
`peito_up` 0,018.

**Variação entre corridas (segunda amostra — o diagnóstico tinha uma
só):** tronco direto até ±0,14, pelve direta até ±3,5 cm, deriva x de
rear 2,3 vs 5,0 cm, yaw físico em rear com o adulto ligado 14° vs 37°.
Números de uma corrida só não devem ser tratados como exatos.

**Série do joelho, H-P0-1 (780 quadros por janela, 1 amostra/quadro):**

| Janela | pelve_y fim | \|flex_error\| máx | quadros > 0,20 | torque/teto máx | joelho assentado |
|---|---|---|---|---|---|
| prone direta | 0,193 | 0,317 / 0,308 rad | 113 / 89 de 780 | 0,05 / 0,04 | −1,8° / −1,8° |
| chest_close→prone | 0,466 | 1,860 / 1,846 rad | **780 / 780** | 0,31 / 0,30 | 112,2° / 112,5° |
| low_front→prone | 0,468 | 1,863 / 1,880 rad | **780 / 780** | 0,33 / 0,31 | 109,9° / 115,4° |

O gate do assistente de joelho de chão está aberto 100% do tempo nas
transições (`hold` satura em 1,00), **mas o torque aplicado nas
canelas chega a só ~31–33% do teto de 81 N·m** (~23 N·m assentado; a
parcela do assistente é no máximo `0,22 × 81 ≈ 17,8 N·m`). Os joelhos
assentam em ~110–115°, encostados no limite articular de 116°
(`knee_limit.y`), com os pés plantados e `flex_error` estacionado em
−1,82 rad (a referência quer a perna quase reta, joelho ≈ 8°).

**Leitura para H-P0-1:** refinamento, não confirmação simples. O
bloqueio observado é **geométrico** (joelho no limite de flexão + pés
plantados), não saturação de torque. Isolar o papel causal do
assistente exigiria A/B com ele desligado — mudança de código, fora
do escopo desta sonda.

**Implicações para D1:**
- O alvo visual está travado (prone-reference.jpg / V4), mas os
  valores-alvo de altura/tronco **não podem ser fixados a partir de
  uma corrida**: a variação medida (±0,14 de tronco, ±3,5 cm de
  pelve) exige faixas e repetição, não um número único.
- O apoio físico do quadril continua sem resposta: nenhum corpo de
  apoio sob pelve/peito existe no jogo (`place_pose_support()` só
  cria assento para `chair`) — sem ele, o alvo elevado é inalcançável
  por referência, como já dizia o diagnóstico (H-P0-2).
- O joelho travado dobrado com pés plantados é um dado novo para o
  desenho da correção: soltar a perna faz parte do problema, não só
  "segurar a pelve".

## 6. (d) Attach da câmera ao pivot da peça

**Código:** `adult_interaction.gd:906-917` — `attach_to` faz
`pivot.reparent(camera)` (:908).

**Evidência runtime:** antes `parent=Camera3D, state=ATTACHED`; após
`detach()` `parent=Gameplay, state=DETACHED`; após
`attach_to(game.camera)` `parent=Camera3D`,
`pivot.get_parent() == game.camera` → `true`,
`adult.camera == game.camera` → `true`. **Confirmado: o attach
reparenta o pivot da peça à câmera** — câmera ≠ pose é um defeito
real, não uma hipótese.

**Implicação:** serve a R3/R5 (desacoplar o pivot da câmera). Nenhuma
decisão D1/D5/N7 depende dele.

## 7. O que cada medição implica — resumo

| Medição | Implica para |
|---|---|
| (a) Yaw cervical | **N7: a pergunta existe.** Fallback (face-cam/corte, N2) necessário; cabeça virada inalcançável no rig atual. |
| (b) Ganho do arraste | Nenhuma decisão D1/D5/N7; serve a R4/R5 e à sonda §8.5. |
| (c) Prone + joelho | **D1: continua aberta.** Alvos precisam de faixas (variação medida) e de apoio físico escolhido; bloqueio do joelho é geométrico, não de torque. |
| (d) Attach | Nenhuma decisão D1/D5/N7; confirma o defeito câmera=pose para R3/R5. |

**D5:** nenhuma medição R0 decide D5 (omitir o botão da Surface vs
renderizá-lo desabilitado como "depreciada") — D5 continua sendo uma
decisão pura de produto/interface. O que R0 confirma de passagem é a
base da depreciação em si: surface direta medida novamente com tronco
0,126 e pelve 0,101, tronco longe do supino esperado.

## 8. Divergências código × documentação encontradas

1. Variação entre corridas agora medida (segunda amostra): os
   números-base do diagnóstico reproduzem em assinatura, não em valor
   exato.
2. O twist da cabeça em rear (14–37°) vem dos grips adultos
   (`_position_look`, `adult_interaction.gd:1962-1982`), não da pose
   — não estava no diagnóstico.
3. O "yaw 20°" de prone não é yaw no mundo (tronco horizontal).
4. Ganho realizado de oral é 67% do analítico citado no
   diagnóstico/roadmap.
5. O Godot gerou 4 `.uid` novos sem rastreio durante as corridas
   (mesma classe dos 5 já existentes); nenhum arquivo rastreado foi
   modificado.

## 9. Limitações

- Uma corrida por sonda (exceto yaw em rear, duas corridas). A
  variação reportada é uma segunda amostra, não uma distribuição.
- Só headless, viewport 400×400; nada valida Android (no S25 o ganho
  px→m será menor; física a 120 Hz sob carga térmica não medida).
- Série do joelho amostrada a 60 Hz (1 quadro de defasagem máx. vs o
  `drive`); valores assentados não dependem disso.
- Causalidade de H-P0-1 não isolada (exigiria A/B com o assistente
  desligado = mudança de código).

## 10. O que continua bloqueado

- **D1–D5 sem resposta do usuário** — nenhuma implementação pode
  começar (R1 depende de D5; R2 de D1; R4 de D4; R5 de D2/D3).
- **N1, N2, N3, N5** (decisões dos vídeos) também sem resposta; N7
  agora está respondida como medição (fallback necessário), mas N2
  (qual fallback) continua aberta.
- Próximo passo recomendado (roadmap): R0 está feito na parte de
  medição; falta só as respostas D1–D5 para destravar R1.
