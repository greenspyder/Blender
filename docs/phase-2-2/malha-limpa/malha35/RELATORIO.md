# malha35 — cunha do olho/socket/blush/cabelo trás na malha

Sobre `19c09e30` (malha34). Residuais atacados: cunha preta sob o
olho, socket banda pálida, blush em mancha, cabelo trás roxo-escuro,
franja domo.

## Variantes renderizadas/lidas (Godot real, zoom rosto funda+rasa)
- A socket cheio opaco (1,0×0,85): cunha sumiu, banda pálida cresceu.
- B socket intermediário + blush suave + relevo franja: cunha virou
  lasca preta, pontas da franja serrilhadas — rejeitada.
- C socket com fade alpha: buraco volta como sombra cinza — rejeitada.
- D final: socket cheio opaco cor da pele (0,97/0,82/0,70), blush
  alpha 0,50 queda 2,5, cabelo trás preto na fonte (0,008). Cunha
  sumiu nas duas fases, socket funde na pele, blush sem mancha dura.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas. PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract. 0 SCRIPT ERROR.

## Residual honesto
Franja ainda domo liso (relevo lê pouco no escuro), mecha lateral
massa roxa-escura, olho desenho planar agora na malha, base frontal
blush/boca lineart runtime. Diferença ref×jogo ainda reconhecível.
Kimi malha rodando em paralelo: ponta conferida antes do push, sem
conflito até aqui. Sem prova no S25; 0.1 aberto.
