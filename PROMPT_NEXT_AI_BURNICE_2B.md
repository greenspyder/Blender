# Prompt — corrigir íris e enquadramento da câmera (Burnice, rodada 2 revisada)

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`.)

---

Você é um desenvolvedor Godot / artista técnico 3D. O modelo da personagem Burnice foi corrigido na rodada anterior (a pose da viewport foi assada no repouso de exportação — commit `a8bb0f0`), e o corpo agora bate com a fonte no Blender. Mas o teste no aparelho (Galaxy S25, ZIP `a8bb0f0`) encontrou **dois defeitos**. Sua tarefa é diagnosticar e corrigir os dois, **comparando com os arquivos de referência do Blender** (`blender-models/` no repo, via Git LFS).

## Primeiro passo obrigatório

Clone o repositório `greenspyder/Blender`, checkout na branch `rose/buburosto-phase-2-2-refinement` (HEAD `2402738`), e **leia o arquivo `BURNICE_HANDOFF.md` na raiz do repo**. Depois instale as skills: leia `skills/README.md` e as skills em `skills/` (5 de Godot, 8 de Blender) — leia a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos das skills.

## Os dois defeitos (teste no S25, ZIP `a8bb0f0`)

### 1. A íris sumiu de novo
Os olhos estão sem a íris novamente (só a marca vermelha, sem detalhe). Na rodada anterior, uma textura de íris autorada (`eye_bake`, 512², discos concêntricos) tinha sido aplicada no material dos olhos — mas a nova exportação (`a8bb0f0`, com o novo script `tools/export_burnice.py`) parece ter perdido ela. Diagnostique onde a textura se perdeu na cadeia de exportação: a textura está no `.blend`? Está no GLB novo (`assets/burnice.glb`)? Está no import do Godot? O material dos olhos no GLB é o Principled com a textura, ou voltou ao material procedural da fonte (que exporta como cor chapada)? Corrija para a íris aparecer no Godot como na fonte. **Referência:** no `burnice_base.blend`, os olhos têm íris detalhada (vermelho/laranja/dourado) — compare o render do Blender com o do Godot lado a lado.

### 2. O enquadramento da câmera está muito próximo em algumas poses
A câmera está muito próxima da personagem em algumas poses (o enquadramento corta o corpo). Diagnostique por pose: quais poses estão com o enquadramento apertado, e o que mudou — a pose da viewport assada no repouso alterou a altura/proporção da personagem (pelve y=0,999 agora), e o enquadramento por pose pode estar calibrado para o modelo antigo. Ajuste a distância/campo de visão por pose para a personagem ficar enquadrada como nas referências. **Referência:** os arquivos de cena do Blender mostram o enquadramento pretendido (distância da câmera à personagem em cada tipo de cena) — compare e ajuste até bater.

## Método: comparar com as referências
Para cada defeito, faça a comparação lado a lado: render da viewport/cena no Blender (arquivo de referência) vs render do Godot. Ajuste até os dois baterem. Os arquivos de referência estão em `blender-models/` (Git LFS): `burnice_base.blend` para a personagem (olhos, proporções) e os arquivos de cena (`burnice_blow.blend`, `burnice_ceasar.blend`, `burnice_lucy.blend`, `burnice_burnice.blend`, `yuri_backshots.blend`, `yuri_backshots_alt.blend`) para o enquadramento.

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
- A personagem é a Burnice (modelo do artista amplected). O exportador está em `tools/export_burnice.py` e o mapa de pais dos ossos em `tools/burnice_bone_parents.json` (commit `a8bb0f0`).
- O modelo exportado está em `assets/burnice.glb`. A textura de íris autorada é `eye_bake` (512²).
- Godot 4.7.2: `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` (se tiver acesso a essa pasta).

## Entrega esperada
Relatório final com: diagnóstico por defeito com evidência (incluindo a comparação lado a lado com as referências), commits, verificação headless, ZIP (nome, tamanho e SHA-256), pendências e decisões para o dono. Trabalhe com implementador e verificador independentes — só reporte o que o verificador confirmou com as próprias sondas.
