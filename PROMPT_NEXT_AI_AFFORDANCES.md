# Prompt — implementar as affordances (opções de interação sobre a cena)

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`.)

---

Você é um desenvolvedor Godot / artista técnico 3D. Sua tarefa é implementar as affordances — as opções de interação com opacidade baixa sobre a cena — seguindo a especificação completa em `docs/AFFORDANCES.md` no repositório.

## Primeiro passo obrigatório

Clone o repositório `greenspyder/Blender`, checkout na branch `rose/buburosto-phase-2-2-refinement` no commit `3de8d8472abefdcbd5024bbe4b4556d834ffab92` ("Replace affordances forms F3 and F5") — é o HEAD atual da branch, com a documentação das affordances atualizada —, e **leia o arquivo `docs/AFFORDANCES.md` na raiz do repo** — ele é a especificação completa da tarefa, com 9 seções. Depois instale as skills: leia `skills/README.md` e as skills em `skills/` (5 de Godot, 8 de Blender) — leia a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos das skills. Leia também `BURNICE_HANDOFF.md` na raiz do repo para o contexto do projeto.

## O que são as affordances

Ícones com opacidade baixa, em quadrados sobre a parte do corpo que usam, mostrando as formas de interação disponíveis naquela pose. Um olho no canto superior direito liga e desliga a visualização (olho aberto mostra, fechado esconde; com a visualização desligada, o grab direto continua funcionando igual). Escolher uma opção esconde as outras opções e trava as mãos na forma definida, até soltar ou trocar.

Em **todas** as interações, ao escolher uma opção, aparece uma linha (ou indicador visual) mostrando até onde as mãos/a peça podem se mover e a instrução daquela interação. O documento dá 5 exemplos completos (quadril com duas mãos sincronizadas; peito com duas mãos juntando ao centro, linha branca vertical; segurar a cabeça; peça com linha de avanço/recuo; abrir os lados do quadril).

## O que implementar (seguir `docs/AFFORDANCES.md`)

1. **Interface** — ícones de opacidade baixa em quadrados 44×44 sobre a parte do corpo; o botão do olho no canto superior direito, ao lado do botão `center` existente.
2. **Comportamento** — escolher uma opção esconde as outras e trava as mãos na forma definida até soltar/trocar.
3. **Linha de limite + instrução** — em todas as interações, como regra geral (§4 do documento).
4. **Formas oferecidas** — F1–F5 por pose: F1 quadril duas mãos, F2 peito duas mãos, F3 segurar cabeça, F4 peça avanço/recuo, F5 abrir os lados do quadril (detalhes na seção "As 5 interações" abaixo). O documento separa o que é [FIXO] (reproduzir exatamente) do que é [AUTORIA] (texto final, ícone final e números de apresentação — o dono decide; o documento dá o significado e um exemplo).
5. **Remoção dos botões E/D "prender"** — onde estão, o que fazem, o que os substitui, e o que acontece com os testes que os referenciam (devem afirmar a remoção/substituição). O `toggle_contact_lock` fica como API interna da forma.
6. **Arquitetura** — novo módulo `gameplay/affordances.gd` + renderização no controlador de UI existente; a injeção da forma em `hand_contacts()` (§7.2.1 do documento).
7. **Testes** — teste novo `tests/s25_affordances_test.gd` com as 9 asserções (T1–T9) do documento, e a tabela dos testes existentes.

## As 5 interações (formas F1–F5)

O documento define 5 formas. Implemente as 5. Cada forma tem um ícone, as poses em que aparece, o que ela define (quais mãos/peça ficam presas e como o gesto as move) e a linha de limite com a instrução.

1. **F1 — Quadril, duas mãos sincronizadas.** Ícone de duas mãos, acima do quadril. Poses: `rear`, `chair`, `prone`, `stand_lean`. As duas mãos do parceiro, uma de cada lado do quadril, movem juntas — um gesto move as duas na mesma medida. Linha horizontal ligando os dois lados, mostrando o deslocamento máximo por lado. Instrução: arrastar para os lados para abrir e fechar.
2. **F2 — Peito, duas mãos, juntar ao centro.** Ícone de duas mãos, sobre o peito. Pose: `chest_close`. As duas mãos do parceiro, uma de cada lado do peito, movem juntas. Linha branca vertical no centro. Instrução: "Arraste para cima para juntar ao centro."
3. **F3 — Segurar a cabeça.** Ícone de uma mão sobre a cabeça. Poses: as que têm a cabeça ao alcance (principalmente `oral`). A mão do parceiro segura a cabeça — o gesto move a cabeça para frente ou para trás. Linha mostrando o alcance do movimento da cabeça (para frente até para trás). Instrução: arrastar para mover a cabeça para frente ou para trás.
4. **F4 — Peça, avanço/recuo.** Ícone da peça com uma seta ao longo do eixo. Poses: todas com estação (`oral`, `rear`, `chair`, `low_front`, `prone`, `stand_lean`, `chest_close`). A peça em forma fixa — o gesto passa a mover a peça ao longo do eixo. Linha ao longo do eixo, do recuo total até o avanço máximo.
5. **F5 — Abrir os lados do quadril.** Ícone de duas mãos, uma de cada lado do quadril. Poses: `rear`, `prone` (onde os lados estão ao alcance). As duas mãos do parceiro, uma de cada lado, afastam os lados. Linha horizontal mostrando a abertura máxima. Instrução: arrastar para os lados para abrir.

## Ajuste do eixo da peça (defeito a corrigir)

A peça hoje está mirando para baixo e a mira nos alvos foi perdida. Ajuste o eixo da peça para ela mirar ao longo do eixo de aproximação, apontando para o ponto de interação (o alvo) em cada pose — nunca para baixo. Verifique em cada pose que a peça aponta para o alvo, e que a mira no alvo está presente. **Referência:** nos arquivos de cena do Blender (`blender-models/`, Git LFS), a peça aponta para o ponto de interação — compare a direção dela no Blender com a do Godot e ajuste até bater.

## Resposta natural do corpo ao toque (tecido mole)

Quando o usuário interage (agarra, toca, move), o corpo precisa reagir naturalmente ao contato: a superfície se deforma sob o contato e se recupera, e as regiões de tecido mole do peito e do quadril têm movimento secundário — elas seguem o movimento do corpo com um pequeno atraso e se acomodam, como tecido mole, em vez de ficarem rígidas. Se o modelo de origem no Blender tiver física de tecido mole nessas regiões (movimento guiado por ossos com mola, deformação, ou outro mecanismo), traga esse comportamento para o Godot — assado (bake) ou re-implementado com molas. A resposta é guiada pelo contato e pelo movimento, não por uma animação fixa. **Referência:** nos arquivos de cena do Blender (`blender-models/`, Git LFS), observe como essas regiões se movem e se deformam durante o contato e o movimento — compare com o Godot lado a lado e ajuste até bater.

## O que NÃO muda

- **Active Body é a única autoridade motora do corpo.** Não passe esse papel ao tecido, a um soft-body novo ou a um grip de apresentação.
- O arraste direto continua igual. A troca de pose continua sendo fade + recarregar. O `recenter()` e o `restore_preferences()` ficam intactos.
- **Não toque na BUBUROSTO.** Ela fica intacta como referência e fallback. Nada dela é apagado, renomeado ou alterado.

## Convenções do documento

O documento usa as marcas **[FATO]** (verificado no código, com arquivo:linha), **[FIXO]** (reproduzir exatamente), **[AUTORIA]** (o dono decide o texto/ícone final) e **[A VERIFICAR]** (divergência no código que você tem de confirmar antes de mexer no ponto — ver Apêndice A). Respeite cada uma. Dois pontos estão marcados para confirmação: o mapeamento E=esquerdo / D=direito e a regra de soltar a forma ao abrir o painel — confirme no código e, se não conseguir confirmar, pergunte ao dono no relatório (não invente).

## Regras inegociáveis
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.** Corrija o defeito visível específico no código, meça, rode a regressão uma vez como rede de segurança.
- **Pergunta em aberto resolve pela opção que deixa o produto mais fiel à especificação** — não pergunte de novo a cada decisão.
- Commits pequenos, mensagem em inglês no imperativo, autor `ROSE <dev@local>` via variáveis de ambiente, sem `git config`. **Sem push sem decisão explícita do dono.**
- Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas temporárias. Um processo Godot por vez. Testes SceneTree: `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s res://tests/<suite>.gd`, sem `--quit-after`.
- Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`.

## Contexto útil
- Godot 4.7.2: `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` (se tiver acesso a essa pasta).
- O documento base de desenho é `CONTROL_INTERFACE_DESIGN.md` §8.1 (affordances), §8.2 e §8.2.1 (joystick/câmera e botão do canto superior direito — contexto).

## Entrega esperada
Relatório final com: o que foi implementado por seção do documento, commits, verificação headless (incluindo o teste novo T1–T9), ZIP (nome, tamanho e SHA-256), pendências e decisões para o dono. Trabalhe com implementador e verificador independentes — só reporte o que o verificador confirmou com as próprias sondas.
