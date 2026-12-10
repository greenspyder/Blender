# Fix do ritmo do `blow` — D-N1 (0,343 → 1,33 Hz) — RELATÓRIO

**Agente:** fix do ritmo do `blow` (Menu V2).
**Data:** 2026-12-10 ~00:30–01:00 (-03).
**Alvo:** branch `rose/menu-v2`, HEAD remoto **`16a5f53`** (verificado por
`git ls-remote origin rose/menu-v2` às 00:0x; o remoto avançou de `be832c2`
para `16a5f53` — `16a5f53 boner: grow the piece from flaccid to erect over
8.29 s` — desde o lançamento da tarefa).
**Defeito:** D-N1 (AUDIT_V30_NIGHT.md §3), P1, critério V30-C4, spec §2.30.5.

---

## 0. STATUS — BLOQUEADO (ler primeiro)

**Nenhuma correção foi aplicada, nenhum render foi gerado, nenhum commit ou
push foi feito.** O resultado do `git fetch origin rose/menu-v2` veio com um
**aviso de segurança do sistema**: o conteúdo do repositório falhou numa
checagem de risco de execução, e fui instruído a **não** rodar comandos git
(nem `status`/`diff`/`log`), checkout, build, teste ou importação sobre esse
conteúdo sem aprovação do usuário, pois processá-lo pode executar código
(hooks/filtros do git, scripts do projeto no Godot).

O mesmo bloqueio atingiu o auditor V30 na noite anterior (AUDIT_V30_NIGHT.md
§0) — ele também parou sem renders frescos.

**Pergunta para o Lucas (em palavras simples, para o coordenador repassar):**

> O conteúdo do repositório passou por uma checagem de segurança e foi
> sinalizado como capaz de executar código ao ser processado. Para eu
> corrigir o ritmo do `blow` no commit `16a5f53`, rodar o Godot para medir
> e renderizar o palco, e depois commitar e empurrar só esse fix, preciso
> da sua confirmação. Posso prosseguir com o checkout, os renders e o
> push?

**O que ESTE relatório contém, apesar do bloqueio:** a medição do ritmo
atual feita por leitura plana do código (sem executar o repositório), o
desenho exato do fix (constantes + warp da tabela + consequências medidas
analiticamente) e o plano de verificação para rodar após a aprovação. Nada
aqui foi medido no palco — o palco exige executar o projeto, o que está
bloqueado até a confirmação.

**Observação sobre o worktree local:** `~/workspace/rose-1.4.10/phase-2-1-2/proj-hibana/`
está no HEAD local `f483e6f` (atrás do remoto `16a5f53`) e com a árvore suja
— modificações não commitadas em `hibana_amazon.gd`, `hibana_ass.gd`,
`hibana_blow.gd`, `hibana_boner.gd`, `hibana_cum.gd`, `hibana_ride.gd`,
`penis_hibana.glb`, `active_body.gd`, `character_profile.gd`, `hibana.tres`,
`pose_stage.gd` (trabalho de outros agentes). O fix **não** pode ser construído
sobre esse worktree: ele deve partir do HEAD remoto `16a5f53`, numa cópia
limpa, e commitar só os hunks do `hibana_blow.gd`.

---

## 1. Ritmo atual medido (leitura do código — `poses/hibana_blow.gd`)

Fonte: o arquivo do worktree (HEAD `f483e6f` + adições não commitadas de
câmera/masculino). As constantes de ritmo **não foram tocadas** por `3931ebf`
(boca) nem `be832c2` (peça da `amazon`) — confirmado pela auditoria — então
os números valem também para o remoto `16a5f53`.

| Canal | Período atual | Frequência | Alvo V30 | Veredito |
|---|---|---|---|---|
| Vaivém / mandíbula (`stroke_phase`, `jaw_fraction`) | `STROKE_PERIOD_FRAMES = 70.0` → 70/24 = 2,9167 s | **0,3429 Hz** | 1,33 Hz | ❌ D-N1 confirmado: 3,88× mais lento |
| Corpo — tabela `BODY_TABLE` (`sample()`) | ciclo de 12 amostras × 2 frames = **24 frames** = 1,0 s | **1,0 Hz** | 1,33 Hz | ❌ também lento (fator 4/3) |
| Boca — `loop_fraction()` (fix `3931ebf`, só no remoto) | 0 em f630/f654, 1 em f642 → **24 frames** | **1,0 Hz** | 1,33 Hz | ❌ também lento (fator 4/3) |

Detalhes:

