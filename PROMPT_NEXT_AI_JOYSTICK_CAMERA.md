# Prompt — mover a câmera na estação com o joystick

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`. Envie para o mesmo chat que está fazendo o trabalho atual — um chat novo não tem os commits locais.)

---

Você é um desenvolvedor Godot. Sua tarefa é implementar a câmera controlada por joystick na estação: com a câmera presa numa posição, o joystick passa a orbitar a câmera ao redor da personagem, de forma que seja possível chegar às visões dos vídeos de referência.

## Primeiro passo obrigatório

**Antes de começar: empurre os commits locais pendentes.** Rode `git status` e `git log --oneline -5` no seu checkout e liste o que está pendente (o trabalho anterior de contato/abertura e de detalhes/movimento secundário pode ter commits locais ainda não empurrados). Empurre para o remoto com rebase sobre o HEAD mais recente antes de começar este trabalho. Se o push for recusado (o push anterior falhou com erro de credencial — `401 Bad credentials`; o remoto continua em `8a4f948`), **não trave**: commite localmente, empacote o ZIP no fim e reporte o bloqueio no relatório final — o dono resolve o acesso depois. Depois parta do HEAD mais recente. Clone o repositório `greenspyder/Blender`, checkout na branch `rose/buburosto-phase-2-2-refinement`, e **leia o arquivo `BURNICE_HANDOFF.md` na raiz do repo**. Leia também `docs/AFFORDANCES.md` (a camada de affordances e o olho no canto superior direito) e `docs/SIMILARITY.md` (os alvos de semelhança). Depois instale as skills: leia `skills/README.md` e as skills em `skills/` (5 de Godot, 8 de Blender) — leia a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos das skills. Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`. O desenho da feature está em `phase-2-2/CONTROL_INTERFACE_DESIGN.md` §8.2 e §8.2.1 (leia antes de implementar).

## O estado atual (medido no checkout)

- Com a câmera presa numa posição (estação), **o joystick não serve para nada atualmente** — o jogador não se move na estação. O stick virtual (`place_stick`, `gameplay/gameplay_ui_controller.gd:277`, 112 px, só em layout compacto e com o painel fechado) move o POV em vista livre, mas não faz nada na estação presa.
- O enquadramento base da estação é poucos graus: `STATION_YAW` 14°, pitch −58°/+12° (`gameplay/camera_overlay.gd:36`, clamp em `:93-95`).
- O botão do canto superior direito (`center`, `gameplay/gameplay_ui_controller.gd:109`, 44×44, em `right-96, top`) chama `game.recenter()` (`gameplay/gameplay.gd:455`), que solta a posição (`select_position("free")`, `gameplay.gd:220`) e reseta o enquadramento — leva para uma visão legada (sem pose, a visão "Livre"), fora do que o usuário está fazendo. **Esse comportamento é o defeito a corrigir.**
- `recenter()` também é chamado por `restore_preferences()` (`gameplay/gameplay.gd:1254`) — o caminho de reset de fábrica, que volta para "Livre" de propósito. Esse caminho não muda.
- O olho das affordances (implementado nas affordances) é um botão separado no canto superior direito; o layout precisa acomodar os dois botões.

## O que fazer

