# 0.0.5fg — boca fonte fenda->bolsa, selo na propria boca (sobre fed5a7cb autorizada)

Folha/zoom/variantes: ~/workspace/scratch/fisica005fg-2026-12-20/
(folha_005fg.jpg base×final, zoom_005fg.jpg, cmp_varA-G.jpg, sondas).
Integrado, sem prova no S25, 0.1/0.0.5 abertos. Lucas: abertura da
boca extremamente estranha, prioridade boca fonte; cabelo depois
(pesquisa de cabelo pronto registrada no relatorio da rodada).
Skills rose_visual_validation e rose_external_agent_rounds relidas
(externo nao usado, cadeia local custo zero).

## Diagnostico provado
- Labio da fonte minusculo (50x11mm) e bolsa 'mouth' escondida no
  blow pelo runtime: abertura lia fragmento rosa + pads disco +
  cavidade solta + fio rosa vertical na bochecha.
- Sonda sem LipRing: fio rosa vertical some = arco lateral do anel.
- Sonda sem boca.fonte: fragmento rosa da funda persiste =
  skin.lips antigo saturado (material linear tratado como sRGB).
- C sem pads (antes do morph): boca some — rim pequeno demais pra
  haste e teto de deslocamento do campo nao estica.

## O que entrou
- Fonte (bake): massa no labio existente (LIP_SY1.9 SX1.15 Z0.002),
  loops concentricos rolando p/ dentro — rim em skin.lips (campo de
  contato pina o selo) + bolsa interior escura continua
  (rosto.boca.bolsa), mesh propria boca.fonte com morph boca_abre
  (repouso fenda; MOUTH_BAG_S1.15, OPEN_SY1.6), material do labio
  linear palido. Rebake A0.22 reproduz GLB md5 7c0c2346.
- Runtime: morph dirigido pelo mouth_open fisico (contato, nao
  fase; queixo nao avanca), flush preserva blend shapes,
  vertex_color no skin.lips, anel/pads/cavidade aposentados quando
  a fonte existe, lingua menor. Teste blow_opening_contact cobra
  morph aberto por contato + bolsa na fonte (nao afrouxou).

## Variantes lidas no Godot real
A massa labio quase igual. B bolsa sem morph quase igual (frontal
boca legivel). C sem pads boca some, rejeitada. D morph+pads
overlay cobre. E morph forte sem pads: labio inferior le. F anel
fora + rim palido + lingua menor. G vertex_color + material palido:
retirada sem disco/fio, arco labial grudado; funda fragmento menor.

## Medidas/testes
Blow funda 150,9mm no_limite, lateral 0,0, dobra 10,4; retirada
45,9mm. Ride 92,6/9,0 t25 114,9/7,0; amazon 68,2/99,4 t25
67,6/62,3. PASS: contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact (FAILURES 0). 0 SCRIPT ERROR.

## Residual honesto
Boca ainda falta: labio superior fino/palido na retirada, abertura
ao redor da glande pouco escura, fragmento rosa menor na funda,
frontal le sorriso com dentes. Cabelo segue domo/cortina com degrau
(pesquisa pronto: VRoid CC0 OpenGameArt e Mint CC0 GLB sao os
testes custo zero; VRoid Studio preset e o teto de qualidade).
Diferenca ref×jogo ainda reconhecivel. Cadeia segue, agente atras
de agente.
