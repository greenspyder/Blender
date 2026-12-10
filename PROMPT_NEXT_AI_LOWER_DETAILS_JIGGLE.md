# Prompt — detalhes da malha no Godot e movimento secundário do tecido

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`. Envie para o mesmo chat que está fazendo o trabalho atual — um chat novo não tem os commits locais.)

---

Você é um desenvolvedor Godot / artista técnico 3D. Sua tarefa tem dois pontos, nesta ordem.

## Primeiro passo obrigatório

**Antes de começar: o push está bloqueado no momento (o GitHub recusou o token, `401 Bad credentials`) — commite localmente e empacote o ZIP; o push acontece quando o login voltar. Não tente outro token nem outro caminho de autenticação.** Clone o repositório `greenspyder/Blender`, checkout na branch `rose/buburosto-phase-2-2-refinement` no HEAD mais recente que você tem (`8a4f948`; se o remoto avançou, use a ponta dele), e **leia o arquivo `BURNICE_HANDOFF.md` na raiz do repo**. Leia também `docs/SIMILARITY.md` (§1 proporções, §6 toque e tecido mole — a referência do movimento do tecido) e a auditoria em `phase-2-2/CLIPPING_AUDIT.md` no checkout local. Depois instale as skills: leia `skills/README.md` e as skills em `skills/` (5 de Godot, 8 de Blender) — leia a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos das skills. Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`.

## Ponto 1 — todos os detalhes da malha no Godot

A malha da personagem perde detalhes no caminho do Blender para o Godot: alguns materiais estão mascarados (com zero vértices) e nunca chegam à exportação, e certas regiões da malha aparecem como uma superfície lisa, sem relevo, no Godot.

1. **Verifique o que chega ao Godot.** Compare a malha da personagem no Blender (`blender-models/burnice_base.blend`, via Git LFS) com o modelo do jogo (`assets/burnice.glb`): geometria, materiais e detalhes visíveis, região por região. Liste o que existe no Blender e falta no Godot.
2. **Faça todos os detalhes chegarem ao Godot.** Corrija/desmascare os materiais para eles exportarem, e garanta que a geometria e os detalhes visíveis de cada região estejam no modelo do jogo. Não mude a forma do corpo no Blender — o arquivo de origem fica como está; o trabalho é fazer a exportação preservar o que já existe.
3. **Meça.** Registre, antes e depois: contagem de vértices por região no Godot, quais materiais estão presentes no modelo do jogo, e quais detalhes visíveis aparecem. Não afirme que um detalhe está no Godot sem medir.

## Ponto 2 — o movimento secundário do tecido no Godot

A personagem no Blender tem movimento secundário do tecido mole — a malha do torso e do quadril se deforma e balança acompanhando o movimento do esqueleto, com uma frequência e um atraso próprios. Esse movimento secundário tem de funcionar também no Godot.

1. **Observe o movimento no Blender.** Nos arquivos de cena (`blender-models/`, Git LFS), observe como o tecido do torso e do quadril se move com o esqueleto: a frequência do balanço, o atraso (lag) em relação ao corpo, e o quanto ele se estica/comprime. A referência de comportamento está em `docs/SIMILARITY.md` §6 (balanço ~1,75 Hz; tecido justo segue o corpo com lag zero; só o elemento solto balança como pêndulo).
2. **Reproduza o movimento no Godot.** Use os morphs de tecido que já existem — guiados pelo movimento do esqueleto (o ciclo), com a frequência e o lag medidos no Blender. Não crie um solver novo, não passe o papel de motor para o tecido, e não escreva em ossos. Active Body é a única autoridade motora do corpo. O tecido só segue o corpo; ele não move o corpo.
3. **Meça.** Registre a frequência do balanço no Godot, o lag em relação ao corpo, e compare com o medido no Blender. Não afirme que o movimento bate sem medir.

## O que NÃO muda

- **Não toque na outra personagem (BUBUROSTO).** Ela fica intacta como referência e fallback. Nada dela é apagado, renomeado ou alterado.
- Não mude a forma do corpo no Blender (o arquivo de origem fica como está). Não mude a pose de repouso nem a hierarquia `DEF` que o Godot já aceita.
- Active Body é a única autoridade motora do corpo. Não passe esse papel ao tecido, a um soft-body novo ou a um grip de apresentação.
- O arraste direto, a troca de pose (fade + recarregar), as affordances, o `recenter()` e o `restore_preferences()` ficam intactos.

## Regras inegociáveis
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.**
- **Foque só na Burnice.**
- Commits pequenos, mensagem em inglês no imperativo, autor `ROSE <dev@local>` via variáveis de ambiente, sem `git config`. **Sem push sem decisão explícita do dono** — e o push está bloqueado agora (`401 Bad credentials`); commite localmente e empacote o ZIP.
- Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas temporárias. Um processo Godot por vez.
- Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`.

## Verificação (não rode os testes)

**Não rode as suítes de testes.** A verificação dos testes é feita por aqui, não por você. O seu trabalho é entregar o código e o modelo corretos. Antes de entregar, faça só a checagem básica: o modelo importa no Godot com 0 erros e a cena principal abre (sem rodar as suítes). Liste o que você mudou e como medir o resultado — a verificação completa (testes, medidas, S25) é feita por aqui.

## Entrega esperada
Relatório final com: o que faltava no Godot e o que foi corrigido (Ponto 1 — com medidas antes/depois), o movimento do tecido medido no Blender e reproduzido no Godot (Ponto 2 — frequência, lag, comparação), commits locais (o push está bloqueado), e o ZIP (nome, tamanho e SHA-256) empacotado com `DynamicInteraction/package_integration.py` a partir de um commit limpo. Trabalhe com implementador e verificador independentes — só reporte o que o verificador confirmou com as próprias sondas.