1. **Joystick orbita a câmera na estação.** Enquanto a câmera estiver presa na estação, o stick virtual orbita a câmera ao redor da personagem (yaw + pitch), sem mover o jogador e sem soltar a pose. A órbita amplia o que o usuário pode ver dentro da estação — é uma revisão parcial da decisão "só os poucos graus": os poucos graus continuam sendo o enquadramento base da estação, mas o joystick permite orbitar para buscar o ângulo das referências. **Os limites de yaw/pitch da órbita são critério a fixar na implementação** — a estação continua enquadrada pela pose, não vira órbita livre total. Registre os limites escolhidos e o motivo.
2. **As visões-alvo (das referências).** A órbita tem de alcançar, no mínimo, as visões que as referências usam — para a tela conseguir ficar igual às referências quando necessário:
   - **Traseira em POV, câmera baixa na altura do quadril** — a visão principal (traseira, peça engajada, nádegas no quadro; câmera fixa o clipe inteiro).
   - **Traseira em close** — a mesma visão, mais próxima.
   - **Lateral / perfil** — vista de lado (a pose de quatro, com o parceiro visível de corpo inteiro; oral em perfil).
   - **Frontal em POV** — vista de frente (supina, pernas abertas e levantadas; sentada ereta).
   - **Frontal por cima do encosto** — a visão da cadeira (ajoelhada de frente para o encosto, tronco debruçado sobre ele).
   - **Close da abertura** — close-up da região de contato, depois plano aberto com a peça engajada.
   Meça cada visão-alvo contra a órbita implementada e registre se ela é alcançável e com que ângulo (yaw/pitch) — não afirme que uma visão é alcançável sem medir.
3. **Botão do canto superior direito vira "voltar à visão padrão".** O mesmo botão (`center`, mesmo lugar) passa a servir à feature:
   - Quando a câmera está na visão padrão, o botão fica **inativo** (apagado/escondido — não há para onde voltar).
   - Se o usuário move a câmera a partir da padrão (orbita pelo joystick), o botão **ativa**.
   - Clicar nele **volta para a visão em primeira pessoa, a visão padrão** — o enquadramento padrão da estação/pose atual, **sem soltar a posição** (a pose continua; só a câmera volta).
   - **Não quebre o `restore_preferences()`**: o caminho de reset de fábrica continua voltando para "Livre" de propósito — o botão muda de comportamento, o caminho de restaurar preferências não muda (ou ganha seu próprio reset interno, sem passar pelo botão).
4. **Não quebre o que existe.** O arraste direto, a troca de pose (fade + recarregar), as affordances (ícones, olho, formas F1–F5), o `restore_preferences()` e o caminho de reset de fábrica ficam intactos. Active Body é a única autoridade motora do corpo.

## Regras inegociáveis
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.** Corrija o defeito específico, meça. **Não rode as suítes de testes; elas são rodadas por aqui** — a verificação da sua parte é só a básica (o modelo importa e a cena principal abre com 0 `SCRIPT ERROR`).
- **Pergunta em aberto resolve pela opção que deixa o produto mais fiel à especificação** — não pergunte de novo a cada decisão.
- **Foque só na Burnice** — não ajuste a outra personagem (BUBUROSTO); ela fica intacta como referência e fallback, nada dela é apagado, renomeado ou alterado.
- Commits pequenos, mensagem em inglês no imperativo, autor `ROSE <dev@local>` via variáveis de ambiente, sem `git config`. **Sem push sem decisão explícita do dono.**
- Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas temporárias. Um processo Godot por vez. **Não rode as suítes de testes; elas são rodadas por aqui.**
- Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`.

## Contexto útil
- Godot 4.7.2: `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` (se tiver acesso a essa pasta).
- O desenho da feature (§8.2/§8.2.1) é a referência de comportamento; o código manda se divergir do desenho — corrija o desenho no mesmo tipo de commit, ou diga a divergência.

## Entrega esperada
Relatório final com: os limites de órbita escolhidos (yaw/pitch) e o motivo, a tabela de visões-alvo (alcançável ou não, com que ângulo), o comportamento do botão (inativo na padrão, ativo fora dela, volta sem soltar a pose), commits, verificação básica (a cena principal roda com 0 `SCRIPT ERROR` — **não rode as suítes de testes; elas são rodadas por aqui**), ZIP (nome, tamanho e SHA-256), pendências e decisões para o dono. Trabalhe com implementador e verificador independentes — só reporte o que o verificador confirmou com as próprias sondas. Se o push continuar bloqueado, reporte o bloqueio e entregue o ZIP local.
