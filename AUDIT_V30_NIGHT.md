# Auditoria visual V30 — Menu V2 (noite 2026-12-09/10)

**Auditor:** agente de auditoria visual V30 (coordenador noturno).
**Data:** 2026-12-10 ~00:00–01:30 (-03).
**Referência:** V30 (§2.30 da spec), frames em `reference_frames/hibana_code_arct_main/`.
**Alvo:** branch `rose/menu-v2`, HEAD remoto **`be832c2`** (verificado por `git ls-remote origin rose/menu-v2` às 23:59 e confirmado pelo `MEMORY.md` — fix da peça da `amazon`, `3931ebf..be832c2`).

---

## 0. STATUS — BLOQUEADO (ler primeiro)

**Os renders frescos no HEAD remoto NÃO foram produzidos.** O resultado da minha chamada `git ls-remote`/`git fetch` veio com um **aviso de segurança do sistema**: o conteúdo do repositório falhou numa checagem de risco de execução, e fui instruído a **não** rodar comandos git (nem `status`/`diff`/`log`), checkout, build, teste ou importação sobre esse conteúdo sem aprovação do usuário, pois processá-lo pode executar código (hooks/filtros do git, scripts do projeto no Godot).

**Consequência direta:**

- A cópia limpa `audit-v30-clean/` **continua em `1598fdd`** — NÃO foi atualizada para `be832c2`.
- **Nenhum render novo foi gerado** (nem `render_pose_check.gd`, nem adaptação com roupa OFF).
- Nenhum commit, push ou correção foi feito (como manda a tarefa).

**Pergunta para o Lucas (em palavras simples, para o coordenador repassar):**

> O conteúdo do repositório passou por uma checagem de segurança e foi sinalizado como capaz de executar código ao ser processado. Para eu atualizar a cópia limpa para o commit `be832c2` e rodar o Godot nela para renderizar as 7 poses, preciso da sua confirmação. Posso prosseguir com o checkout e os renders?

**O que ESTE relatório contém, apesar do bloqueio:** a auditoria completa do que é verificável sem executar o repositório — spec §2.30 lida, 4 frames V30-chave olhados, **15 renders existentes olhados um a um**, código das poses lido (ritmos), e o cruzamento com a auditoria de estado (`MENU_V2_STATE_AUDIT.md`) e o `MEMORY.md`. Os defeitos novos abaixo são **candidatos com evidência**, cada um marcado com o que falta para confirmar no render fresco em `be832c2`. Nada aqui deve ser tratado como veredito final sobre o HEAD atual — os renders usados são do HEAD ~`f483e6f` (09/12, antes dos fixes da boca `3931ebf` e da peça da `amazon` `be832c2`).

**Observação pré-existente sobre a cópia limpa** (vista no `git status` antes do bloqueio): a working tree de `audit-v30-clean/` tem deleções não commitadas (`.gitattributes`, `.github/workflows/*`, entre outros). A cópia não está pristina — o follow-up deve restaurá-la (`git checkout -- .` ou equivalente) ao atualizar para `be832c2`, dentro da aprovação acima.

---

## 1. O que foi verificado (sem executar o repositório)

| Item | Fonte | Resultado |
|---|---|---|
| Spec §2.30 (V30, 5 atos, V30-C1–C10) | `VIDEO_REPRODUCTION_SPEC.md` L6746–6890 | Lida na íntegra |
| Frames V30-chave | `reference_frames/hibana_code_arct_main/f_001.png` (ato 1, look-back), `f_045.png` (ato 3, oral), `f_077.png` (ato 4, close traseiro), `f_080.png` (ato 5, titjob) | Olhados |
| Renders existentes do jogo | `pose_render_check/audit_head_<pose>_{front,side,motion}.png` (21 arquivos, HEAD ~`f483e6f`, 2026-12-09) | 15 olhados um a um: `base` front/side, `ride` front/side, `blow` front/side/motion, `ass` front/side, `amazon` front/side, `boner` front/side, `cum` front/side |
| Código das poses (ritmos) | `audit-v30-clean/DynamicInteraction/game/poses/hibana_*.gd` (HEAD `1598fdd`; as constantes de ritmo não foram tocadas por `3931ebf`/`be832c2`) | Lido — ver §2 |
| Script de render | `delta-tools/render_pose_check.gd` (78 linhas) | Lido — ver §5 |
| Estado conhecido | `MENU_V2_STATE_AUDIT.md` (§§3.3, 4.2–4.4, 5–7, 14–16) + `MEMORY.md` | Cruzado — ver §4 |

