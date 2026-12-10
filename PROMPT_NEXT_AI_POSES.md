# Prompt — corrigir as posturas da Burnice (auditoria de poses)

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch
`rose/buburosto-phase-2-2-refinement`. Envie para o mesmo chat que está fazendo o trabalho atual —
um chat novo não tem os commits e as edições locais.)

---

Você é um desenvolvedor Godot / artista técnico 3D. Sua tarefa é corrigir as posturas da personagem
principal do projeto (a Burnice) nas posições jogáveis, a partir de uma auditoria medida no Godot
headless. O trabalho é só postura, mira do ponto de interação e alcance das mãos — nada de
remodelagem de proporções, nada de roupa, nada de efeitos de emissão, nada de reação.

## Ponto de partida

1. **Empurre os commits locais pendentes antes de começar.** Rode `git status` e `git log --oneline -5`
   no seu checkout e liste o que está pendente (o trabalho anterior de contato/abertura pode ter
   commits locais ainda não empurrados). Empurre para o remoto com rebase sobre o HEAD mais recente
   antes de começar este trabalho. Se o push for recusado (o push anterior falhou com erro de
   credencial), **não trave**: commite localmente, empacote o ZIP no fim e reporte o bloqueio
   no relatório final — o dono resolve o acesso depois.
2. **Parta do HEAD `d39d7e2`** (ou do HEAD mais recente da branch, com rebase, se o remoto avançou).
   As medidas da auditoria foram tomadas em `d39d7e2` — **re-meça os números de mira antes de
   construir sobre eles**, porque o trabalho anterior de contato/abertura mexeu no canal e pode
   tê-los alterado.
3. **Foque só na Burnice** — não ajuste a outra personagem (BUBUROSTO); ela fica intacta como
   referência e fallback, nada dela é apagado, renomeado ou alterado. Nenhum número, peso ou banda
   medido numa personagem é copiado para a outra: cada valor da Burnice tem de ser medido na malha
   e no rig dela.

## Primeiro passo (leitura obrigatória, antes de tudo)

Leia `BURNICE_HANDOFF.md` na raiz do repo, `docs/SIMILARITY.md` (os alvos de semelhança) e a
auditoria completa em `phase-2-2/POSE_AUDIT.md` no checkout local. Depois instale as skills: leia
`skills/README.md` e as skills em `skills/` (5 de Godot, 8 de Blender) — leia a skill que cabe na
tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos
das skills. Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em
`phase-2-1-2/proj-5802/`.

## O que está errado (medido — ver `POSE_AUDIT.md` §8, defeitos D1–D12)

Prioridade máxima, nesta ordem:

1. **D1 — `prone` (de bruços): postura toda errada.** Tronco a −0,63 (fora da banda postural
   −0,55..−0,10); a cabeça apoia no chão (centro a 0,053 m; `head` em `active_support` nas três
   amostras — o alvo é ~3 cm de folga, sem apoiar); joelhos assimétricos (88°/106°); ombros
   assimétricos (93°/−79°). Re-ajustar o pedido de bruços e o ajuste de piso para a perna dela
   (1,069 m), com a cabeça sem apoiar e joelhos/ombros simétricos. A mira está certa (3,3°) —
   o problema é postural.
2. **D2 — A mão dela não alcança o alvo (`oral` / `low_front`).** Série temporal medida
   (palma → alvo): na `oral`, 281 mm no assentamento e 62 mm após +10 s num boot, **236 mm**
   noutro; na `low_front`, 121 mm após +10 s num boot, 26 mm noutro. O piso do mecanismo é
   ~60–80 mm — a mão nunca toca o marcador de ponta. O pedido de braço segura a mão no alto
   (`oral`: palma 179 mm acima do `chest`, cotovelo dobrado −124°) enquanto o alvo está abaixo do alvo `oral`; e o `auto_hold` é gated na proximidade da cabeça, não na chegada da mão
   (num boot a mão chegou a 26 mm e o `auto_hold` cortou para 0). Baixar o pedido de braço para
   o alvo e gatar o `auto_hold` também na chegada da mão. Alvo de validação: palma → alvo
   ≤ ~80 mm em ≤ 5 s, em duas execuções seguidas.
3. **D3 — A mira do ponto de interação está fora do eixo anatômico (`rear` 50,7°, `chair` 48,9°,
   `stand_lean` 29,8°).** Causa: os pesos de mistura do `approach` em `_place_attached`
   (0,45 na Burnice em `rear`/`stand_lean`, 0,15 na `chair` — o 0,90 só vale na outra personagem
   e no `prone`). Autorar o peso de cada posição medido na Burnice, até o eixo ficar a poucos
   graus do eixo anatômico em regime permanente (janela ≥ 10 s — o primeiro segundo é transitório
   e mede ~16°). Não copiar o 0,90 da outra personagem.
4. **D4 — `rear`: tronco a 59–63° da vertical, alvo ~45°.** Reduzir o pedido de inclinação na
   Burnice até assentar a ~45°, sem voltar a ampliar a oscilação lenta.
5. **D5 — `stand_lean`: tronco a 35°, alvo 45–70°; sem pedido de braço.** Subir a inclinação
   para a faixa e autorar os braços (mãos entrelaçadas entre os joelhos, na face interna das
   coxas), com os pés plantados.
