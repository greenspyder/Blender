# blow_grossa — loop contínuo sem a parada herdada (2026-12-16)

Lucas testou no aparelho: "a animação do blow grossura tá parando mas não devia".

## Diagnóstico

A `blow_grossa` herda de `hibana_blow.gd`, autorada para o V30 ato 3:
três ciclos com desaceleração (16/18/20 frames) e parada definitiva em
`HEAD_STOP_FRAME` (f684, ~2,73 s a 19,8 fps), segurando engajamento e
lábios em 1 e a tabela do corpo congelada até o fluido (f722). Medido
antes da correção, em t = 3,000/3,227/3,455/3,682 s: engajamento e
lábios travados em 1,000 e profundidade da garganta idêntica de 58 mm
nas quatro fases — os prints eram o mesmo quadro.

Não era o botão de animação nem a velocidade: `_motion_on` nasce ligado
e o botão de velocidade só escala o avanço de `_time` (0,25–1,5×). A
parada era o relógio herdado da pose mãe.

## Correção (só `blow_grossa`; `blow` herdada intacta)

- `_loop_phase()` periódico no ciclo uniforme de 18 frames a 19,8 fps
  = 1,10 Hz (ritmo da referência), sem desaceleração nem parada.
- `engagement_fraction()`, `lip_fraction()` (sucção na retirada),
  `lid_close_fraction()`, `jaw_fraction()` e `stroke_phase()` seguem a
  fase periódica; `is_frozen()` sempre falso.
- `sample(t)` amostra a mãe dentro do primeiro ciclo uniforme
  (`fposmod(t, 18/19,8)`), senão a tabela do corpo continuava congelada
  em f684 mesmo com a fase periódica. O wrap cai em índices idênticos
  da tabela (0/12), sem salto.
- `frame_for_time()` continua linear: o evento de fluido herdado
  (f722–775, ~4,65 s) e a derivação de fps do `fluid_renderer`
  (diferença entre frame_for_time(1) e frame_for_time(0)) não mudam.
  O loop do corpo/boca continua durante e depois do evento.

## Medidas (Godot real, sem roupa, mesma câmera)

Depois da correção, nas mesmas fases após a antiga parada:
engajamento 0,65 / 0,98 / 0,34 / 0,02 e profundidade da garganta
49 / 57 / 41 / 32 mm em t = 3,000/3,227/3,455/3,682 s. Folha
antes/depois lida inteira: antes idêntico nas quatro fases; depois
cabeça, boca e saliva variam e a fase rasa recua.

## Testes

Regressões novas em `blow_grossa_xray_test`: segue animando após a
parada herdada, lábios não travam em 1, nunca congela, `sample()`
repete após um período de 0,909 s, corpo varia entre fases e a
velocidade 0,25× avança o relógio (0,4 s reais → 0,1 s de pose). O
teste do pico labial passou a medir o máximo do ciclo (96 mm), porque
o frame do pico mudou com o relógio uniforme.

PASS: `blow_grossa_xray_test` (FAILURES 0), `v4_contact_limit_test`,
`internal_anatomy_test`, `teste_controles_02`, `male_body_toggle_test`;
0 `SCRIPT ERROR` nos renders e testes.

Residual: sem prova no S25 nesta rodada; o evento de fluido continua
no relógio linear herdado (~4,65 s) enquanto o vaivém segue em loop —
se o fluido deve repetir ou ficar como estado é decisão da frente de
satisfação/ejaculação, não desta correção.
