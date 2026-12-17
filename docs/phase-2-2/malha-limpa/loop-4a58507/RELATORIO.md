# Loop 4a58507 — dobra curva, fio, ânus, mãos (2026-12-16)

Critério: só sobe se a folha ref b1/81 × antes/depois, mesma
câmera/luz, sem roupa, ficar visivelmente melhor que a base
`4a58507`. Folha lida inteira antes do push.

## Diagnóstico por isolamento
- O fio preto abaixo do patch persiste com patch, canal e pele
  pintados de verde: é o vão/lineart entre as coxas chegando ao
  patch, não material. Coxas menos afastadas encurtam o fio.
- A sombra triangular é dobra da casca base (diagonal na fechada
  também), não do morph: suavizar o delta do morph (variante
  descartada, GLB revertido) não mudou a leitura.
- Normal radial na face inferior sozinha mudou 1-4% dos pixels
  (variantes A/B): mantida como gradiente, quem quebra o plano
  é a sombra da dobra curva.

## Mudanças
1. `buttock_sulco.gd` (opening): dobra curva sob cada banda
   (y=0,798+1,15(ax-0,105)², AO k 0,90×dose) — sombra da dobra
   como b1/81, arredonda a face inferior; normal radial na
   banda inferior (base+morph); sombra interior do patch começa
   mais alto (0,832) p/ não vazar abaixo dele.
2. `hibana_opening.gd` + alvo em `pose_stage.gd`: mãos mais
   mediais/baixas, giro 0,72→0,58, curl 0,82/1,05/0,78→
   0,62/0,80/0,58, adução menor — dedos mais longos/agrupados
   sobre a coroa, menos chevron pálido. Pontas abertas
   x150-158→141-145 mm, y 981-992→964-969 mm.
   Coxas menos afastadas (thigh z 0,048→0,020): vão entre
   coxas fecha mais alto, fio preto encurta.
3. GLB (`editar_anus.py` versionado): ânus x1,45/y1,25
   (aberto 9,2→13,3 mm de largura), centro escurecido.

## Verificação
- Folha ref × antes/depois lida: dobra curva visível aberta e
  fechada, mãos agrupadas, ânus maior, perfil intacto.
  Base/ride/amazon/ass/boner sem regressão nova (pair quebrado
  pré-existente).
- Canal: ride 88 mm/lateral 2,5; amazon 55/13,7; ass 42/9,6;
  boner 66/25,1 — sem regressão.
- Testes PASS: internal_anatomy, teste_controles_02,
  blow_grossa_xray, male_body_toggle, v4_contact_limit.
  0 SCRIPT ERROR nos renders.

## Residual honesto
Diagonal da casca ainda lê no zoom aberto; fio preto encurtou,
não sumiu; mãos ainda pálidas contra b1/81; ânus ainda pequeno
no palco. Não é fechamento de bunda/vagina/ânus, sem prova no
S25, 0.1 aberto.
