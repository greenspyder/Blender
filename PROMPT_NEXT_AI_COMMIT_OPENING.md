# Prompt — commitar as edições de contato/abertura, depois empacotar

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`. Envie para o mesmo chat que está fazendo o trabalho atual — um chat novo não tem os commits e as edições locais.)

---

Você é um desenvolvedor Godot / artista técnico 3D. Você tem edições locais ainda não commitadas (contato/abertura) que ficaram de fora do ZIP e do push. Sua tarefa agora é commitar essas edições, empurrar para o remoto e empacotar um novo ZIP com elas.

## O que fazer

1. **Veja o que está pendente.** Rode `git status` e `git diff` no seu checkout e liste as edições locais não commitadas (contato/abertura — o trabalho da boca abrindo guiada pelo tamanho da peça). Não inclua nada que não seja desse trabalho.
2. **Commite as edições.** Commits pequenos, mensagem em inglês no imperativo, autor `ROSE <dev@local>` via variáveis de ambiente, sem `git config`. Separe em commits lógicos se as edições cobrirem mais de um ponto. Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas temporárias.
3. **Traga o modelo para o Godot como está.** Não mude a região inferior do corpo no Blender — o arquivo de origem (`blender-models/burnice_base.blend`) fica como está, sem modelagem nova na região. Se o modelo do jogo (`assets/burnice.glb`) estiver desatualizado em relação às edições commitadas, re-exporte com o exportador do projeto (`tools/export_burnice.py`, mapa de pais dos ossos em `tools/burnice_bone_parents.json`) e verifique que o modelo importa no Godot com 0 erros. As aberturas da região inferior são autoradas no Godot (como morphs, no trabalho de contato/clipping que já foi pedido separadamente) — não como geometria nova no Blender.
4. **Empurre (push) tudo para o remoto**, branch `rose/buburosto-phase-2-2-refinement`. Se o remoto avançou desde a sua base, faça rebase sobre o HEAD mais recente antes de empurrar. **Foque só na Burnice** — não ajuste a outra personagem (BUBUROSTO); ela fica intacta como referência e fallback, nada dela é apagado, renomeado ou alterado.
5. **Empacote um novo ZIP** a partir do commit limpo, com `DynamicInteraction/package_integration.py` (só de uma árvore limpa, nunca de uma árvore suja). O ZIP tem de incluir as edições commitadas — verifique que o conteúdo dos scripts e do modelo bate com o HEAD empurrado.
6. **Verifique antes de entregar.** Rode os testes relevantes (`tests/s25_affordances_test.gd` e os testes de contato/posição que o trabalho toca) com `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s res://tests/<suite>.gd`, sem `--quit-after`. Não afrouxe nenhuma asserção para obter PASS.

## Primeiro passo (leitura obrigatória, antes de tudo)

Leia `BURNICE_HANDOFF.md` na raiz do repo, `docs/SIMILARITY.md` (os alvos de semelhança) e a auditoria completa em `phase-2-2/CLIPPING_AUDIT.md` no checkout local. Depois instale as skills: leia `skills/README.md` e as skills em `skills/` (5 de Godot, 8 de Blender) — leia a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos das skills. Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`. Parta do HEAD mais recente da branch (a última que você tem é `8a4f948`; se o remoto avançou, use a ponta dele).

## Regras inegociáveis
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.**
- **Sem push sem decisão explícita do dono** — exceto este push, que o dono já autorizou neste prompt.
- O exportador congela a pose da viewport (não o repouso de edição) — é o que fez o corpo bater com a fonte. Mantenha isso.
- Preserve o rig, o esqueleto, os nomes dos ossos e o código. Não mude a pose de repouso nem a hierarquia `DEF` que o Godot já aceita.
- Active Body é a única autoridade motora do corpo.

## Entrega esperada
Relatório final com: o que estava pendente e o que foi commitado, a confirmação de que o remoto está no novo HEAD, a verificação headless (o modelo importa com 0 erros, a cena principal roda com 0 `SCRIPT ERROR`), e o ZIP (nome, tamanho e SHA-256). Trabalhe com implementador e verificador independentes — só reporte o que o verificador confirmou com as próprias sondas.
