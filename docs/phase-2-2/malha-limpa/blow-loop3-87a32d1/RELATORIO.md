# Blow loop sobre 87a32d1 — anel pálido contínuo e saliva filme

Base: `87a32d1`, refs `blow_novas/d9988248` e `5edcd3fc`.
Folha: `~/workspace/scratch/blow-loop3-87a32d1-2026-12-17/folha_ref_antes_depois.jpg`
(ref topo-esquerda; antes/depois mesma câmera/fase; paisagem mesma câmera).

## Variantes renderizadas no Godot real e lidas inteiras
- A franja -95 mm larga: mancha preta sobre olho/testa — rejeitada.
- B anel centro 0,88/0,94: arco rosa flutuando sobre nariz/bochecha — rejeitada.
- C franja -84 mm + paisagem próxima: manchas sobre sobrancelhas e perna
  dele maior — rejeitada (anel pálido/saliva aproveitados).
- D tronco pitch -0,28/yaw menor: cabeça na borda, tronco de perfil,
  perna dele atrás dela — rejeitada.
- E comprimir faixa da franja p/ y=1,705: franja some, testa maior — rejeitada.
- F franja overlay por ossos testa/olhos: viseira quadrada deslocada — rejeitada.
- G paisagem lateral: perna dele continua dominando — rejeitada.
- I câmera frontal: corpo dele oculta ela/peitos — rejeitada.
- H (ficou): anel centro vertical 0,80/0,96, tubo mais cheio e pálido
  cor de pele, centro 12 mm abaixo, saliva filme (alpha/emissão e
  larguras menores). Na funda o arco pálido lê contínuo da bochecha ao
  queixo selando a haste (antes arco rosa quebrado) e as gotas brancas
  somem; na rasa o arco fica pálido sobre a glande.

## Medidas
Funda 126,0 mm, lateral 0,0; rasa 67,5 mm, lateral 0,2; dobra 12°.
Testes PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
teste_controles_02, male_body_toggle, v4_contact_limit; 0 SCRIPT ERROR
nos renders.

## Residual honesto
Franja ainda não reta/baixa (testa alta, marcas pretas sobre olhos);
tronco diagonal e perna dele dominam a paisagem; anel ainda arco, não
anel fechado da ref; saliva ainda fio visível na rasa. Sem prova no S25;
0.1 aberto.