6. **D6 — `low_front`: agachamento profundo em vez de ajoelhada.** A hipótese de trabalho é
   joelhos no chão + tronco ereto; hoje é base de agachar (pés plantados, `pelvis` 0,65 m). Levar
   para a base de ajoelhar ou registrar o agachamento como convenção — e estabilizar a torção
   do tronco, que varia entre execuções (`chest` yaw −33°/−7°).
7. **D7 — `chest_close`: as mãos dela nos alvos `breast_l`/`breast_r`.** O pose atual as põe a ~21 cm do ponto médio (piso do
   mecanismo). No material de referência as mãos dela nunca participam — as mãos nos alvos `breast_l`/`breast_r` são as
   flutuantes do parceiro. Decidir: ou as mãos dela saem dos alvos `breast_l`/`breast_r` (braço direito levantado ao lado
   da cabeça, esquerdo ao lado do corpo) e a pressão fica com as mãos flutuantes do parceiro,
   ou as mãos dela passam a alcançar de fato. Corrigir também o comentário que atribui ao
   material de referência o que ele não mostra (`gameplay.gd:1041`).
8. **D8 — `chair`: tronco ereto ("inclinada" sem inclinação no corpo) + mira 48,9°.** Decidir o
   que "inclinada" significa no corpo ou registrar como sentada ereta; e corrigir a mira (D3).
9. **D9 — `oral`: cabeça a −60° (rosto para o teto).** O pedido é −30° e o limite de pitch é 28°;
   na outra personagem a mesma pose mede +19°. Investigar por que a cabeça da Burnice ultrapassa
   o pedido em 2× (os grips que puxam a cabeça para o alvo) e trazer o rosto para a frente,
   para o ponto de vista.
10. **D10–D12 — registrar:** torção do tronco superior em repouso (`free`, presente nas duas
    personagens — isolar a causa antes de mexer); apoios de ajoelhar marginais (medir numa janela
    de 10 s, não num instante); contaminação por ordem de transição (`prone`→`stand_lean` deixa o
    corpo em recuperação com joelhos assimétricos — validar cada pose em boot limpo **e** após
    cada transição de chegada).

## Regras inegociáveis

- **Active Body é a única autoridade motora do corpo.** Não passar esse papel ao tecido, a um
  soft-body novo ou a um grip de apresentação. Não alterar `cloth/xpbd.gd`, os colisores de
  `active_body.make_segment`, nem a estrutura de corpos e juntas.
- **Não remodelar proporções.** Nenhuma mudança de geometria da malha, de rig, de esqueleto ou
  de nomes de ossos. Não mudar a pose de repouso.
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê
  porcentagem de semelhança a partir de números headless. O dono valida cada pose no aparelho.
- **Nunca afrouxe um teste ou critério para obter PASS.** Se uma banda postural não passa, o
  conserto está errado — não a banda. Medir em janela ≥ 10 s em regime permanente; o primeiro
  segundo após a troca de pose é transitório e não vale como medida.
- **Commits pequenos**, mensagem em inglês no imperativo, autor `ROSE <dev@local>` via variáveis
  de ambiente, sem `git config`. Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas
  temporárias. Sondas ficam em `/tmp`, fora do repo.
- **Sem push sem decisão explícita do dono** — exceto o push dos commits pendentes do item 1,
  que este prompt autoriza.
- **Performance é inegociável.** Nada que trave ou deixe lento o aplicativo. O conserto é local
  e O(1) por tick; nada de checagem geral por quadro.
- Trabalhe com **implementador e verificador independentes** — só reporte o que o verificador
  confirmou com as próprias sondas.

## Como medir (protocolo da auditoria — reproduzir, não confiar)

- Sonda SceneTree: instanciar a cena principal, selecionar a Burnice, `select_position(<pose>)`,
  esperar o assentamento (`pelvis` estável numa janela de 120 quadros: variação vertical < 4 mm e
  deriva horizontal < 10 mm, até 1800 quadros) + 120 quadros.
- Por pose, registrar: orientação do tronco e da `pelvis` (pitch/yaw/roll), ângulos de
  joelho/cotovelo/`hip`/ombro (esquerdo e direito), altura da `pelvis`, posição da cabeça,
  posição das mãos (dela e os alvos das mãos flutuantes do parceiro, se emitidas), posição do
  marcador de ponta em relação ao alvo/âncora, e o ângulo eixo×eixo anatômico (referencial do
  osso, não do corpo físico — os dois diferem ~33° em `prone`).
- Para a mão seguidora: série temporal palma→alvo a +2/+5/+10 s, em **duas execuções** (a
  convergência varia entre boots). Para a mira: série temporal de 10 s após o assentamento.
- Comparar cada pose com a outra personagem (BUBUROSTO) medida com a mesma sonda — os números
  dela estão na auditoria (§3) — mas sem copiar nenhum valor dela.

## Entrega esperada

Relatório final com: as medidas por pose antes e depois (tabela lado a lado com a auditoria),
os commits (hashes), a verificação básica (o modelo importa e a cena principal abre com 0
`SCRIPT ERROR` — **não rode as suítes de testes; elas são rodadas por aqui**), e o ZIP empacotado a partir do commit
limpo com `DynamicInteraction/package_integration.py` — **nome, tamanho e SHA-256**. Trabalhe com
implementador e verificador independentes — só reporte o que o verificador confirmou com as
próprias sondas. Se o push continuar bloqueado, reporte o bloqueio e entregue o ZIP local.
