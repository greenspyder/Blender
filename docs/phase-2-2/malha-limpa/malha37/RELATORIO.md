# malha37 — blush da ref, olho maior, cabelo neutro (2026-12-18)

Base: `9d17e570` (malha36). Cadeia local custo zero, malha fonte GLB.
Bake reproduzível: defaults de `bake_rosto_glb.py` geram o GLB final por md5
(`04551acab0d77e19024daf17fcd6d00b`); base reproduzida por md5 antes de mexer.

## Variantes (Godot real, zoom rosto funda+rasa, mesma câmera)
- A mecha/franja contraste de fio + tom mais claro: quase não leu — insuficiente sozinha.
- B blush forte (0,68/1,7) + mecha estreita/curta + olho maior: blush/olho ganho,
  mecha estreita expôs orelha pálida — parte revertida.
- C final: blush 0,60/queda 2,0 (rosa largo bochechas como ref d9988248),
  olho x1,14/y1,22 íris x1,12, materiais de cabelo neutros (faixa roxa menor),
  fio da franja com contraste. Ganho claro lido na folha.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas.
Diff final×base >10: 73.801 px funda / 79.959 px rasa. 0 SCRIPT ERROR.
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy, male_body_toggle,
pose_registry_contract. Sem prova no S25; 0.1 aberto.

## Residual honesto
Franja ainda domo liso, mecha massa única, olho desenho planar na malha,
arranhões cinza na bochecha e fio rosa no contato (runtime), faixa roxa
menor mas presente. Diferença ref×jogo ainda reconhecível — cadeia segue.
