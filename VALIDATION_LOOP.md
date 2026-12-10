# Validação persistente — Menu V2 (o loop render→comparar→documentar→otimizar)

**Autoridade:** Lucas, 2026-12-10 00:33 (agente de validação persistente — "deixe um agente
sempre rodando depois de uma entrega apenas para validação com os vídeos") e 2026-12-10
00:26 (processo "nunca parar"). **Regra de registro:** Lucas, 2026-12-10 00:35 ("não perca
contexto e foco, anote o que aprender") — cada ciclo de validação deixa o seu registro aqui
(§10) e no relatório final.
**Branch:** `rose/menu-v2`. **Referências:** V1–V30, não só o V30
(`VIDEO_REPRODUCTION_SPEC.md`, `reference_frames/`). **Personagem:** Hibana (amplected).

> **O validador NÃO corrige, NÃO commita, NÃO empurra.** Ele valida, documenta as
> discrepâncias e dispara melhoria (brief para o coordenador). Uma entrega só é "resolvida"
> quando não há mais discrepância vs a referência — ou quando está documentada como
> bloqueada por um motivo técnico concreto, com plano de retomada. **Nunca parar no "só
> falta a validação do Lucas".**

---

## 1. Estado atual (snapshot desta sessão — 2026-12-10 ~00:36, -03)

**HEAD remoto — NÃO VERIFICADO nesta sessão.** O `git ls-remote` está bloqueado pelo aviso
de segurança do sistema (ver §8). Último HEAD remoto conhecido por relato de outro agente:
**pelo menos `79aa67c`** (mãos/pernas do masculino) — o agente da nova `ass` viu o remoto
avançar `be832c2` → `43ed801` (rig-fix da `ride`) → `79aa67c` durante o trabalho
(`newass/NEW_ASS_REPORT.md` §7). Antes disso, `16a5f53` (crescimento do `boner`) foi
verificado pelo agente do ritmo do `blow` em 2026-12-10 ~00:0x. **A ordem linear exata entre
`16a5f53`, `43ed801` e `79aa67c` não está estabelecida nas fontes desta sessão — não afirmar
que o remoto "está em" um commit específico sem verificar.** A primeira ação de cada ciclo é
confirmar o HEAD.

**Worktree local** `phase-2-1-2/proj-hibana/`: HEAD local `f483e6f`, **atrás do remoto e com
a árvore suja** (modificações não commitadas de outros agentes). Serve só como referência do
que existe — nunca como base de medição do remoto. Constantes de ritmo lidas nele nesta
sessão (`STROKE_PERIOD_FRAMES = 70.0`, sem `PIECE_GROWTH_KEYS`) batem com o remoto
pré-`16a5f53` nos pontos que `3931ebf`/`be832c2`/`16a5f53` não tocaram; onde tocaram, o
worktree está desatualizado — usar os relatórios de entrega, não o worktree.

### 1.1 Vereditos das entregas recentes (boca, peça da `amazon`, `boner` + nova `ass`)

| Entrega | Afirmação (relatório) | Validação desta sessão | Veredito |
|---|---|---|---|
| Boca `3931ebf` (drive dos lábios por translação) | Pico **70,6 mm** em f642, alvo 70,0 mm (diâmetro da haste) | Número coerente com o alvo (+0,9%); **nenhum render mostra a boca abrindo** — `diag_mouth_blow.png` e `blow_new_t1.250/t1.667_*` mostram ela de costas/deitada, rosto escondido; a boca nunca está em quadro num close frontal | **NUMERICAMENTE OK, VISUALMENTE NÃO CONFIRMADO** — ver V-VAL-2 |
| Peça da `amazon` `be832c2` (pelve dele +200 mm) | Base→pelve dele **284,0 → 77,9 mm**; ponta→pelve dela 76,7 mm (inalterada) | **Confirmado visualmente** em `amzfix2_side_off.png`: peça vertical entre as pernas dela, bolas/base repousando sobre a pelve dele, sem vão, sem flutuar. Em `amzfix2_front_off.png` (vista lateral) a peça fica escondida atrás da coxa — a conexão só é visível em 1 ângulo. O fix desvia do Blender (lá ele está no chão e a peça flutua) — desvio documentado e na direção pedida pelo Lucas | **CONFIRMADO (1 ângulo)** — re-confirmar no render fresco com 2 ângulos; discrepâncias restantes na mesma pose são de personagem, não da peça |
| `boner` `16a5f53` (crescimento da peça, 8,29 s) | Haste (corda `Bone`→`Bone.002`) **51,8 → 73,3 mm (+41,5%)**; escala do `root` bate o `PENIS_BASE_POSE` a ~1e-5 | Números coerentes com o `.blend` (F-curve f1–f200). **Nenhum render mostra o crescimento**: `boner_growth_t0.png` é um close do rosto/cabelo (peça fora de quadro) e `boner_growth_t9.png` é a nuca dela (peça fora de quadro) — o enquadramento deriva com o vaivém | **NUMERICAMENTE OK, VISUALMENTE NÃO CONFIRMADO** — ver V-VAL-1 |
| Nova `ass` (reverse cowgirl) — **implementada, NÃO commitada** (`newass/hibana_ass_new.gd`, `NEW_ASS_REPORT.md`) | Base→pelve dele **8,6 mm** (conectada); ponta→pelve dela **52,8 mm** (engajada); 0,6 Hz; ele supino (`cum` re-derivado, SCALE=1.0, pelve +0,200 m padrão `amazon`); ela = `ride` rig.002 rodada 180° (FK 0,00 mm) | **Intenção legível:** em `newass_ass3_side.png` ela está sentada ereta sobre ele, de costas; em `newass_ass3_front.png` (lateral) o tronco ereto e a posição sentada leem. **Mas:** o masculino é uma massa emaranhada nos dois quadros (V-VAL-7); as mãos dela estão espalmadas em garra no peito (V-VAL-8); roupa OFF não existe (engajamento não visível — a peça fica escondida pelo vestido); rótulos `_side`/`_front` trocados de novo (V-VAL-5). O próprio relatório declara "não é um PASS pelo critério estrito" | **NÃO É PASS — melhoria disparada** (agente de melhoria lançado para masculino, pernas no motion, enquadramento, roupa OFF). Números FK plausíveis, mas sem verificação independente (modo leitura) e sem commit — validar de novo quando pousar |

### 1.2 Discrepâncias novas desta sessão (V-VAL — candidatas, a confirmar no render fresco)

Critério estrito: qualquer mínima discrepância vs os vídeos é defeito. P1 = quebra a
semelhança; P2 = visível; P3 = sutil. "Confirmar no render fresco" = o que falta para o
veredito final.

| # | Sev. | Discrepância | Evidência | Referência | Confirmar em |
|---|---|---|---|---|---|
| **V-VAL-1** | P1 (processo) | **Crescimento do `boner` sem prova visual.** Os renders `boner_growth_t0/t9` não enquadram a peça (t0: close do rosto; t9: nuca). O crescimento está provado só numericamente (escala + corda da haste) | `pose_render_check/boner_growth_t0.png`, `boner_growth_t9.png` (olhados nesta sessão) | V30 ato 2 (§2.30.3 — a peça cresce antes do vaivém; o foco f200–f400 já é ereto) | Re-render com **câmara fixa, plano largo, peça centrada** em t=0 / t=4 s / t=9 s, roupa OFF; medir o comprimento da haste no quadro |
| **V-VAL-2** | P1 (processo) | **Boca `3931ebf` sem prova visual.** Nenhum render mostra a boca aberta (70,6 mm). `diag_mouth_blow.png` e `blow_new_*` mostram ela deitada/de costas, rosto escondido | `diag_mouth_blow.png`, `blow_new_t1.250_front.png`, `blow_new_t1.667_front.png` (olhados) | V30 ato 3, `f_045` (boca ao redor da peça, sem atravessar o rosto); alvo 70 mm = diâmetro da haste | Close frontal 3/4 do rosto no `blow` em f642 (pico), peça engajada, roupa OFF; medir o gap labial no quadro |
| **V-VAL-3** | P2 (confirmação) | **Salto alto persiste com roupa OFF.** O salto escuro aparece em `amzfix2_*` e em `boner_nude_rear.png` com roupa OFF — é parte do modelo do corpo, não da roupa | `amzfix2_side_off.png`, `amzfix2_front_off.png`, `boner_nude_rear.png` (olhados) | V30 `f_080` (o único pé visível está descalço); D-N8 (P3) sobe para P2 pela confirmação roupa OFF | Render de pé/close da perna roupa OFF; decisão de guarda-roupa, não de pose |
| **V-VAL-4** | P2 (confirmação) | **Cabelo: domo liso por fora, comprido de lado — evidência continua ambígua por ângulo.** Em `boner_growth_t0.png` (frente) o cabelo lê como um domo/capuz lilás liso, sem mechas; em `boner_nude_side/rear.png` (trás) é um capuz com caudas curtas, não o cabelo longo ondulado. Mas em `amzfix2_front_off.png` (lateral) o cabelo cai longo até o meio das costas/peito | Renders acima (olhados) vs `f_045` (cabelo longo, ondulado, emoldurando o rosto, passando dos ombros) | V30 §2.30.1, `f_001`, `f_045`; D-N3 (P1, massa escura por trás) e D-N5 (P2, bob curto) | Traseira 3/4 + close frontal, roupa OFF, sem o capuz do uniforme — para separar "culpa do uniforme" de "culpa do cabelo" (o teste que o D-N3 já pedia e ainda não existe) |
| **V-VAL-5** | P3 (ferramenta) | **Rótulos `_side`/`_front` não descrevem o que o quadro mostra.** `amzfix2_side_off.png` lê como vista frontal dela; `boner_nude_side.png` lê como vista traseira. As câmaras são relativas ao mundo, não à direção que a pose olha — e o enquadramento deriva com o vaivém (V-VAL-1). O validador deve descrever o que o quadro mostra, não confiar no sufixo | Renders acima (olhados) | — (processo, não produto) | Na matriz de renders (§6): travar a câmara por pose, nomear pelo que se vê (`_face`, `_rear`, `_piece_close`), e registrar a posição da câmara no nome/relatório |
| **V-VAL-6** | P2 (confirmação) | **D-N2 e D-N7 persistem nos renders mais novos do `blow`.** `diag_mouth_blow.png` e `blow_new_t1.250_front.png` (conjunto mais recente que os `audit_head_*`) ainda mostram ela **deitada na horizontal** (D-N2) de **vestido branco comprido** (D-N7) — não são defeitos de renders velhos | `diag_mouth_blow.png`, `blow_new_t1.250_front.png` (olhados) vs `f_045` | V30 ato 3, §2.30.5 (oral ereta/ajoelhada de frente); §2.30.1 (blusa escura + calcinha branca no ato 1; blusa aberta no peito nos atos 3–5) | Render fresco do `blow` após o re-pose (D-N2, Blender-first); o D-N7 é de guarda-roupa/modelo |
| **V-VAL-7** | P1 | **Nova `ass`: masculino emaranhado.** Nos renders `newass_ass3_front/side` (roupa ON) ele é uma massa confusa de membros — não se lê um corpo supino coerente deitado sob ela. O próprio relatório declara: "não é um PASS pelo critério estrito" | `newass_ass3_front.png`, `newass_ass3_side.png` (olhados); `NEW_ASS_REPORT.md` §5–§6 item 1 | V30 atos 2/4 (o masculino existe como corpo, não como massa); V15 (POV traseiro) | Fix do masculino (dobrar a coluna dele — "bridge" — ou usar o masculino da `ride` reclinado); re-render lado + frente, roupa ON/OFF |
| **V-VAL-8** | P2 | **Nova `ass`: mãos dela em garra.** Em `newass_ass3_side.png` as mãos dela estão espalmadas na frente do peito, dedos longos e abertos, sem segurar nada — não é uma mão em repouso nem uma pegada | `newass_ass3_side.png` (olhado) | V30 (as mãos dela: na peça no titjob, `f_080`; na cabeça/joelho nos outros atos — nunca espalmadas em garra no peito) | Verificar se é o mesmo defeito de mãos já conhecido (agente de mãos) ou específico da base rodada; close das mãos, roupa OFF |
| **V-VAL-9** | P1 (decisão) | **Conflito rig.001 vs rig.002 — a base visual da `ride` está em disputa.** O agente da nova `ass` mediu que a `ride` rig.001/kat.002 (f231) é uma pose **reclinada/deitada** (pelve y=0,082, mãos y=−0,17 abaixo do chão, tronco ~55–70° da vertical) e usou a rig.002 (PC-confirmada) como base — divergindo da instrução inicial e, em aparência, da lição do "rig errado". Se a rig.001 for mesmo reclinada, o rig-fix `43ed801` entregou uma `ride` que não é a cavalgada sentada ereta que o Lucas confirmou no PC | `NEW_ASS_REPORT.md` §2.1; `newass_rig001_side/front/motion.png`; `RIGFIX_RIDE_REPORT.md` §5.3/§6 | V30 atos 2/4 (cavalgada sentada ereta); decisão do Lucas no PC (ride rig.002) | **Decisão do Lucas/coordenador pendente.** Comparação lado a lado: `ride` rig.001 (`43ed801`) vs `ride` rig.002 (`be832c2`), frente + lado, roupa ON/OFF — e o veredito sobre qual é a base visual certa (ou o splice com a `base` para endireitar o tronco) |

### 1.3 Defeitos herdados ainda abertos (da auditoria V30 — `AUDIT_V30_NIGHT.md` §3)

| # | Sev. | Defeito | Estado |
|---|---|---|---|
| D-N1 | P1 | `blow` a **0,343 Hz** vs **1,33 Hz** do V30 ato 3 (V30-C4); corpo a 1,0 Hz e boca a 1,0 Hz, dessincronizados | **ABERTO — fix desenhado, bloqueado.** `BLOW_RHYTHM_FIX_REPORT.md`: `STROKE_PERIOD_FRAMES` 70 → 18 + warp 4/3 na tabela; nada aplicado, nada commitado. Efeito colateral conhecido: a parada antes do fluido alonga para ~1,88 s (V30: ~1,5 s) — para o Lucas julgar no S25 |
| D-N2 | P1 | `blow` deitada/horizontal vs oral ereta do V30 ato 3 (~90° de orientação) | **ABERTO** — re-pose Blender-first (agente separado; `BLOW_REPOSE_HANDOVER.md`) |
| D-N3 | P1 | Massa escura cobre a cabeça por trás e esconde o cabelo lilás | **ABERTO** — ver V-VAL-4 (falta o teste roupa OFF traseiro) |
| D-N4 | P1 | Pele clara demais vs o moreno do V30 (~2 tons) | **ABERTO, evidência conflitante** — renders `audit_head_*` mostram bege pálido; `boner_nude_*` (olhados nesta sessão) mostram tom médio bronzeado. Provável efeito de iluminação do palco; falta o teste em luz neutra (§6) |
| D-N5 | P2 | Cabelo curto (bob) nas frontais vs longo e ondulado no V30 | **ABERTO** — ver V-VAL-4 (ambíguo por ângulo) |
| D-N6 | P2 | `cum` ajoelhada ereta — não corresponde nem à fonte ("reclinada/supina") nem ao V30 ato 5 (titjob, `f_080`) | **ABERTO** — pose de titjob futura, Blender-first (`TITJOB_POSE_REPORT.md`: definição pronta, bloqueada; nada criado) |
| D-N7 | P2 | Vestido branco comprido no lugar da calcinha branca + blusa aberta do V30 | **ABERTO** — ver V-VAL-6 (guarda-roupa/modelo, não pose) |
| D-N8 | P3→P2 | Salto alto escuro em todas as poses (V30: descalça, `f_080`) | **ABERTO** — ver V-VAL-3 |
| D-N9 | P1 (especificação) | Fluido do `.blend` em **três ondas**; o V30 tem **um evento crescente por ato** (V30-C10) | **ABERTO** — correção de especificação para o agente de fluido (verificar se já está rodando) |
| D-ASS-2 | P1 | Peça nunca engaja na `ass` antiga (ponta a ~0,745 m da pelve dela; a fonte tem o mesmo vão) | **EM ANDAMENTO — nova pose implementada, NÃO commitada.** `newass/hibana_ass_new.gd` + `NEW_ASS_REPORT.md`: reverse cowgirl (ele supino, ela sentada de costas, 0,6 Hz); base→pelve dele **8,6 mm**, ponta→pelve dela **52,8 mm** (FK, palco Godot). **Não é PASS:** masculino emaranhado (V-VAL-7), mãos em garra (V-VAL-8), pernas estranhas no motion, roupa OFF não renderizada; agente de melhoria lançado. **Não commitada por bloqueio** (§8) |
| Defeito #1 (estado) | P1 | Nádegas quadradas (pelve +30/+39/+56 mm; redondeza 0,69 vs 0,76) | **ABERTO — bloqueado** (agente do método bind; `BONER_IMPROVEMENT_REPORT.md` §2: o método bind falhou na verificação e NÃO foi commitado; re-derivação "walking" não resolve o termo cruzado) |
| Defeito #10 (estado) | P1 | Fluido ausente do palco (só rótulo) | **ABERTO** — renders `fluidv30_cum_*` existem e estão **na fila (§9)**, não validados nesta sessão |
| Defeito #11 (estado) | P1 | Peça ausente do palco (agente de controle da peça) | **ABERTO** — a peça não aparece em nenhum dos 15 renders `audit_head_*` |
| — | — | `shaft_swing_deg` medido mas nunca aplicado no `boner` (51,71°/37,40°/25,98°) | **ABERTO** — defeito separado, documentado (`BONER_IMPROVEMENT_REPORT.md` §3), para um próximo agente |

### 1.4 Conformidades já confirmadas (não reabrir sem evidência nova)

- Ritmos de `ride` (0,6 Hz), `boner` (0,6 Hz) e `amazon` (1,2 Hz) = alvos V30 (0,62 / 0,62 / 1,20 Hz).
- Cabeça para ~1,2 s antes do fluido no `blow` (f693 → f722), próximo dos ~1,5 s do V30 ato 3.
- Sem contração das bolas (`BALLS_CONTRACT := false`), sem pulso da peça, sem reação ao fluido, sem alternância das nádegas, sem jato aéreo — conforme V30-C10 (achados negativos).
- Listras ciano + branca nas mangas e na cintura/barra do uniforme; cinto/tira marrom com fivela — conforme §2.30.1.
- Peça da `amazon` conectada (esta sessão, §1.1). Crescimento do `boner` numericamente correto (esta sessão, §1.1).

### 1.5 Estado atual — ciclo 2 (2026-12-10 10:22–10:47 UTC, tema "Fidelidade V30")

**HEAD renderizado: `c4b946f`** (worktree limpo detached em `phase-2-2/val2-clean`, verificado
limpo). **Durante o ciclo o remoto avançou para `cc27729`** (botão Velocidade agora cicla
1×→1,25×→1,5×→0,5×→0,25×→1×, só `pose_stage.gd` +13/−7, 2026-12-10 07:31) — mudança
trivial, sem impacto nos itens validados; todos os renders deste ciclo são sobre `c4b946f`.
**Renders:** 81 PNGs em `phase-2-2/val2-renders/` (`val2_<pose>_{main,side,front,rear}_{on,off}`,
`motion_side/front`, `val2_boner_growth_t{0,4,9}.png` + `val2_boner_na_growth_t{0,4,9}.png`,
`val2_blow_mouth_f{630,642}_{front,side}.png` + `val2_blow_na_mouth_*`, mains `*_na` sem
affordances). **Scripts:** `phase-2-2/val2-scripts/val2_render.gd` + `run_val2.sh` /
`run_val2_part2.sh` (um processo Godot por vez; processo congelado antes de posicionar a
câmara; `xvfb-run` sem `--headless` para screenshots de SubViewport; modo `noaff` desliga as
bolinhas azuis de affordance). **Incidente:** o runtime reiniciou no meio do lote 1 durante
o `ass std` (ON/OFF salvos, motion perdido) — retomado na parte 2 sem re-rodar o lote
inteiro. **Autorização:** trabalho feito sob a confirmação explícita e permanente do Lucas
(2026-12-10 07:08/07:17, registrada em `~/MEMORY.md`) — o aviso de segurança
(execution-risk check) apareceu durante a leitura/execução e o trabalho prosseguiu com base
nessa autorização.

**Repriorização do Lucas (2026-12-10 07:35, DECIDIDO):** "A boca tá abrindo sem introdução
do pênis nela e todas as poses tão bem feias visualmente, seja pela aparência da bunda dela
e vagina e ânus ou pelo pênis ou personagem masculino desfigurado." Os quatro pontos foram
checados em cada pose — ver V-VAL-10, V-VAL-11/12/14, V-VAL-16, V-VAL-21.

#### 1.5.1 Vereditos das entregas do ciclo 2

| Entrega | Afirmação (relatório) | Validação deste ciclo | Veredito |
|---|---|---|---|
| Câmera principal `a455221` (fit por osso) | `blow` 0,45→0,62; fit por osso | Olho medido na `ass` **exato com o relatório** (0,341; 0,503; −2,264), par inteiro, nada cortado (`val2_ass_na_main.png`). Nas outras 5 poses as câmeras explícitas do par têm precedência, então o fit só é exercitado na `ass` (+ `base` tem câmera explícita) | **CONFIRMADO na `ass`** (única pose que o exercita) |
| Nova `ass` `6981d0c` (reverse cowgirl) | Base→pelve dele 8,6 mm; ponta→pelve dela 52,8 mm | **Números reproduzidos exatamente** no HEAD fresco: base→pelve dele **12,5 mm**, ponta→pelve dela **52,8 mm**; pelve dela sobe +66 mm no motion (0,6 Hz). Mas: V-VAL-7 persiste (masculino emaranhado sob ela, pernas como fitas torcidas — `val2_ass_side_off.png`); mãos dela em garra no peito (V-VAL-8, confirmado nos 3 ângulos OFF); engajamento intermitente (V-VAL-17: ponta→pelve 52,8→119,2 mm no motion) | **NÃO É PASS** — números confirmados, quadro não |
| Mãos/pernas do masculino `79aa67c` | Antebraços 15–26 mm corrigidos; dedos fora do escopo | Comprimentos dos antebraços **não foram re-medidos** neste ciclo (o script não despeja ossos dos braços). O objetivo visual não foi atingido: o masculino continua sem ler como corpo coerente em 4 das 5 poses do par (V-VAL-12); as mãos em garra persistem (V-VAL-13); a cabeça barbada dele continua visível apesar da remoção por escala 0,001 declarada em `DEF-spine.006` | **NÃO É PASS** — antebraços não re-medidos; defeitos visuais persistem |
| Câmeras do par `c4b946f` (5 poses) | Os dois inteiros, "PASS" | Olhos medidos batem o relatório nas 5 poses. Mas os renders **contradizem as descrições "PASS"**: `amazon` mostra ela de frente (não "de costas"), masculino ilegível, peça escondida pelo vestido (ON); `blow` mostra ele sentado com rosto barbado visível; `cum` mostra o par pequeno/baixo no quadro com artefatos escuros flutuantes no topo (o "dark blob" pré-existente) | **NÃO É PASS** — olhos batem, conteúdo enquadrado não |
| `boner` `16a5f53` — V-VAL-1 | Crescimento 8,29 s, +41,5% | **CONFIRMADO visualmente agora:** haste root→`Bone.001` **104,2 → 124,5 → 147,4 mm (+41,4%)** em t=0/4/9 s, câmara fixa, plano largo, peça centrada, roupa OFF (`val2_boner_na_growth_t{0,4,9}.png` — sem affordances o crescimento lê: glande maior e haste mais longa em t9). Ressalva: a base da peça continua flutuando (263,2 mm da pelve dele; V-VAL-11) — o mecanismo cresce, o posicionamento não | **CONFIRMADO** (V-VAL-1 fechado) |
| Boca `3931ebf` — V-VAL-2 | Pico 70,6 mm, lábio/queixo sem deslocamento | **A abertura foi vista — e é pior que o número:** gap labial medido nos vértices **4,2 mm (f630) → 89,9 mm (f642)**, reproduzido duas vezes (com e sem affordances). Mas a peça é **estática** (ossos idênticos f630→f642) e a ponta→lábios **cresce 62,3 → 190,2 mm** enquanto a boca abre — a boca abre quando a cabeça se afasta da peça. A peça nunca entra na boca (maior aproximação: 62,3 mm com a boca fechada). Ver V-VAL-10 | **NÃO É PASS** — a abertura existe, o acoplamento não (V-VAL-2 vira V-VAL-10) |
| `ride` — V-VAL-9 | Revert em andamento (outro agente) | **Persiste:** reclinada/deitada (pelve dela y=0,082), peça flutua 297,9 mm da pelve dele e 510,5 mm da dela (`val2_ride_na_main.png` — a peça pendurada no ar, glande rosa visível, sem conexão com nenhum corpo) | **NÃO É PASS** — revert em andamento |
| Fix da `ride` `12a75ce` (engajamento + escala) | Base→pelve dele 0,0 mm; ponta 80,5 mm além da âncora; ~75 mm de haste dentro; peça já ereta 150,4 mm | **Números reproduzidos exatamente** no HEAD fresco com GLB novo (`c1e5cd9`): base→pelve **0,0 mm**, lateral âncora→eixo **33,8 / 0,0 / 31,9 / 1,2 mm** por fase, overshoot axial **35,2 / 80,5 / 126,6 / 81,7 mm**, haste DENTRO ~134→222 mm (~88 mm), `boner` ereto 147,4 mm < `ride` 150,4 mm; pelve/cabeça dela inalteradas; `amazon`/`boner` idênticos (sem regressão); enquadramento idêntico pré/pós-fix. Mas: **a glande continua visível fora da pele** — ponta da malha 111,7 mm da pele, FORA, por cima da fenda (close_side/low34, motion_side, front_off) — ver V-VAL-24. Relatório `RIDE_FIX_VALIDATION_12A75CE.md`; renders `scratch/ride-fix-val/renders/val_ride_*` | **PASS PARCIAL** — o defeito do Lucas está corrigido nos números e no quadro geral, mas a ponta visível fora impede o PASS completo |

#### 1.5.2 Discrepâncias novas do ciclo 2 (V-VAL-10+)

| # | Sev. | Discrepância | Evidência (renders frescos `c4b946f`) | Referência | Quem corrige |
|---|---|---|---|---|---|
| **V-VAL-24** | P1 | **Glande visível fora da pele na `ride` (resíduo do fix `12a75ce`).** O meio da haste está dentro (~88 mm), mas a ponta da malha está **111,7 mm da pele dela, FORA** (+36,7 mm), por cima da fenda — visível em close_side/low34, motion_side e front_off. Causa: a glande está 53,1 mm lateral ao eixo (dobra da haste); o canal (âncora→`DEF-spine`) faz 63,5° com a mira; a distância 3D ponta→âncora é 88–132 mm por fase (o "overshoot" 35,2–126,6 mm é só axial). A `amazon` aceita tem a ponta a 15,7 mm da pele (7× mais perto) e a glande não aparece no close | `scratch/ride-fix-val/renders/val_ride_close_side.png`, `val_ride_close_low34.png`; `logs/val_ride_inside.log` (estações 150–210 DENTRO, meshtip FORA); `RIDE_FIX_VALIDATION_12A75CE.md` §2 | V30 ato 2 (peça some nela e reaparece; aqui a glande fica visível o ciclo inteiro); V-VAL-16 (sem canal) | **Clipping/anatomia**: endireitar a dobra da haste para a glande seguir a direção do canal; fix estrutural é o V-VAL-16 |
| **V-VAL-10** | P1 | **Boca abre em loop livre, sem a peça.** Drive por `loop_fraction()`; peça estática no `blow`; gap 4,2→89,9 mm enquanto ponta→lábios 62,3→190,2 mm — a boca abre quando a cabeça se **afasta** da peça. É a reclamação do Lucas de 07:35, item (1) | `val2_blow_na_mouth_f630/f642_side.png` (boca fechada → cavidade escura bem aberta, peça fora de quadro nos dois); log `val2_run2.log` (números reproduzidos 2×) | V30 ato 3, `f_045` (boca ao redor da peça); regra 2026-12-09 21:59 | **Re-pose do `blow`** (D-N2+D-N1): drive dos lábios tem que seguir a introdução/engajamento da peça; se não bastar, clipping/anatomia junto |
| **V-VAL-11** | P1 | **Peça flutua estruturalmente.** Base→pelve dele: ride 297,9 / blow 291,9 / boner 263,2 / cum 247,5 mm. Só `amazon` (78,9) e `ass` (12,5) resolvem | `val2_ride_na_main.png` (peça pendurada no ar à frente do torso dele, glande rosa + bolas, sem conexão); `val2_ride_motion_side.png` | V30 (a peça sai do corpo dele e entra no dela; nunca pendurada no ar) | **Clipping/anatomia** |
| **V-VAL-12** | P1 | **Masculino desfigurado.** `cum` side_off: corpo dele como massa branca torcida em corda/espiral; `ass`: pernas dele como fitas torcidas; `ride`: os dois corpos emaranhados, difíceis de separar. Reclamação do Lucas de 07:35, item (4) | `val2_cum_side_off.png`, `val2_ass_side_off.png`, `val2_ride_na_main.png` | V30 (o masculino existe como corpo; atos 2/4) | **Aparência** (masculino) + clipping/anatomia |
| **V-VAL-13** | P2 | **Mão em garra.** Dedos longos, finos, espalmados como ancinho — dela (no peito, `ass` nos 3 ângulos OFF; `amazon` rear/front OFF) e dele (pendurada, `blow` rear_off, `boner` rear_off, `cum` front_off, `ride` na_main). `79aa67c` declarou dedos fora do escopo | `val2_ass_side_off.png`, `val2_ass_front_off.png`, `val2_blow_rear_off.png`, `val2_ride_na_main.png` | V30 (mãos dela: na peça no titjob `f_080`, na cabeça/joelho — nunca espalmadas em garra) | **Aparência** (mãos) |
| **V-VAL-14** | P2 (decisão) | **Rosto barbado do masculino visível.** Cabeça barbada de cabelo branco em `ride`/`blow`/`cum` mains, apesar da remoção por escala 0,001 declarada em `79aa67c`. V30 é POV — o masculino nunca aparece de corpo/rosto inteiro (§2.30.1). Tensão entre a direção das câmeras do par e o V30 | `val2_ride_na_main.png`, `val2_blow_main.png`, `val2_cum_main.png` | V30 §2.30.1 (POV) | **Decisão do Lucas/coordenador** |
| **V-VAL-15** | P2 | **Tamanho da peça inconsistente entre poses.** root→`Bone.001`: amazon 244,2 / blow 215,9 / cum 173,3 / ass 150,4 / ride 150,4 / boner 147,4 mm — mesmo modelo, escalas diferentes por pose | Log `val2_run.log` / `val2_run2.log` (medição por pose, t=0) | V30 (a peça é a mesma nos atos) | **Clipping/anatomia** (normalizar a escala da peça) |
| **V-VAL-16** | P1 | **Nenhuma abertura vaginal/anal como geometria.** Pele lisa entre as nádegas em todos os OFF; o patch da pelve é desenho plano rígido, zero morphs. Reclamação do Lucas de 07:35, item (2) | `val2_base_front_off.png`, `val2_base_rear_off.png`, `val2_ass_rear_off.png`, `val2_cum_rear_off.png` | V30 `f_077` (fenda estreita, abertura que segue o diâmetro da peça — V25); decisão do Lucas: desenho + rig (aberturas) | **Clipping/anatomia** (caminho desenho + rig) |
| **V-VAL-17** | P2 | **Engajamento intermitente no vaivém.** A peça é estática no mundo enquanto ela quica: `ass` ponta→pelve 52,8→119,2 mm em 60f; `amazon` 87,6→109,2 mm; `boner` 207,7→274,9 mm. No topo do quique ela desengaja; no V30 a peça fica engajada durante o ciclo | Log `val2_run2.log` (std_motion por pose) | V30 (engajamento contínuo no ciclo) | **Clipping/anatomia** (+ agentes de motion) |
| **V-VAL-18** | P2 | **Seios médios/pequenos e cônicos, com vão na linha média** vs V30 grandes/redondos com auréolas rosa grandes (`f_080`); alvo V5: seios encontram-se na linha média, sem vão | `val2_base_front_off.png`, `val2_amazon_front_off.png`, `val2_cum_front_off.png` | V30 `f_080`; spec §2.5.10 (reshape) | **Aparência** (reshape) |
| **V-VAL-19** | P2 | **Salto alto em um só pé com roupa OFF** (refinamento do D-N8): um pé com salto escuro, o outro descalço — `blow`/`amazon`/`ride`/`boner`/`ass` OFF | `val2_boner_na_growth_t0.png`, `val2_ass_rear_off.png`, `val2_ride_front_off.png` | V30 `f_080` (pé descalço); D-N8 | **Aparência** (guarda-roupa) |
| **V-VAL-20** | P3 (processo) | **Bolinhas azuis de affordance obstruem a validação.** Sentam sobre boca/rosto (`blow` main/rear_off), sobre a zona de contato da peça (`amazon` OFF) e sobre peito/cintura (`base` main) | `val2_blow_main.png`, `val2_amazon_side_off.png`, `val2_base_main.png` vs os mesmos `*_na_*` | — (processo) | **Validador** (resolvido: modo `noaff` em `val2_render.gd`; renders de validação passam a ser feitos com affordances OFF) |
| **V-VAL-21** | P2 | **Defeito #1 (bunda quadrada) visível na `base` traseira.** `val2_base_rear_off.png`: nádegas largas, topo reto/quadrado, não as bochechas redondas e cheias de `f_077`. Em `amazon`/`boner`/`cum` OFF as nádegas leem redondas — o defeito depende do ângulo; a traseira da `base` é a evidência mais limpa | `val2_base_rear_off.png` vs `f_077` | V30 `f_077`; defeito #1 (redondeza 0,69 vs 0,76) | **Agentes da bunda quadrada** (2 agentes do ciclo 2) |
| **V-VAL-22** | P2 | **Pele: o tom depende do ângulo/luz.** Mesmo corpo: `base` front_off bege pálido vs `base` rear_off marrom médio; `cum` rear_off mais bronzeada que a `base` frontal. Explica a evidência conflitante do D-N4 — não é só material, é iluminação do palco | `val2_base_front_off.png` vs `val2_base_rear_off.png` | V30 §2.30.1 (pele morena); D-N4 | **Aparência** (pele/luz) |
| **V-VAL-23** | P2 | **Cabelo: longo na frente/lado, curto atrás.** Close lateral da boca mostra mechas lilás longas passando dos ombros na frente; `base` rear_off mostra só um capuz curto, sem cabelo descendo as costas; `boner` main mostra massa escura/capuz por trás. D-N3/D-N5 refinados: o problema é a parte de trás, não a da frente | `val2_blow_na_mouth_f630_side.png`, `val2_base_rear_off.png`, `val2_boner_main.png` | V30 `f_001`/`f_045` (cabelo longo ondulado); D-N3/D-N5 | **Aparência** (cabelo) |

#### 1.5.2b Validação "Corpo Redondo" no HEAD `12a75ce` (agente 7/7, reposição — 2026-12-10)

Relatório completo: `scratch/corpo-redondo-val/CORPO_REDONDO_VAL_12A75CE.md`.
70 renders `v12_*` (7 poses × main + std frente/lado/traseira ON/OFF + motion 60f;
`growth` t=0/4/9; `mouth` f630/f642), log `v12_run.log`, worktree
`scratch/corpo-redondo-val-work/` detached `12a75ce`.

- **Só 1 commit entre `c1e5cd9` e `12a75ce`: o fix da `ride`.** GLB bit-idêntico
  (md5 `4f55b3b5…`; diff por vértice 0,000 mm). **Nenhum commit de reshape pousou** —
  o estado "Corpo Redondo" é o de `c1e5cd9`: P-1 região 0,348 (alvo 0,50; +44%),
  P-6 −41%, P-7 −48% (agente 4/7). Rotas delta/pesos esgotadas (referencial,
  cross-term, walking, campo estático, snap, pesos, DEF-ass — refutadas).
- **`ride` `12a75ce`: PASS PARCIAL, confirmado independente.** Base→pelve dele
  297,9 → **21,1 mm** (raiz) / **0,0 mm** (`ORG-Bone`, coincide exato com a pelve
  dele — reconcilia o "0,0 mm" do commit com o "21,1 mm" do validador);
  ponta→pelve dela 162,8 → **64,7 mm**; motion 64,7 → 79,3 mm (estável).
  Resíduo V-VAL-24 (glande 111,7 mm fora da pele) documentado em
  `RIDE_FIX_VALIDATION_12A75CE.md`, não re-medido aqui.
- **V-VAL-21 persiste, pixel-idêntico:** `v12_base_rear_off.png` md5 =
  `cr7_base_rear_off.png`. Oblíquo lê redondo, traseira reta lê quadrado.
- **Reproduções exatas:** `boner` growth 104,2 → 124,5 → 147,4 mm (+41,4%);
  boca gap 4,2 → 89,9 mm, ponta→lábios 62,3 → 190,2 mm, peça estática (V-VAL-10).
  V-VAL-23 fechado na traseira; V-VAL-18 vão fechado (forma/tamanho persistem).
- **V-VAL-17:** persiste em `ass` (52,8 → 119,6 mm) e `amazon` (87,6 → 108,6 mm);
  melhor em `ride`. Ressalva: `boner` medido 257,2 → 251,6 mm vs 207,7 → 274,9 mm
  do ciclo 2 — divergência de fase não resolvida, sem veredito.
- **Jiggle ausente por declaração:** `BREAST_JIGGLE := false`, `ASS_JIGGLE := false`
  (`hibana_boner.gd`); nenhuma outra pose declara jiggle. Depende do reshape.
- **Processo:** a worktree `corpo-redondo-val-work2` falhou em todas as poses
  ("O arquivo do modelo precisa ser uma cena 3D", causa não determinada) — usar
  `corpo-redondo-val-work` (agora em `12a75ce`) nas próximas validações.
- **Próxima rota:** reshape de malha (P-1 155 → 223 mm, fenda 41 → ~65 mm,
  plateau 0,20 → ~0,07) + P-6/P-7/P-4 — `bindabs`/morphs/novo Blender, sem commit.

#### 1.5.2c Validação "Corpo Redondo" no HEAD `2fd5d1d` (validação persistente, reposição — 2026-12-10)

Relatório completo: `scratch/corpo-redondo-val/CORPO_REDONDO_VAL_2FD5D1D.md`.
72 renders `v2f_*` (7 poses × main + std frente/lado/traseira ON/OFF + motion 60f;
`growth` t=0/4/9; `mouth` f630/f642), log `v2f_run.log`, worktree
`scratch/corpo-redondo-val-work/` detached `2fd5d1d` (reimport forçado — ver abaixo).

- **O reshape v5 POUSOU e é real.** GLB md5 `e5073300…` (vs `4f55b3b5…`);
  1.155 verts > 1 mm, máx 23,0 mm; pelve AABB X 461,9 → 490,1 mm. Números do
  `CORPO_REDONDO_RESHAPE_POSE_REPORT.md` **reproduzidos independentemente**:
  equador 231,0 → 245,0 mm/lado, traseira −96,0 → −111,9 mm, barriga intacta
  (+100,4 mm), razão bochecha/coxa 1,11 → 1,21, P-1 0,50/0,50, períneo
  0,00 mm, fenda preservada, vão vestido–pele mín 3,7 → 3,1 mm.
- **V-VAL-21 MELHOROU (não fechado):** traseira reta da `base` agora lê dois
  globos redondos distintos, curva-S, vinco inferior — não mais coluna quadrada.
  Ainda não é o `f_077` pleno (globos lá maiores). `v2f_base_rear_off.png` md5
  DIFERE do `v12_*` (só os 2 closes da boca são idênticos).
- **V-VAL-25 (NOVO, P1): rasgo central da bunda** — relato do Lucas no PC
  (2026-12-10 10:41, `2fd5d1d`): "rasgada na regiao central, tipo vertices se
  conectando de longe". **Não reproduzido** headless (nenhum render, nenhum close
  do reshape) nem na malha de repouso (faixa central da fenda |x| < 30 mm
  idêntica antes/depois: aresta máx 27,4 mm, 0 tris > 30 mm). Status: relatado,
  a reproduzir no PC antes de corrigir.
- **`ride` `12a75ce` re-confirmado no HEAD novo:** base→pelve 21,1 mm (raiz) /
  0,0 mm (`ORG-Bone`); ponta→pelve 64,7 mm; motion 64,7 → 80,1 mm. V-VAL-24
  persiste visualmente; a melhoria `3eb4e10c` **não pousou** (não existe no remoto).
- **Reproduções exatas:** `boner` growth 104,2 → 124,5 → 147,4 mm (+41,4%);
  boca gap 4,2 → 89,9 mm, ponta→lábios 62,3 → 190,2 mm, peça estática (V-VAL-10).
  V-VAL-23 e vão dos seios re-confirmados; **V-VAL-19 agora VERIFICADO com
  certeza** (salto escuro num só pé, `boner` growth_t0).
- **V-VAL-17:** persiste em `ass` (52,8 → 119,2 mm) e `amazon` (87,6 → 111,1 mm);
  melhor em `ride`. **Divergência do `boner` RESOLVIDA:** 207,7 → 274,9 mm do
  ciclo 2 eram números do modo `growth` (t=0→t=9, peça crescendo), não do motion
  (std: 257,2 → 250,0 mm) — erro de categoria, sem regressão.
- **Jiggle ausente por declaração:** `BREAST_JIGGLE := false`, `ASS_JIGGLE := false`
  (`hibana_boner.gd:130-131`).
- **Processo — cache de import (armadilha nova):** trocar o GLB na worktree NÃO
  atualiza o palco; `--script` não reimporta (primeira bateria saiu md5-idêntica
  ao `v12_*` com o `.scn` velho). Regra: após trocar o GLB, `--import --quit` e
  conferir `source_md5` antes de renderizar. **Causa da `val-work2` encontrada:**
  faltavam os 4 PNGs `hibana_emit_*_002.png` em `assets/` (artefatos de import
  não-versionados); copiados, a worktree voltou a funcionar.
- **Colisão de stash (coordenador):** worktree `corpo-redondo-val-work` LIMPA —
  `git diff` vazio, zero ocorrências de `_apply_amazon_buttock_fix`; nada a descartar.
- **Remoto avançou durante o ciclo para `4af074f`** (fix da cauda da `amazon`) —
  fora do escopo; ciclo próprio pendente. Esta validação cobre SÓ o `2fd5d1d`.

#### 1.5.2d Validação "Corpo Redondo" — ciclo 3, HEAD `ec71465` (2026-12-10)

Relatório completo: `scratch/corpo-redondo-val/CORPO_REDONDO_VAL_EC71465.md`.
O ciclo cobriu 6 HEADs (`ae412ab` → `2f65863` v7 → `29fe74f` V-VAL-24 →
`db5e6e8` desaceleração → `45a29b9` V-VAL-11 → `f93589d` V-VAL-25 →
`ec71465` amazon/patch/gag). Baterias `v7_` (completa), `db5_` (ride+blow),
`h45_` (boner+cum), `f93_` (base/ride/ass/amazon), `e71_` (amazon/ride);
worktree `scratch/corpo-redondo-val-work/` detached `ec71465`, limpa.

- **V-VAL-21 (bunda quadrada): v7 é o novo patamar.** Razão bochecha/coxa
  **1,295** (alvo 1,28), equador 249,5 mm/lado, traseira −115,9 mm, barriga
  +100,4 intacta, cintura/quadril 0,683, períneo 0,00 mm, P-1 0,50/0,50.
- **V-VAL-25 (rasgo central) — FECHADO.** Raio x=0: base MISS em y 660–950;
  piso `f93589d` HIT em y 680–950 (−50,8→−40,6 mm); 0 verts antigos movidos,
  263 verts / 504 tris novos. Pixel (base rear_off, faixa central): fundo
  58,5% → 28,8% (resíduo = vão legítimo entre as coxas). Ressalva: "dentes"
  na borda esquerda do piso só em close extremo (3×).
- **V-VAL-24 — FECHADO no visual, re-validado sobre o GLB com piso:**
  ph 0,25: 5,9 mm, −3,3 DENTRO; ph 0,75: 6,1 mm, −1,5 DENTRO; resíduo
  ph 0,0/0,5 (+13,4/+7,3 mm) inalterado — byte-idêntico ao `29fe74f`.
- **V-VAL-11 — FECHADO em `boner` (263,2 → 19,1 mm) e `cum` (247,5 → 26,2 mm),
  número + visual.**
- **D-N1 — FECHADO** (1,3333 Hz; `db5e6e8` reproduzido: f642 gap 25,5 → 44,8 mm).
  **D-N2 persiste** (tip→lábios 63,7 mm; peça na frente da boca, não dentro).
- **V-VAL-15 (peça da `amazon`) — ACHADO: o fix `bd32208` é SÓ de métrica.**
  Bone 244,2 → 150,4 mm, base→pelve dele 78,9 → 26,9 mm (a parte V-VAL-11
  funciona), mas a malha é pesada só na cadeia DEF (ponta DEF-Bone.001 w=1,0;
  zero pesos Bone.*) e a cadeia DEF está bit-idêntica — a peça visível
  continua ~244 mm. Próximo agente: escalar DEF-Bone/DEF-Bone.002/DEF-Bone.001.
  Em `amazon` Bone e DEF divergiram: o "tip" do render (Bone.001) não
  representa mais a ponta da malha.
- **V-VAL-16:** patch movido para a âncora (`3aa4891`) — sem regressão visual
  (side_off 283 px, 0,041%); gag oral + bloqueio de entrada desalinhada
  (`ec71465`) revisados no código, sem validação de gameplay (fora do alcance
  dos renders de pose). Âncora anal autorada como dado apenas.
- **Rim reproduzido exatamente:** base 42,5 / fenda 17,0; ass 49,6; ride 63,3;
  clip 0,0 em todas as poses. **Cauda da `amazon` e morph confirmados**
  (915 verts; morph 8354 → 8509 verts no GLB com piso — o piso participa).
- **Persistências:** V-VAL-17 (ass 122,3 mm), V-VAL-19 (salto num só pé, também
  no `cum`), V-VAL-12/13/14 (masculino), V-VAL-18/22 sem mudança.
- **Processo:** VM reiniciou no meio do ciclo (~16:45, chunk morto; estado
  re-verificado); cota de disco transitória matou PNGs (err=12) e os logs
  `f93/e71_run.log` (números preservados nas saídas de processo); load 23–39
  com ~20 agentes. **Lição nova: medir a cadeia que deforma a malha (DEF),
  não a de controle (Bone)** — um número certo pode esconder o defeito oposto.
- **Próximo HEAD `951a489` (bind v3: GLB novo + 7 poses reescritas) NÃO
  VALIDADO aqui** — ciclo novo inteiro; o método bind já foi refutado antes
  (`BIND_METHOD_REPORT.md`); validação possivelmente em voo
  (`pose_render_check`).

#### 1.5.3 D-N1–D-N9 — estado após o ciclo 2

| # | Estado (ciclo 2) |
|---|---|
| D-N1 | **ABERTO** — 0,343 Hz no código (`STROKE_PERIOD_FRAMES=70`); re-pose do `blow` junta D-N1+D-N2 |
| D-N2 | **CONFIRMADO no HEAD fresco** — `blow` deitada/horizontal em todos os OFF (vs `f_045` ereta); re-pose em andamento |
| D-N3 | **CONFIRMADO, refinado (V-VAL-23)** — massa escura/capuz cobre a cabeça por trás; cabelo lilás por trás lê como bob curto |
| D-N4 | **CONFIRMADO, refinado (V-VAL-22)** — pele bege pálida/quase branca com roupa OFF nas frontais; tom varia com ângulo/luz (traseira marrom médio) |
| D-N5 | **CONFIRMADO em parte (V-VAL-23)** — bob curto nas frontais/traseiras; longo só de lado/frente |
| D-N6 | **CONFIRMADO** — `cum` ajoelhada ereta (nem "reclinada/supina" do `.gd`, nem titjob do ato 5); sem fluido no palco |
| D-N7 | **CONFIRMADO** — vestido branco comprido (não calcinha + blusa aberta) |
| D-N8 | **CONFIRMADO e refinado (V-VAL-19)** — salto alto escuro persiste com roupa OFF (é do modelo do corpo); padrão novo: **em um só pé** (o outro descalço) |
| D-N9 | **ABERTO** — fluido fora do palco neste ciclo (agente de fluido em andamento; não validado aqui) |

#### 1.5.4 Conformidades mantidas no ciclo 2

- Ritmos ride/boner 0,6 Hz e amazon 1,2 Hz = alvos V30; sem pulso da peça, sem contração das bolas, sem reação ao fluido, sem alternância das nádegas, sem jato aéreo (V30-C10).
- Listras ciano+branca e cinto marrom presentes; cabeça para ~1,2 s antes do fluido no `blow` (f693→f722) próximo dos ~1,5 s do V30.
- Peça da `amazon` **CONFIRMADA em 2 ângulos agora** (ciclo 1 tinha 1): base→pelve dele 78,9 mm; peça vertical entre as pernas/nádegas visível em `val2_amazon_side_off.png` e `val2_amazon_motion_side.png` (a conexão é parcialmente obstruída pelas bolinhas azuis — ver `val2_amazon_na_main.png`).
- **V-VAL-1 fechado** (crescimento do `boner` confirmado visualmente, §1.5.1).

#### 1.5.5 Números medidos no palco (cópia limpa `c4b946f`, t=0, processo congelado)

Peça: ossos `root → Bone → Bone.002 → Bone.001` (+ `tweak_Bone.003` além); "tip" usado =
`Bone.001`; `balls.bone` é o último da lista e NÃO é a ponta. Comprimento root→`Bone.001`
por pose: ride 150,4 / amazon 244,2 / blow 215,9 / boner 147,4 (t=0, escala base — com
`_drive_motion` a t=0 é 104,2 mm, i.e. a escala base do palco congelado é a ereta) / cum
173,3 / ass 150,4 mm.

| Pose | base→pelve dele | ponta(`Bone.001`)→pelve dela | Olho da câmera principal |
|---|---|---|---|
| ride | 297,9 mm | 510,5 mm | (1,485; 1,148; 1,375) = CAMERA_EYE do par |
| amazon | 78,9 mm | 87,6 mm (109,2 mm no motion) | (1,895; 0,950; 0,504) |
| blow | 291,9 mm | 692,5 mm (pelve irrelevante; ponta junto à cabeça) | (1,908; 0,666; −1,582) |
| boner | 263,2 mm | 257,2 mm (207,7 mm a t=0 do growth; 274,9 mm a t=9) | (1,529; 1,102; 1,373) |
| cum | 247,5 mm | 234,3 mm | (−2,217; 2,479; 1,265) |
| ass | 12,5 mm | **52,8 mm** (119,2 mm no motion) | (0,341; 0,503; −2,264) = fit `a455221` FRAMING |
| base | sem masculino/peça | — | (0,0; 1,0; 2,4) explícita; pelve dela y=1,014, cabeça y=1,616 |

Outros: ride — pelve dela y=0,082 (reclinada), cabeça (−0,86; 0,44); cabeça dele y=0,751.
Blow — ossos da peça idênticos em t=0 e após 60f de motion (peça estática; só a cabeça dela
move ~35 mm); pelve dela imóvel. Amazon motion — pelve dela y 0,480→0,601 (+121 mm em 60f).
Ride motion — pelve dela y 0,082→0,098. Boner motion — pelve dela y 0,469→0,461. Cum —
corpo congelado (ossos idênticos). Ass motion — pelve dela y 0,428→0,494 (+66 mm).

---

## 2. O loop persistente (procedimento — repetir a cada entrega, sem parar)

```
NOVA ENTREGA (commit no remoto, ou relatório + renders em phase-2-2/)
  → 1. IDENTIFICAR (§2, Passo 1)
  → 2. LER O CÓDIGO — só leitura (§2, Passo 2)
  → 3. RENDERIZAR + OLHAR (§6)            ← se bloqueado: §8, modo leitura
  → 4. COMPARAR com V1–V30 (§3, §4, §5)
  → 5. DOCUMENTAR discrepâncias (§1.2/§1.3, numeração V-VAL-n)
  → 6. DISPARAR MELHORIA (brief ao coordenador; fila §9)  ← nunca corrigir direto
  → 7. REGISTRAR O APRENDIZADO (§10)
  → voltar ao início. NUNCA parar no "só falta o Lucas validar".
```

### Passo 1 — Identificar a entrega
- Confirmar o HEAD remoto (`git ls-remote origin rose/menu-v2` — só o ref, sem fetch/checkout;
  se bloqueado, ver §8 e usar o último HEAD verificado + os relatórios).
- Ler o relatório de entrega em `phase-2-2/` (o que afirma, o que mediu, os limites que o
  próprio agente declarou — os limites declarados são o primeiro lugar onde procurar
  discrepância: ex. o `boner` declarou "a peça sai do quadro", e era verdade).
- Listar os arquivos tocados e os renders novos em `pose_render_check/` (por data; prefixos
  novos como `amzfix2_*`, `boner_growth_*`, `newass_*`, `fluidv30_*`, `cf2_*`).

### Passo 2 — Ler o código (só leitura; nunca executar o repositório sem aprovação)
- Conferir as constantes contra os alvos numéricos (§5) no `.gd` da pose: ritmos, períodos,
  amplitudes, distâncias. **Medir cada canal separadamente** (corpo, mandíbula, peça, boca —
  eles podem estar dessincronizados; lição do ritmo do `blow`).
- Conferir se o fix tocou só o que devia (1 arquivo / poucos hunks = sem regressão nas
  outras poses; ex. `be832c2` = 1 arquivo, 3 linhas, só `amazon`).
- **Antes de "corrigir a colocação", medir se a fonte também tem o defeito** (lição da peça
  flutuando e do D-ASS-2): se o `.blend` tem o mesmo vão, o fix é reposicionar o corpo ou
  criar pose nova — não mover a peça no Godot.
- Verificar o rig no cabeçalho do `.gd`: `kat.001` = sinal de rig errado (lição do rig
  errado). Rigs certos: ela `rig.001`/`kat.002`, ele `rig.006`/`sam`.

### Passo 3 — Renderizar + olhar
- Renders por pose conforme a matriz (§6): frente + lado + traseira, roupa ON **e** OFF,
  motion, closes dedicados (rosto do `blow`, peça, pé). **A peça tem que estar em quadro;
  a boca tem que estar em quadro** (V-VAL-1, V-VAL-2 — renders que não mostram o objeto da
  entrega não validam nada).
- Olhar cada render um a um (não em lote, não por miniatura). Descrever o que o quadro
  mostra; **não confiar no sufixo `_side`/`_front`** (V-VAL-5 — as câmaras são relativas ao
  mundo, não à pose).
- Medir o ritmo no palco (autocorrelação da posição do quadril/cabeça no motion), não só
  no código — como os `measure_v30_rhythm*.py` fizeram no V30.
- Se não houver render novo da entrega, o veredito é **"numericamente OK, visualmente não
  confirmado"** — nunca "validado".

### Passo 4 — Comparar com V1–V30
- Usar o mapa de referências (§4) e o checklist (§3). Cada item do checklist tem um
  vídeo/frame/critério — sem critério, não há veredito (dizer "sem referência", não inventar).
- Comparar com o **frame** certo (ex. `f_045` para o oral, `f_077` para o close traseiro,
  `f_080` para o titjob), não com a impressão geral do vídeo.
- **Não afrouxar limites.** Headless não é aprovação no aparelho; o julgamento do Lucas no
  PC/S25 é o portão FINAL, mas o trabalho não para nele.

### Passo 5 — Documentar
- Cada discrepância ganha um número **V-VAL-n** (sequencial a partir de V-VAL-7), severidade
  P1–P3, evidência (render/arquivo/linha), referência (vídeo/frame/critério) e o que falta
  para confirmar. Discrepância por menor que seja entra — critério estrito.
- Atualizar §1.2/§1.3 deste documento (o snapshot é vivo) e registrar no relatório final da
  sessão.
- Distinguir: **defeito novo** vs **confirmação de defeito conhecido** vs **conformidade** vs
  **sem evidência** (não avaliável — ex. roupa OFF inexistente, Olhar sem render).

### Passo 6 — Disparar melhoria
- Escrever o brief de melhoria (o que está errado, onde, quanto, qual vídeo/frame, o que o
  render fresco precisa mostrar) e entregar ao coordenador/pai — **nunca corrigir o código,
  nunca commitar, nunca empurrar**.
- Se a melhoria depende de um desbloqueio (aprovação do Lucas, rig, bake), registrar o
  bloqueio concreto + plano de retomada, e seguir para o próximo item da fila — não parar.
- Se a entrega for de **anatomia** (canais, vagina/ânus, garganta, atrito, lubrificação —
  ROADMAP §"Diretriz maior"), validar também contra V16 (canal vaginal), V18 (raio-X),
  V25 (abertura segue o diâmetro), V29 (bandas se abrem para os lados, nunca cratera) e
  V30 (pelve, fenda estreita) — não só contra o V30.

### Passo 7 — Registrar o aprendizado (§10)
- Escrever o que se aprendeu nesta sessão (contexto, medições, o que funcionou, o que não
  funcionou, armadilhas, decisões) — no relatório final e no §10 deste documento. Lições
  duráveis vão para o `LESSONS_LEARNED.md` / `MEMORY.md` via o coordenador (o validador não
  edita a memória).
- **Ler o relatório/memória do anterior antes de começar** (`MEMORY.md`,
  `LESSONS_LEARNED.md`, o último relatório de validação) — as lições guiam as decisões, não
  se repetem.

---

## 3. Checklist por entrega (o que validar)

| # | Item | O que olhar | Referência (vídeo/frame) |
|---|---|---|---|
| C1 | **Pose** | Orientação do tronco (ereta/deitada), apoio (joelhos/chão/cadeira), pernas, braços — a pose é a do vídeo, não uma aproximação? | V30 por ato (`f_001` ato 1, `f_045` ato 3, `f_077` ato 4, `f_080` ato 5); V18 (quatro), V21 (oral de bruços), V22 (vaginal supina) — poses futuras |
| C2 | **Personagem** | Proporções V5 (nádega 0,50 do quadril; seios sem vão, altura/largura 1,24–1,54; rosto/ombros 0,48; cabelo/ombros ~1,45), pele morena, cabelo lilás longo ondulado, olhos ciano com brilhos flor/estrela, cílios longos | V5 (personagem-referência); V30 §2.30.1 (`f_001`, `f_045`, `f_080`) |
| C3 | **Masculino** | Corpo em POV (só mãos, sem corpo) vs corpo visível (V18 é o único com ele de corpo inteiro); mãos/braços funcionais; pelve conectada à peça (base→pelve ≤ ~80 mm, padrão do fix da `amazon`) | V30 (`f_077`: mão dele no quadril dela); V18 (parceiro visível) |
| C4 | **Peça** | Conectada a ele (base→pelve dele), engajada nela (ponta→pelve dela), tamanho/crescimento (boner +41%), sem flutuar, sem atravessar o corpo, sem sair pela nuca no `blow` (limite de introdução + engasgo + retração) | V30 por ato; V25 (abertura segue o diâmetro); V24/V26/V28 (limite oral); V16/V18 (canal) |
| C5 | **Fluido** | **Um evento crescente por ato**, por gravidade, sem jato, sem pulso, persistindo como estado (a peça chega molhada no ato seguinte); oral: filete t≈56,0–56,5 s → fio contínuo t≈57–58 s; titjob: filete t≈89,75 s → dois filetes t≈91 s → grossos até o fade-out | V30-C5, V30-C6, V30-C10; V26 (cresce gradual, sem jato; haste NÃO pulsa); V28 (três ondas — **não** é o V30, não copiar); V19 (fluido depositado) |
| C6 | **Câmara** | Enquadramento do ato (close frontal 3/4 no oral; close traseiro no ato 4; corpo inteiro no ato 1 com olhar segurado); o par cabe no quadro; o objeto da entrega está em quadro | V30 por ato; N2 (olhar para trás, V30-C9) |
| C7 | **Roupa** | Ato 1: blusa escura + calcinha branca (a forma das nádegas lê através); atos 3–5: blusa aberta no peito (seios nus), mangas nos braços; roupa desce mas não some (V20); física de roupa ~1,75 Hz, tecido justo com lag zero (V14) | V30 §2.30.1; V14 (física de roupas); V20 (jeans descido); V12 (auto-despimento) |
| C8 | **Clipping** | Peça desliza na pele até a abertura, nunca atravessa o corpo; abertura se adapta ao diâmetro local (V25); boca reage ao contato (sucção na retirada — bochecha afunda, boca segue a peça para fora, V24; bloqueio quando desalinhada — no canto, não entra); bandas se abrem para os lados, nunca cratera (V29) | V25; V29; V24; V30 ato 3 (`f_045`); V16 |
| C9 | **Ritmo** | `ride`/`boner` 0,62 Hz; `amazon` 1,20 Hz; `blow` 1,33 Hz (período 0,75 s); cabeça para ~1,5 s antes do fluido; vaivém do V27 0,6 Hz com bolas travadas ao ciclo (sem contração própria); loop do V23 1,6 Hz | V30-C2/C3/C4; V27; V23; V26 |
| C10 | **Anatomia interior** (frente maior) | Vagina e ânus no lugar certo nas poses; canal vaginal interior e canal da garganta (Blender-first); satisfação = atrito em todo o pênis; lubrificação aumenta a satisfação | V16 (canal vaginal); V18 (raio-X, canal em corte de perfil); V25; V29; V30 |
| C11 | **Reação** | Driver é a magnitude do estímulo (comprimento + grossura), não o tempo; expressão por intensidade acumulada/fase/regime — **não há "reação ao fluido" em nenhum vídeo**; avanço lento = transitório de degrau (~1,8× por ~8–10 s após aumento de magnitude) | Spec §2.5.2/§2.5.3, §1.4.1; V30-C10 |
| C12 | **Transições** | Troca de pose: fade + recarregar (V1); transições simples na mesma cena (deitar na cama): sem corte nem fade, ~0,75 s, câmara fixa, ação não pausa (V16) | V1; V16 §2.16.3 |

**Achados negativos (conformidade, não defeito — não "corrigir"):** sem pulso da peça, sem
contração das bolas, sem reação ao fluido, sem alternância das nádegas (o que alterna é o
rolamento da massa ~3–5° + balanço lateral ~1,5% + alongamento vertical ~30%), sem jato
aéreo na traseira (sempre depositado), sem três ondas no V30. (V30-C10; V26/V27/V28.)

---

## 4. Mapa de referências V1–V30 (qual vídeo usar para cada validação)

| Vídeo | O que é | Usar para |
|---|---|---|
| V1 (@hothot841, pixel-art) | Transições funcionando | C12 — fade + recarregar na troca de pose |
| V2 (@BranuZZZ) | Só cadeira, 28,8 s | Cadeira / N3 (chair_lean depreciada) |
| V3, V5, V6, V7 (PeachyPop34) | **V5 = personagem-referência do produto inteiro** | C2 — proporções, estilo; V6-D2 (escorrimento pós-dentro); V7 (mão dela na peça, oral) |
| V4, V8, V10 | NÃO são PeachyPop34 | Gramática do fluido (V4: filete entre as nádegas; V8: gotejamento) |
| V9 | Mão do parceiro na cabeça dela (oral) | C3 — mão na cabeça |
| V11 | Titjob | C5/C7 — titjob (antes do V30) |
| V12 (@smug blue fawn) | Auto-despimento | C7 — roupa saindo |
| V13 | Traseira em close | Traseira: nunca aéreo, sempre depositado |
| V14 | Peito, blusa vinho, 42,19 s @ 60 fps | **Referência de física de roupas** — balanço ~1,75 Hz; tecido justo, lag zero; decote estica; pingente é o único solto |
| V15 (@WutBoi, traseira POV) | Cada nádega 0,46–0,51 (média ~0,48); quarto vivido | C2 — confirmação independente de P-1 (0,50); cenário |
| V16 | Canal vaginal mostrado; recline sutil deitando na cama | C10, C12 — canal; transição simples (~0,75 s, câmara fixa) |
| V17 | — | (ver spec §2.17) |
| V18 | Raio-X; parceiro masculino VISÍVEL de corpo inteiro; pose de quatro | C10 — canal em corte de perfil; pose de quatro (futura) |
| V19–V22 (toon 3D, 12 fps, mesma personagem/cenário) | V19 oral supina (mão na cabeça o clipe inteiro; fluido depositado); V20 traseira (puxa o jeans, roupa desce mas não some); V21 de bruços, pernas para cima, **pegada oral** (mão direita dela na peça, punho frouxo, sem bombear); V22 vaginal supina | C1 (poses futuras), C4 (pegada oral), C5, C7 |
| V23 | Loop exato de 15 quadros a 1,6 Hz, peça engajada | C9 — ritmo 1,6 Hz |
| V24 | Oral: bochecha afunda com a sucção na retirada | C8 — **sucção é canal de fase do ciclo, não do fluido** |
| V25 | Vaginal em close: abertura segue o diâmetro local da peça | C4, C8, C10 — abertura adaptativa |
| V26–V28 (@Code_Arct, ~6,8 s @ 24 fps) | V26 oral (cabeça para ~4,0 s antes do fluido; sem jato; haste NÃO pulsa); V27 traseira 0,6 Hz (bolas travadas ao ciclo, sem contração própria; sem fluido); V28 oral no carro (fluido em três ondas) | C5, C9 — **nenhum mostra pulso nem contração das bolas** |
| V29 | Abertura das nádegas | C8 — **bandas se abrem para os lados, nunca uma cratera** |
| V30 (@Code_Arct, Hibana, 5 atos) | **Referência principal do Menu V2** | Tudo — critérios V30-C1–C10 (§5) |

### Critérios V30 (spec §2.30, tabela)

| Critério | Alvo |
|---|---|
| V30-C1 | Cinco atos, cortes em 14,375 s; 34,458 s; 61,083 s; 79,083 s |
| V30-C2 | Ato 2: vaivém traseiro **0,62 Hz** (autocorrelação 1,625 s) |
| V30-C3 | Ato 4: vaivém traseiro **1,20 Hz** (autocorrelação 0,833 s) |
| V30-C4 | Ato 3: balanço oral **1,33 Hz** (autocorrelação 0,75 s); cabeça para por t≈55 s |
| V30-C5 | Fluido oral: filete t≈56,0–56,5 s → fio contínuo t≈57–58 s; um evento crescente, por gravidade, sem jato e sem pulso |
| V30-C6 | Fluido no peito: filete t≈89,75 s → dois filetes t≈91 s → grossos até o fade-out; um evento crescente, por gravidade |
| V30-C7 | Pegada de duas mãos no titjob (dedos enrolados na haste, juntas) — `f_080` |
| V30-C8 | Nádegas redondas, close traseiro (fenda estreita, 2/3 inferiores) — `f_077` |
| V30-C9 | Olhar para trás segurado (rosto 3/4, dois olhos, sorrindo, ato 1 inteiro) — `f_001` |
| V30-C10 | Achados negativos: sem pulso, sem contração das bolas, sem reação ao fluido, sem alternância das nádegas, sem jato aéreo, sem três ondas |

**Frames-chave:** `f_001` (ato 1, look-back), `f_045` (ato 3, oral), `f_077` (ato 4, close
traseiro), `f_080` (ato 5, titjob). Densos: `dense_act2`, `dense12_act4`, `dense12_oral`,
`dense_fluid_oral`, `dense_fluid_titjob`, `dense12_oral`.

---

## 5. Alvos numéricos (não afrouxar)

| Medida | Alvo | Fonte |
|---|---|---|
| `ride` / `boner` (vaivém) | 0,62 Hz (período 1,61 s) | V30-C2 |
| `amazon` (vaivém) | 1,20 Hz (período 0,83 s) | V30-C3 |
| `blow` (balanço oral) | 1,33 Hz (período 0,75 s = 18 frames) | V30-C4 |
| Cabeça parada antes do fluido (oral) | ~1,5 s | V30 ato 3 |
| Boca aberta (pico) | 70,0 mm (diâmetro da haste); medido 70,6 mm em `3931ebf` | `3931ebf` |
| Peça da `amazon`: base→pelve dele | ≤ ~80 mm (medido 77,9 mm) | `be832c2` |
| Peça da `amazon`: ponta→pelve dela | ~77 mm (inalterada) | `be832c2` |
| `boner`: haste (corda) murcha → ereta | 51,8 → 73,3 mm (+41,5%) em 8,29 s | `16a5f53` |
| Nádegas: redondeza | 0,76 (jogo: 0,69 — defeito #1) | Estado #1 |
| Nádegas: cada uma / quadril | 0,50 (BUBUROSTO 0,39–0,415) | Spec §2.5.10 / V15 |
| Pelve (Godot vs Blender) | < 5 mm por eixo (jogo: +30/+39/+56 mm — defeito #1) | Estado #1 |
| Patch skinned da pelve | coincide com o rígido a < 5 mm no rest do GLB | Lição do rest |
| Fluido | 1 evento crescente por ato (não 3 ondas) | V30-C5/C6/C10 |

---

## 6. Matriz de renders (o que renderizar por entrega — `render_pose_check.gd`)

Script existente: `delta-tools/render_pose_check.gd` (960×720; lateral `(2.6, 0.8, 0)` →
`_side.png`; frontal `(0, 0.8, 2.6)` → `_front.png`; motion 60 frames → `_motion.png`).
Um processo Godot por vez no mesmo projeto. Saída com prefixo distinto por ciclo
(ex. `v30b_<pose>_...`) para não sobrescrever os `audit_head_*` (HEAD ~`f483e6f`).

**Por pose, sempre:** frente + lado + traseira, **roupa ON e OFF**, motion. **Além disso:**

| Entrega / pose | Shots obrigatórios | Por quê |
|---|---|---|
| Qualquer pose | Frente/lado/traseira, ON/OFF, motion | Base mínima; roupa OFF é indispensável para seios, nádegas, pele e cabelo sem o capuz |
| `blow` | **Close frontal 3/4 do rosto** em f642 (pico da boca), peça engajada, roupa OFF; frente + lado do corpo | V-VAL-2 — a boca tem que estar em quadro; o enquadramento do V30 ato 3 é o close do rosto |
| `boner` (crescimento) | **Câmara fixa, plano largo, peça centrada** em t=0 / t=4 s / t=9 s, roupa OFF | V-VAL-1 — o enquadramento não pode derivar com o vaivém |
| `amazon` | Lado + frente, ON/OFF, com a peça visível nos 2 ângulos | A conexão só foi vista em 1 ângulo (§1.1) |
| Pele (D-N4) | Plano com a pele em **luz neutra** + o mesmo plano na luz do palco | Separar "material" de "iluminação" |
| Cabelo (D-N3/D-N5) | Traseira 3/4 + close frontal, roupa OFF | Separar "culpa do uniforme" de "culpa do cabelo" |
| Olhar (N2, V30-C9) | Render dedicado do botão "Olhar" segurado (a `ass`) | Sem render do Olhar até hoje — não avaliado |
| `cum` / titjob | Frente (peça vertical entre os seios, duas mãos) + fluido | V30-C6/C7; D-N6 |
| Fluido | Close da zona + frente, t=0 / t=meio / t=fim do evento | V30-C5/C6 — um evento crescente, não três ondas |
| Anatomia (canais) | Close da abertura + corte lateral (raio-X, cf. V18) + peça engajada | C10 — vagina/ânus no lugar certo; canal interior |

**Regra de enquadramento:** a câmara é travada por pose e registrada no relatório
(posição + o que se vê). **O objeto da entrega tem que estar em quadro** — render sem o
objeto não valida nada (V-VAL-1, V-VAL-2). **Ritmos:** medir no palco por autocorrelação
(quadril/cabeça no motion), não só no código.

---

## 7. Regras do validador (lições que guiam as decisões — `LESSONS_LEARNED.md`)

1. **Rig errado:** verificar no `.blend` qual armature/action é a da personagem antes de
   derivar; `kat.001` no cabeçalho = rig errado. Certos: ela `rig.001`/`kat.002`, ele
   `rig.006`/`sam`. Nunca derivar pose do rig errado.
2. **Shear descartado:** o delta com decomposição polar descarta a anisotropia; o fix é o
   método "walking" (pai-primeiro), não a decomposição polar. Não copiar parâmetros de outra
   personagem; medir as bandas de cada uma.
3. **Lineart fechado:** `far_factor` não remove mecha larga (persistência ≈ 1); não lançar
   mais agentes de lineart nem ajustar o `far_factor`. (Lucas aceitou como está, 23:44.)
4. **Rest do GLB ≠ rest do Blender:** bakear as posições de bind no mesmo referencial do
   Skin do jogo (critério < 5 mm). Não trocar o patch rígido sem isso.
5. **Boca:** o rig perfeito (`MCH-jaw_master`) existe no `.blend`; se o drive atual não bater
   com o rig/o V30, o fix é usar o rig (não mais compensação em código). (Roadmap item 1.)
6. **Peça flutuando / D-ASS-2:** medir a fonte antes de culpar o Godot — se o `.blend` tem o
   mesmo vão, o fix é reposicionar o corpo ou criar pose nova, nunca só mover a peça. A peça
   é parte do corpo dele — tem que estar conectada à pelve dele.
7. **Lâmina do vestido:** medir o peso (qual osso move o vértice) antes de culpar a pose.
8. **Ritmo:** medir cada canal separadamente (corpo, mandíbula, peça, boca) — podem estar
   dessincronizados. O fix do `blow` é período 70 → 18 + warp 4/3 na tabela.
9. **Fluido:** um evento crescente por ato (V30); três ondas é do `.blend`/V28, não do V30.
10. **Não afrouxar limites; headless não é aprovação no aparelho; S25 é o portão final.**
11. **Não mexer na lineart (fechada). Não reenviar o que o Claude recusou** (pipeline
    paralelo). Sandbox: só padrões genéricos provados, portados manualmente, sem nomes de
    produto — grep 0 ocorrências antes de enviar.
12. **Nunca parar:** render → comparar → documentar → otimizar → repetir. Uma entrega só é
    "resolvida" sem discrepância vs a referência (ou bloqueada com plano de retomada).

---

## 8. Modo bloqueado (quando git/Blender/Godot estão bloqueados — o estado desta sessão)

- **Não rodar** git (nem `ls-remote`/`status`/`diff`/`log`), checkout, build, teste,
  importação, Blender ou Godot sobre o repositório sem a confirmação do Lucas. **Não
  contornar o bloqueio.** A decisão de prosseguir é do Lucas.
- **Trabalhar por leitura:** ler os `.gd`, a spec, os relatórios, os renders existentes; medir
  constantes no código; olhar frames e renders; documentar discrepâncias candidatas e o plano
  de retomada (o que o render fresco precisa mostrar).
- **Marcar claramente** o que é candidato (evidência indireta) e o que é confirmado (render
  fresco no HEAD). Nada é veredito final sem render fresco no HEAD remoto.
- **Manter a fila (§9)** para quando o desbloqueio chegar: o primeiro ciclo pós-aprovação é
  atualizar a cópia limpa para o HEAD remoto, rodar a matriz (§6) e re-auditar cada V-VAL e
  D-N contra o render fresco.

**Pergunta para o Lucas (para o coordenador repassar, em palavras simples):**

> O conteúdo do repositório passou por uma checagem de segurança e foi sinalizado como capaz
> de executar código ao ser processado. Para eu atualizar a cópia limpa para o HEAD remoto e
> rodar o Godot nela para renderizar as poses e validar cada entrega contra os vídeos,
> preciso da sua confirmação. Posso prosseguir com o checkout e os renders?

---

## 9. Fila — próximas entregas a validar (fila do próximo ciclo)

| Entrega / artefato | Estado conhecido | O que validar quando chegar a vez |
|---|---|---|
| Renders `newass_ass*` / `newass_ass2_*` / `newass_ass3_*` (nova pose `ass`, reverse cowgirl) | **VALIDADO NO CICLO 2 (§1.5.1):** commit `6981d0c` no remoto `c4b946f`; números reproduzidos exatamente (12,5 / 52,8 mm); **masculino emaranhado (V-VAL-7/V-VAL-12), mãos em garra (V-VAL-8/V-VAL-13), engajamento intermitente (V-VAL-17) — NÃO É PASS** | Fix do masculino/pernas/mãos + peça que acompanhe o quique (V-VAL-17) + decisão V-VAL-9 (rig.001 vs rig.002) |
| Re-pose do `blow` (D-N2+D-N1) + boca (V-VAL-10) | **Em andamento (agente do ciclo 2).** V-VAL-10 medido: gap 4,2→89,9 mm, ponta→lábios 62,3→190,2 mm, peça estática | Oral ereta (`f_045`); boca abrindo **só com a peça introduzida** (drive por engajamento, não `loop_fraction`); ritmo 1,33 Hz; cabeça para ~1,5 s antes do fluido |
| Aparência (D-N3/D-N4/D-N5/D-N8 + V-VAL-13/14/18/19/21/22/23) | **Em andamento (agente do ciclo 2).** Escopo ampliado pela reclamação do Lucas de 07:35: + vagina/ânus (V-VAL-16), pênis (V-VAL-15), masculino (V-VAL-12/14) | Cabelo longo atrás (V-VAL-23); pele morena estável por ângulo/luz (V-VAL-22); seios grandes/redondos sem vão (V-VAL-18); descalça nos dois pés (V-VAL-19); mãos sem garra (V-VAL-13); masculino coerente, rosto fora de quadro (V-VAL-12/14); bunda redonda na traseira da `base` (V-VAL-21) |
| Clipping/anatomia (V-VAL-11/15/16/17) | **Em andamento (agente do ciclo 2).** Peça flutua 247–298 mm em 4 poses; tamanho 147–244 mm por pose; sem aberturas; engajamento intermitente | Peça conectada à pelve dele em todas as poses; escala única da peça; aberturas vaginal/anal (caminho desenho + rig); peça acompanha o quique (engajamento contínuo) |
| Revert da `ride` (V-VAL-9) | **Em andamento (agente do ciclo 2, passos 0–5 de `RIDE_REVERT_BLOCKED.md`).** `ride` reclinada no `c4b946f`, peça a 297,9/510,5 mm | Cavalgada sentada ereta (PC-confirmada, rig.002) ou decisão do Lucas sobre a base visual |
| Renders `fluidv30_cum_*` (fluido, `cum`) | Existem (39 arquivos `fluidv30`/`newass`/`cf2`); D-N9 + defeito #10 abertos | Um evento crescente (V30-C6), por gravidade, sem jato/pulso; onset e forma; persistência como estado |
| Renders `cf2_*` (closes) | Existem | O que cada close mostra vs o seu ato (V30-C7/C8) |
| Fix do ritmo do `blow` (D-N1) | Desenhado, **bloqueado** (`BLOW_RHYTHM_FIX_REPORT.md`) | 1,333 Hz no palco (autocorrelação); corpo e mandíbula sincronizados; parada antes do fluido (~1,88 s — para o Lucas julgar); sem salto no wrap |
| Pose de titjob (D-N6) | Definição pronta, **bloqueada** (`TITJOB_POSE_REPORT.md`) | Peça vertical entre os seios, duas mãos dela na peça (V30-C7), bombeio de curso curto, fluido V30-C6 |
| Pose `ass` nova + `cum` | Agentes em andamento/bloqueados | Ver linhas acima |
| Anatomia (canais vaginal/garganta, vagina/ânus, atrito, lubrificação) | Planejamento em paralelo (Roadmap) | C10 — V16/V18/V25/V29/V30 |
| Olhar (N2, `ef998c2`) | Botão pousou; **sem render dedicado** | V30-C9 — rosto 3/4, dois olhos, sorrindo, segurado |

---

## 10. Registro de lições — o que cada ciclo aprendeu (append-only; Lucas 00:35)

### Ciclo 1 — 2026-12-10 ~00:36 (esta sessão; validação do estado atual, modo leitura)

**Contexto:** primeiro ciclo do validador persistente. Remoto por último verificado em
`16a5f53`; `git ls-remote` bloqueado nesta sessão (não verificado de novo). Worktree local
atrás do remoto (`f483e6f`) e sujo — só referência. Lidos: `MEMORY.md`, `LESSONS_LEARNED.md`,
spec §2.30 (V30-C1–C10), `AUDIT_V30_NIGHT.md`, `ROADMAP_NEXT_PHASE.md`,
`AMAZON_PIECE_FIX_REPORT.md`, `BONER_IMPROVEMENT_REPORT.md`, `BLOW_RHYTHM_FIX_REPORT.md`,
`TITJOB_POSE_REPORT.md`; olhados: `f_045`, `amzfix2_side/front_off.png`,
`boner_growth_t0/t9.png`, `boner_nude_side/rear.png`, `diag_mouth_blow.png`,
`blow_new_t1.250_front.png`.

**O que foi medido:** boca 70,6 mm (alvo 70,0); `amazon` base→pelve dele 284,0 → 77,9 mm
(relatório) e **confirmado visualmente** em 1 ângulo; `boner` haste 51,8 → 73,3 mm (+41,5%,
relatório); `blow` 0,343 Hz no código local (`STROKE_PERIOD_FRAMES = 70.0`, sem
`PIECE_GROWTH_KEYS` no worktree — coerente com o remoto pré-`16a5f53` nos pontos não tocados).

**O que funcionou:** validar por leitura + renders existentes dá vereditos sólidos sobre o
que já tem render (peça da `amazon` confirmada; D-N2/D-N7 confirmados nos renders mais
novos do `blow`); os relatórios de entrega trazem números verificáveis e limites declarados
— os limites declarados são o melhor lugar para procurar a próxima discrepância.

**O que NÃO funcionou:** renders que não enquadram o objeto da entrega não validam nada —
o crescimento do `boner` e a boca aberta estão provados só numericamente, e os próprios
agentes já tinham declarado o limite ("a peça sai do quadro") sem que ninguém tivesse
disparado o re-render. Rótulos `_side`/`_front` não descrevem o quadro (as câmaras são
relativas ao mundo). A evidência do cabelo e da pele muda com o ângulo e a luz — sem um
teste dedicado (traseira 3/4 roupa OFF; pele em luz neutra) o D-N3/D-N4/D-N5 não fecha.

**Armadilhas:** (1) o worktree local mente — está atrás do remoto e sujo; medir nele é medir
o passado de outro agente. (2) Um número certo não é uma validação — 70,6 mm e +41,5% são
números, não imagens; sem o objeto em quadro, o veredito é "não confirmado", nunca
"validado". (3) "Renders novos" ≠ "renders da entrega" — `newass_*`/`fluidv30_*`/`cf2_*`
existem mas não pertencem às 3 entregas validadas aqui; não misturar as filas. (4) O
`blow_new_*`/`diag_mouth_blow.png` parecem renders de diagnóstico da boca, mas mostram ela
de costas — o nome do arquivo não garante o conteúdo; olhar o quadro.

**Decisões:** (1) veredito em três estados — CONFIRMADO / NUMERICAMENTE OK, VISUALMENTE NÃO
CONFIRMADO / ABERTO — nunca "validado" sem render fresco no HEAD. (2) Toda entrega futura
exige o objeto em quadro (§6) e câmara travada por pose (V-VAL-5). (3) A fila (§9) é
explícita: o próximo ciclo valida `newass_*`, `fluidv30_*`, `cf2_*` e o fix do ritmo do
`blow` quando pousar — nesta sessão eles ficam como "não validados", não como "ok".

### Ciclo 1 — adendo (nova `ass`, 2026-12-10 ~00:36 — chegou via `MEMORY.md` durante a sessão)

**Contexto:** durante a sessão, a memória passou a registrar a nova `ass` implementada (não
commitada) e o remoto avançado para pelo menos `79aa67c` (`43ed801` rig-fix da `ride`,
`79aa67c` mãos/pernas do masculino). Lidos: `newass/NEW_ASS_REPORT.md`; olhados:
`newass_ass3_front/side.png`.

**O que foi medido (relatório, FK no palco):** base→pelve dele 8,6 mm; ponta→pelve dela
52,8 mm; haste 0,154 m vertical; ciclo 0,6 Hz; FK da rotação 0,00 mm; pés dele y=0,031/0,047.

**O que funcionou:** a intenção da pose lê no render (sentada ereta, de costas); os números
de conexão/engajamento são os melhores já medidos numa pose vaginal (8,6 mm é melhor que os
77,9 mm da `amazon`); o relatório é honesto ("não é um PASS", defeitos listados sem esconder).

**O que NÃO funcionou:** o masculino emaranhado invalida o quadro inteiro como produto — a
pose só existe se os dois corpos lerem; as mãos em garra mostram que a base rodada carrega
defeitos que ninguém olhou (a base rig.002 não foi auditada para as mãos); roupa OFF
inexistente significa que o engajamento (o ponto da pose) nunca foi visto.

**Armadilhas:** (1) **A lição do "rig errado" colide com a evidência visual** — o agente da
nova `ass` provou (FK + render) que a `ride` rig.001 é reclinada, não sentada, e usou a
rig.002. Uma lição ("nunca derivar do rig errado") não pode ser aplicada cegamente quando a
medição visual diz o contrário: o conflito vai para decisão do Lucas (V-VAL-9), não para
repetição da regra. (2) O remoto anda durante o trabalho — o "HEAD verificado" envelhece em
minutos; cada ciclo re-verifica o HEAD antes de qualquer afirmação sobre ele. (3) "Arquivo
pronto" ≠ "entrega": a nova `ass` existe num arquivo, não no remoto; o validador valida o
arquivo que existe (renders do verify worktree) mas o veredito final só vale quando pousar.

**Decisões:** (1) V-VAL-9 entra como decisão pendente do Lucas/coordenador — comparação lado
a lado `ride` rig.001 vs rig.002. (2) A nova `ass` fica como "não é PASS, melhoria em
andamento" — o próximo ciclo re-valida o commit dela + o fix do masculino. (3) O snapshot
§1 passa a registrar o HEAD como "pelo menos `79aa67c`, ordem exata não estabelecida" —
nunca um HEAD afirmado sem verificação.

### Ciclo 2 — 2026-12-10 10:22–10:47 UTC (tema "Fidelidade V30"; HEAD `c4b946f`, remoto avançou para `cc27729` durante o ciclo)

**Contexto:** segundo ciclo do validador persistente, com autorização explícita e permanente
do Lucas para rodar git/Blender/Godot (07:08/07:17) e tema "Fidelidade V30" (07:16).
Repriorização do Lucas às 07:35 (DECIDIDO): boca abrindo sem a peça + "todas as poses tão
bem feias visualmente" (bunda/vagina/ânus, pênis, masculino desfigurado) — os quatro pontos
foram checados em cada pose. Trabalho a partir de worktree limpa detached em `c4b946f`
(`phase-2-2/val2-clean`); renders próprios (`val2-scripts/val2_render.gd`, modos `main` /
`std` / `growth` / `mouth` + `noaff`), 81 PNGs em `phase-2-2/val2-renders/`, logs
`val2_run.log` / `val2_run2.log`. **Nenhum commit, push ou alteração de arquivo do jogo;
nenhuma suíte de testes rodada.** Incidente: o runtime reiniciou no meio do lote 1 durante
o `ass std` (ON/OFF salvos, motion perdido) — retomado na parte 2 sem re-rodar o lote.

**O que foi medido (HEAD fresco, t=0, processo congelado):** peça root→`Bone.001` por pose
(ride 150,4 / amazon 244,2 / blow 215,9 / boner 147,4 / cum 173,3 / ass 150,4 mm);
base→pelve dele (ass 12,5 / amazon 78,9 / cum 247,5 / boner 263,2 / blow 291,9 / ride
297,9 mm); ponta→pelve dela (ass 52,8 / amazon 87,6 / cum 234,3 / boner 257,2 / ride
510,5 mm); crescimento do `boner` **104,2 → 124,5 → 147,4 mm (+41,4%)** em t=0/4/9 s;
boca **gap 4,2 → 89,9 mm** (f630→f642, medido nos vértices, reproduzido 2×) com
ponta→lábios **62,3 → 190,2 mm** e peça estática; `ass` pelve +66 mm no motion (0,6 Hz);
`amazon` pelve +121 mm em 60f; `ride` pelve dela y=0,082 (reclinada); olhos das 5
câmeras do par batem o relatório `c4b946f`; olho do fit `a455221` exato na `ass`.

**O que foi validado:** V-VAL-1 **fechado** (crescimento visível + medido); peça da `amazon`
confirmada em **2 ângulos**; câmera `a455221` confirmada na `ass`; D-N2/D-N3/D-N4/D-N6/
D-N7/D-N8 confirmados no HEAD fresco (D-N3/D-N4/D-N5/D-N8 refinados: V-VAL-19/22/23);
V-VAL-9 persiste (ride reclinada). **Não é PASS:** nova `ass` `6981d0c` (números exatos,
quadro não — V-VAL-7/8/17); `79aa67c` (antebraços não re-medidos, masculino continua
desfigurado); câmeras do par `c4b946f` (olhos batem, conteúdo contradiz os "PASS");
`ride` (revert em andamento); boca `3931ebf` (a abertura existe, o acoplamento não —
V-VAL-10). **14 discrepâncias novas:** V-VAL-10 (boca em loop livre) a V-VAL-23
(cabelo longo na frente, curto atrás) — ver §1.5.2. A mais grave é a V-VAL-10: a boca abre
quando a cabeça se **afasta** da peça (ponta→lábios cresce 62→190 mm), o inverso do que o
V30 mostra.

**O que funcionou:** o script próprio de render (processo congelado + câmara fixa + medição
de ossos no mesmo processo) dá números e imagens do mesmo estado — o par número+imagem
fechou o V-VAL-1 e provou o V-VAL-10; o modo `noaff` (affordances OFF) resolveu a
obstrução das bolinhas azuis (V-VAL-20) e foi o que tornou o crescimento legível; medir a
ponta da peça ao centro dos lábios (não só o gap) é o que distingue "boca abre" de "boca
abre com a peça" — o gap sozinho teria dado PASS falso (89,9 mm > 70 mm).

**O que NÃO funcionou:** o lote 1 morreu no restart do runtime no meio do `ass std` (o
lote não era retomável por pose — a parte 2 foi escrita depois); a câmara frontal do modo
`mouth` enquadra a parte de trás da cabeça (a cabeça do `blow` está deitada — a "frente"
da câmara não é a frente do rosto); a câmara fixa do `std` corta a cabeça da `base` em pé
(alvo y=0,45 baixo demais para a pose em pé); os renders `growth` com affordances ON
tinham a bolinha azul sobre a haste; o `std` congelado mostra a peça do `boner` na escala
base ereta (147,4 mm), não a murcha de t=0 (104,2 mm) — o `_drive_motion` só roda no modo
`growth`, então o `std` do `boner` não representa o t=0 real.

**Armadilhas:** (1) **Um número certo pode esconder o defeito oposto** — o gap labial de
89,9 mm supera o alvo de 70 mm, mas a peça está a 190 mm dos lábios nesse instante; medir
só o objeto (boca) sem medir a relação (boca↔peça) dá PASS falso. (2) **A escala base do
palco congelado ≠ o t=0 do jogo** — no `boner`, o palco congelado mostra a peça ereta e
só o `_drive_motion` mostra a murcha; comparar `std` com `growth` sem saber disso mistura
dois estados. (3) **A evidência muda com o ângulo** — nádegas redondas em `amazon`/`boner`/
`cum` OFF mas quadradas na traseira da `base`; pele pálida na frente, marrom atrás; cabelo
longo de lado, curto por trás — um só ângulo não fecha D-N3/D-N4/D-N5 nem o defeito #1.
(4) **O remoto anda durante o ciclo** — `c4b946f` → `cc27729` no meio do trabalho; o
relatório registra o HEAD renderizado e a mudança (trivial, sem impacto). (5) **O
`balls.bone` é o último osso da lista e NÃO é a ponta** — usar `Bone.001` como tip (e
`tweak_Bone.003` como extensão); o erro já tinha sido cometido uma vez no ciclo 1 e
corrigido.

**Decisões:** (1) V-VAL-1 fechado como CONFIRMADO; V-VAL-2 vira V-VAL-10 (a abertura
existe, o acoplamento é o defeito — P1, bloqueia o re-pose do `blow`). (2) V-VAL-14 vai
para decisão do Lucas/coordenador (POV do V30 vs câmeras do par que mostram o rosto
barbado). (3) Renders de validação passam a ser feitos com affordances OFF (`noaff`) por
padrão. (4) A fila (§9) passa a registrar os agentes do ciclo 2 por discrepância
(re-pose do `blow`, aparência, clipping/anatomia, revert da `ride`, bunda quadrada).
(5) Próximo ciclo re-valida: re-pose do `blow` (boca+ritmo+postura), aparência
(cabelo/pele/seios/salto/mãos/masculino), clipping/anatomia (peça flutuante, escala única,
aberturas, engajamento contínuo), revert da `ride`, fluido (D-N9 — não validado neste
ciclo).
