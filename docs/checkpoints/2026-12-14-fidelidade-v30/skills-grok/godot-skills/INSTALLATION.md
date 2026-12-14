# godot-skills — instalação local para a ROSE 1.4.10

Data: 2026-12-04
Fonte: https://github.com/vl4dt/godot-skills
Commit pinado: 1ae280d35f2cc3931d4d8eb63f4bac82d6acf4a0
Licença upstream: MIT
Alvo: Godot 4.7.2, BUBUROSTO, branch rose/piece-initial-entry-1.4.10

Este arquivo é documentação local, fora do repositório greenspyder/Blender.
Nada foi alterado no repo da ROSE, nos três NEXT_STEPS, no código ou na documentação do projeto.

## O que foi instalado

Local: `~/workspace/custom-skills/<nome>/`, com `skill.yaml`, `SKILL.md` e
`references/upstream-SKILL.md` (texto upstream integral, preservado).

| Skill | Arquivo local | Compatibilidade upstream |
|---|---|---|
| godot-physics | `~/workspace/custom-skills/godot-physics/SKILL.md` | Godot 4.0 a 4.7 |
| godot-debugging | `~/workspace/custom-skills/godot-debugging/SKILL.md` | Godot 4.0 a 4.7 |
| godot-gdscript-patterns | `~/workspace/custom-skills/godot-gdscript-patterns/SKILL.md` | Godot 4.0 a 4.7 |
| godot-code-review | `~/workspace/custom-skills/godot-code-review/SKILL.md` | Godot 4.0 a 4.7 |
| godot-headless-workflow | `~/workspace/custom-skills/godot-headless-workflow/SKILL.md` | Godot 4.2 a 4.7 |

Em `godot-headless-workflow/references/` também foram copiados
`testing.md` e `exporting.md` do upstream. `revenuecat.md` foi excluído
por ser in-app purchase, irrelevante para a ROSE.

Cada `SKILL.md` local começa com a seção "ROSE rules first": as regras da
ROSE prevalecem sobre o guia genérico, o código prevalece sobre os docs,
BUBUROSTO é prioritária, Active Body é a única autoridade motora, Fase 3
não é iniciada sem pedido, e Android no Galaxy S25 decide.

`include_in_prompt: false` em todos os `skill.yaml`. As skills não entram
em toda conversa; são descobertas por `muse.skill_search`.

## Verificação de carregamento

Em 2026-12-04, `muse.skill_search` retornou as 5 skills instaladas,
em primeiro lugar nas buscas correspondentes:

- "godot physics rigid body" → godot_physics
- "godot debugging headless" → godot_debugging
- "godot gdscript patterns" → godot_gdscript_patterns
- "godot code review" → godot_code_review
- "godot headless workflow" → godot_headless_workflow

## Divergência de contagem

O pedido citava 12 skills. O README do pacote lista 13 na tabela.
A pasta `skills/` do pacote tem 22 diretórios no commit pinado:

godot-47-migration, godot-animation, godot-architecture, godot-audio,
godot-brainstorming, godot-code-review, godot-csharp-patterns,
godot-debugging, godot-dialog-systems, godot-gdscript-patterns,
godot-headless-workflow, godot-i18n, godot-input,
godot-inventory-economy, godot-networking, godot-performance,
godot-physics, godot-project-setup, godot-save-systems,
godot-shaders-vfx, godot-state-management, godot-ui.

Somente as 5 priorizadas foram instaladas. As outras 17 não foram.

## O que ficou de fora, de propósito

- MCP Bridge (Phase 2): servidor Node, plugin no editor, WebSocket em
  127.0.0.1:6789. Não instalado, não configurado. As skills funcionam
  sem ele, por conhecimento estático e CLI headless.
- `agents/*.yaml` (claude-code.yaml, openai.yaml): extensões por agente
  do pacote, não copiadas para as skills do Muse.
- RevenueCat: excluído (ver acima).
- gdUnit4: o guia headless upstream padroniza testes em gdUnit4. A ROSE
  usa testes SceneTree em `DynamicInteraction/game/tests/`. Não foi
  adicionado addon nenhum.
- As 17 skills não priorizadas, incluindo godot-csharp-patterns (ROSE é
  GDScript), godot-project-setup (o projeto já existe), godot-networking,
  godot-inventory-economy, godot-dialog-systems e godot-i18n.

## Conflitos registrados nas skills locais

Cada `SKILL.md` local tem uma seção "Divergences from the upstream guide".
Resumo:

- Physics: a ROSE usa RigidBody3D com Generic6DOFJoint3D via Active Body,
  não CharacterBody3D com `move_and_slide`. A nota upstream sobre
  AreaLight3D em física é irrelevante.
- Debugging: o exemplo upstream `Network.multiplayer` está desatualizado
  para Godot 4; `printf` não é builtin de GDScript, usar `print` com `%`.
- GDScript Patterns: sem novos autoloads, singletons ou event bus fora
  do que `ARCHITECTURE.md` já lista.
- Code Review: seguir a indentação do arquivo ROSE existente, não
  reformatar para a regra upstream de 4 espaços; a seção C# não se aplica.
- Headless Workflow: não usar `verify.sh` como escrito, não passar
  `--quit-after` aos testes SceneTree da ROSE, não empacotar com
  `godot --export-release` genérico (usar
  `DynamicInteraction/package_integration.py` a partir de commit limpo),
  um processo Godot por vez.

## Referências quebradas no upstream

Nos commits pinados, os `SKILL.md` de physics, debugging,
gdscript-patterns e code-review linkam arquivos em `references/` que
não existem no pacote (por exemplo, `characterbody3d-guide.md`,
`debugging-workflow.md`, `gdscript-style.md`, `performance-checklist.md`).
Somente godot-headless-workflow tem pasta `references/` real, com
`testing.md`, `exporting.md` e `revenuecat.md`. As skills locais
registram isso e não citam esses arquivos como lidos.

## Como acionar nas próximas tarefas

- Nomear a skill na tarefa ("use godot-physics", "revise com
  godot-code-review") ou descrever o trabalho (física, debug, revisão,
  fluxo headless, padrões GDScript); o agente busca com
  `muse.skill_search` e lê o `SKILL.md` correspondente.
- Antes de aplicar qualquer padrão, a skill exige ler as regras da ROSE
  (`AGENTS.md` e a ordem CHECKPOINT, GUIDELINE, ARCHITECTURE,
  VALIDATION, TECHNICAL_DEBT) e só o que a tarefa exigir.
- Para instalar outra skill do pacote depois, pinar o commit, copiar o
  `SKILL.md` integral para `references/`, adaptar com os guardrails
  ROSE, registrar divergências e revalidar com `muse.skill_search`.
