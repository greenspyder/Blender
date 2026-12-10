# Prompt — melhorar as opções de interação (affordances), rodada 2

## Ponto de partida

- Repo: `~/workspace/rose-1.4.10/phase-2-1-2/proj-5802/`, branch
  `rose/buburosto-phase-2-2-refinement`, HEAD **`d39d7e2`**.
- Personagem: **foque só na Burnice** — não ajuste a BUBUROSTO, que fica
  intacta como referência e fallback.
- Leia primeiro: `docs/AFFORDANCES.md` (a especificação, 1115 linhas) e
  `~/workspace/rose-1.4.10/phase-2-2/AFFORDANCES_AUDIT.md` (o relatório
  da auditoria desta rodada, com medidas por forma e por pose). O trabalho
  é executar os defeitos priorizados desse relatório, nesta ordem.
- Leia `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/` antes de
  editar. Active Body é a única autoridade motora do corpo. Não altere
  `cloth/xpbd.gd`, os colisores de `active_body.make_segment`, nem a
  estrutura de corpos e juntas, sem um pedido que cite o defeito medido.
  Não remodele proporções nem crie poses novas. Não toque na BUBUROSTO.
- O aparelho (Galaxy S25) é o juiz — headless nunca é aprovação.
  **Não rode as suítes de testes** (`tests/s25_affordances_test.gd`,
  `tests/direct_touch_test.gd` e outras): a verificação dos testes é feita
  por aqui. Faça só a checagem básica de que o modelo importa e a cena
  principal abre sem erro de script.
- Não afrouxe nenhum teste para obter PASS. Commits pequenos, mensagem no
  imperativo, em inglês. Autor via variáveis de ambiente, sem
  `git config`: `GIT_AUTHOR_NAME=ROSE GIT_AUTHOR_EMAIL=dev@local
  GIT_COMMITTER_NAME=ROSE GIT_COMMITTER_EMAIL=dev@local git commit -m
  "..."`. Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas
  temporárias. **Sem push sem decisão explícita do dono.**
- Se o código divergir de `docs/AFFORDANCES.md`, o código manda e a
  especificação é corrigida no mesmo tipo de commit (regra da casa).

## Contexto

As opções de interação são ícones de baixa opacidade sobre a cena que
mostram o que pode ser feito em cada pose. Ao escolher uma opção, as
outras somem, as mãos do parceiro ficam presas na forma definida, e
aparecem uma linha de limite e uma instrução em pt-BR. Um olho no canto
superior direito liga e desliga só a visualização. O dono testou no
aparelho e disse que a opção "não ficou muito boa": os ícones são difíceis
de achar, uma das formas não responde ao gesto, as mãos não fecham de
verdade ao agarrar, e as instruções são cortadas na borda da tela. A
auditoria mediu cada um desses pontos (ver o relatório). Execute os itens
abaixo, na ordem.

## O que fazer

### 1. (P0) O gesto da forma tem de arrancar onde o usuário toca

Hoje, com uma forma ativa, tocar nas laterais do corpo, na linha ou no objeto de
interação **solta a forma** em vez de iniciar o gesto — o gesto só
arranca em fundo vazio, e a instrução nunca diz isso (auditoria §2.4).
A causa está em `gameplay/gameplay.gd:1483-1500` (`start_gesture`): com
forma ativa, qualquer toque sobre o objeto (`_penis_hit`, 34 px) ou
sobre uma parte do corpo (`part_at`, raio 26 px) ou sobre o corpo via
`picker.cast` é classificado como arraste direto e solta a forma.

- Dê à forma ativa uma **zona de arraste própria**: o toque sobre a
  linha (ou até ~22 px dela) ou sobre a instrução inicia o gesto da
  forma em vez de soltar. Só o toque no objeto ou no corpo **fora** da
  linha continua a soltar a forma para o arraste direto.
