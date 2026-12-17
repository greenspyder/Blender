# Olhos e franja rodada 7 (2026-12-17)

Base `c3b0a59c`, refs blow_novas d9988248/5edcd3fc. A captura da base
mostrava iris da malha vazando sobre os discos, olhos abertos, triangulos
nas sobrancelhas, cunha no canto e V de testa.

## Aplicado

- Uma amendoa semicerrada por olho; iris/pupila castanhas sao recortadas
  analiticamente pela palpebra, cilio escuro superior e canto externo alto.
- Remove as cartas oculares originais concorrentes e as tres calotas
  antigas. Bases locais de pele fecham orbita/sobrancelha.
- Ponte reta e baixa adicionada a propria malha skinned da franja, com o
  material e o osso da cabeca originais. Boca, canal, peca, camera e pose
  nao mudaram.

## Medidas e prova

Godot 4.7.2, GL Compatibility, xvfb/llvmpipe, zoom frontal, fases 0,25 e
0,0. Renders pos-limpeza pixel-identicos aos da variante aprovada.

- Esclera na mesma caixa ocular: funda 2524 -> 755 px; rasa 5834 -> 1729 px.
- Sonda `blow_frame`, base -> final, quatro fases na mesma ordem:
  profundidade -0,6/31,4/56,4/13,6 mm; lateral 24,3/34,7/69,9/26,0 mm;
  dobra 1,1/3,0/3,1/2,9 graus. `ORAL_IDENTICAL=True`.
- `blow_grossa_xray_test`: 20 PASS, `FAILURES 0`; glande na garganta 94 mm.

Residual: olho continua desenho planar e a franja e uma faixa reta, nao
fios individuais. Sem execucao no Galaxy S25; 0.1 nao aberto.
