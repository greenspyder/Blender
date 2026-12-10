# Prompt — fix a 3D character model that doesn't match its Blender source (Godot 4.7.2)

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`.)

---

Você é um desenvolvedor Godot / artista técnico 3D. Um modelo de personagem exportado do Blender para o Godot via GLB ficou distorcido no Godot: as proporções do corpo (peito, tronco, pescoço e parte inferior do corpo) não batem com a fonte no Blender. Sua tarefa é descobrir por quê e corrigir a exportação/importação para o modelo no Godot ficar exatamente igual ao do Blender.

## Primeiro passo obrigatório

Clone o repositório `greenspyder/Blender`, checkout na branch `rose/buburosto-phase-2-2-refinement` (HEAD `7fce35b`), e **leia o arquivo `BURNICE_HANDOFF.md` na raiz do repo**. Ele tem o estado do projeto: o que foi feito, os diagnósticos anteriores e a tarefa. **Depois instale as skills: leia `skills/README.md` na raiz do repo e as 13 skills em `skills/` — 5 de Godot (`godot-physics`, `godot-debugging`, `godot-gdscript-patterns`, `godot-code-review`, `godot-headless-workflow`) e 8 de Blender (`blender-animation-rigging`, `blender-python-scripting`, `blender-modeling-modifiers`, `blender-shader-nodes`, `blender-scene-rendering`, `blender-physics-simulation`, `blender-geometry-nodes`, `blender-compositing-nodes`) — leia a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos das skills.**

## O problema central (fato verificado pelo dono)

O dono (Lucas) abriu o `blender-models/burnice_base.blend` no Blender e confirmou: **o modelo está correto e detalhado no Blender. No Godot, o mesmo modelo ficou distorcido.** No teste no aparelho (Galaxy S25, ZIP `6a23a24`), **peito, tronco, pescoço e parte inferior do corpo continuam errados**.

Um relatório anterior afirmava que tronco/pernas/peito são fiéis à fonte e que corrigir seria "decisão de design". **Isso está REFUTADO pela inspeção direta do dono. Não confie nessa conclusão.** A investigação recomeça do zero a partir da inspeção dele.

## Sua tarefa, em ordem

1. **Diagnosticar POR QUE o modelo no Godot está errado.** Compare a fonte (`blender-models/burnice_base.blend`, corpo `body.011`, rig `rig.002`) com o modelo no Godot (`assets/burnice.glb`, em jogo). Investigue com medição: exportação GLB (modificadores, escala, armature, pose de exportação), importação no Godot, esqueleto e poses de repouso dos ossos, alvos do pose solver, segmentos e raios do Active Body (`rig/active/burnice_muscles.tres`), materiais e iluminação. Foco: peito, tronco, pescoço e parte inferior do corpo. Entregue a(s) causa(s) medida(s) com evidência (números + renders lado a lado do modelo sem vestimenta — Blender vs Godot — para a forma do corpo ficar visível). Se alguma causa for limitação real de importação, reporte o quê e por quê, com evidência. Não afirme paridade sem o render lado a lado.
2. **Corrigir as causas diagnosticadas** na árvore mergeada. O modelo da personagem é o foco — é o que o dono vai julgar no aparelho.
3. **Verificar e empacotar.** Verificação headless + novo ZIP a partir de um commit limpo via `DynamicInteraction/package_integration.py`. Verifique extração, import e cena principal (0 `SCRIPT ERROR`).

**Fora de escopo desta tarefa:** refatoração e qualquer merge. Isso fica para depois — agora é só o modelo.

## Regras inegociáveis

- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.** Corrija o defeito visível específico no código, meça, rode a regressão uma vez como rede de segurança.
- **Pergunta em aberto resolve pela opção que deixa o modelo no Godot mais fiel à fonte no Blender** — não pergunte de novo a cada decisão.
- **Não toque na BUBUROSTO.** Ela fica intacta como referência e fallback. Nada dela é apagado, renomeado ou alterado.
- **Active Body é a única autoridade motora do corpo.** Não passe esse papel ao tecido, a um soft-body novo ou a um grip de apresentação.
- Commits pequenos, mensagem em inglês no imperativo, autor `ROSE <dev@local>` via variáveis de ambiente, sem `git config`. **Sem push sem decisão explícita do dono.**
- Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas temporárias. Um processo Godot por vez. Testes SceneTree: `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s res://tests/<suite>.gd`, sem `--quit-after`.
- Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`.

## Contexto útil

- A personagem é a Burnice (modelo do artista amplected, arquivo `burnice_base.blend`). A fonte `.blend` está em `blender-models/` (Git LFS, 8 arquivos). **Para ver a personagem no Blender, abra `blender-models/burnice_base.blend`.**
- O modelo exportado está em `assets/burnice.glb` (918 ossos, 11 malhas com skinning). O rig mapeado está em `rig/burnice.tres` e `rig/active/burnice_muscles.tres`.
- Diagnósticos anteriores (detalhe no `BURNICE_HANDOFF.md`): olhos (textura de íris autorada), pele (luzes do laboratório estavam 2–3,3× o albedo), cabelo (re-esquinhado para cabeça/pescoço), escala (armature 1,0205 aplicada às juntas), toon shader (limitação real — `SHADERTORGB` não tem equivalente em glTF, trabalho pós-R7).
- Decisões pendentes para o dono (não decida sozinho): correção do `rest()` da BUBUROSTO (cabeça dela em idle a +37° para trás); split do pescoço efetivo 30/60/10 vs documentado 30/30/40 (correção de 1 linha); detalhe de superfície da parte inferior do corpo (ausente na fonte).
- Godot 4.7.2: `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` (se tiver acesso a essa pasta).

## Entrega esperada

Relatório final com: diagnóstico por defeito com evidência, commits, verificação headless, ZIP (nome, tamanho e SHA-256), pendências e decisões para o dono. Trabalhe com implementador e verificador independentes — só reporte o que o verificador confirmou com as próprias sondas.