- Diga na instrução onde arrastar (ex.: "Arraste a linha para os lados
  para abrir.").
- Não mude `part_at`, `_penis_hit` nem os caminhos do arraste direto —
  só a precedência quando há forma ativa.
- Critério: com a forma F5 ativa em `rear`, tocar no ponto médio da
  linha arranca o gesto e o `pull` cresce; tocar no objeto continua a
  soltar a forma.

### 2. (P0) Separar os ícones que se sobrepõem

Medido (px lógicos, botões de 44 px — auditoria §2.1): em `prone`, os
centros de F4 e F5 estão a **6,8 px** (o verificador mediu 2,5 px noutra
corrida — pior) — o centro de F4 cai dentro do
botão de F5 (desenhado por cima), logo F4 não é tocável em `prone`. Em
`rear`, `chair` e `stand_lean`, F1–F4 e F4–F5 estão a ~16–42 px (o
auditor mediu 24,8–31,2 px; o verificador mediu em `rear` 15,8/41,8 px
— as distâncias exatas variam entre corridas).
A causa é que F1/F5 partilham a âncora do ponto médio entre os dois lados
(`glute_l`/`glute_r`) (só
±28 px em Y, `gameplay_ui_controller.gd:418-419`) e F4 não tem nenhum
deslocamento em ecrã.

- Separe as âncoras no ecrã — por exemplo, F4 deslocado ao longo do
  eixo projetado do objeto, F1/F5 espalhados na horizontal em vez de na
  vertical, ou um pequeno leque radial quando duas âncoras projetam a
  menos de 44 px.
- Critério: em cada pose jogável, a distância mínima entre centros de
  ícones visíveis é **≥ 44 px**. Não mude as âncoras 3D nem as formas —
  só o deslocamento em ecrã dos botões.

### 3. (P0) Instruções legíveis em retrato

Medido (auditoria §2.2): a instrução começa no ponto médio da linha +
(8, −22) (`gameplay_ui_controller.gd:434`), sem quebra de linha, e é
cortada na borda direita — F1 corta 178,5 px, F3 136,8 px, F4 ~100 px,
F2 51,7 px; F5 fica no limite na largura lógica de 400 px (cabe por
~0 px numa corrida, corta 3–4 px nas restantes — verificador).

- Ancore a instrução à esquerda (começar em x ≈ 10 px, ou centrada no
  ecrã) com quebra de linha automática e largura máxima de 380 px, ou
  encurte os textos; mantenha 13 px.
- Critério: com cada forma ativa, a borda direita do texto fica dentro
  da largura lógica do HUD.

### 4. (P0) F3: o gesto tem de mover a cabeça na estação

Medido (auditoria §2.6): com o deslocamento do gesto no máximo, a
coroa move-se **~0 mm** ao longo da direção comandada em 2 s na pose
`oral` (o verificador mediu −7,9 mm), e ~5 cm numa direção não comandada ao fim de 3 s. Em `free`
assentado (5 s após a transição) o mesmo comando move ~14 mm ao longo
da direção em 2 s (verificador; os ~8 cm do auditor foram medidos
durante a transição). O drive atual
(`_drive_form_head`, `gameplay/gameplay.gd:1365-1370`, mola com
`dt*0.35`) perde para os grips da zona que seguram o ponto de contacto
da forma F3 no sítio.
A linha mostra ±4,5 cm (`HEAD_RANGE`, `gameplay/affordances.gd:7`) e o
drive mira 4,0 cm — nem os dois valores batem entre si.

- Defina **um** alcance para a cabeça (linha e drive com o mesmo valor,
  medido) e dê ao drive autoridade suficiente para mover a cabeça na
  estação sem soltar o engajamento — ou, se a cabeça não puder mover-se
  com o objeto engajado, encurte a linha para o que o drive entrega e
  ajuste a instrução.
- Critério: com F3 ativa e arraste completo, a coroa desloca-se ≥ 80%
  do alcance da linha ao longo da direção comandada em ≤ 1 s, sem a base do
  corpo se mover além da tolerância de repouso. Não toque nos grips da
  zona nem no Active Body sem medir o defeito.

### 5. (P1) F4: gesto utilizável em todas as poses com estação

Medido (auditoria §2.3): o eixo projetado entre `entry_retreat` e
`entry_limit` tem 1,7 px em `low_front` — abaixo do limiar de 4 px em
`_drag_piece` (`gameplay/affordances.gd:246`) — e o gesto não faz nada;
em `stand_lean` são 28 px e o ganho fica no mínimo (`span/40`).

- Quando o eixo projetado for menor que o limiar, use um eixo de ecrã
  fixo (por exemplo, vertical) com o mesmo mapeamento de ganho, ou
  esconda o gesto de F4 nessa pose e registe-o (a linha continua a
  mostrar o limite).
- Critério: eixo projetado e ganho efetivo medidos por pose; nenhuma
  pose com estação fica com o gesto F4 morto sem registo.

### 6. (P1) F1: o gesto precisa de direção (abrir e fechar)

Hoje `pull` segue `|Δx|` a partir da origem do toque
(`gameplay/affordances.gd:228`): arrastar para a esquerda abre tanto
como para a direita, e a instrução promete "abrir e fechar".

- Use o Δx com sinal ao longo do eixo da linha (por exemplo, para a
  direita abre, para a esquerda fecha), com `pull` preso a [0, 1].
  Para F5, o "só abre" é da especificação (§4.6) e pode ficar.

### 7. (P1) Ícones descobríveis: opacidade e tamanho do glifo

O dono relatou opacidade 0,42 baixa demais no aparelho. O glifo
renderiza a ~19 px (`icon_max_width` 19, `gameplay_ui_controller.gd:54`)
dentro de um quadrado de 44 px, com traço `#f5d6e7` a 0,42 sobre o corpo.

- Suba a opacidade de repouso para **0,60** e o glifo para **~28 px**,
  mantendo a área de toque 44×44. Verifique o contraste sobre a pele
  em cada pose.
- Atualize a faixa da especificação (`docs/AFFORDANCES.md` §2.1,
  0,35–0,50) para o valor aprovado, no mesmo commit — a faixa atual foi
  rejeitada no aparelho.
- Dê à forma F2 um deslocamento próprio em ecrã (afaste o ícone do
  objeto vertical próximo a ele): na auditoria, o ícone de F2 está a
  82,2 px do ponto do objeto, sem sobreposição nesta build, e mesmo
  assim não foi encontrado no aparelho — a causa mais provável é esta
  combinação de opacidade, glifo pequeno e pouco contraste sobre o
  corpo.

### 8. (P1) A pegada fecha ao agarrar

Medido (auditoria §2.7): com a forma ativa, o `curl` das mãos é fixo
em 0,62 (`gameplay/affordances.gd:184-207`), o polegar nunca é
articulado (`pose()` só percorre os quatro dedos,
`gameplay/procedural_hands.gd:133-141`) e a palma fica a 26,8 mm fixos do
ponto de contacto (`procedural_hands.gd:51`).

- Varie o `curl` com o estado da forma (por exemplo, rampa de ~0,3 em
  repouso para ~0,85 com a forma ativa / com o `pull`), articule o
  polegar junto, e aproxime a palma do ponto de contacto à medida que o
  `curl` sobe.
- Critério: `curl`, ângulo do polegar e distância palma–superfície
  medidos com a forma ativa vs. inativa. Só as mãos do parceiro; não
  toque na BUBUROSTO nem remodele proporções.

### 9. (P2) Decisão em aberto — registar, não assumir

A especificação promete troca direta ao tocar noutra opção (§3.4), mas
as outras opções somem ao escolher uma (§3.1) — na interface não há
outra opção tocável. Não mude este comportamento sem decisão: se
escolher manter os outros ícones visíveis (esbatidos) com uma forma
ativa para a troca ser um toque, registe a decisão e ajuste a spec
§3.1; se preferir manter como está, corrija a spec §3.4. Em qualquer
caso, o controle × da linha continua a ser o caminho de soltar.

## O que NÃO fazer

- Não rodar as suítes de testes (a verificação é feita por aqui).
- Não afrouxar testes, não mudar `drag_penis`, `begin_touch`,
  `begin_grab`, `_drag_part`, `_max_insert`, `AIM_LIMIT` nem `AIM_GAIN`.
- Não tocar em `cloth/xpbd.gd`, nos colisores de
  `active_body.make_segment`, nem na estrutura de corpos e juntas.
- Não tocar na BUBUROSTO nem na Rosé; foque só na Burnice.
- Não criar um segundo sistema de mãos, um segundo travamento por lado,
  nem um segundo arraste. As opções configuram os sistemas que já
  existem.
- Não inventar sistema que `ARCHITECTURE.md` não lista.
- Não empacotar ZIP nem dar push sem decisão explícita do dono.

## Entrega

- Commits pequenos no branch, com a mensagem no imperativo, em inglês.
- Ao final, reporte: o que mudou por item (1–9), os valores medidos
  (distância mínima entre ícones por pose, borda direita da instrução,
  deslocamento da coroa com F3, eixo projetado e ganho de F4 por pose,
  `curl` e distância da palma com a forma ativa), e a confirmação de que
  o modelo importa e a cena principal abre sem erro de script.
- Se algum item não for exequível como descrito, diga qual, porquê, e o
  que propõe em vez dele — não invente um comportamento diferente em
  silêncio.
