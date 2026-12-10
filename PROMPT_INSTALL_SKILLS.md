# Prompt — instalar as skills de Godot e Blender

(Copie e cole para a IA. Prompt curto, só para instalar as skills — o prompt da tarefa em si já foi enviado antes.)

---

Antes de continuar a tarefa, instale as skills do projeto:

1. No repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`, leia o arquivo `skills/README.md` na raiz do repo.
2. Instale e passe a usar as skills listadas lá:
   - **Godot (5):** `godot-physics`, `godot-debugging`, `godot-gdscript-patterns`, `godot-code-review`, `godot-headless-workflow` — para o trabalho no Godot 4.7.2.
   - **Blender (8):** `blender-animation-rigging`, `blender-python-scripting`, `blender-modeling-modifiers`, `blender-shader-nodes`, `blender-scene-rendering`, `blender-physics-simulation`, `blender-geometry-nodes`, `blender-compositing-nodes` — para o trabalho nos arquivos `.blend` e na exportação GLB.
3. Cada skill é uma pasta em `skills/` com um `SKILL.md` e referências. Leia o `SKILL.md` da skill que cabe na tarefa antes de começar e siga o que ela diz.
4. Observações:
   - As skills de Blender miram o Blender 5.x; este projeto inspeciona os arquivos com o Blender 4.0.2 — a API `bpy` central vale, mas recursos só do 5.x podem não existir aqui.
   - As skills de Blender preferem o MCP oficial do Blender Lab, mas sem uma conexão MCP ativa, use o fallback de gerar scripts `bpy` executáveis (headless: `blender -b -P script.py`) — é assim que este projeto trabalha.
   - Um caminho como `~/workspace/rose-1.4.10/AGENTS.md` dentro de uma skill significa o `AGENTS.md` da raiz do repo. Leia-o e os documentos que ele ordena primeiro.
   - As regras da ROSE prevalecem sobre os guias genéricos das skills.
5. Confirme a instalação listando as 13 skills que você agora consegue usar e dizendo qual delas você vai usar para a tarefa atual.
