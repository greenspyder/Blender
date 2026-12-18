# Olhos26 — franja domo / mecha massa / cunha branca do olho (2026-12-17)

Base: `2f4312a9` (olhos25). Local, sem GLM/Kimi. Cuidado com o
feio/engracado: sulco/nervura ja rejeitado na rodada 14, nao voltou.

## Variantes renderizadas/lidas (Godot real, zoom rosto funda+rasa)
- A pontas: pontas de mecha pontiagudas na borda da franja
  (mergulho 11->16 mm com perfil pow 1,6) + pontas na borda
  inferior da mecha lateral. Ganho pequeno limpo, ficou.
- B brilho: brilho diagonal na franja + contraste das mechas
  laterais. Le pouco, sem piorar; ficou.
- C esclera: amendoa rosada (0,96/0,86/0,82) no lugar do branco
  (0,99/0,93/0,89) — cunha branca do canto externo some, igual a
  ref d9988248 (esclera quase nao aparece, rosada). Ficou.
- D vaos (final): vao escuro suave entre as pontas da franja,
  sumindo para cima (sem nervura/capacete nervurado).

## Medidas
- Branco na caixa do olho direito: funda 299->0 px, rasa 229->0 px.
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm,
  dobra 6 graus inalteradas. 0 SCRIPT ERROR.
- PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
  male_body_toggle, pose_registry_contract.

## Residual honesto
Franja ainda domo liso na parte alta, mecha lateral ainda massa
unica preta (pontas so na borda), olho desenho planar, orelha em
crescente com mancha escura, bochecha massa palida. Sem prova no
S25; 0.1 aberto. Renders em scratch/olhos26-2026-12-17/.
