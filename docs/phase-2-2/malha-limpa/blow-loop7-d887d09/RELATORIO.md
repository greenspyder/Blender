# Blow loop sobre d887d09 — haste sob a mandibula, franja, tronco

Base: `d887d09`, refs `blow_novas/d9988248` e `5edcd3fc`.
Folha: `~/workspace/scratch/blow-loop7-d887d09-2026-12-17/folha_ref_antes_depois.jpg`
(ref topo-esquerda; antes/depois mesma fase/camera).

## Diagnostico
- Massa marrom sob o queixo na funda (126 mm): a dobra inserida de
  12 graus jogava a ponta da haste para baixo da mandibula, separada
  da haste principal pelo queixo — lia clipping sob a mandibula.
- Ao reduzir a dobra, a lingua da malha pinada na cavidade (raio da
  haste ~65 mm) aparecia como lamina rosa pendurada sob o queixo;
  ela estava escondida atras da massa marrom.

## Variantes renderizadas no Godot real e lidas inteiras
- A dobra 6: massa marrom some, lamina rosa da lingua aparece.
- B dobra 3 / C dobra 0: idem, lamina maior — rejeitadas.
- D dobra 6 + lingua pinada so a 55 mm dos labios: lamina continua.
- E dobra 6 + lingua a 40 mm: lamina continua — rejeitada.
- F (ficou) dobra 6 + lingua da malha sem pinagem na cavidade
  (a ponta geometrica sob a haste do loop6 ja le na rasa): funda com
  mandibula/pescoco limpos, haste some dentro da boca, ponta rosa
  pequena sob a haste; rasa igual a base com lingua visivel.
- G tronco pitch -0,26: quase igual a base no retrato — rejeitada.
- H ponte do entalhe +8 mm no GLB (total 36 mm): entalhe so
  marginalmente menor, zigue-zague igual — rejeitada, GLB restaurado.

## Medidas
Funda 126,0 mm, lateral 0,0; rasa 67,5 mm, lateral 0,2; dobra 6
(antes 12). Testes PASS: blow_grossa_xray (FAILURES 0),
internal_anatomy, teste_controles_02, male_body_toggle,
v4_contact_limit; 0 SCRIPT ERROR nos renders e testes.

## Residual honesto
Borda da franja em zigue-zague e entalhe de testa continuam (H
marginal). Tronco ainda diagonal no retrato (G sem ganho). Anel
labial ainda arco palido, nao anel fechado da ref. Sem prova no
S25; 0.1 aberto.