**Limite dos renders existentes:** todos são **roupa ON**, câmara larga de corpo inteiro, fundo preto sem ambiente. Não existe render roupa OFF neste conjunto, nem close de rosto, nem render do botão "Olhar". O script `render_pose_check.gd` não alterna roupa — o follow-up precisa adaptá-lo (ver §5).

---

## 2. Ritmos medidos no código (fonte: `hibana_*.gd` em `1598fdd`)

| Pose | Ritmo no jogo | Alvo V30 | Veredito |
|---|---|---|---|
| `ride` | **0,6 Hz** (40 frames @ 24 fps, período 1,667 s) | Ato 2: **0,62 Hz** (V30-C2) | ✅ OK (diferença 3%) |
| `boner` | **0,6 Hz** (40 frames, pico f220) | Ato 2: **0,62 Hz** | ✅ OK |
| `amazon` | **1,2 Hz** (20 frames, período 0,833 s) | Ato 4: **1,20 Hz** (V30-C3) | ✅ OK |
| `ass` (antiga) | **0,6 Hz** (40 frames, dois pulsos) | Ato 2: 0,62 Hz / Ato 4: 1,20 Hz | — MOOT: pose sendo substituída pela nova `ass` (reverse cowgirl, agente em andamento) |
| `blow` | **0,343 Hz** (período de 70 frames; extremos f635 retirado → f670 introduzido; `THRUST_MM` 99,0) | Ato 3: **1,33 Hz** (V30-C4) | ❌ **P1 — ver D-N1** |
| `cum` | Sem ciclo (corpo congelado no foco; só o fluido anima, f779–839) | Ato 5: evento único crescente de fluido | Fluido ausente no palco (conhecido #10) — ver D-N9 |

**Detalhe do `blow`:** o próprio `.gd` admite que o movimento da cabeça/boca não se ajusta a nenhum período único ("senoidal na fase do vaivém de 70 frames; pior resíduo relativo ~1,0 em todos os períodos 18–70"). Ou seja: não existe um balanço de cabeça a 1,33 Hz no `blow` — só o ciclo de 70 frames (0,343 Hz) da peça. A boca está num ciclo separado de 24 frames (1,0 Hz, `loop_fraction()` do fix `3931ebf`), também abaixo dos 1,33 Hz.

**Coincidência que NÃO é defeito:** no `blow`, a ação da personagem termina em f693 e o fluido começa em f722 — **29 frames = 1,2 s de cabeça parada antes do fluido**, próximo dos ~1,5 s do V30 ato 3 (cabeça para por t≈55 s, fluido em t≈56,0–56,5 s). O padrão "cabeça para antes do fluido" existe no jogo. O que falta é o ritmo durante a fase ativa.

---

## 3. DEFEITOS NOVOS (candidatos — confirmar no render fresco em `be832c2`)

Critério estrito: qualquer mínima discrepância vs o V30 é defeito. Prioridade: P1 = quebra a semelhança; P2 = visível; P3 = sutil. "Confirmar em `be832c2`" indica o que o render fresco precisa mostrar.

### D-N1 — P1 — `blow`: ritmo 3,9× mais lento que o V30 ato 3

- **O que está errado:** o ciclo do `blow` é de 70 frames = **0,343 Hz**; o V30 ato 3 é **1,33 Hz** (período 0,75 s ≈ 18 frames). O balanço da cabeça (a peça entrando/saindo da boca) no jogo é ~3,9× mais lento que a referência. A cabeça não tem nenhum ciclo limpo a 1,33 Hz (resíduo ~1,0 em todos os períodos 18–70, conforme o próprio `.gd`).
- **Frame V30:** `f_045` (ato 3, 34,458–61,083 s); critério V30-C4.
- **Confirmar em `be832c2`:** medir o período do balanço da cabeça no palco (frames por ciclo no motion). O número vem do código (`STROKE_PERIOD_FRAMES := 70`), que não mudou em `3931ebf` — a confirmação é sobretudo visual (o movimento precisa *parecer* 1,33 Hz).
- **Nota:** o fix é de ritmo/animação (provavelmente Blender-first: o ciclo de 70 frames vem do `hibana_blow.blend`), não de câmera. Não confundir com o fix da boca (`3931ebf`, já entregue — a boca abre; o que falta é o ritmo).

### D-N2 — P1 — `blow`: postura deitada/horizontal vs oral ereta do V30 ato 3

- **O que está errado:** nos renders `audit_head_blow_front/side/motion`, ela está **deitada na horizontal** (corpo estendido, pernas esticadas, cabeça à direita, flutuando no ar — confirmado também em `MENU_V2_STATE_AUDIT.md` §4.2: "A `blow` flutua horizontal no ar"). No V30 ato 3 (`f_045`) ela está **ereta/ajoelhada de frente para a câmera**: cabeça e ombros em close frontal 3/4, torso vertical atrás, o torso uniformizado dele atrás dela. O eixo do tronco no jogo é horizontal (~90° de diferença de orientação); a cabeça está baixa e de perfil, não em 3/4 olhando para cima/para a câmera.
- **Frame V30:** `f_045`; §2.30.5.
- **Confirmar em `be832c2`:** o `blow` foi tocado só na boca por `3931ebf` — a postura vem do `.blend` e não deve ter mudado, mas confirmar no render fresco (frente + lado).
- **Nota:** o enquadramento close do rosto é do agente de câmera/framing do `blow` (já coberto — não listar). O que é novo aqui é a **postura do corpo** (deitada vs ereta), que nenhuma câmera resolve: é trabalho de pose (Blender-first, provavelmente).

### D-N3 — P1 — Personagem (todas as poses): massa escura cobre a cabeça por trás e esconde o cabelo lilás

- **O que está errado:** em **todas** as vistas traseiras/laterais (`ride` side, `boner` side, `ass` side, `cum` side, `base` side), a cabeça é uma **massa escura cinza-chumbo** (capuz/cabelo) que cobre a cabeça inteira por trás e se ergue acima dela como uma barbatana/capuz — o cabelo lilás **não aparece por trás**. No V30, visto por trás, o elemento dominante é o **cabelo longo, ondulado, lilás/rosa claro** caindo sobre ombros e costas (`f_001`: o cabelo lilás emoldura e cobre as costas; `f_077`: o cabelo não está no quadro, mas nas vistas 3/4 traseiras o lilás é o que se vê). De frente o cabelo lilás aparece (bob claro), mas por trás some.
- **Frames V30:** `f_001` (ato 1), `f_045` (o cabelo emoldura o rosto), `f_077` (ato 4); §2.30.1.
- **Confirmar em `be832c2`:** render traseiro com roupa OFF (sem o capuz do uniforme) para separar as causas: (a) é o capuz do uniforme cobrindo o cabelo, ou (b) é o verso do cabelo (mesh escuro por trás). Se com roupa OFF o cabelo lilás aparecer por trás, o culpado é o uniforme; se não, é o cabelo.
- **Nota:** não é o "franja branca" do lineart (§4.4 da auditoria de estado, já conhecido/limite do lineart — lineart está fechado, não mexer). Isto é massa/cor, não linha.

### D-N4 — P1 — Personagem (todas as poses): tom de pele claro demais vs o moreno do V30

- **O que está errado:** a pele dela nos renders (pernas, braços, rosto) é **bege claro/pálida**. No V30 a pele é **morena, tom médio-escuro** (`f_001`, `f_045`, `f_077`, `f_080` — pernas, braços, nádegas e seios com o mesmo tom médio-escuro, com manchas redondas de brilho claro). A diferença é de ~2 tons e quebra a semelhança da personagem à primeira vista.
- **Frames V30:** `f_001`, `f_080`; §2.30.1.
- **Confirmar em `be832c2`:** comparar o tom sob a iluminação do palco vs a referência — se for o material, o fix é de material; se for a luz do palco lavando o tom, o fix é de iluminação. O render fresco precisa incluir um plano com a pele em luz neutra.
- **Nota:** o vestido branco e a jaqueta escura leem com as cores certas nos mesmos renders — o desvio é específico da pele.

### D-N5 — P2 — Personagem: cabelo curto (bob) nas vistas frontais vs longo e ondulado no V30

- **O que está errado:** nas vistas frontais (`base` front, `amazon` front, `cum` front) o cabelo lê como um **bob curto até os ombros**. No V30 o cabelo é **longo, ondulado, passando dos ombros**, emoldurando o rosto (`f_045`) e caindo sobre ombros e costas (`f_001`).
- **Frames V30:** `f_001`, `f_045`; §2.30.1.
- **Confirmar em `be832c2`:** a vista lateral do `blow` mostra o cabelo chegando ao peito (mais longo), então a evidência é ambígua — é preciso um **close frontal** para medir o comprimento real. P2 (e não P1) por essa ambiguidade.
- **Nota:** se confirmado, o fix é de modelo (cabelo), não de pose.

### D-N6 — P2 — `cum`: pose ajoelhada ereta não corresponde nem à fonte nem ao V30 ato 5

- **O que está errado:** os renders `audit_head_cum_front/side` mostram ela **ajoelhada ereta** (tronco vertical, cabeça baixa, braços ao lado). O próprio `hibana_cum.gd` declara a pose como **"reclinada/supina"** — a renderização não reproduz a fonte declarada. E o V30 ato 5 (`f_080`) é outra coisa: **tronco frontal, seios nus no centro do quadro, peça vertical entre os seios, as duas mãos dela segurando a peça**. O jogo **não tem pose de titjob** (a spec §2.30.10 já registra: pose futura, Blender-first).
- **Frame V30:** `f_080`; §2.30.7, §2.30.10.
- **Confirmar em `be832c2`:** o `cum` não foi tocado desde `f483e6f` — confirmar se a pose renderizada continua ajoelhada. A parte acionável agora é o fluido (D-N9); a pose de titjob é trabalho futuro (Blender-first), não um fix de código.
- **Nota:** não listar "falta a pose de titjob" como tarefa de código — é lacuna de pose, futura, por decisão de escopo (a spec já a marca assim).

### D-N7 — P2 — Roupa (todas as poses): vestido branco comprido no lugar da calcinha branca do V30 ato 1

- **O que está errado:** com roupa ON, ela veste um **vestido/saia branca comprido** (até o meio da coxa, evasê rígido) por baixo da jaqueta escura. No V30 ato 1 (`f_001`) a roupa é **blusa escura + calcinha branca** — a calcinha cobre as nádegas mas a **forma redonda das nádegas lê através dela**; não há vestido. Nos atos 3–5 a blusa está **aberta no peito (seios nus) mas as mangas continuam nos braços** — a parte de cima abre na frente, não some. No jogo, com roupa ON, o peito fica coberto pelo vestido e o quadril fica escondido sob a saia evasê.
- **Frame V30:** `f_001` (ato 1), `f_045`/`f_080` (atos 3–5, blusa aberta); §2.30.1.
- **Confirmar em `be832c2`:** render roupa OFF (o que aparece sem a roupa — a calcinha existe como peça separada?) e roupa ON frontal da `base`. A rigidez do vestido é o defeito conhecido #12 (bloqueado, aguardando o Lucas) — o que é **novo aqui é a identidade da peça** (vestido vs calcinha + blusa aberta), não a rigidez.
- **Nota:** o vestido é peça do modelo-fonte (amplected), não invenção do jogo — o fix é de guarda-roupa/modelo, não de pose.

### D-N8 — P3 — Personagem (todas as poses): salto alto escuro em todas as poses

- **O que está errado:** ela usa **sapato de salto alto escuro** em todas as poses. No V30, o único pé visível (`f_080`, canto direito do ato 5) está **descalço**.
- **Frame V30:** `f_080`.
- **Confirmar em `be832c2`:** evidência fraca (um só pé, numa borda de quadro) — P3, sutil. Se o modelo-fonte tem o salto, é decisão de guarda-roupa, não defeito de pose.

### D-N9 — P1 (informação nova para o agente de fluido) — `cum`/`blow`: o fluido do `.blend` tem TRÊS ondas; o V30 tem UM evento crescente por ato

- **O que está errado (na especificação do fluido, não no palco):** o `hibana_cum.gd` documenta o fluido (`cum.001`) em **três ondas** (f779–796, f800–820, f820–839; 60 frames, 2,5 s). O V30 mostra **um único evento crescente por ato** (V30-C10, §2.30.8): ato 3 — filete no canto da boca t≈56,0–56,5 s → fio contínuo t≈57–58 s; ato 5 — filete fino t≈89,75 s → dois filetes t≈91 s → filetes grossos até o fade-out. **O V30 NÃO mostra três ondas.** O `cum` do `.blend` (e o V28) são a origem das três ondas — não o V30.
- **Frames V30:** `f_045` (ato 3, denso `dense_fluid_oral`), `f_080` (ato 5, denso `dense_fluid_titjob`); V30-C5, V30-C6, V30-C10.
- **Confirmar em `be832c2`:** nada a confirmar no palco — o fluido ainda é só rótulo ("fluido 100%" no `audit_head_blow_motion.png` sem nenhum fluido visível). A correção é de **especificação para o agente de fluido**: um evento crescente por ato, por gravidade, sem jato, sem pulso, persistindo como estado (o fluido do ato 3 persiste no ato 4 — a peça chega molhada).
- **Nota:** a ausência de visual de fluido é o defeito conhecido #10 da auditoria de estado, com agente de fluido no plano da noite (§16) — **verificar se esse agente já está rodando**; se sim, este item é confirmação + correção de especificação para ele, não trabalho novo. O que é novo é a correção "três ondas → um evento crescente".

---

## 4. O que NÃO foi listado (já coberto, corrigido ou fora do escopo)

| Item | Por que não está na lista de novos |
|---|---|
| Lâmina do vestido na `ass` (D-ASS-1) | **Corrigido** em `1598fdd` (repeso da saia; Zmin −0,956 → −0,635). Os renders antigos ainda mostram a lâmina porque são pré-fix. |
| Peça não engajada na `ass` (D-ASS-2) | **Confirmado**, com agente da nova pose (reverse cowgirl, autorizado 23:52). |
| Boca não abria | **Corrigido** em `3931ebf` (pico 70,6 mm em f642, alvo 70,0 mm). Os renders antigos mostram a boca fechada porque são pré-fix. |
| Peça flutuando na `amazon` | **Corrigido** em `be832c2` (base→pelve dele 284,0 → 77,9 mm). Os renders antigos mostram o estado pré-fix. |
| Nádegas quadradas (pelve +30/+39/+56 mm; redondeza 0,69 vs 0,76) | Defeito #1 da auditoria de estado — **agente do método bind** (rig fix). |
| Barriga/cintura fina na `base` | Defeito #2 — **agente de qualidade** (braços + barriga). |
| Braços deformados na `amazon` | Defeito #3 — **agente de qualidade**. |
| `boner` (pêndulo rígido de cabeça, etc.) | **Agente da `boner`** rodando (defeito #6). Os stills do `boner` são quase idênticos aos do `ride` — não listar. |
| Rigidez do vestido / remoção impossível | Defeito #12 — **bloqueado**, aguardando o Lucas. (A identidade da peça é D-N7; a rigidez não é nova.) |
| Peça ausente do palco | Defeito #11 — **agente de controle da peça** (por isso a peça não aparece em nenhum dos 15 renders). |
| Câmera corta o par / framing do `blow` | Defeitos #16 — **agentes de câmera** (casal; framing do `blow`). |
| Affordance | **Agente da noite** (§16). |
| Mãos/braços do masculino | **Agente dedicado**. A mão dele no quadril dela em `f_077` é referência para ele, não defeito novo. |
| Lineart | **Fechado** por decisão do Lucas — não mexer. (A "franja branca" no `ass` front é limite conhecido do lineart, §4.4.) |
| Palco passivo / sem toque / sem ambiente | Defeitos #13/#15 — híbrido (em andamento, não commitado) e quarto (futuro, pós-correção/S25). O vazio preto e a flutuação são limitação do palco, não da pose. |
| Olhar para trás (N2) | **Agente N2** — já pousou (`ef998c2`, botão "Olhar" manual segurado). Sem render dedicado do Olhar neste conjunto — **não avaliado** (ver §6). |
| Sem pulso da peça / sem contração das bolas / sem reação ao fluido / sem alternância das nádegas / sem jato aéreo | Achados negativos V30-C10 — o jogo **não** os tem (o `.blend` confirma: `BALLS_CONTRACT := false`; sem pulso). Conformidade, não defeito. |

---

## 5. Procedimento para o render fresco (follow-up, após a aprovação)

Script existente (lido, não executado): `delta-tools/render_pose_check.gd` — usa o caminho real do palco (`PoseRegistry` → `pose_stage.tscn`), 960×720, câmara lateral `(2.6, 0.8, 0)` → `_side.png`, frontal `(0, 0.8, 2.6)` → `_front.png`, motion ON por 60 frames → `_motion.png`, todos com `err=0` esperado. Uso (no diretório `DynamicInteraction/game`, sob Xvfb):

```bash
xvfb-run -a <godot> --script delta-tools/render_pose_check.gd -- <pose_id> <out_prefix>
# por pose: base ride blow amazon ass boner cum  (7 poses)
```

**Adaptações necessárias para a auditoria completa (o script atual não faz):**

1. **Roupa OFF:** o script não alterna roupa — todos os renders existentes são roupa ON. Adaptar para renderizar cada pose com roupa ON e OFF (a roupa OFF é indispensável para auditar seios, nádegas, pele e o cabelo por trás sem o capuz).
2. **Close de rosto:** o `blow` precisa de um close frontal 3/4 do rosto (o enquadramento do V30 ato 3) — coordenar com o agente de câmera/framing do `blow`, sem duplicar.
3. **Olhar:** render dedicado do botão "Olhar" segurado (a `ass` + o N2) para auditar o V30-C9 (rosto em 3/4, os dois olhos, sorrindo, segurado).
4. **Saída:** gravar em `pose_render_check/` com prefixo distinto (ex.: `v30b_<pose>_...`) para não sobrescrever os `audit_head_*` (HEAD ~`f483e6f`).
5. **Um processo Godot por vez** no mesmo projeto (regra da casa).

**Ritmos a medir no palco (não só no código):** período do balanço da cabeça no `blow` (alvo 1,33 Hz / 0,75 s); período do vaivém no `ride`/`boner` (alvo 0,62 Hz / 1,61 s) e na `amazon` (alvo 1,20 Hz / 0,83 s) — medir por autocorrelação da posição do quadril/cabeça no motion, como os `measure_v30_rhythm*.py` fizeram no V30.

---

## 6. O que NÃO pôde ser avaliado (lacunas desta auditoria)

- **Roupa OFF:** nenhum render OFF existe — seios (forma, P-3/P-4 do V5 vs o V30), nádegas nuas (redondeza vs `f_077`, fenda), pele nua e cabelo por trás sem o capuz.
- **Rosto/olhos em close:** o rosto raramente é visível de frente nos renders largos (e cortado na `base` lateral — enquadramento da ferramenta, não defeito do produto). Olhos grandes azul-ciano com brilhos flor/estrela e cílios longos (§2.30.1) **não avaliáveis** nestes stills.
- **Olhar para trás segurado (V30-C9):** sem render do botão "Olhar".
- **Movimento:** os `_motion.png` são um só quadro após ~1 s, não uma trilha — ritmo avaliado pelo código (§2), não pelo vídeo do palco.
- **Mudanças de `3931ebf` (boca) e `be832c2` (peça da `amazon`):** os renders usados são anteriores aos dois fixes — a boca e a peça da `amazon` **não foram re-auditadas aqui**.
- **Fluido:** ausente do palco (só rótulo) — nada a olhar até o agente de fluido entregar.
- **`base` de corpo inteiro:** o V30 não tem plano ereto/parado de corpo inteiro (§2.30.11, lacuna honesta) — a `base` só pode ser auditada pelo desenho (§2.30.1), não por um ato.

---

## 7. Conformidades encontradas (o que o jogo já acerta vs o V30)

- Ritmos de `ride` (0,6 Hz), `boner` (0,6 Hz) e `amazon` (1,2 Hz) = alvos V30 (0,62 / 0,62 / 1,20 Hz).
- Cabeça para ~1,2 s antes do fluido no `blow` (f693 → f722), próximo dos ~1,5 s do V30 ato 3.
- Sem contração das bolas no source (`BALLS_CONTRACT := false`) — conforme V30-C10.
- Listras ciano + branca nas mangas e na cintura/barra do uniforme — conforme §2.30.1 (o uniforme escuro com as duas listras é o elemento mais fiel do modelo).
- Cinto/tira marrom com fivela — presente no jogo (visto na `base` front e no `blow` side), conforme o ato 3.

---

## 8. Resumo para o coordenador

**Bloqueio:** renders frescos em `be832c2` **não produzidos** — aviso de segurança do sistema sobre o conteúdo do repositório; preciso da confirmação do Lucas (ver §0) para o checkout e os renders.

**Defeitos novos (candidatos, a confirmar no render fresco):** 9 itens — **4 P1** (D-N1 ritmo do `blow` 0,343 vs 1,33 Hz; D-N2 `blow` deitada vs ereta; D-N3 massa escura escondendo o cabelo lilás por trás; D-N4 pele clara demais), **3 P2** (D-N5 cabelo curto; D-N6 `cum` ajoelhada vs fonte/V30 ato 5; D-N7 vestido no lugar da calcinha), **1 P3** (D-N8 salto alto), **1 P1 de especificação** (D-N9: três ondas → um evento crescente, para o agente de fluido).

**Nada disto duplica os agentes em andamento** (§4) — exceto D-N9, que é correção de especificação para o agente de fluido (verificar se ele já está rodando).

**Próximo passo:** após a aprovação, o follow-up atualiza `audit-v30-clean/` para `be832c2`, roda os 7×2 renders (roupa ON/OFF) + close do `blow` + Olhar (§5), e re-audita cada D-N contra o render fresco — em especial D-N3/D-N4 (que decidem se o problema é de modelo/material) e D-N1/D-N2 (que decidem se o `blow` precisa de re-pose no Blender.
