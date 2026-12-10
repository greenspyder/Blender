# Revert do `BASE_POSE` da `ride` (`43ed801` → `be832c2`) — PLANO PRONTO, BLOQUEADO

**Data:** 2026-12-10 ~00:55 (-03). **Branch:** `rose/menu-v2`.
**Status: NÃO APLICADO — bloqueado por aviso de segurança (execution-risk check).**
Nenhum commit, push, render, Blender ou Godot foi executado nesta sessão após o
bloqueio. Este documento é o plano pronto para aplicar: o diff exato está no
arquivo `ride_revert.diff` ao lado, com hashes de verificação abaixo.

## 1. O que aconteceu (o bloqueio)

1. `git ls-remote` confirmou a ponta da branch antes do bloqueio:
   `refs/heads/rose/menu-v2` = `a455221e8624e7877a2b63fa51106af86fad5623`
   (o HEAD do repositório como um todo é outro commit, `64d547e` — outra
   branch; não confundir).
2. O `git clone --branch rose/menu-v2 --depth 1` terminou, mas o resultado
   veio com um aviso de segurança (execution-risk check): o checkout veio
   **vazio — todos os arquivos com 0 bytes** (`hibana_ride.gd` com sha256 do
   arquivo vazio, `e3b0c44...`), e o `git status` do clone listava arquivos
   como apagados. O aviso proíbe rodar git/Blender/Godot sobre esse
   conteúdo, abrir em editor, ou copiar/mover seus arquivos.
3. **Parei imediatamente**, conforme a tarefa (item 5): não tentei contornar,
   não rodei `git` dentro do clone, não rodei Blender/Godot, não apliquei
   patch nenhum no repositório. O clone vazio foi removido (`/tmp/ride-revert`
   não existe mais) para nenhum agente futuro confundi-lo com uma árvore
   utilizável.
4. O diff exato foi calculado **só por leitura** dos arquivos de referência
   locais (que a investigação V-VAL-9 já tinha verificado), sem executar
   código do repositório.

**Consequência do bloqueio:** o conteúdo exato do `hibana_ride.gd` no HEAD
remoto (`a455221`) **não foi confirmado diretamente nesta sessão** — o passo
0 abaixo é obrigatório antes de aplicar. A investigação V-VAL-9 já tinha
deixado o mesmo ponto em aberto (§7 item 1).

## 2. O diff exato (pronto para aplicar)

**Arquivo do patch:** `~/workspace/rose-1.4.10/phase-2-2/ride_revert.diff`
**sha256 do patch:** `6c0e79a592f3a8a2ecddd29d728478d857b75488f09ad55469f8eeea3800e00d`

O patch é `diff -u` entre os dois arquivos de referência locais:

| lado | arquivo | sha256 | linhas |
|---|---|---|---|
| antes (o que o `43ed801` commitou) | `delta-tools/rig001/out/hibana_ride_new.gd` | `0e9602c0841d77840a524e2e3c999a991a0d3d2b783b20ebafe71f5c873c76ac` | 763 |
| depois (o `be832c2` a restaurar) | `delta-tools/rig001/out/hibana_ride_be832c2.gd` | `976c46cd4e5408d9650f5ef3e494d08b648135ec4476124a27ae0f121e12bc41` | 762 |

**Conteúdo do patch — exatamente 2 hunks, nada mais:**

- Hunk 1 (`@@ -324,7 +324,6 @@`): remove **1 linha de comentário** — a linha 327
  do arquivo atual:
  `## BASE_POSE re-derivada do rig certo rig.001/kat.002 (927 bones, casa com o GLB); o dump antigo era do rig.002/kat.001 (924) e errava o shin_r em ~43 deg (diagnostico shin_r 2026-12-09).`
  O cabeçalho do arquivo já diz `kat.001`/`rig.002` (linha 4) e volta a ser
  verdade depois do revert.
- Hunk 2 (`@@ -344,183 +343,183 @@`): substitui o bloco `BASE_POSE` inteiro —
  **177 ossos** (contados nos dois arquivos), linhas 346–528 do arquivo atual
  → 345–527 do restaurado.

**Verificado nesta sessão (por leitura + `diff`, sem executar o jogo):**

- `CHANNELS` (linha 68 nos dois arquivos) **idêntico** — o diff não o toca.
  O revert restaura a consistência base↔canais (o `43ed801` tinha deixado
  base rig.001 + canais rig.002).
- `MALE_BASE_POSE` e `PENIS_BASE_POSE` **idênticos** — fora dos hunks.
- Contagem de linhas do patch: 371 linhas; 179 linhas `-` (= 177 ossos + 1
  comentário + 1 cabeçalho `---`) e 178 linhas `+` (= 177 ossos + 1 cabeçalho
  `+++`). Nenhum outro arquivo muda.

**O que NÃO reverter (inalterado por este plano):** as ferramentas do
rig-fix (`dump_pose_frame.py` etc.), o `RIGFIX_RIDE_REPORT.md`, a base da
nova `ass` (já é rig.002), a lineart (fechada). O follow-up "re-derivar
canais do ciclo rig.001" continua **cancelado**.

