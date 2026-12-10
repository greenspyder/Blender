# Prompt — melhorar o sistema interativo (mãos que agarram de verdade + ajustes das affordances)

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`. Envie para o mesmo chat que fez as affordances — um chat novo não tem os commits locais.)

---

Você é um desenvolvedor Godot / artista técnico 3D. Sua tarefa é melhorar o sistema interativo — as mãos devem agarrar de forma que faça sentido e, ao agarrar, devem realmente agarrar — e corrigir os defeitos que o aparelho mostrou nas affordances.

## Primeiro passo obrigatório

Você já tem o trabalho das affordances no seu ambiente local (commits `79bc0f2`, `86fa2bd`, `cf68c9b`). **Primeiro empurre (push) esses commits para o remoto**, branch `rose/buburosto-phase-2-2-refinement`, para o trabalho não se perder. Depois parta desse HEAD.

Leia `docs/AFFORDANCES.md` e `docs/SIMILARITY.md` no repo (se o `SIMILARITY.md` ainda não estiver no remoto, leia a cópia local que você tem) e as skills em `skills/README.md` — leia a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos das skills. Leia também `BURNICE_HANDOFF.md` na raiz do repo para o contexto do projeto.

## O que o aparelho (Galaxy S25) mostrou — defeitos a corrigir

O dono testou o ZIP `86fa2bd` no aparelho. O aparelho é o juiz — o que ele mostra vale mais que qualquer número headless.

1. **A peça ainda mira para baixo, na vertical, no aparelho.** O relatório headless dizia que o marcador do tip aponta para o alvo (produto 0,98–1,0) e a malha chega nesse marcador — mas no aparelho a peça mira para baixo. O número headless não vale. Corrija o eixo da peça para ela mirar ao longo do eixo de aproximação, apontando para o ponto de interação em cada pose — nunca para baixo. Verifique a direção da malha, não só do marcador.
2. **A opacidade dos ícones das affordances (0,42) é baixa demais** — os botões aparecem mas são difíceis de ver. Aumente para ~0,6 (um pouco maior, ainda com opacidade baixa para não dominar a cena). O valor exato é [AUTORIA] (o dono decide).
3. **F2 (peito, duas mãos) não foi encontrada** — o ícone não aparece ou não é achável. Faça o ícone aparecer e funcionar em `chest_close`: ao tocar, as duas mãos travam no peito, a linha vertical aparece, e arrastar para cima junta ao centro.
4. **F5 (abrir os lados do quadril) não funciona** — não foi possível abrir os lados. Faça funcionar em `rear`/`prone`: ao tocar, as duas mãos travam nos lados, a linha horizontal aparece, e arrastar para os lados abre.

## A melhoria grande — o sistema interativo: mãos que agarram de verdade

Hoje as mãos encostam mas não agarram. A pegada precisa ser de verdade.

1. **Audite primeiro o sistema interativo.** Leia o código que move as mãos (seguidores de alvo, contatos, pegada), como a peça é mirada, e como o corpo responde ao toque, à pressão e ao atrito. Entenda como as mãos agarram hoje e por que não parece uma pegada de verdade. Não mude nada antes de entender.
2. **Busque referências na internet.** Antes de construir, pesquise como ragdolls interativos e jogos com mãos fazem a pegada — os dedos fechando ao redor do objeto/corpo, a palma fazendo contato, a pegada segurando enquanto a mão move, a deformação do tecido sob a pegada. Aprenda com exemplos da internet (implementações de referência, boas práticas, armadilhas comuns) e use isso no desenho, citando as fontes no relatório.
3. **Implemente a pegada de verdade.** Quando uma mão agarra uma parte do corpo: os dedos fecham ao redor dela, a palma faz contato, o tecido deforma sob a pegada (indentação), e a pegada segura enquanto a mão move — a parte do corpo acompanha a mão. Não é só a mão encostando; é a mão agarrando.
4. **Mantenha a restrição de performance.** Nada de colisão da peça contra o corpo inteiro, nada pesado que trave o aplicativo. Só os pontos de contato reais. O corpo reage ao toque e à pressão no ponto de contato, e as aberturas abrem para a peça (não colisão geral). O modelo de contato inclui o atrito por local (só nos pontos de contato reais) — ver `docs/SIMILARITY.md` §8.
5. **Active Body é a única autoridade motora do corpo.** Não passe esse papel ao tecido, a um soft-body novo ou a um grip de apresentação.

## O que NÃO muda

- O arraste direto continua igual. A troca de pose continua sendo fade + recarregar. O `recenter()` e o `restore_preferences()` ficam intactos.
- **Não toque na BUBUROSTO.** Ela fica intacta como referência e fallback. Nada dela é apagado, renomeado ou alterado.
- As 5 formas (F1–F5) e o olho das affordances continuam como estão — só os 4 ajustes acima (eixo da peça, opacidade, F2, F5).

## Convenções do documento

Os documentos usam as marcas **[FATO]** (verificado no código, com arquivo:linha), **[FIXO]** (reproduzir exatamente), **[AUTORIA]** (o dono decide o texto/ícone final) e **[A VERIFICAR]** (divergência no código que você tem de confirmar antes de mexer no ponto). Respeite cada uma. Se não conseguir confirmar um ponto, pergunte ao dono no relatório (não invente).

## Regras inegociáveis
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.** Corrija o defeito visível específico no código, meça, rode a regressão uma vez como rede de segurança.
- **Pergunta em aberto resolve pela opção que deixa o produto mais fiel à especificação** — não pergunte de novo a cada decisão.
- Commits pequenos, mensagem em inglês no imperativo, autor `ROSE <dev@local>` via variáveis de ambiente, sem `git config`. **Sem push sem decisão explícita do dono.**
- Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas temporárias. Um processo Godot por vez. Testes SceneTree: `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s res://tests/<suite>.gd`, sem `--quit-after`.
- Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`.

## Contexto útil
- Godot 4.7.2: `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` (se tiver acesso a essa pasta).
- O teste novo das affordances é `tests/s25_affordances_test.gd` (T1–T9) — ele tem de continuar passando.

## Entrega esperada
Relatório final com: o que foi auditado no sistema interativo (como as mãos agarram hoje), as referências da internet usadas (com fontes), o que foi implementado (pegada de verdade + os 4 ajustes), commits, verificação headless (incluindo o teste T1–T9), ZIP (nome, tamanho e SHA-256), pendências e decisões para o dono. Trabalhe com implementador e verificador independentes — só reporte o que o verificador confirmou com as próprias sondas.
