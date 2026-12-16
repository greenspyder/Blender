# Loop 35c34b8 — boca/punho, bochecha/blush, lingua, agarre ass, saliva/succao (2026-12-16)

Referencia: d9988248 (labios selando, lingua sob a haste na fase
rasa, bochecha cheia com blush, saliva brilhando na haste, succao
na retirada).

## Diagnostico medido na folha antes
- O "punho" palido ao redor da haste era a glande rosa
  (skin.coc.tip.002, intocada pelo override de albedo) fora da
  boca, nao a lingua da cavidade.
- Agarre na ass: offset so em x era o eixo errado (lateral dela
  e z na ass) e a mao nao chegava: pulso a ~334 mm do osso da
  banda; a escolha por distancia pegava a mesma mao p/ os dois
  lados. Camera da ass longe e fora do alvo (cam x 0,264 vs
  pelve -0,020).

## O que mudou
- Glande com tom perto da haste so nas poses orais; banda labial
  da cavidade encurtada (+-6 mm), selo labio 1,5 mm, lingua da
  cavidade so pressionando por baixo (nao pinada na volta).
- Anel labial: tubo com mais volume embaixo/comissura e fino em
  cima, cor rosada mais definida; succao projeta -12 mm na fase
  rasa e recolhe +5 mm no mergulho (proj_mm medido por fase).
- Bochecha cheia no ciclo inteiro (base 0,80, mandibula 18 mm,
  so por osso) + blush translucido sobre a bochecha.
- Lingua geometrica mais alta/larga sob a haste; saliva com
  brilho/fio/gota/ponte maiores e emissao mais forte, seguindo
  vaivem e lubrificacao.
- Agarre: mao dele do mesmo lado lateral da banda vai ate ela
  por IK + translacao com teto 0,22 m, dedos fechando; pulso
  aberto medido (-0,156, 0,512, -0,206)/( -0,156, 0,512, 0,136)
  contra fechado (-0,266, 0,458, -0,227)/(-0,233, 0,462, 0,073).
- Enquadramento ass: zoom 1,18, altura 0,04, alvo puxado p/ a
  pelve (cam z -2,159 -> -1,615).

## Prints/medidas/testes
Folha ref x antes/depois fases + agarre em scratch
loop-35c34b8-2026-12-16/folha_ref_fases_antes_depois.jpg, lida
antes de entregar. 32 renders blow + agarre, 0 SCRIPT ERROR.
Canal sem regressao: profundidade 18,9/22,7/23,5/17,7 mm e
lateral 10,1/14,5/21,0/7,1 mm nas quatro fases.
Testes PASS: blow_grossa_xray 14/14, v4_contact_limit,
internal_anatomy, teste_controles_02, male_body_toggle 9/9.

Residual honesto: melhorou, nao fechou — glande ainda le
segmento mauve fora da boca, anel le arco sobre a bochecha em
perfil, lingua segue aba rosa, blush e saliva ainda discretos
no palco, maos dele na ass tocam a banda mas com dedos em
garra e bracos esticados. Sem prova no S25; 0.1 segue aberto.