## 3. Passos para aplicar (quando o bloqueio for liberado)

### Passo 0 — confirmar o HEAD (obrigatório, não pular)

```bash
git ls-remote https://github.com/greenspyder/Blender.git refs/heads/rose/menu-v2
# esperado: a455221e8624e7877a2b63fa51106af86fad5623 (ou mais novo — se mudou,
# re-verificar o passo 1 contra o novo HEAD; outros agentes podem ter empurrado)

git clone --branch rose/menu-v2 --single-branch https://github.com/greenspyder/Blender.git /tmp/ride-revert
cd /tmp/ride-revert && git log --oneline -5 && git status --short
# o checkout tem que ser COMPLETO (arquivos com tamanho real, status limpo).
# Se voltar vazio/0 bytes como nesta sessão: PARAR, não aplicar.
sha256sum DynamicInteraction/game/poses/hibana_ride.gd
# esperado: 0e9602c0841d77840a524e2e3c999a991a0d3d2b783b20ebafe71f5c873c76ac
# (= hibana_ride_new.gd). Se for outro hash: PARAR — o HEAD mudou desde o
# 43ed801 e o patch precisa ser refeito contra o HEAD real.
```

Não usar a worktree suja `~/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/`
(HEAD `f483e6f`, atrás do remoto e suja).

### Passo 1 — aplicar o patch (só os hunks do revert)

```bash
cd /tmp/ride-revert
git apply --check ~/workspace/rose-1.4.10/phase-2-2/ride_revert.diff
git apply ~/workspace/rose-1.4.10/phase-2-2/ride_revert.diff
git diff --stat        # esperado: 1 file changed, 178 insertions(+), 179 deletions(-)
git diff -- DynamicInteraction/game/poses/hibana_ride.gd | grep '^@@'
# esperado: só os 2 hunks (@@ -324,7 +324,6 @@ e @@ -344,183 +343,183 @@)
sha256sum DynamicInteraction/game/poses/hibana_ride.gd
# esperado: 976c46cd4e5408d9650f5ef3e494d08b648135ec4476124a27ae0f121e12bc41
# (= hibana_ride_be832c2.gd)
```

Se `git apply --check` falhar, o HEAD divergiu do `43ed801` — não forçar;
refazer o diff contra o HEAD real.

### Passo 2 — verificação FK (antes de renderizar)

Rodar o FK da base restaurada no palco Godot (mesma pipeline da
`newass/compare_ride_rigs.py` / `fk_report.py`). Critérios de aceite
(V-VAL-9 §4.1/§4.2 — a revertida tem que bater com a rig.002):

| medida | esperado (rig.002) | o que o `43ed801` tinha |
|---|---|---|
| `DEF-spine` (pelve), y | **+0,428 m** | +0,082 m |
| `DEF-spine.006` (cabeça), y | **+0,780 m** | +0,439 m |
| `DEF-hand.L` / `DEF-hand.R`, y | **+0,525 / +0,465 m** | −0,174 / −0,177 m |
| tronco pelve→cabeça, da vertical | ~52,5° (não discrimina — igual nos dois) | ~55,2° |
| extensão do corpo em X | **~0,55 m (compacta)** | 1,47 m |
| pés, y | ~0,11 m | ~0,06–0,10 m |

Se a pelve não voltar a ~0,43 m ou as mãos continuarem abaixo do chão, o
patch não é o revert certo — parar e investigar, não commitar.

### Passo 3 — render fresco e OLHAR (regra dura: antes de commitar/push)

Render lado a lado, **câmara travada por pose** (V-VAL-5: nomear pelo que se
vê, não pelo sufixo), peça em quadro:

- `ride` revertida (rig.002) vs `ride` `43ed801` (rig.001);
- frente + lado (+ traseira se ajudar), **roupa ON e OFF**;
- a revertida tem que ler como cavalgada **compacta e alta** (pelve
  y≈0,43, mãos y≈+0,5, corpo em ~0,55 m de X) — curvada/debruçada para a
  frente, consistente com o V30 ato 2 (spec §2.30.4: "de quatro/debruçada",
  vaivém 0,62 Hz);
- a `43ed801` tem que ler como a reclinada/deitada (pelve 0,08, mãos sob o
  chão, corpo estendido 1,47 m) — o contraste é a prova.

Guardar os renders em `pose_render_check/` com nomes pelo que se vê
(ex.: `ride_revert_side.png`, `ride_43ed801_side.png`).

### Passo 4 — commit + push (só os hunks do revert)

