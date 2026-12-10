Tarefa: corrigir os olhos pretos da Hibana. Só isso, nada mais.

Base: commit d5d072f na branch rose/hibana-integration (o commit que normalizou as escalas dos ossos para a personagem carregar). Parta daí. Não volte para um commit anterior.

Contexto: o bake da forma do viewport já está no GLB (cintura, peito, pescoço e cabeça batem com o frame 2) e a personagem carrega no Godot. Mas os olhos estão pretos no jogo.

O que fazer:
- Verificar os materiais dos olhos no GLB atual (eyes.002, eye.white.002, eyelashes.002) e as texturas bakadas (rebake_eyes_002.png, rebake_eye_white_002.png, rebake_eyelashes_002.png, rebake_skin_face_002.png).
- Descobrir por que os olhos renderizam pretos no jogo (textura bakada preta/vazia, cor base preta, textura não ligada, UV errado, material errado na malha).
- Corrigir para que a íris apareça como no viewport (ciano, como no bake anterior) e o branco do olho fique claro, com os cílios escuros. A pele do rosto (pêssego) e os lábios não mudam.
- Verificar no Godot headless (importar o GLB e confirmar que as texturas dos olhos estão presentes e não são pretas).

Verificação (headless, sem rodar suítes de teste):
- Importar o GLB no Godot e confirmar: olhos com íris visível (não pretos), branco do olho claro.
- Confirmar que a forma do viewport continua correta (cintura, peito, pescoço, cabeça) e que o esqueleto continua com 927 ossos.
- Confirmar que a personagem continua carregando (o validador de personagem passa sem erros).

Entrega: commit na branch rose/hibana-integration e push para o GitHub. Não precisa empacotar ZIP.

Não mexer em mais nada: não tocar em Burnice, BUBUROSTO, nem em outras partes do jogo. Só os olhos, na Hibana.