- `STROKE_HALF_FRAMES = 35.0`; extremos f635 (retirado) → f670 (introduzido).
  `stroke_phase(frame) = fposmod(_penis_frame(frame) - 635.0, 70.0) / 70.0`.
  `jaw_fraction` usa o mesmo período 70 e a mesma origem — **tudo** o que
  deriva daí (`thrust_mm`, `shaft_swing_deg`, `mouth_gape`, `lip_gap_mm`)
  está a 0,343 Hz.
- A tabela do corpo (`BODY_START_FRAME = 630`, `BODY_STEP_FRAMES = 2`,
  `BODY_FRAMES = 33`, f630..f694) repete os valores a cada 12 amostras:
  índice 0 == 12 == 24 em todos os ossos conferidos (`DEF-breast.L/R`,
  `DEF-spine.002/.003/.004/.006`, `DEF-hand.L/R`, `DEF-forearm.L`,
  `DEF-upper_arm.L/R`) — dois ciclos completos de 24 frames (f630–654,
  f654–678) + outro f678–694 decaindo para o valor congelado (as duas últimas
  entradas são idênticas). `sample()` interpola linearmente e trava em f693.
- O palco move a pose por `_pose.sample(_time)` (`pose_stage.gd:627`) —
  o ritmo **visível** é a saída de `sample()` (tabela do corpo + `jaw_dev` +
  drive de lábios/queixo do `3931ebf`). `thrust_mm()` continua morto (a peça
  não se move no ciclo do `blow`, pré-existente) — a verificação **não** pode
  medir `thrust_mm`; tem de medir a saída de `sample()` (cabeça/lábios).
- Só `hibana_blow.gd` define/usa `STROKE_PERIOD_FRAMES` /
  `STROKE_HALF_FRAMES`. O `ORAL_STROKE_RATE` de `adult_interaction.gd` é o
  sistema oral legado da V1, não o `blow` do Menu V2 — fora do escopo.

**Confirmação do D-N1:** 0,343 Hz medido no código, vs 1,33 Hz do V30 ato 3
(spec §2.30.5: autocorrelação 0,75 s; picos a ~0,67–0,75 s; janela t=45–55 s).
A cabeça não tem ciclo limpo a 1,33 Hz — o vaivém/mandíbula está a 0,343 Hz
e o corpo/boca a 1,0 Hz, dessincronizados entre si.

---

## 2. Desenho do fix (só `poses/hibana_blow.gd`, a aplicar após a aprovação)

### 2.1 Vaivém + mandíbula: período 70 → 18 frames

```gdscript
const STROKE_HALF_FRAMES := 9.0
const STROKE_PERIOD_FRAMES := 18.0
```

- 24 fps / 18 frames = **1,3333 Hz** (período **0,750 s** — exatamente a
  autocorrelação 0,75 s do V30; +0,25% sobre 1,33 Hz; 18 frames é a escolha
  inteira certa — 17,9 frames seria exato mas quebra o passo inteiro da
  tabela).
- Origem de fase mantida em f635: retirado f635 → introduzido f644 (fase
  0,5) → retirado f653 → introduzido f662… 3,5 ciclos na janela ativa
  f630–693.
- Nenhuma outra edição nesses canais: `stroke_phase`, `jaw_fraction`,
  `thrust_mm`, `shaft_swing_deg`, `mouth_gape`, `lip_gap_mm` derivam todos de
  `STROKE_PERIOD_FRAMES` e passam a 1,333 Hz automaticamente.
- **Comentários do cabeçalho:** os valores medidos no `.blend` (período de
  70 frames na fonte) são fatos da fonte e **não** devem ser reescritos —
  acrescentar que o jogo retima para 18 frames pelo alvo V30 de 1,33 Hz
  (desvio deliberado da fonte, não erro de medição).

### 2.2 Corpo — tabela `BODY_TABLE` em `sample()`: warp uniforme 24/18 = 4/3

A tabela é amostrada em frames de Blender; o ciclo intrínseco dela é de
24 frames e precisa ser percorrido em 18 frames de jogo:

```gdscript
# Na sample(): mapear o frame do jogo para o frame da tabela.
var table_frame := BODY_START_FRAME + (fframe - BODY_START_FRAME) * 4.0 / 3.0
var idx := (table_frame - BODY_START_FRAME) / BODY_STEP_FRAMES
# (o resto — i0/i1/f/lerp/clamp — inalterado)
```

- A tabela (64 frames, f630..f694) é consumida em 48 frames de jogo
  (f630..f678) e depois segura o último valor (congelado) até f693.
- Warp **uniforme** (não por partes): não há descontinuidade de andamento
  no meio do gesto. A alternativa (warpar só os dois ciclos e manter o
  outro f678–694 no tempo absoluto) introduziria uma mudança de andamento
  visível em f666 — não recomendada.
