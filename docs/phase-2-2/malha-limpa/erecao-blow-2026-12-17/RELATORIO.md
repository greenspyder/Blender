# Ereção no palco do blow — diagnóstico (2026-12-17)

## Veredito: intencional, teste velho (não é regressão)

- Lucas (2026-12-16 manhã): peça dura igual em blow (estava murcha),
  mecanismo de atrito+lubrificação, tamanho normal duro como teto;
  fora reta e dura, dobra só inserido seguindo a estrutura dela.
- Entrega inicial: blow h=0,55→0,99 em ~6 s (h0 0,55 no modelo).
- `d6b9831` (2026-12-16) trocou deliberadamente o h0 da blow
  0,55→1,0: com 0,55 a haste ficava mole/dobrada (~59° fora do
  tubo da pele, centro da glande 32–53 mm fora do eixo da
  garganta); dura e reta, 1,1 mm. Comentário no
  `erection_model.gd`: "blow engajada: dura desde o quadro (h0 1)".
  `blow_grossa` nasceu com h0 1,0 em `aabb8a0`.
- O `erection_model_test.gd` não foi atualizado em `d6b9831`:
  continuou exigindo palco blow murcho (<0,60) e haste crescendo.
  Reproduzido na ponta `d8e12162`: exit 1, h 1,00→0,99 em 6 s,
  escala Y 0,981→0,981 — igual ao relato do Grok. Os ERROR de
  `piece_shaft_*.png`/`hibana_eyes_*.ctex` são import ausente e
  não derrubam assert.

## Correção (só teste, sem afrouxar)

- Modelo puro: mecanismo de atrito provado partindo do murcho
  histórico 0,55 → h≥0,95 em 3,1 s (antes o t95 era 0,0 s trivial
  porque o reset já nasce h0=1; agora exige t95 > 0,5 s).
- Palco blow e blow_grossa: dura desde o quadro (h0 ≥ 0,95),
  h_min > 0,90 no ciclo de 6 s, escala Y estável no teto autorado
  (±2%) e length_factor > 0,99.
- Ride inalterada: não murcha (h_min > 0,85).

## Medidas (Godot 4.7.2 headless, ponta d8e12162 + este teste)

| pose | h0 | h_min | h 6 s | escala Y | comp |
|---|---|---|---|---|---|
| blow | 1,00 | 0,99 | 0,99 | 0,981→0,981 | x1,000 |
| blow_grossa | 1,00 | 1,00 | 1,00 | 0,981→0,981 | x1,000 |
| ride | 0,91 | 0,91 | 0,99 | — | — |

Testes PASS: `erection_model_test` (exit 0), `male_body_toggle_test`,
`blow_grossa_xray_test` (FAILURES 0), `internal_anatomy_test`.
Visual inalterado (mudança só de teste); folha de medidas em
`~/workspace/scratch/erection-blow-2026-12-17/folha_medidas.jpg`.
Sem prova no S25; 0.1 segue aberto.
