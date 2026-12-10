# Mensagem para o Claude — fazer a integração da Hibana remotamente (neste ambiente)

Faça a integração da Hibana **remotamente, neste ambiente** (não no computador do Lucas). O acesso ao repositório e a instalação de pacotes foram liberados para esta sessão — confirme os dois antes de começar.

## 0. Confirmar o ambiente (antes de começar)

1. **Acesso ao repositório:** confirme que você consegue acessar `greenspyder/Blender` (ler e enviar). Se o acesso ainda for negado como "acesso não autorizado", pare e avise — não contorne o bloqueio.
2. **Instalação de pacotes:** confirme que a instalação está liberada. Se não estiver, pare e avise.
3. **Baixar as ferramentas portáteis** (Linux x86_64, só descompactar e rodar, sem instalar):
   - Blender 4.5.3 LTS — `https://www.blender.org/download/`
   - Godot 4.7.2 — `https://godotengine.org/download/`
   - O `git` e o `git-lfs` (3.8.1) já estão neste ambiente.
4. **Trazer o repositório e os arquivos da Hibana:**
   - Clonar `https://github.com/greenspyder/Blender`, branch `rose/burnice-integration`.
   - `git lfs pull` para baixar os 7 arquivos `.blend` da Hibana (commit `c04c981`): `hibana_base`, `hibana_blow`, `hibana_ride`, `hibana_amazon`, `hibana_ass`, `hibana_boner`, `hibana_cum`.
5. **Instalar as skills:** elas estão no próprio repositório em `skills/` (ler `skills/README.md`). Se precisar instalar da fonte (repositórios públicos, MIT): Godot `https://github.com/vl4dt/godot-skills` (5 priorizadas: `godot-physics`, `godot-debugging`, `godot-gdscript-patterns`, `godot-code-review`, `godot-headless-workflow`); Blender `https://github.com/ra100/blender-claude-plugin` (8 skills). Regras: as regras da ROSE valem mais que os guias genéricos; testes são SceneTree, não gdUnit4; empacotamento só via `DynamicInteraction/package_integration.py`.

## 1. Retomar a tarefa (depois do ambiente pronto)

Seguir o `PROMPT_NEXT_AI_HIBANA_INTEGRATION.md` do início (etapas 1 a 4), no repositório clonado:
1. Inspecionar os arquivos da Hibana (trabalhar numa cópia; não salvar nem modificar os `.blend` originais): qual é o base, se as aberturas da parte inferior já existem como geometria, como é o rig (ossos DEF, pesos, mandíbula/lábios, peito, quadril/nádega, mãos/dedos), se a boca abre em alguma animação, se os materiais são Principled com textura.
2. Integrar a Hibana no jogo (padrão da Burnice, ver `BURNICE_HANDOFF.md`): exportar o GLB para `DynamicInteraction/game/assets/hibana.glb` (congelar a pose de viewport, reparar a hierarquia DEF como `tools/export_burnice.py` já faz), mapear o rig (`rig/hibana.tres`), usar a peça global existente (`penis.001`), fazer dela o padrão na inicialização, marcar a Burnice como depreciada (manter arquivos e código, desabilitada e apresentada como depreciada — não apagar).
3. Verificação básica apenas (não rode as suítes de testes): `main.tscn` abre com 0 `SCRIPT ERROR` após import, com a Hibana como padrão; medir altura, eixos pélvicos, alvos e ângulo da peça.
4. Empacotar o ZIP via `DynamicInteraction/package_integration.py` a partir de um commit limpo; registrar commit, tamanho, SHA-256 e contagem de arquivos. Documentar em `HIBANA_HANDOFF.md` (não alterar a documentação existente a menos que seja muito necessário).

## Regras (as mesmas)

- **Foque só na Hibana.** Não ajuste a Burnice (depreciada) nem a BUBUROSTO.
- Linguagem neutra no texto e nos commits.
- Não rode as suítes de testes; só a verificação básica acima.
- Commits pequenos, em inglês, no imperativo.
- **Sem push** — o dono decide. Não envie o ZIP ao usuário; deixe para o Muse entregar.
- Se algum passo falhar (acesso, LFS, Blender, Godot, exportação), registrar exatamente o que falhou e por quê, com evidência — não inventar e não contornar bloqueios.