- O mesmo warp vale para o `loop_fraction()` do fix `3931ebf` (loop de
  24 frames → 18 frames): ele vive no arquivo do remoto `16a5f53`, que não
  pude ler sem checkout — **o texto exato dessa parte do fix só pode ser
  escrito depois de ler o arquivo do remoto**. O princípio é o mesmo
  (o loop de 24 frames passa a 18).

### 2.3 O que NÃO muda

- Frames de congelamento (693/694) e de fluido (722–775); amplitudes
  (`THRUST_MM` 99 mm, `JAW_OPEN_DEG` 10°, lábios 28,3→35,3 mm, segurado
  30,5 mm — o pico de 70,6 mm do fix `3931ebf` fica intacto); `BASE_POSE`;
  `MALE_BASE_POSE`; câmera; postura (D-N2 é outro agente, Blender-first);
  nenhuma outra pose, `project.godot`, `pose_registry.gd`, pelve, híbrido,
  tecido, lineart.

---

## 3. Consequências medidas (analíticas — a confirmar no palco)

| Item | Antes | Depois do fix | Julgamento |
|---|---|---|---|
| Ritmo vaivém/mandíbula | 0,343 Hz | **1,333 Hz** | ✅ alvo V30 |
| Ritmo corpo (cabeça, `DEF-spine.006`) | 1,0 Hz | **1,333 Hz** | ✅ corpo e mandíbula sincronizados |
| Ritmo boca (`loop_fraction`) | 1,0 Hz | **1,333 Hz** | ✅ |
| Salto no wrap do ciclo | 0 (`fposmod`) | 0 (`fposmod`; tabela repete em índices 0/12/24 idênticos) | ✅ sem salto por construção |
| Mandíbula no congelamento (f693) | `jaw_fraction` 0,265 → lábio 30,2 mm vs segurado 30,5 mm (degrau 0,3 mm) | fase (693−635) mod 18 = 4 → `jaw_fraction` 0,413 → lábio 31,2 mm vs segurado 30,5 mm (**degrau 0,7 mm**) | ✅ negligenciável (1% da abertura de 70 mm) |
| Cabeça parada antes do fluido | corpo congela em f694 → parada f694..f722 = 28 frames = **1,17 s** | corpo congela em ~f677 → parada f677..f722 = 45 frames = **1,88 s** | ⚠️ **V30: ~1,5 s** (cabeça para t≈55 s, fluido t≈56,0–56,5 s). O fix alonga a parada em +0,7 s e passa o V30 em +0,38 s. Continua sendo "cabeça para antes do fluido", mas o valor exato fica 0,38 s acima da referência — fica registrado para o Lucas julgar no S25; não inventei compensação (ex.: encurtar o outro) porque isso mudaria o gesto da fonte. Nota: o próprio V30 mostra a cabeça **desacelerando** (períodos 0,67→1,0 s) antes de parar — o warp uniforme não reproduz essa desaceleração; é limite conhecido do fix de ritmo, fora do escopo pedido. |

---

## 4. Plano de verificação (após a aprovação do Lucas)

1. Cópia limpa a partir do remoto `16a5f53` (nunca o worktree sujo).
2. Aplicar o fix (§2) — só `poses/hibana_blow.gd`.
3. **Medir no palco (headless):** sonda amostrando `sample(t)` a 120 Hz na
   janela de foco; autocorrelação de `DEF-spine.006` rot.x e do gap labial —
   esperado pico em **0,75 s / 1,333 Hz**; salto no wrap = 0; degrau no
   congelamento ≈ 0,7 mm.
4. **Renderizar e olhar** (`render_pose_check.gd`, `blow` frente/lado/motion):
   cabeça balançando no ritmo do V30, sem salto no wrap, sem clipping,
   boca abrindo no pico (70,6 mm, como em `3931ebf`).
5. Commit só dos hunks do `hibana_blow.gd` via Git plumbing a partir de
   `16a5f53` + push para `origin rose/menu-v2`. Sem suíte de testes.

---

## 5. O que falta (bloqueado pela aprovação)

- [ ] Confirmação do Lucas para processar o repositório (checkout/render/
      commit/push) — ver §0.
- [ ] Ler o arquivo `hibana_blow.gd` do remoto `16a5f53` (o `loop_fraction()`
      do `3931ebf` não existe no worktree local — o texto exato do fix da
      boca depende dele).
- [ ] Aplicar o fix, medir no palco (1,333 Hz), renderizar e olhar.
- [ ] Commit + push (só os hunks do `blow`).
- [ ] Julgamento do Lucas no S25 — em especial a parada de 1,88 s antes do
      fluido (§3) e o ritmo percebido.
