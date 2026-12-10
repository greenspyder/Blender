# Mensagem para o Claude — instalar as skills e resolver o acesso ao repositório e às ferramentas (Hibana)

Você aceitou a tarefa da Hibana, mas parou em dois bloqueios: (1) sem acesso ao repositório `greenspyder/Blender` (pedido negado como "acesso não autorizado") e (2) sem Blender nem Godot, sem poder instalar pacotes. Seguem as instruções para instalar as skills e os caminhos para resolver os dois bloqueios.

## 1. Instalar as skills

O projeto já usa 13 skills, e elas estão no próprio repositório em `skills/` (com `skills/README.md`). Assim que você tiver acesso ao repositório, leia `skills/README.md` e use as skills de lá — não é preciso instalar nada separado.

Se precisar instalar a partir da fonte (os dois repositórios são públicos, MIT, sem autenticação):
- **Godot (5 priorizadas):** `https://github.com/vl4dt/godot-skills` — copiar as pastas `godot-physics`, `godot-debugging`, `godot-gdscript-patterns`, `godot-code-review`, `godot-headless-workflow` (cada uma com seu `SKILL.md`).
- **Blender (8):** `https://github.com/ra100/blender-claude-plugin` — copiar as pastas `blender-animation-rigging`, `blender-python-scripting`, `blender-modeling-modifiers`, `blender-shader-nodes`, `blender-scene-rendering`, `blender-physics-simulation`, `blender-geometry-nodes`, `blender-compositing-nodes`.

Regras de uso (valem mais que os guias genéricos das skills):
- As regras da ROSE prevalecem sobre os guias genéricos.
- Os testes da ROSE são SceneTree, não gdUnit4.
- Empacotamento só via `DynamicInteraction/package_integration.py`, a partir de um commit limpo.
- Leia as skills antes de trabalhar e siga-as; o `AGENTS.md` da raiz do repositório tem as regras da casa (commits pequenos, inglês no imperativo, autor via variáveis de ambiente, não versionar `.godot`/`*.uid`).

## 2. Resolver o acesso ao repositório

O repositório `greenspyder/Blender` é privado e este ambiente não tem credencial nenhuma — por isso o pedido foi negado. Não contorne o bloqueio. Os caminhos:

- **Recomendado — rodar onde o repositório já está (resolve acesso + ferramentas de uma vez):** abrir o Claude Code no computador do Lucas, dentro da pasta onde o repositório já está clonado (o checkout principal fica em `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/` e o worktree da integração em `~/workspace/rose-1.4.10/phase-2-1-2/proj-burnice/`, branch `rose/burnice-integration`). Lá o git já usa as credenciais locais, os arquivos da Hibana já estão no LFS e o Blender e o Godot já estão instalados. Depois de abrir lá, fazer `git lfs pull` para baixar os 7 arquivos `.blend` da Hibana (commit `c04c981`, branch `rose/burnice-integration`).
- **Alternativa — token do GitHub:** o Lucas cria um Personal Access Token (clássico, com escopo `repo`) em `github.com/settings/tokens` e configura o git para usá-lo. Não peça o token em texto puro no chat se houver um método seguro no seu ambiente para recebê-lo. Este caminho é mais trabalhoso e envolve uma credencial — só usar se o caminho local não for possível.
- **Não fazer:** não tente contornar o bloqueio de acesso, não invente outra forma de baixar o repositório.

## 3. Resolver as ferramentas (Blender e Godot)

Versões necessárias: **Blender 4.5.3 LTS** (ou 4.0.2+, que serve para inspecionar) e **Godot 4.7.2** (binário Linux x86_64).

- **Recomendado — rodar onde já estão instalados:** no computador do Lucas o Blender e o Godot já estão instalados (o Godot 4.7.2 está em `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`). Este é o mesmo caminho que resolve o acesso ao repositório (item 2).
- **Alternativa — liberar a instalação e abrir um chat novo:** liberar a instalação de pacotes nas configurações de rede e abrir um chat novo (a mudança de rede costuma valer só para um chat novo). Depois baixar os binários portáteis — Blender em `https://www.blender.org/download/` e Godot 4.7.2 em `https://godotengine.org/download/` (Linux x86_64, só descompactar e rodar, sem instalar). O `git` e o `git-lfs` (3.8.1) já estão neste ambiente.
- **Não fazer:** não tente instalar pacotes com a instalação bloqueada; não prossiga sem o Blender e o Godot, porque sem eles não dá para abrir os `.blend`, exportar o GLB nem conferir se o `main.tscn` abre sem erros.

## 4. Qual caminho seguir (ordem de preferência)

1. **Rodar o Claude Code no computador do Lucas, com a pasta do repositório adicionada** — resolve acesso, LFS, Blender e Godot de uma vez, sem chat novo e sem compartilhar token.
2. **Liberar a instalação nas configurações de rede + abrir um chat novo** — baixar Blender e Godot portáteis e pedir o acesso ao repositório novamente.
3. **Enviar os arquivos aqui** (os `.blend` da Hibana, `tools/export_burnice.py`, `BURNICE_HANDOFF.md`) — só como último recurso: dá para inspecionar os modelos e adiantar o script de exportação, o mapeamento do rig e o `HIBANA_HANDOFF.md`, mas **não dá para medir nada nem verificar o jogo de verdade** (sem Blender/Godot). Se for por este caminho, deixe claro no relatório o que foi verificado e o que ficou sem verificação.

## 5. Depois de resolver — retomar a tarefa

Com o repositório acessível e o Blender + Godot disponíveis, retomar o `PROMPT_NEXT_AI_HIBANA_INTEGRATION.md` do início (etapas 1 a 4): inspecionar os arquivos da Hibana, integrar no jogo, verificação básica, empacotar o ZIP. As regras continuam as mesmas: **foque só na Hibana** (não ajuste a Burnice, que está depreciada, nem a BUBUROSTO), linguagem neutra, não rode as suítes de testes, commits pequenos em inglês no imperativo, **sem push** — o dono decide.
