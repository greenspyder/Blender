# Olhos rodada 3 (rosto limpo, 2026-12-17)

Base `beeb536f`, branch `rose/menu-v2`. Refs blow_novas d9988248 e
5edcd3fc (folhas em `docs/phase-2-2/reference_frames/blow_novas/`).
Commits `9b7d1ec2` (olhos) e `fe7fa0ae` (franja).

## Causa raiz medida (nova, fecha o residual das rodadas 1 e 2)

A cunha cinza na testa, o "triangulo preto" e os cacos cinza no canto
do olho NAO sao sobrancelha/cabelo/pele desenhada: sao BURACOS da
propria pele do rosto (`skin.face.003`/`skin.face.004` do head_002),
por onde aparece o rosto DELE (body_008) que esta atras. Fechado por
sondas de ocultacao (superficie a superficie do head_002, no head_002
inteiro, nos body_* e no head_009 dele) mais pintura por superficie
(com coloredo, corpo inteiro): so com o head_002 escondido o buraco
some; nenhuma superficie isolada o explica. O lineart so aporta o
contorno (`RealtimeLineart` escondido tira a linha, nao a mancha).

## Aplicado (tudo so na blow_grossa)

- `eyes.002` (globo): encolhido por olho (cluster pelo sinal de x no
  repouso) x0,72 / y0,46 / z0,92 — a iris vira fresta sob o cilio.
- `eyelashes.002` (cilios de malha): alpha 0; a linha de cilio
  desenhada (RostoCilios) fica no lugar.
- Calotas de pele (`RostoRemendo_brow/low/up_*`): cascas da esfera da
  cabeca (R 75 mm, centro = eye_c − 33 mm hfront), unshaded, tom de
  pele medido (0,97/0,78/0,66), ancoradas por osso no
  `_update_front_outline` (acompanham a pose). Direcoes centrais:
  brow (−31,4, −16, +66,2 mm) ang 0,32 rad; low (−20, +14, +69,4)
  ang 0,22; up (−25,5, −45, +54,5) ang 0,22.
- Franja: desce 18 mm (`v.y -= 0.018*f`) e o plato baixa 1,695 →
  1,680 — franja reta baixa sobre a sobrancelha (ref), sem faixa de
  testa (a folha inteira desce).
- Variantes rejeitadas nesta rodada: afundar/trazer os fios de
  `hair.sam.007` da testa (+0,05 para dentro; +0,095/+0,120/+0,150
  para frente — o skinning leva a banda para o lado, medido), alpha 0
  em `eyebrows.sam`/`eyelashes.003`/`eye.white.001` do head_009
  (rosto DELE, nao e o buraco), remendo plano tangent (fica atras da
  bochecha a 40 mm do ancora).

## Medidas (Godot 4.7.2, xvfb + llvmpipe, zoom olho 0,19 m, t 0,25)

- Caixa da cunha (150,170)-(380,280), 25.300 px: media
  (161,134,117) → **(242,194,164)** — cinza do rosto dele saiu, ficou
  tom de pele. Pixels escuros (<100 lum) na caixa: 12.181 (48%) →
  **1.080 (4%)** — so a fresta da iris + linha do cilio.
- Iris (blob escuro 300-9000 px): disco enorme na base → fresta
  **68 x 30 px** (bbox 307,222-375,252), ref "iris castanha mal
  aparecendo".
- Franja: borda desce ~18 mm; a testa deixa de ler capacete e o
  buraco do triangulo fica sob a franja.
- Suites (HEAD `fe7fa0ae`): blow_grossa_xray **FAILURES 0**,
  pose_registry_contract PASS, internal_anatomy PASS,
  male_body_toggle PASS.

## Gaps / proximos passos

- O buraco e da MALHA (skin.face.003/004): a correcao de fundo e
  preencher os recortes no Blender (ou importar as sobrancelhas/cilios
  originais da Hibana), eliminando os remendos. Enquanto isso, os
  remendos sao novos pontos de canto em close extremo.
- As calotas usam centro/esfera constantes (R 75 mm, offset 46 mm):
  se o corretivo de rosto mudar a superficie, revisitar as direcoes
  (t0/s0/ang estao no `_build_face_draw`).
- A fresta da iris esta pequena demais em angulo raso — a ref 5e
  mostra mais iris na retirada; se o Lucas pedir, subir o shrink y do
  globo (0,46) e o lid_follow.
- Franja: a borda baixou 18 mm; o serrilhado da borda continua (fios
  da fonte GLB). Suavizar a borda no Blender continua em aberto.
- Sem execução no Galaxy S25 (sem aparelho); sem pacote ZIP novo.
  Proxima: aceite do Lucas no zoom de rosto antes de mexer em mais
  geometria.
- Renders desta rodada: `/workspaces/Blender/scratch-olhos3/`
  (base/, r13-r33, sondas de ocultacao s0-s11, pallnodes), nao
  versionados; metodo: boot de `pose_stage.tscn` com meta
  blow_grossa + camera própria + `RenderingServer.frame_post_draw`.
