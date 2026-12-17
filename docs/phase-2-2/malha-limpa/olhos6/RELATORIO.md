# Olhos rodada 6 (local, sem GLM, 2026-12-17)

Base `b94a1f05` (olhos5), refs blow_novas d9988248/5edcd3fc.
Lucas julgou ela sem olhos: a fenda semicerrada das rodadas 3-5
apagou o olho. Prioridade nova: olhos visiveis e bonitos, iris,
cilios e palpebra legiveis, nao fenda invisivel.

## Variantes renderizadas/lidas (Godot real, zoom rosto funda/rasa)
- A globo da malha de volta (0,82/0,62/0,92), esclera rosada,
  iris castanha mais clara, palpebra superior 0,42->0,22 rad e
  inferior -0,14->-0,07, cilios mais grossos, linha inferior
  visivel: olho aparece, mas iris da malha palida/deslocada e
  crescente cinza sobre a amendoa. Rejeitada como final.
- B amendoa/iris/pupila/brilho desenhados ancorados no olho:
  amendoa visivel, iris atras dela (ordem z local invertida).
  Rejeitada.
- C ordem de profundidade corrigida (amendoa 50x17 mm, iris
  21 mm castanha, pupila, brilho): olhos legiveis nas duas
  fases. Ficou.
- D final = C + globo menor (0,66/0,42/0,84), esclera da malha
  fora (quem le e a amendoa desenhada), cilio 5,2 mm, linha
  inferior 1,8 mm: crescente cinza some, olho bonito e visivel
  sem voltar a esclera triangular enorme.

## Medidas/testes
- Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
  graus (iguais a base).
- PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
  male_body_toggle, pose_registry_contract; 0 SCRIPT ERROR.

## Residual honesto
- Entalhe preto sob a franja, vao palido entre franja e mecha
  lateral e cacos no canto externo continuam (malha/mecha).
- Olho desenhado e plano; em angulo extremo pode ler decalque.
- Sem prova no S25; 0.1 aberto. Renders em
  scratch/olhos6-2026-12-17 (base, candA-D, folha).
