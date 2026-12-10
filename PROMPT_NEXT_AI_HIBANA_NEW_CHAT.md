# Prompt — Integração da Hibana como personagem principal (chat novo, trabalho remoto)

**Contexto:** ROSE 1.4.10, Godot 4.7.2, repositório `greenspyder/Blender`. Este é um chat novo; não há contexto anterior — siga este prompt do início.

**Decisão do dono:** a Hibana é a nova personagem principal. A Burnice passa a ser **depreciada** (manter os arquivos e o código dela, marcados como depreciados — não apagar). A Hibana é um modelo mais atualizado: já possui as aberturas da parte inferior modeladas e provavelmente um rig muito superior.

**Arquivos da Hibana (já no repositório):** branch `rose/burnice-integration`, commit `c04c981` ("hibana"), 7 arquivos `.blend` via Git LFS (somam ~1,87 GB; o base sozinho tem 160 MB):
- `blender-models/hibana_base.blend` (modelo base — ponto de partida da integração)
- `blender-models/hibana_blow.blend`
- `blender-models/hibana_ride.blend`
- `blender-models/hibana_amazon.blend`
- `blender-models/hibana_ass.blend`
- `blender-models/hibana_boner.blend`
- `blender-models/hibana_cum.blend`

## Passo 0 — Confirmar o ambiente (antes de começar)

O acesso ao repositório, o LFS e os downloads foram liberados para esta sessão. Confirme cada item; se algum falhar, pare e avise exatamente o que falhou — não contorne bloqueios e não comece a integração.

1. **Acesso ao repositório:** confirme que você consegue ler `greenspyder/Blender` (e enviar, se precisar). Se o acesso for negado, pare e avise.
2. **Ferramentas:** este ambiente precisa de Blender e Godot. Baixar os binários portáteis (Linux x86_64, só descompactar e rodar, sem instalar):
   - Blender 4.5.3 LTS — `https://www.blender.org/download/` (host `blender.org` liberado)
   - Godot 4.7.2 — `https://godotengine.org/download/` (releases no GitHub, host `github.com` liberado)
   - O `git` e o `git-lfs` (3.8.1) já estão neste ambiente.
3. **Trazer o repositório e os arquivos da Hibana:**
   - Clonar `https://github.com/greenspyder/Blender`, branch `rose/burnice-integration` (o último commit é `c04c981`).
   - `git lfs pull` para baixar os 7 arquivos `.blend` da Hibana. Confirmar que eles vieram com o conteúdo (não só os ponteiros de 134 bytes).
4. **Instalar as skills:** elas estão no próprio repositório em `skills/` (ler `skills/README.md`). Se precisar instalar da fonte (repositórios públicos, MIT): Godot `https://github.com/vl4dt/godot-skills` (5 priorizadas: `godot-physics`, `godot-debugging`, `godot-gdscript-patterns`, `godot-code-review`, `godot-headless-workflow`); Blender `https://github.com/ra100/blender-claude-plugin` (8 skills). Regras: as regras da ROSE valem mais que os guias genéricos; testes são SceneTree, não gdUnit4; empacotamento só via `DynamicInteraction/package_integration.py`. Ler o `AGENTS.md` da raiz do repositório antes de editar (commits pequenos, inglês no imperativo, autor via variáveis de ambiente, não versionar `.godot`/`*.uid`).

## Passo 1 — Inspecionar os arquivos da Hibana

Trabalhar numa cópia; não salvar nem modificar os `.blend` originais.

- Qual arquivo é o modelo base completo (corpo, rig, materiais)? Confirmar que é `hibana_base.blend` ou indicar outro.
- As aberturas da parte inferior já existem como geometria no modelo base? Medir (faces, posição).
- O rig: quantos ossos, ossos DEF, pesos de skinning (em especial: mandíbula/lábios, peito, quadril/nádega, mãos/dedos). O rig é superior ao da Burnice? Em quê (medir, não assumir)?
- A boca abre em alguma animação? (A Burnice não abre em nenhuma das 129 ações — verificar se a Hibana é diferente.)
- Materiais: são Principled BSDF com textura (exportam com cor) ou procedurais (exportam branco, como a Burnice na primeira rodada)?

## Passo 2 — Integrar a Hibana no jogo

Seguir o padrão da integração da Burnice, documentado no `BURNICE_HANDOFF.md` e nos commits de integração.

- Exportar o GLB da Hibana para `DynamicInteraction/game/assets/hibana.glb` (congelar a pose de viewport, não a de repouso de edição; reparar a hierarquia DEF como `tools/export_burnice.py` já faz; Principled + textura).
- Mapear o rig (`rig/hibana.tres`, papéis DEF; canais faciais por osso).
- Usar a peça global existente (`penis.001`, `penis_burnice.glb`) com a Hibana — não criar outra peça. O seletor de tamanho da peça continua depreciado.
- Fazer da Hibana o padrão na inicialização (o jogo abre com ela).
- Marcar a Burnice como depreciada: manter os arquivos e o código, mas desabilitar e apresentar como depreciada (mesmo padrão usado para `chair_lean` e Surface — não apagar). O catálogo de personagens mantém a Burnice listada como depreciada.
- Não mexer na BUBUROSTO. **Foque só na Hibana.**

## Passo 3 — Verificação básica apenas

Não rode as suítes de testes; elas são rodadas por aqui.

- `main.tscn` abre com 0 `SCRIPT ERROR` após import, com a Hibana como padrão.
- Medir e registrar: altura da personagem, eixos pélvicos, posição dos alvos (boca, peito, quadril), ângulo da peça nas poses de engajamento.

## Passo 4 — Empacotar e documentar

- Gerar o ZIP candidato via `DynamicInteraction/package_integration.py` a partir de um commit limpo. Registrar commit, tamanho, SHA-256 e contagem de arquivos.
- Documentar em `HIBANA_HANDOFF.md` na raiz do repositório: o que foi feito, o que foi medido (rig, aberturas, boca, materiais) e o que ficou pendente. Não remover nem alterar a documentação existente (`SIMILARITY.md`, `CONTROL_INTERFACE_DESIGN.md`, `AFFORDANCES.md`, `BURNICE_HANDOFF.md`, etc.) a menos que seja muito necessário; se for, explicar o porquê no relatório.

## Regras

- **Foque só na Hibana.** Não ajuste a Burnice (ela está depreciada) nem a BUBUROSTO.
- Linguagem neutra no texto e nos commits.
- Não rode as suítes de testes; só a verificação básica acima.
- Commits pequenos, em inglês, no imperativo.
- **Sem push** — o dono decide. Não envie o ZIP ao usuário; deixe para o Muse entregar.
- Se algum arquivo `.blend` não abrir, o LFS falhar ou alguma ferramenta não estiver disponível, registrar exatamente o que falhou e por quê, com evidência — não inventar e não contornar bloqueios.
