# Prompt — trazer a região inferior do corpo para o Godot como está (sem modelar no Blender)

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`. Envie para o mesmo chat que está fazendo o trabalho atual — um chat novo não tem os commits locais.)

---

Você é um desenvolvedor Godot / artista técnico 3D. Sua tarefa é trazer a região inferior do corpo para o Godot como está — sem modelar nada novo no Blender. Hoje as aberturas não aparecem nem no Blender nem no Godot, e elas serão autoradas no Godot (como morphs, no trabalho de contato/clipping) — não como geometria nova no Blender.

## Primeiro passo obrigatório

**Antes de começar: empurre (push) os seus commits locais pendentes (a melhoria interativa) — eles estão sobre o `cf68c9b`, então faça rebase sobre o `d39d7e2` antes de empurrar. Depois parta do HEAD mais recente da branch.** Clone o repositório `greenspyder/Blender`, checkout na branch `rose/buburosto-phase-2-2-refinement` no commit `d39d7e2` ("Document reference similarity targets for Phase 2") — é o HEAD atual da branch —, e **leia o arquivo `BURNICE_HANDOFF.md` na raiz do repo**. Leia também `docs/SIMILARITY.md` (os alvos de semelhança) e a auditoria completa em `phase-2-2/CLIPPING_AUDIT.md` no checkout local (ela mede o defeito abaixo). Depois instale as skills: leia `skills/README.md` e as skills em `skills/` (5 de Godot, 8 de Blender) — leia a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos das skills. Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`.

## O defeito

A região inferior do corpo é hoje uma superfície lisa, sem relevo — as aberturas não aparecem no modelo dentro do Blender nem no Godot. Os materiais da região estão mascarados (com zero vértices) e nunca chegam à exportação. A auditoria (`CLIPPING_AUDIT.md`) mediu que a peça cruza a pele fechada por 26–36 mm em todas as poses, porque não existe abertura — a peça entra por pele fechada em vez de entrar por uma abertura. A boca já está sendo tratada separadamente (abertura guiada pelo tamanho da peça); **esta tarefa é só a região inferior do corpo, não a boca.**

## O que fazer

1. **Abra o arquivo de origem no Blender** (`blender-models/burnice_base.blend`, via Git LFS) e inspecione a região inferior do corpo: a malha, os materiais mascarados e por que as aberturas não aparecem. Diagnóstico apenas — registre o que está mascarado/ausente e por quê.
2. **NÃO modele nada novo no Blender.** O arquivo de origem fica como está, sem modelagem nova na região inferior — sem criar fenda/abertura como geometria, sem relevo externo novo, sem desmascarar/remodelar os materiais da região. A fonte também não tem abertura modelada, e o precedente da outra personagem prova o caminho: as aberturas dela (`VaginaOpen`, 24,4 mm) são morphs do Godot, nunca foram modeladas no Blender.
3. **Traga o modelo para o Godot como está.** Se o modelo do jogo (`assets/burnice.glb`) estiver desatualizado, re-exporte com o exportador do projeto (`tools/export_burnice.py`, mapa de pais dos ossos em `tools/burnice_bone_parents.json`) e verifique que a região importa no Godot com 0 erros, como está. As aberturas da região inferior serão autoradas no Godot (como morphs, no trabalho de contato/clipping que já foi pedido separadamente) — a abertura precisa poder se deformar/abrir para acomodar a peça, guiada pelo tamanho da peça até o limite de capacidade, mas isso é trabalho do Godot, não deste prompt.
4. **Compare com os arquivos de cena do Blender** (`blender-models/`, Git LFS) — como a região é tratada nas cenas de origem — e com `docs/SIMILARITY.md` (§1 proporções, §6 toque e tecido mole). Compare só para confirmar o diagnóstico; não modele para a regra no Blender — a regra (abertura que se deforma à peça) é cumprida no Godot, via morphs.

## O que NÃO muda

- **Foque só na Burnice. Não toque na BUBUROSTO.** Ela fica intacta como referência e fallback. Nada dela é apagado, renomeado ou alterado.
- Preserve o rig, o esqueleto, os nomes dos ossos e o código. Não mude a pose de repouso nem a hierarquia `DEF` que o Godot já aceita.
- Active Body é a única autoridade motora do corpo. Não passe esse papel ao tecido, a um soft-body novo ou a um grip de apresentação.
- O arraste direto, a troca de pose (fade + recarregar), o `recenter()` e o `restore_preferences()` ficam intactos.

## Regras inegociáveis
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.** Corrija o defeito visível específico no código, meça, rode a regressão uma vez como rede de segurança.
- **Pergunta em aberto resolve pela opção que deixa o produto mais fiel à especificação** — não pergunte de novo a cada decisão.
- Commits pequenos, mensagem em inglês no imperativo, autor `ROSE <dev@local>` via variáveis de ambiente, sem `git config`. **Sem push sem decisão explícita do dono.** Os arquivos `.blend` vão por Git LFS (`blender-models/*.blend`), como os existentes.
- Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas temporárias. Um processo Godot por vez. Testes SceneTree: `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s res://tests/<suite>.gd`, sem `--quit-after`.
- Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`.

## Contexto útil
- Godot 4.7.2: `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` (se tiver acesso a essa pasta).
- O exportador congela a pose da viewport (não o repouso de edição) — é o que fez o corpo bater com a fonte. Mantenha isso.

## Entrega esperada
Relatório final com: o que estava mascarado/ausente e por quê (diagnóstico), o que foi re-exportado (se algo) e a confirmação de que nada foi modelado no Blender, commits (se houver), verificação headless (o modelo importa com 0 erros, a região aparece como está, a cena principal roda com 0 `SCRIPT ERROR`), ZIP (nome, tamanho e SHA-256), pendências e decisões para o dono. Trabalhe com implementador e verificador independentes — só reporte o que o verificador confirmou com as próprias sondas.
