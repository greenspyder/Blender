Tarefa: corrigir os olhos pretos da Hibana e trazer a geometria da vagina e do ânus para o Godot. Só isso, nada mais.

Base: commit d5d072f na branch rose/hibana-integration (o commit que normalizou as escalas dos ossos para a personagem carregar). Parta daí. Não volte para um commit anterior.

Contexto: o bake da forma do viewport já está no GLB (cintura, peito, pescoço e cabeça batem com o frame 2) e a personagem carrega no Godot. Mas dois problemas restam: (1) os olhos estão pretos no jogo; (2) a geometria da vagina e do ânus não está no Godot.

O que fazer:

1. Olhos pretos — diagnosticar e corrigir.
   - Verificar os materiais dos olhos no GLB atual (eyes.002, eye.white.002, eyelashes.002) e as texturas bakadas (rebake_eyes_002.png, rebake_eye_white_002.png, rebake_eyelashes_002.png, rebake_skin_face_002.png).
   - Descobrir por que os olhos renderizam pretos no jogo (textura bakada preta/vazia, cor base preta, textura não ligada, UV errado, material errado na malha).
   - Corrigir para que a íris apareça como no viewport (ciano, como no bake anterior) e o branco do olho fique claro, com os cílios escuros. A pele do rosto (pêssego) e os lábios não mudam.
   - Verificar no Godot headless (importar o GLB e confirmar que as texturas dos olhos estão presentes e não são pretas).

2. Geometria da vagina e do ânus — trazer do Blender para o Godot.
   - No GLB atual, os objetos vagina.001, asshole.001, inside.001, lips.001 e lips têm 0 faces no body.011 — essa geometria não está no Godot.
   - Procurar essa geometria nos 7 arquivos hibana_*.blend (hibana_base, hibana_amazon, hibana_ass, hibana_blow, hibana_boner, hibana_cum, hibana_ride). Verificar em cada arquivo se os objetos vagina.001, asshole.001, inside.001, lips.001, lips (ou equivalentes) têm faces.
   - Se a geometria existir em algum arquivo, trazê-la para o modelo base e incluí-la na exportação do GLB, com skinning correto (ligada ao rig, para acompanhar o corpo) e materiais corretos, para que apareça no Godot.
   - Se a geometria NÃO existir em nenhum arquivo, apenas reportar isso (não inventar nem criar geometria nova) — nesse caso as aberturas serão autoradas depois, no Godot.
   - Verificar no Godot headless que a geometria está presente no GLB importado (contar faces/vértices dos objetos correspondentes).

Verificação (headless, sem rodar suítes de teste):
- Importar o GLB no Godot e confirmar: olhos com íris visível (não pretos), branco do olho claro; geometria da vagina e do ânus presente (se encontrada no Blender) com contagem de faces.
- Confirmar que a forma do viewport continua correta (cintura, peito, pescoço, cabeça) e que o esqueleto continua com 927 ossos.
- Confirmar que a personagem continua carregando (o validador de personagem passa sem erros).

Entrega: commit na branch rose/hibana-integration e push para o GitHub. Não precisa empacotar ZIP.

Não mexer em mais nada: não tocar em Burnice, BUBUROSTO, nem em outras partes do jogo. Só os olhos e a geometria da vagina e do ânus, na Hibana.