```bash
cd /tmp/ride-revert
git add DynamicInteraction/game/poses/hibana_ride.gd
GIT_AUTHOR_NAME=ROSE GIT_AUTHOR_EMAIL=dev@local \
GIT_COMMITTER_NAME=ROSE GIT_COMMITTER_EMAIL=dev@local \
git commit -m "Revert ride BASE_POSE to rig.002 kat.001

V-VAL-9 found 43ed801 delivered a reclined/lying ride (pelvis y 0.082 m,
hands below the floor, body stretched 1.47 m), not the PC-confirmed
cowgirl. Restore the be832c2 BASE_POSE (rig.002/kat.001): compact high
cowgirl, pelvis y 0.428 m, hands y +0.47/+0.53 m, 0.55 m span, matching
V30 act 2. This also restores base/channels consistency (43ed801 left a
rig.001 base with rig.002 channels). The rig.001 cycle-channel
re-derivation follow-up is cancelled."
git push origin rose/menu-v2
```

Regras do `AGENTS.md`: mensagem no imperativo, em inglês; autor via
prefixo de ambiente (sem `git config`); commit pequeno (1 arquivo).
Não versionar `.godot`, `__pycache__`, sondas temporárias.

### Passo 5 — pós-revert (não bloqueia o commit, mas fica registrado)

- **Sonda do `shin` com o alvo rig.002** (V-VAL-9 §6.3): re-rodar base +
  seat; se o `shin_r` ficar perto do resíduo mínimo do alvo rig.002, o
  defeito de tracking some e sobra só o limite cinemático conhecido
  (`max_deg` ~53° ≫ critério, twist 1-DOF).
- **Adendo ao `RIGFIX_RIDE_REPORT.md`:** acrescentar o veredito V-VAL-9
  (não reescrever a história).
- **Varredura `kat.002` f1–f300 no Blender** (V-VAL-9 §7 item 2): procurar
  o frame cujo FK bata com a ride rig.002 (pelve y≈0,43, mãos y≈+0,5,
  extensão X≈0,55, joelhos ~145°). Se existir, re-derivar a `ride` do
  rig.001 nesse frame (melhor dos dois mundos); se não existir, a `ride`
  fica na rig.002/`kat.001` definitivamente.
- Regressão **uma vez** como rede de segurança após o fix (não como
  trabalho principal), conforme a regra S25-first.

## 4. O que falta (resumo)

- [ ] Passo 0: confirmar o `hibana_ride.gd` do HEAD remoto = `0e9602c0…`
- [ ] Passo 1: aplicar `ride_revert.diff` e conferir o hash `976c46cd…`
- [ ] Passo 2: FK — pelve 0,428 / mãos +0,47/+0,53 / extensão 0,55 m
- [ ] Passo 3: render fresco frente+lado, roupa ON/OFF, câmara travada — OLHAR
- [ ] Passo 4: commit + push (mensagem acima)
- [ ] Passo 5: sonda do `shin` com alvo rig.002; adendo ao relatório do rig-fix;
      varredura `kat.002`; regressão uma vez

## 5. Aprendizado (Lucas, 2026-12-10 00:35 — o que eu aprendi)

- **Um clone pode voltar vazio e parecer normal.** O `git clone` desta
  sessão saiu com código 0, mas o checkout tinha 0 bytes em todos os
  arquivos e o `git status` listava tudo como apagado — e só o sha256 do
  arquivo-alvo denunciou. Lição: **depois de clonar, verificar o conteúdo
  (tamanho/hash de um arquivo conhecido) antes de qualquer outra coisa**;
  exit 0 não é prova de checkout.
- **`/tmp` cheio é recorrente, não acidente.** O tmpfs de 512 MB estava em
  100% e quebrou o primeiro `diff` ("No space left on device") — o mesmo
  `/tmp` cheio que o relatório do fix da câmera diz ter perdido o primeiro
  fix. Lição: **scratch no workspace, nunca em `/tmp`**, para diffs,
  patches e arquivos de verificação (o `ride_revert.diff` vive no
  workspace por isso).
- **O bloqueio de segurança muda o formato da entrega, não o rigor.**
  Sem poder rodar git/Blender/Godot, o trabalho virou: provar o diff por
  leitura (2 hunks, 177 ossos + 1 comentário, hashes dos dois lados),
  deixar o patch como arquivo exato em vez de transcrevê-lo (transcrição
  de 371 linhas seria erro certo), e escrever os passos de verificação
  como checklist executável — incluindo o passo 0 que a própria V-VAL-9
  deixou em aberto (confirmar o HEAD). Um plano bloqueado bem amarrado
  vale mais que um revert aplicado sem prova.
- **A verificação tem que começar pelo FK global, não pelo osso do fix.**
  É a lição central da V-VAL-9, e este plano a aplica: o passo 2 verifica
  pelve/mãos/extensão antes de qualquer render ou commit — o joelho
  (~43°) era o sintoma que motivou o fix errado, e o tronco inclinado
  (~52–55°) é o parâmetro que não discrimina nada.
- **"Rig certo" ≠ "ação certa", e o remoto anda durante o trabalho.**
  A ponta da branch estava em `a455221` quando a tarefa foi lançada; o
  HEAD do repo (`64d547e`) é outra branch. Registrar os dois hashes e
  re-verificar antes de afirmar qualquer coisa sobre o remoto.
