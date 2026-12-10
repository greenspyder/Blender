# Prompt — trazer as poses para cima do `5ce98b7` (rebase) e empurrar

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch
`rose/buburosto-phase-2-2-refinement`. Envie para o mesmo chat que está fazendo o trabalho atual —
um chat novo não tem os commits e as edições locais.)

Você é um desenvolvedor Godot / artista técnico 3D. O trabalho de contato/abertura e de detalhes
já foi recuperado e empurrado (`8a4f948..5ce98b7`). O trabalho de poses ficou de fora — ele está
numa história separada, também a partir de `8a4f948`. A sua tarefa é **trazer os commits de poses
para cima do `5ce98b7` (rebase) e empurrar**, para que tudo fique numa só história.

## Ponto de partida

- **Remoto em `5ce98b7`** (contato/abertura + detalhes): commits `461d6c4`, `7376bd8`, `66dd2e6`,
  `4194793`, `2907822`, `5ce98b7`.
- **Poses a trazer:** commits `c3b5a8b`, `77e9a4f`, `4889f93`, handoff `0edea2e` (trabalho de poses
  da Burnice, medido em `8a4f948`: `rear` tronco 47,6° e mira 0,9°; `chair` mira 0,5°; `stand_lean`
  tronco 42° e mira 0,9°; `oral` 77/79 mm aos 5 s; `low_front` mão a 250–270 mm; `prone` cabeça
  ainda apoia; `chest_close` braços reposicionados; pesos `inward` dela 0,97/0,98/0,99).
- **Foque só na Burnice** — não ajuste a outra personagem (BUBUROSTO); ela fica intacta como
  referência e fallback, nada dela é apagado, renomeado ou alterado.
- O push voltou a funcionar (o `8a4f948..5ce98b7` foi empurrado). **Este prompt autoriza o push**
  dos commits rebaseados.

## Como fazer

1. **Traga o trabalho de poses para cima do `5ce98b7`** com rebase (`git rebase 5ce98b7` na
   história das poses, ou cherry-pick dos commits `c3b5a8b`, `77e9a4f`, `4889f93` sobre o
   `5ce98b7`).
2. **Resolva os conflitos preservando os dois lados:** o comportamento de contato/abertura e de
   detalhes (que já está no `5ce98b7`) **e** os ajustes de poses (tronco, mira, alcance da mão,
   pesos). As poses não tocam os mesmos trechos que o contato/abertura e os detalhes na maior
   parte — se houver sobreposição (por exemplo, em `adult_interaction.gd`), preserve os dois
   comportamentos: o de contato/abertura e o de poses. Não desfaça nenhum dos dois.
3. **Re-meça as poses depois do rebase** (as medidas foram tomadas em `8a4f948`, antes do
   contato/abertura): confirme que `rear`, `chair`, `stand_lean`, `oral`, `low_front`, `prone`
   e `chest_close` mantêm os números da entrega de poses (tronco e mira por pose, alcance da
   mão). Se algum número regredir por causa do rebase, ajuste só o que regrediu.
4. **Commite os commits rebaseados** (mensagem em inglês no imperativo, autor `ROSE <dev@local>`
   via variáveis de ambiente, sem `git config`). Não versione `.godot`, `__pycache__`, `*.uid`
   soltos ou sondas temporárias.
5. **Verificação básica:** o modelo importa e a cena principal abre com 0 `SCRIPT ERROR`.
   **Não rode as suítes de testes; elas são rodadas por aqui.**
6. **Empacote o ZIP** a partir do commit limpo com `DynamicInteraction/package_integration.py` —
   **nome, tamanho e SHA-256** no relatório final.
7. **Empurre a branch** (`git push origin rose/buburosto-phase-2-2-refinement`). Se o push
   falhar, reporte o bloqueio e entregue o ZIP local.

## Regras inegociáveis

- **Active Body é a única autoridade motora do corpo.** Não passar esse papel ao tecido, a um
  soft-body novo ou a um grip de apresentação. Não alterar `cloth/xpbd.gd`, os colisores de
  `active_body.make_segment`, nem a estrutura de corpos e juntas.
- **Não remodelar proporções.** Nenhuma mudança de geometria da malha, de rig, de esqueleto ou
  de nomes de ossos. Não mudar a pose de repouso. Não editar o arquivo `.blend`.
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê
  porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.**
- **Performance é inegociável.** Nada que trave ou deixe lento o aplicativo.

## Entrega esperada

Relatório final com: os commits rebaseados (hashes), as medidas por pose depois do rebase
(tabela lado a lado com a entrega de poses), a verificação básica (importação + cena principal
com 0 `SCRIPT ERROR`), o push (confirmado ou o bloqueio reportado), e o ZIP empacotado a partir
do commit limpo — **nome, tamanho e SHA-256**.
