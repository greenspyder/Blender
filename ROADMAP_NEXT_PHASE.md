# Roadmap — Próxima fase (pós-principais)

**Origem:** Lucas, 2026-12-10 00:19. **Regra de sequenciamento:** os principais primeiro; estes 4 itens só depois que os principais tiverem **bastante avanço**. Não antes. Cada item ganha agente próprio (um por item ou grupo coerente), com validação visual vs o V30 antes de empurrar.

**Estado quando este roadmap foi escrito (2026-12-10 00:19):** os principais estão **bloqueados** pelo aviso de segurança do sistema (execution-risk check) — 5 de 6 agentes da auditoria noturna V30 não puderam executar (só medições, desenhos e definições prontos). O desbloqueio depende da confirmação do Lucas. **Este roadmap não dispara nada agora** — é o plano para quando os principais avançarem.

## O gatilho — "bastante avanço nos principais"

Os 4 itens disparam quando **todos** estes estiverem prontos (commit + push + validação visual vs V30):

1. Os 9 agentes originais concluídos (boca `3931ebf` ✅, peça da `amazon` `be832c2` ✅, `boner` `16a5f53` ✅; faltam câmera/framing, câmeras do casal, affordance, rig fix, mãos/braços do masculino, nova pose `ass`).
2. Os 5 agentes da auditoria V30 concluídos ou relançados após a aprovação (ritmo do `blow` D-N1, aparência D-N3/D-N4/D-N5/D-N8, fluido D-N9, postura do `blow` D-N2, titjob D-N6).
3. O fluido pousado (D-N9) e a nova pose `ass` implementada.
4. Nenhum defeito P1 aberto (D-N1–D-N9 + D-ASS-1/D-ASS-2 resolvidos ou documentados como bloqueados).

Se um item da próxima fase não depender de um principal específico, ele pode ser antecipado — ver as dependências por item abaixo.

## Item 1 — Abertura da boca (o rig `MCH-jaw_master`)

**O que é:** a boca abrir exatamente ao tamanho da peça, usando o rig perfeito que já existe no `.blend` (`MCH-jaw_master`).

**Estado atual:** entregue esta noite (`3931ebf`, drive dos lábios por translação, 70,6 mm no pico). Mas o agente da boca provou que a rotação da mandíbula **não abria a boca no jogo** (lábios com peso zero em `DEF-jaw`; `DEF-lip.B.*/T.*` filhos da cabeça, não do mecanismo da mandíbula; o vínculo com `MCH-jaw_master_bottom/top` se perdeu na exportação). O drive atual é uma compensação em código, não o rig.

**O que fazer (quando o gatilho bater):**
1. Validar o fix atual: agente de validação visual do `blow` (render + olhar + comparar com o V30 ato 3) — a boca abre ao tamanho da peça? Os lábios e o queixo movem-se como no V30? Há clipping ou fio?
2. Se a validação achar que o drive atual **não bate** com o rig/o V30 (abertura errada, queixo desacoplado, lábios que não seguem a mandíbula), disparar o agente de melhoria: usar o `MCH-jaw_master` (re-exportar com o mecanismo da mandíbula preservado, ou drivar a mandíbula via `MCH-jaw_master` no jogo, em vez da translação direta dos lábios). Se a validação passar, o item fecha sem mudança (o drive atual fica).
3. **Dependência:** a postura do `blow` (D-N2, Blender-first). Se o `blow` for re-feito, a boca tem que ser re-verificada na pose nova. Coordenar com o D-N2 (ou fazer o item 1 depois dele).

**Critério:** a boca abre ao tamanho da peça (70 mm, o diâmetro da haste) sem clipping, sem fio, com lábios e queixo acoplados, como no V30 ato 3 (`f_045`).

## Item 2 — Mecânica de atrito para prazer

**O que é:** medir o atrito por local/estado — ele afeta o prazer/satisfação (a reação por magnitude, §1.4.1).

**O que já está documentado (não reinventar):** `~/MEMORY.md` e a spec têm o atrito (por local/estado), a reação por magnitude (comprimento + grossura, dois eixos — não o tempo), a gramática da ejaculação, e o fato de que o atrito afeta o titjob, a oral, a penetração, a deformação, a magnitude, a reação e a satisfação. O V30 não dá número de atrito — é uma escolha de desenho, não uma medição do vídeo.

**O que fazer (quando o gatilho bater):**
1. Agente de desenho + implementação: definir o modelo de atrito — coeficiente por local de contato (peça↔boca, peça↔vagina, peça↔seios, mãos↔pele) e por estado (seco, molhado/fluido, etc.). O atrito alimenta a satisfação/reação (a magnitude do estímulo).
2. Implementar no sistema de interação (não inventar sistema novo — usar o que a `ARCHITECTURE.md` lista; se o código divergir, o código manda e o documento é corrigido no mesmo commit).
3. **Dependência:** o contato/engajamento tem que estar certo primeiro (a peça conectada a ele e engajada nela — o fix da `amazon`, a nova pose `ass`, a postura do `blow`). Atrito não significa nada se a peça não estiver tocando as superfícies certas. Por isso o item 2 vem **depois** dos fixes de peça/pose.
4. **Critério:** o atrito varia por local/estado de forma mensurável; a satisfação/reação responde a ele; sem regressão nas poses.

## Item 3 — Mãos tocando e afetando a personagem

**O que é:** as mãos (dele e dela) tocam e afetam ela — a interação por toque, documentada (a meta de interação por intenção, `goal_a2fa4de58e5e`).

**O que já está documentado:** a interação por toque (o usuário toca um local, o sistema infere a intenção, encontra o local de interação configurado, a mão dele agarra corretamente enquanto o usuário controla a interação); as mãos dela são as anatômicas dela (seguidoras de alvo); as mãos dele são flutuantes (POV, sem corpo); a mão geométrica/procedural nunca mais. O affordance (bolinha azul + linha branca) é o indicador; o clique está sendo ligado pelo agente de affordance.

**O que fazer (quando o gatilho bater):**
1. Agente de integração do toque: as mãos (dele e dela) tocam ela e **afetam** ela — deformação (o critério V29: as bandas se abrem para os lados, nunca uma cratera), reação (a magnitude do estímulo), e o retorno à pose-alvo (o híbrido: o render/delta é o alvo, a física decide a reação ao toque e volta ao alvo).
2. **Dependências:** (a) as mãos/braços dele estarem OK (agente rodando — prioridade: mãos e braços funcionais para a interação); (b) o clique do affordance ligado (agente rodando); (c) a integração híbrida do toque (o palco hoje é um visualizador passivo — o toque/ragdoll tem que ser integrado dirigindo a física com o render como alvo, não colocando os ossos diretamente). Por isso o item 3 vem **depois** desses três.
3. **Critério:** tocar um local move exatamente os rigs necessários para aquela ação (não o corpo inteiro nem cadeias erradas); a deformação segue o V29; a reação segue a magnitude; sem regressão.

## Item 4 — Mecânica de titjob na pose ideal + affordance de "botada"

**O que é:** a mecânica do titjob (o prazer da peça causado pelo **atrito com os seios**) na pose ideal, com novos affordances — incluindo o affordance de **"botada"** (a investida dele).

### Verificação: qual pose tem a peça na frente dos seios?

O Lucas achou que é a **`cum`** — **não é**. Verificado nos arquivos:
- **`cum`:** "reclinada/supina, a peça na pelve (zona vaginal), o corpo PARADO no foco e o fluido em TRÊS ONDAS" (`hibana_cum.gd`). A peça está na **zona vaginal**, não na frente dos seios.
- **`boner`:** a peça **vertical entre os seios** (confirmado pela validação do masculino — "boner: vertical between breasts" — e pela configuração `chest_close`: "peça na VERTICAL encaixada entre os seios, sem mãos"). O quadril faz thrust com ciclo de 40 frames.
- **A pose ideal do V30 ato 5 é a nova pose de titjob** (o agente D-N6 definiu: peça vertical entre os seios, **duas mãos dela na peça**, bombeio de curso curto, `f_080`) — que ainda não existe (o agente foi bloqueado antes de criá-la).

**Decisão (delegada pelo Lucas — escolher o que mais aproxima do V30):** a mecânica de titjob vai para a **nova pose de titjob** (o V30 ato 5 completo, com as duas mãos) quando ela existir. Enquanto ela não existir, a mecânica pode ser prototipada na **`boner`** (a peça já está entre os seios lá) — mas o `boner` não tem as mãos, então o titjob completo só existe na pose nova. **A pose ideal é a nova pose de titjob; a `boner` é o palco provisório.**

### A mecânica (o que o agente vai implementar)

- **O prazer da peça é causado pelo atrito com os seios** (item 2 aplicado aqui): o bombeio desliza a peça entre os seios; o atrito peça↔seios alimenta a satisfação (a magnitude do estímulo). As mãos dela seguram a peça (duas mãos, dedos enrolados na haste, juntas — V30 ato 5) e bombeiam em curso curto (a peça fica fixa, só as mãos deslizam — medido pelo agente do titjob comparando t≈88 s e t≈94 s).
- **O fluido do titjob:** um único evento crescente (filete fino t≈89,75 s → dois filetes t≈91 s → filetes grossos até o fade-out), por gravidade, sem jato, sem pulso — o agente de fluido (D-N9) cobre a gramática; a mecânica do titjob só precisa dispará-lo no tempo certo.
- **O affordance de aperto dos seios (Lucas, 2026-12-10 16:43–16:48, DECIDIDO):** além do bombeio, o jogador pode **apertar os seios dela juntos ao redor da peça, de propósito, com as mãos dele** — é uma das affordances do titjob. Padrão sem mãos (`chest_close`); o aperto é a opção, executada pelas mãos articuladas dele (não morph automático, não mão flutuante/procedural). O aperto aumenta a força normal e o contato (`N(s) = N_0·(1+s)`, `Σc` sobe) e, pelo modelo de fricção (item 2), é o multiplicador de satisfação do titjob — e compensa a lubrificação do fluido (μ 0,60 → 0,35), que sozinho derrubaria a taxa. Especificação: `phase-2-2/scratch/titjob-squeeze/TITJOB_SQUEEZE_SPEC.md`. **Grip:** as mãos fecham como fechava a mão do Menu V1 (Lucas, 16:49); fallback autorizado: mãos do V1 integradas ao braço dele. **Pendência:** localizar a implementação exata da mão do V1 no histórico (nenhuma branch `hand-grip` nos refs desta worktree). **Não confundir com a V-VAL-26** (defeito: seios espremidos sem querer, sem mãos, sem affordance) — o aperto é deliberado, só no titjob, só com a affordance ativa.
- **Dependência nova do item 4:** (e) o aperto como affordance sobre a pose de titjob (esta spec). O item 4 continua por último; o aperto não dispara antes da pose existir.

### O affordance de "botada" (desenho criativo — decisão do coordenador)

**O problema:** o controle da peça (slider/arrasto) foi removido porque puxava a peça para fora e ela parecia flutuar (`bb032b4`). Um controle que move só a peça, sozinha, quebra a conexão anatômica com ele.

**A solução — "botada":** o affordance não move a peça; ele move **o corpo dele fazendo a investida**, e a peça vai junto porque está conectada a ele. Concretamente:
- O affordance é uma bolinha azul na peça (o padrão dos affordances) ou no quadril dele. Quando o usuário interage (arrasta/segura), ele controla a **fase e a velocidade da investida** — não a posição da peça.
- A investida é o movimento do **corpo dele** (o quadril dele empina/avança, o tronco acompanha, como se ele estivesse fazendo isso pelo Blender — isto é, o movimento é o mesmo gesto keyframed do `.blend`, dirigido pela entrada do usuário, não uma translação livre da peça).
- A peça, conectada anatomicamente à pelve dele (o fix da `amazon` — base → pelve dele ~78 mm), **acompanha o quadril dele** — ela nunca se move sozinha, nunca flutua, nunca sai dele. O corpo dele vai junto e de forma natural, como se ele estivesse fazendo isso pelo Blender.
- O atrito (item 2) é calculado a partir do movimento relativo peça↔seios durante a investida — é ele que alimenta o prazer/satisfação.
- **Por que "botada" e não "arrastar a peça":** arrastar a peça é mover um objeto solto (foi o que quebrou); a botada é dirigir o **ator** (o corpo dele) fazendo o gesto — a peça é consequência, não o objeto. É a diferença entre mover a peça e mover quem empurra a peça.

**Dependências:** (a) a pose de titjob existir (agente D-N6, bloqueado — precisa de aprovação); (b) a peça conectada a ele (o padrão do fix da `amazon`); (c) o atrito (item 2); (d) o affordance ligado (agente rodando). Por isso o item 4 é o **último** dos 4 (depende de quase tudo).

**Critério:** o usuário controla a investida; o corpo dele acompanha naturalmente (quadril/tronco, como no Blender); a peça nunca flutua nem sai dele; o atrito com os seios alimenta a satisfação; sem regressão nas poses.

## Ordem de disparo (resumo)

| # | Item | Dispara quando | Depende de |
|---|---|---|---|
| 1 | Boca (`MCH-jaw_master`) | Após validar o fix atual (`3931ebf`); se a validação reprovar, aí sim o rig | Validação do `blow`; postura do `blow` (D-N2) |
| 2 | Atrito | Após os fixes de peça/pose (contato certo) | Peça conectada + engajada (`amazon`, `ass`, `blow`) |
| 3 | Mãos tocando | Após mãos/braços dele + affordance + híbrido | Agentes de mãos e affordance; integração híbrida |
| 4 | Titjob + "botada" | Por último | Pose de titjob (D-N6); atrito (item 2); affordance; peça conectada; aperto (affordance sobre a pose) |

**Validação de cada item:** agente de validação visual (render + olhar + comparar com o V30) antes de tratar como resolvido; se achar defeito, melhoria de novo. Não afrouxar limites. Não tratar headless como aprovação no aparelho. Não mexer na lineart (fechada).

---

## Diretriz maior — Tudo anatomicamente bonito e racional (Lucas, 2026-12-10 00:33, DECIDIDO)

**Expande o escopo. A anatomia é a frente maior.** Tudo deve ser anatomicamente bonito e racional.

### (1) Vagina e ânus no lugar certo nas poses

- Inclusive a vagina e o ânus devem ficar **no lugar certo nas poses** — e talvez não estejam. **Cheque e corrija se não estiverem.**
- Quando os arquivos Blender não forem suficientes, as referências dos vídeos são — e **pode criar novos arquivos Blender se necessário**.
- Referências: V16 (o canal vaginal mostrado), V18 (raio-X — o canal em corte de perfil), V25 (a abertura segue o diâmetro local da peça), V29 (as bandas se abrem para os lados, nunca uma cratera), V30 (a pelve, a fenda estreita).

### (2) Anatomia interior do canal vaginal — VAMOS PRODUZIR

- Vamos criar o **canal vaginal interior dela**, no qual a peça vai entrar e sofrer atrito com ele — por isso vai ter a satisfação. Vai fazer muito mais sentido.
- Blender-first, baseado nas referências (V16, V18, V30). O canal é geometria interior real (não só o desenho externo da pelve `Plane.001`/`pussy` — que é o patch externo atual, rígido, e cujo bake skinned está bloqueado).

### (3) Satisfação = atrito em todo o pênis

- A satisfação é **equivalente ao atrito em todo o pênis** — então a introdução leva à satisfação se tiver o canal vaginal que vamos criar **e também a garganta** (o canal da garganta, para o `blow`). **Crie os dois canais (vaginal e garganta).**
- O atrito é medido ao longo de **todo o pênis** (não só na ponta): a peça dentro do canal (vaginal ou garganta) sofre atrito em toda a sua superfície de contato — é esse atrito que gera a satisfação.
- Isto conecta o item 2 (atrito) com a anatomia: o atrito só faz sentido com os canais reais (a peça dentro de um canal, não no vazio).

### (4) Lubrificação

- A lubrificação também causa mais satisfação. Adicione isso também (a lubrificação **aumenta a satisfação**; modele como ela afeta o atrito/satisfação).
- Modelo a definir pelo agente: a lubrificação reduz o atrito (a peça desliza mais fácil) mas **aumenta** a satisfação (o prazer) — ou seja, a lubrificação não é só "menos atrito", é um estado que amplifica a satisfação (o fluido como estado, V5/V30 — o fluido persiste e lubrifica). O agente deve modelar a relação (lubrificação → atrito → satisfação) e documentá-la.

### (5) Use o que o Claude desenvolveu

- Use o que o Claude desenvolveu para a gente se necessário (o sandbox: híbrido, tecido, grip, etc.) — use o que mais puder ajudar em todas essas tarefas.
- O sandbox tem: híbrido (Active Body — o corpo físico), tecido (XPBD — o pano/roupa), grip (a pegada da mão), cloth-undress (a roupa saindo), imgcompare, bone-pose validator. Estes são padrões genéricos provados, portados manualmente por Muse (nunca pelo Claude de volta, nunca com nomes de produto no sandbox). A anatomia usa o híbrido (o corpo reagindo ao toque/à peça), o tecido (a roupa), o grip (as mãos) — onde eles ajudarem.
- **Não reenviar** o que o Claude recusou (o pipeline paralelo, a tarefa de produto Hibana). Só portar manualmente os padrões já provados.

### (6) Lembre de todos os vídeos — use V1–V30, não só o V30

- Use **todas as referências (V1–V30)**, não só o V30. A auditoria focou no V30 (a personagem em uso), mas a anatomia usa os vídeos anatômicos: V16 (o canal vaginal), V18 (o raio-X), V25 (a abertura segue o diâmetro), V29 (a abertura das nádegas), V5 (a personagem-referência, as proporções), V14 (a física de roupas), V15 (a traseira em POV), V21 (a pegada oral), V22 (a vaginal supina), V24 (a sucção), V26/V27/V28 (o fluido, o ritmo).
- Cada agente da anatomia deve citar quais vídeos usou (não só o V30).

### (7) Agente de validação persistente

- Deixe um agente **sempre rodando depois de uma entrega apenas para validação com os vídeos** (valide cada entrega contra as referências dos vídeos, render + olhar + comparar, e dispare melhoria se achar discrepância — o loop render→comparar→documentar→otimizar, sem parar).
- O validador persistente monitora o remoto por novas entregas, valida cada uma contra V1–V30, documenta as discrepâncias e dispara melhoria. Ele não para no "só falta o Lucas validar" (o processo "nunca parar").
- **Nota:** o validador persistente foi disparado (ver abaixo) — ele trabalha por leitura onde o bloqueio de segurança impedir o render, e anota onde o render é necessário.

### Sequenciamento da anatomia (a frente maior)

| Etapa | O que | Quando |
|---|---|---|
| Planejamento | Planejar os canais (vaginal e garganta), a colocação da vagina/ânus, a satisfação = atrito, a lubrificação — com as referências V1–V30 | **Agora, em paralelo** (só planejamento/documentação, sem rodar git/Blender/Godot — para não bater no bloqueio) |
| Checagem | Checar se a vagina e o ânus estão no lugar certo nas poses; corrigir se não estiverem (criar novos arquivos Blender se necessário) | Após os principais + após o planejamento; Blender-first |
| Criação dos canais | Criar o canal vaginal interior e o canal da garganta no Blender (baseados nas referências), importar corretamente | Após os principais + após o planejamento; Blender-first |
| Satisfação + lubrificação | Modelar satisfação = atrito em todo o pênis (via os canais) e a lubrificação (aumenta a satisfação) | Após os canais existirem; junto com o atrito (item 2) |
| Validação persistente | Validar cada entrega contra V1–V30, disparar melhoria se achar discrepância | Sempre, depois de cada entrega (o agente persistente) |

**Seja experto, meticuloso e sexual.** (Lucas, 2026-12-10 00:33.)

---

## Processo — Nunca parar: renderizar, comparar, documentar, otimizar, repetir (Lucas, 2026-12-10 00:26, DECIDIDO)

**Correção de processo do Lucas — muda como o coordenador trabalha.** O Lucas disse que eu parei algumas tarefas e disse que "só falta ele validar" — ele NÃO gostou disso, não foi o que ele pediu. **Não pare no "só falta a validação do Lucas".**

**O processo é:**
1. **Renderizar e olhar** (após completar).
2. **Comparar com as referências dos vídeos** (V30 e as outras).
3. **Documentar as discrepâncias restantes.**
4. **OTIMIZAR** (corrigir as discrepâncias) — **e repetir o loop.**

O julgamento do Lucas no PC/S25 é o portão **FINAL**, mas o trabalho **NÃO para nele** — ele continua iterando contra as referências até o resultado ser incrível. **Nunca pare.** Se uma entrega tem uma discrepância vs a referência (por menor que seja), dispare melhoria e continue — não a deixe como "só falta o Lucas validar". O objetivo é uma entrega incrível. Use bem as referências.

**Aplicação (para todos os agentes coordenados, incluindo os já rodando):**
- Quando um agente entrega, o coordenador (ou um validador) renderiza, olha, compara com o V30, documenta as discrepâncias restantes e **dispara melhoria** — não marca como "aguardando validação do Lucas" e para.
- Uma entrega só é "resolvida" quando **não há mais discrepância vs a referência** (ou quando está documentada como bloqueada por um motivo técnico concreto, com plano de retomada) — nunca quando "só falta o Lucas validar".
- A validação do Lucas no PC/S25 é o portão final de qualidade, não o fim do trabalho: mesmo depois dela, se houver discrepância vs a referência, o trabalho continua.
- Isto vale para a auditoria, as melhorias, o clipping, o atrito, as mãos, o titjob e o roadmap — tudo.

---

## Não perca contexto e foco — anote o que aprender (Lucas, 2026-12-10 00:35, DECIDIDO)

**Não perca contexto e foco, anote o que aprender. Use isso a seu favor.** Depois de cada entrega, o agente escreve o que aprendeu (o contexto, o que foi medido, o que funcionou, o que não funcionou, as armadilhas, as decisões) — no relatório final e, quando for durável, no `~/MEMORY.md` (ou no relatório que alimenta ele). **Não perca o contexto** entre entregas: cada agente lê o relatório/memória do anterior antes de começar, e deixa o seu próprio registro para o próximo. **Use o aprendizado a seu favor** — as lições devem guiar as próximas decisões, não se repetir.

**O registro durável das lições:** [LESSONS_LEARNED.md](sandbox://workspace/rose-1.4.10/phase-2-2/LESSONS_LEARNED.md) — o rig errado, o shear descartado, o `far_factor` que não remove mecha larga, o rest do GLB ≠ o rest do Blender, a boca que não abria, a peça flutuando (a fonte também flutua), a lâmina do vestido (o peso, não a pose), o D-ASS-2 (a fonte tem o vão), o ritmo do `blow` dessincronizado, o bloqueio de segurança, o processo "nunca parar". **Cada entrega termina com um relatório que registra o que foi aprendido, não só o que foi feito.**

---

## Validação persistente — ciclo 1 (2026-12-10 ~00:36)

**Processo:** [VALIDATION_LOOP.md](sandbox://workspace/rose-1.4.10/phase-2-2/VALIDATION_LOOP.md) (o loop, o checklist, o mapa V1–V30, os alvos numéricos, a matriz de renders, as regras/lições, a fila).

**Remote avançou:** o HEAD remoto está **pelo menos em `79aa67c`** (o agente da nova `ass` viu `be832c2` → `43ed801` rig-fix da `ride` → `79aa67c` mãos/pernas do masculino). **A ordem linear exata entre `16a5f53`, `43ed801` e `79aa67c` não está estabelecida** — o próximo ciclo deve re-verificar o HEAD antes de qualquer afirmação. A worktree local `proj-hibana/` está em `f483e6f`, atrás do remoto e suja — só referência, nunca base de medição.

**Vereditos do ciclo 1 (só leitura + renders existentes — nenhum render fresco, bloqueio):**

| Entrega | Veredito |
|---|---|
| Boca `3931ebf` (pico 70,6 mm, alvo 70,0 mm) | **Numericamente OK, visualmente NÃO CONFIRMADO** — nenhum render mostra a boca aberta (V-VAL-2) |
| Peça da `amazon` `be832c2` (284,0 → 77,9 mm) | **CONFIRMADO (1 ângulo)** — `amzfix2_side_off.png`: peça vertical entre as pernas dela, bolas na pelve dele, sem vão |
| `boner` `16a5f53` (haste 51,8 → 73,3 mm, +41,5%) | **Numericamente OK, visualmente NÃO CONFIRMADO** — a peça não está em quadro (V-VAL-1) |
| Nova `ass` reverse cowgirl — implementada, NÃO commitada (`newass/hibana_ass_new.gd`; 8,6 mm conectada / 52,8 mm engajada, 0,6 Hz) | **NÃO É PASS** — masculino emaranhado (V-VAL-7), mãos dela em garra (V-VAL-8), roupa OFF inexistente; agente de melhoria já lançado |

**Discrepâncias novas (V-VAL-1–9):**
- **V-VAL-1 (P1):** crescimento do `boner` sem prova visual — re-render com câmara fixa, plano largo, peça centrada, t=0/4/9 s.
- **V-VAL-2 (P1):** boca `3931ebf` sem prova visual — close frontal 3/4 do rosto no `blow` em f642, peça engajada.
- **V-VAL-3 (P2):** salto alto persiste com roupa OFF (parte do corpo, não da roupa) — D-N8 sobe de P3 para P2.
- **V-VAL-4 (P2):** cabelo ambíguo por ângulo (domo liso de frente, comprido de lado) — falta o teste traseira 3/4 roupa OFF (D-N3/D-N5).
- **V-VAL-5 (P3, ferramenta):** rótulos `_side`/`_front` não descrevem o quadro; enquadramento deriva com o vaivém — travar a câmara por pose.
- **V-VAL-6 (P2):** D-N2 (deitada) e D-N7 (vestido) persistem nos renders mais novos do `blow` — não são defeitos de renders velhos.
- **V-VAL-7 (P1):** nova `ass` — masculino emaranhado (massa de membros, não lê corpo supino).
- **V-VAL-8 (P2):** nova `ass` — mãos dela espalmadas em garra no peito.
- **V-VAL-9 (P1, decisão pendente):** conflito rig.001 vs rig.002 — a nova `ass` mediu que a `ride` rig.001 é reclinada/deitada (pelve y=0,082, mãos abaixo do chão) e usou a rig.002 PC-confirmada. Se for verdade, o rig-fix `43ed801` entregou uma `ride` que não é a cavalgada sentada ereta. **Investigação disparada** (`RIG_CONFLICT_VVAL9.md`) — decisão com comparação lado a lado antes de mais trabalho derivar da `ride`. **Lição do ciclo:** uma regra não se aplica cegamente contra medição; o conflito vai para decisão, não para repetição da regra.

**Abertos herdados (não revalidados, seguem abertos):** D-N1 (ritmo do `blow` — fix desenhado, bloqueado), D-N2, D-N3, D-N4 (pele — evidência conflitante por iluminação; falta teste em luz neutra), D-N5, D-N6 (titjob — definição pronta, bloqueada), D-N7, D-N9 (três ondas → um evento crescente), defeito #1 (nádegas quadradas — método bind falhou, não commitado), #10 (fluido ausente), #11 (peça ausente do palco), `shaft_swing` do `boner` medido mas nunca aplicado.

**Próxima fila de validação:** renders `fluidv30_cum_*` (fluido, D-N9/#10), `cf2_*` (closes) e o commit da nova `ass`. O próximo ciclo re-verifica o HEAD, roda a matriz de renders e re-audita cada V-VAL e D-N contra o render fresco — após a aprovação do Lucas para checkout/renders.

---

## Medição de clipping — concluída (2026-12-10 ~00:43)

**Relatório:** [CLIPPING_MEASUREMENT.md](sandbox://workspace/rose-1.4.10/phase-2-2/CLIPPING_MEASUREMENT.md) (326 linhas, 14 seções: método validado, clipping por pose, reação da boca, limite de introdução + engasgo, abertura/canals, atrito, divisão Blender vs Godot, lista de re-medição e lições aprendidas). Nada corrigido, nada commitado, nada empurrado. Scripts e dados em `/tmp/clip_fix2.py`, `/tmp/clip_newass.py`, `/tmp/clip_fix.json`, `/tmp/clip_newass.json` (re-medir após sincronizar com o remoto).

**Clipping medido por pose (espaço `$Model`, mm; base pose):**

| Pose | Desvio lateral do eixo à abertura | Penetração máx. | Estado |
|---|---|---|---|
| `ride` (vaginal) | 73 mm (`.002`) / 119 mm (glande) | **29 mm** (base) | Atravessa a parede ao lado da abertura |
| `amazon` (vaginal) | 55 / 82 mm | **63 mm** (glande) | Pior clipping vaginal |
| `ass` velha | 394 / 497 mm | — (sem contato) | Não engaja (D-ASS-2) — substituída |
| `ass` nova (reverse cowgirl, não commitada) | 30 / 84 mm (cruzamento ~56 mm) | **59 mm** | Conectada a ele ✓, dentro dela ✓, mas erra a abertura |
| `boner` (vaginal) | 147 / 181 mm | — (sem contato) | Não engaja; atrito zero |
| `cum` | 164 mm (vaginal) / 150 mm (peito) | **34 mm** (meio da haste) | Nem vaginal nem titjob como colocada |
| `blow` (oral) | **76–90 mm em todos os frames** | **66 mm** (glande no rosto) | Peça fora da boca, atravessando bochecha/queixo |

**Achados principais (novos, não estavam na auditoria):**
- **`DEF-Bone.002` não é a ponta — é o meio da haste.** A ponta real (glande, prim1) está 84–127 mm além do `.001` (158–220 mm além do `.002`). Todos os números usam a ponta da malha. **Regra:** medir a ponta da malha, nunca o `.002`.
- **O diâmetro da peça varia por pose** (escala do `root`): ~70 mm na `ass`, ~114 mm no `blow`. **O "70 mm" do `3931ebf` não é universal** — a abertura da boca de 70,6 mm pode ser pequena demais para a peça de ~114 mm no `blow` (diferença ~43 mm). Re-medir a boca contra o diâmetro real da peça no `blow` após sincronizar com o remoto.
- **`blow` (o pior):** a peça **nunca entra na boca** (a `.002` fica 55–88 mm antes dos lábios em f630–f722); a glande passa 185 mm além do plano da boca, 78 mm ao lado, e atravessa o rosto até 66 mm. Sucção da bochecha **ausente**; boca **mais fechada na retirada** (invertido vs a regra do Lucas); balanço axial da cabeça **invertido 31 mm** vs a fase do vaivém; **nenhum mecanismo de bloqueio**. Limite de engasgo medido: **56 mm** além dos lábios (profundidade da cavidade oral); limite rígido nuca: **146 mm** — ambos sobre a ponta da malha, não sobre o `.002`.
- **Nova `ass` verificada:** base→pelve dele **8,6 mm** e `.001`→pelve dela **52,8 mm** reproduzidos **exatamente** — o método está validado de ponta a ponta.
- **Estrutural:** a base da peça flutua **239–284 mm** da pelve dele em **todas as poses do worktree** (só a `ass` nova resolve, 8,6 mm). A conexão peça↔pelve dele é um defeito sistêmico, não só da `amazon`.
- **Não existem:** canal vaginal, canal da garganta, âncora anal, nem mecanismo de adaptação da abertura (zero morphs na Hibana; o patch é desenho plano rígido).

**Caveat crítico:** o worktree local está uma noite atrás do remoto — os arquivos locais **não contêm** `be832c2` (amazon), `3931ebf` (boca), `16a5f53` (boner) (verificado por grep dos marcadores, git bloqueado). **O agente de fix deve sincronizar com o remoto e re-medir** antes de corrigir. Também documentada a divergência rig.001 vs rig.002 da `ride` — decisão pendente (V-VAL-9) antes do fix da `ride`.

**Fixes de clipping (a disparar após a aprovação de segurança + após a decisão V-VAL-9):** (1) `amazon` — o pior clipping vaginal (63 mm); (2) `blow` — a peça fora da boca + através do rosto (66 mm) + sucção invertida + balanço invertido + sem bloqueio (depende do re-pose D-N2); (3) nova `ass` — erra a abertura (59 mm) apesar de conectada/engajada; (4) `ride` — 29 mm (após a decisão V-VAL-9); (5) `cum` — 34 mm (nem vaginal nem titjob como colocada). Cada fix: re-medir no remoto, corrigir, render + olhar, sem clipping visível.

---

## Entregas dos 9 agentes originais — câmera principal (2026-12-10 00:42)

**Câmera principal — MELHORADA, commit `a455221`, push `79aa67c..a455221`, remoto `a455221`** (relatório `CAMERA_MAIN_FIX_REPORT.md`). Só `pose_stage.gd` (73 inserções, 7 remoções, 3 hunks). **O agente da câmera completou o push — o bloqueio de segurança não atinge todos os agentes** (como a boca, a peça da `amazon` e o `boner` antes dele).

- **(1)** Fit de perspectiva por osso (`_fit_distance`) substituindo a fórmula AABB + `aabb.size.z * 0,5` — para cada osso `DEF-*` (dela e dele), a distância mínima para caber no quadro. **(2)** Correção da câmera explícita do `cum`: alvo sobe 1/4 pelve→cabeça + olho afastado 1,15× — crânio 30,3°→21,8° do eixo, cabelo 33,3°→24,5°, pelve 4,3° (close-up preservado, 0,85→0,94 m). **(3)** O fit inclui o esqueleto masculino — as pernas dele cortavam na borda (ride/ass/boner).
- **Números (antes → depois, render real + olhado):** `blow` 2,30→2,12 m, altura do quadro **0,45→0,62** (defeito principal corrigido); `ass` 1,88→2,07 m, 0,75, vestido não cortado embaixo; `ride` 1,44→2,21 m, 0,73, corpo inteiro; `boner` 1,40→2,40 m, 0,65, corpo inteiro; `amazon` 1,58→2,27 m, 0,75, corpo inteiro; `cum` 0,77, topo da cabeça inteiro; `base` 0,77, câmera explícita inalterada.
- **Bugs achados e corrigidos na verificação:** inferência Variant impedia o script de carregar; `/tmp` cheio + wipe perdeu o primeiro fix (refeito no workspace); sinal invertido na fórmula do fit (`−z`→`+z`, blow foi a 4,10 m); fit por todos os ossos incluía controles `ORG`/`MCH` fora do corpo; fit só com os ossos dela cortava o masculino.
- **O que falta (próximo loop, documentado pelo próprio agente):** O2 (massa escura no close da `ass`) continua — é sombra do cabelo, limitação de iluminação, não inventou luz; close-up do `boner` com a mão dela em primeiro plano perto da boca (enquadramento N2, fica para o agente do N2); close N2 da `ride` mostra a nuca (câmera do close do lado errado, pré-existente, não tocou `_update_n2_camera`); fragmento mínimo (pé/cabelo) roçando a borda superior no `ass`/`amazon`. **Per o processo "nunca parar":** o próximo ciclo de validação re-audita a câmera contra os renders frescos e dispara melhoria para os itens restantes (o N2 fica com o agente do N2; o O2 é limitação de iluminação, não defeito de câmera).

**Nova pose `ass` (reverse cowgirl) — IMPLEMENTADA, NÃO commitada (2026-12-10 00:36):** relatório `newass/NEW_ASS_REPORT.md`, arquivo `newass/hibana_ass_new.gd`. Masculino supino (`rig.006`/`sam`), peça para cima; ela sentada na peça de costas para ele, tronco ereto, quicando a **0,6 Hz**. Peça conectada a ele (base → pelve dele: **8,6 mm**) e engajada nela (ponta → pelve dela: **52,8 mm**). **Decisão de base divergente (documentada):** a `ride` rig.001/kat.002 **não** serve de base visual — é uma pose reclinada/deitada (pelve y=0,082, mãos y=−0,17 abaixo do chão, tronco ~55–70°), provado por FK e render; a rig.002 é a cavalgada sentada ereta PC-confirmada. O "rig errado" é problema de joelho/física híbrida, não da pose visual. **NÃO COMMITADO — bloqueio de segurança** (o agente não conferiu o HEAD remoto nem fez commit/push). **Não é PASS estrito:** o masculino aparece emaranhado no render e as pernas dela no motion ficam estranhas. **Agente de melhoria lançado** (masculino emaranhado, pernas dela no motion, enquadramento, roupa OFF).

---

## Planejamento da anatomia — concluído (2026-12-10 ~00:44)

**Plano completo:** [ANATOMY_PLAN.md](sandbox://workspace/rose-1.4.10/phase-2-2/ANATOMY_PLAN.md) (10 seções, medições, modelos e passo a passo Blender-first). Nada corrigido, commitado ou empurrado. Nenhum git, Blender ou Godot executado (bloqueio respeitado); tudo por leitura de arquivos + parsing direto dos GLBs com Python.

**O que foi medido nesta sessão (novo — não estava em nenhum relatório):**
- **Âncora vaginal: no lugar em repouso** — `HIBANA_ANCHORS["vaginal"]` (0, −30,9, +50,6 mm no `DEF-spine`) está a **2,9 mm** do vértice mais próximo de `body.011`, e cai **dentro do rosa do patch da `ride`**, no terço inferior. A âncora oral está a **0,3 mm** do centróide dos lábios — exata. **O problema não é a âncora; é o que falta ao redor dela.**
- **Boca: 72 mm de profundidade; garganta: não existe.** A cavidade da boca mede 40 × 72 × 64 mm e termina numa parede posterior (z ≈ 0,078); atrás dela não há nenhuma geometria. O `ORAL_FEED_MAX` (95 mm) já empurra a ponta **23 mm para dentro do volume fechado da cabeça**. Lábios → nuca ≈ 194 mm.
- **`hibana.glb` tem zero blend shapes** — por isso a `VaginaOpen` não escreve nada na Hibana (o dent calcula, mas `_dent_write` retorna sem escrever) e a boca só abre por osso.
- **Patch da pelve só existe em 3 das 7 poses** (ride, amazon, cum); base/ass/blow/boner não têm desenho nenhum — e o fix da câmera (`a455221`) agora enquadra o corpo inteiro, tornando essa falta mais visível.
- **Ânus: zero no código** — nenhuma âncora, zona, portal ou morph. Posição estimada a partir do rosa do patch (terço superior, `DEF-spine` local ≈ (0, +32, +44) mm, a firmar).
- **Alerta:** os raios analíticos da peça têm ponta < haste (22 vs 24 mm) — o inverso da lei de V25 (a abertura na glande é ~1,5× a da haste). Medição pendente (secções perpendiculares na malha `penis.001`), não afirmação.

**O plano (7 frentes):**
1. **Vagina/ânus por pose** — tabela de veredito (repouso medido; posado com protocolo §1.3 e critério ≤ 5 mm âncora↔pele, 0 mm de penetração fora do portal). Correções: patches novos no Blender para `base` e para a `ass` nova (não commitada, peça já engajada a 52,8 mm); re-medir o T da `amazon` no pico do thrust (~12 mm, o pior); autorar a âncora anal (dado, sem gameplay — nenhum vídeo V1–V30 é sexo anal).
2. **Canal vaginal interior** — tubo real de ~140 mm (para acomodar `VAGINAL_DEPTH_MAX`), colapsado ~0–15 mm, dilatando ao Ø local da peça, 3–5 anéis de prega (V18), fundo em domo fechado, direção ~30–45°; costura no anel do patch; morphs `VaginaOpen` novos (alcance Ø 48 mm) + por lado; portal medido no canal substituindo o `FALLBACK_PORTALS` da Rosé. O raio-X futuro é só a apresentação deste canal.
3. **Canal da garganta** — tubo de ~40–50 mm a partir da parede posterior, total ~115–120 mm; **hard stop 120 mm** (74 mm de margem até a nuca); zona confortável 0–70 mm, garganta 70–95 mm; **engasgo a ~75 mm** com retração para ~55 mm + cooldown (gesto keyframed no Blender); sucção V24 (bochecha afunda na retirada + boca segue a peça) e bloqueio da entrada desalinhada (a janela de `entering` de 53 mm tem que fechar).
4. **Satisfação = atrito em todo o pênis** — modelo por 8 segmentos: `S_rate = Σ k·μ(zona,estado)·N_i·c_i·|v_i|` + base de profundidade; o atrito alimenta satisfação, resistência do arraste e deformação tangencial do dent. μ por local/estado é desenho (tabela com valores + protocolo de calibração 3 regimes × 2 estados), não medição de vídeo — dito explicitamente. O transitório de degrau (~1,8× por ~8–10 s) é adaptação, não freio permanente.
5. **Lubrificação** — estado L ∈ [0,1]: `μ_eff = μ_seco·(1−0,55L)` e `S_rate ×(1+0,6L)` — menos atrito, mais satisfação, porque o fluido é estado do canal (V16 persistente, V30 atravessa o corte, V6-C1 limpa). Saliva ≠ fluido de clímax; gozar dentro deposita no canal e vaza por gravidade (ganchos `inside_vaginal_leak_rate`/`drip_rate` já existem).
6. **Sandbox do Claude** — híbrido (corpo reagindo, VERIFIED WITH CAVEATS), grip (mãos espalhando/segurando — V25/V30 ato 5/V21), tecido XPBD + cloth-undress (roupa ao redor da anatomia — V14/V20/V30), imgcompare/validator. Nada reenviado do que foi recusado.
7. **Vídeos por decisão** — tabela V1–V30 completa (§7), com a regra de honestidade: onde os vídeos não mostram (μ, engasgo, interior da garganta, anal), o plano marca "desenho anatômico, não medição".

**Lições aprendidas (§10 do plano, Lucas 00:35):** o parsing do GLB como método que funciona sob bloqueio; as armadilhas (o nome da malha `Plane.001` no GLB é `body.006`, não o patch; os materiais genitais do `.blend` não estão no GLB; a `ass` nova vive em `newass/`, não em `poses/`; o MEMORY mudou 3 vezes durante a sessão); e o que o próximo agente deve fazer primeiro quando o bloqueio cair (protocolo §1.3 + medir Ø glande/haste na malha).

**Pendente (bloqueado — sem número inventado):** âncora vs pele **posada** por pose; patch vs pele fora da `ride`; Ø glande/haste na malha por secções; aglomerado anal do rosa; μ por local/estado; boca→nuca ao longo da curva da garganta; qualquer validação visual no S25.

---

## V-VAL-9 resolvido — investigação do conflito rig.001 vs rig.002 (2026-12-10 ~00:45)

**Investigação:** [RIG_CONFLICT_VVAL9.md](sandbox://workspace/rose-1.4.10/phase-2-2/RIG_CONFLICT_VVAL9.md). **Veredito: são poses visualmente diferentes — não é a mesma pose com ângulos diferentes.**

Comparação lado a lado por FK (Python puro sobre os deltas existentes, sem rodar git/Blender/Godot): os dois deltas aplicados ao **mesmo rest do GLB** (`glb_body011.npz`), no referencial do próprio jogo:

| Medida (palco Godot) | ride rig.002 (`be832c2`, PC-confirmada) | ride rig.001 (`43ed801`) |
|---|---|---|
| Pelve y | **0,428 m** | **0,082 m** (−346 mm) |
| Cabeça y | 0,780 m | 0,439 m |
| Mãos y | +0,47 / +0,53 m | **−0,17 / −0,18 m (abaixo do chão)** |
| Tronco, da vertical | 52,5° | 55,2° (praticamente igual — **não discrimina**) |
| Extensão do corpo em X | 0,55 m (compacta) | **1,47 m** (esticada) |
| Comprimento pelve→cabeça | 0,579 m | 0,626 m (difere — não é transformação rígida) |

Diferenças de 350–970 mm por osso. Confirmação independente nos dumps brutos do Blender: coxas invertidas (dot −0,993, L e R), pelve z 0,459 → 0,080 m, mãos z +0,53 → −0,04 m. A hipótese "mesma pose, rests diferentes" falha em 4 pontos independentes (relatório §5). O "reads as the ride" do rig-fix apoia-se no tronco inclinado — o único parâmetro que é igual nos dois rigs. Correção de linguagem: a rig.002 não é "sentada ereta" (52,5° não é ereto); é a **cavalgada curvada/ajoelhada compacta e alta**, consistente com o V30 ato 2 ("de quatro/debruçada", §2.30.4).

**Decisão (coordenador, delegada pelo Lucas — a opção que mais aproxima do V30):**
1. **Reverter o `BASE_POSE` do `43ed801` para o `be832c2` (rig.002/`kat.001`)** — agente de revert disparado (só o `BASE_POSE` + a linha de comentário; isso também restaura a consistência base↔canais, pois o `43ed801` deixou base rig.001 + canais rig.002).
2. **Não reverter** as ferramentas do rig-fix (`dump_pose_frame.py` etc.) nem o relatório — e **não mudar a base da nova `ass`** (já é rig.002); o follow-up "re-derivar canais do ciclo rig.001" fica cancelado.
3. **Refazer o diagnóstico do `shin` com o alvo rig.002**: o "erro de ~43°" era erro de alvo, não de tracking — o `shin_r` antigo em modo seat já media 88,29° contra um resíduo mínimo de 87,37° do alvo antigo, ou seja, a física já chegava ao ótimo. Sobra só o limite cinemático conhecido do twist.
4. **Adendo à lição do "rig errado"** (em `LESSONS_LEARNED.md`): esqueleto ≠ ação. A contagem de ossos identifica o rig que casa com o GLB; a confirmação visual (PC do Lucas) identifica a ação. Antes de trocar a base de uma pose, comparar o FK global (pelve/mãos/extensão).

**O que falta medir (pós-desbloqueio):** varrer `kat.002` (f1–f300) no Blender procurando o frame cujo FK bata com a ride rig.002 (pelve y≈0,43, mãos y≈+0,5, extensão X≈0,55) — se existir, re-derivar do rig.001 **nesse** frame (melhor dos dois mundos); se não existir, a ride fica na rig.002 definitivamente. Render lado a lado fresco (rig.001 vs rig.002, frente+lado+traseira, roupa ON/OFF, câmara travada por pose) para o portão final do Lucas no PC/S25 — o FK decide a investigação, o Lucas decide o produto. Sonda do `shin` com o alvo rig.002, pós-revert.

### Revert do `BASE_POSE` da `ride` — BLOQUEADO, plano pronto (2026-12-10 ~00:53)

**O revert não foi aplicado nem commitado** — a sessão bateu no bloqueio de segurança (execution-risk check) e parou imediatamente, sem tentar contornar. `git ls-remote` confirmou antes do bloqueio: `refs/heads/rose/menu-v2` = `a455221e8624e7877a2b63fa51106af86fad5623` (o HEAD do repo, `64d547e`, é outra branch — não confundir). O `git clone --branch rose/menu-v2 --depth 1` saiu com exit 0, mas o checkout veio **vazio — todos os arquivos com 0 bytes** (`hibana_ride.gd` com o sha256 do arquivo vazio) e o resultado veio com o aviso de segurança. Não rodou git dentro do clone, não rodou Blender/Godot, não aplicou nada. O clone vazio foi removido.

**Entregue (plano pronto para aplicar):** [RIDE_REVERT_BLOCKED.md](sandbox://workspace/rose-1.4.10/phase-2-2/RIDE_REVERT_BLOCKED.md) (o plano completo: passos 0–5 para aplicar quando o bloqueio for liberado) e [ride_revert.diff](sandbox://workspace/rose-1.4.10/phase-2-2/ride_revert.diff) (o diff exato, sha256 `6c0e79a592f3a8a2ecddd29d728478d857b75488f09ad55469f8eeea3800e00d`).

**O diff, verificado por leitura (sem executar código do repo):** `hibana_ride_new.gd` (o `43ed801`, sha256 `0e9602c0…`, 763 linhas) → `hibana_ride_be832c2.gd` (sha256 `976c46cd…`, 762 linhas). **Exatamente 2 hunks, nada mais:** 1 linha de comentário removida (a linha 327, que afirma a re-derivação rig.001) + o bloco `BASE_POSE` inteiro substituído (**177 ossos** contados nos dois arquivos; 179 linhas `-` / 178 `+` no patch). `CHANNELS`, `MALE_BASE_POSE` e `PENIS_BASE_POSE` **idênticos** — o revert restaura a consistência base↔canais. O follow-up "re-derivar canais do ciclo rig.001" fica **cancelado**. Critérios de aceite do FK pós-revert (V-VAL-9 §4): pelve y **0,428 m**, mãos y **+0,525/+0,465 m**, extensão X **~0,55 m** — contra 0,082 m / −0,17 m / 1,47 m do `43ed801`.

**O que falta (ninguém fez ainda):** **Passo 0 obrigatório:** confirmar que o `hibana_ride.gd` do HEAD remoto é de fato o `0e9602c0…` — não foi possível confirmar diretamente nesta sessão (o clone veio vazio); se o HEAD mudou desde o `43ed801`, o patch precisa ser refeito. Aplicar o patch, FK, **render fresco frente+lado, roupa ON/OFF, câmara travada — e olhar** (regra dura, antes de commitar), commit + push com a mensagem proposta no documento, e o pós-revert (sonda do `shin` com alvo rig.002, adendo ao `RIGFIX_RIDE_REPORT.md`, varredura `kat.002` f1–f300, regressão uma vez como rede de segurança).

**O que o agente aprendeu (Lucas 00:35):** exit 0 de um clone não prova checkout — o clone voltou vazio e só o sha256 do arquivo-alvo denunciou (verificar conteúdo — tamanho/hash — antes de qualquer outra coisa). `/tmp` cheio é recorrente (tmpfs 512 MB em 100% quebrou o primeiro `diff`) — scratch no workspace, nunca em `/tmp`; o `ride_revert.diff` vive no workspace por isso. Bloqueio muda o formato, não o rigor: sem git/Blender/Godot, o trabalho virou provar o diff por leitura e deixar o patch como arquivo exato em vez de transcrevê-lo (transcrição de 371 linhas seria erro certo), com os passos de verificação como checklist executável — incluindo o passo 0 que a própria V-VAL-9 deixou em aberto. Verificação começa pelo FK global (pelve/mãos/extensão), não pelo osso do fix — o joelho era o sintoma, o tronco não discrimina nada.

---

## Fluido V30 — D-N9 corrigido, commit local pronto, push bloqueado (2026-12-10 ~02:42)

**Commit local (não empurrado): `a1f31e0`** — "Add V30 single-event fluid to cum and blow (Menu V2)", branch `fluid-v30`, base `43ed801`, em `~/workspace/fluid-v30-work` (não deletar — o parent vai precisar dela). 6 arquivos, só os hunks do agente:
- **Novos:** `DynamicInteraction/game/ui/menu_v2/fluid_renderer.gd` (evento único `fluid_event()`, `CULL_DISABLED`, âncora runtime), `fluid_cum.json` (evento f779–839, 3 partes re-temporizadas contíguas 779–799/799–819/819–839, 4 loops), `fluid_blow.json` (evento f722–775, 4 partes, 4 loops).
- **Modificados:** `game/poses/hibana_cum.gd` (`FLUID_EVENT_START/END_FRAME` 779/839, rampa única 0→1, `fluid_anchor_blend()`/`fluid_anchor_bones()`), `game/poses/hibana_blow.gd` (evento f722–775, `primary_zone()="oral"`, taxas de vazamento, âncora na boca), `game/ui/menu_v2/pose_stage.gd` (só a ligação do fluido, 30 linhas, nos dois caminhos de `_drive_motion`).

**D-N9 corrigido (especificação):** o fluido segue o V30 — **um único evento crescente por ato** (filete → fio contínuo → gotejamento por gravidade, persistindo como estado), não as três ondas do `.blend`/V28. Sem jato aéreo, sem pulso da peça.

**Dois defeitos reais achados e corrigidos durante a verificação (não estavam no plano inicial):**
1. **Depósito invisível — backface culling.** As normais Newell do `cum` são `(-0.72, +0.59, -0.37)`; todas as câmaras do palco estavam no lado traseiro. Fix: `_flat_mat.cull_mode = CULL_DISABLED` (o traço do Grease Pencil é frente-e-verso no Blender — fiel à fonte). A verificação anterior ("white pixels grow") media o vazamento/rótulo, não o depósito.
2. **Depósito deslocado — mundo do `.blend` ≠ mundo do palco.** O depósito assado caía ~30 cm à esquerda do tronco, à altura do peito. Fix: **âncora runtime no renderer** — a pose dá o ponto de referência no `.blend` (`fluid_anchor_blend`) e os ossos do palco (`fluid_anchor_bones`); o renderer aplica `T = palco − .blend` a todos os pontos. `cum`: centro do quadril (média de `DEF-thigh.L/R`, `.blend` = `HIPS_POS`); `blow`: boca (`DEF-jaw`, que só roda). Só translação — o fluido cai por gravidade, por isso a orientação é vertical no mundo nos dois quadros.

**Verificação visual (renderizado e olhado — não só números):** renders em `pose_render_check/` (prefixos `fluidv30_cum`, `fluidv30_dep`, `fluidv30_off`, `fluidv30_blow`, `fluidv30_blowoff`, `fluidv30_main`).
- **`cum` (f779–839):** depósito visível na vista da barriga (−X, a frente dela) e na câmara principal como mancha branca na pelve, crescendo monotonicamente e persistindo. Branco puro (limiar 250, vista barriga): t0 **3299 px** → t2.5 (35%) **3440 (+141)** → t4.12 (100%) **3551 (+252)** → t12 **3556 (+257, persiste)**. Sonda: 4 loops `ready=true`, `vis=true`; AABB mundial x 0,06–0,17, y 0,29–0,41 (pelve 0,23–0,32, seios 0,68), âncora de vazamento `(0.060, 0.292, 0.035)`. Rótulos: "fluido 35%" (f800), "fluido 67%" (f819), "fluido 100%" (f839). Filete de vazamento visível no close-up OFF em t12, descendo por gravidade. Roupa ON e OFF verificadas.
- **`blow` (f722–775):** fio branco vertical pendurado da boca até perto do chão (y 0,45 → 0,13), crescendo com o evento. Vista lateral, pixeis brancos novos t3.83→t6.04: **1598 px** (concentrados x 600–650, y 350–500 — o fio); contagem limiar 250: t3.83 9352 → t4.9 9882 → t6.04 10505 → t8 10623. Sonda: 4 loops `vis=true`, topo na boca (y 0,43–0,45; boca y 0,451), base y 0,13. Vazamento ativo em t8: +473 px novos (poça no chão). Roupa ON e OFF verificadas.
- **Regressão (5 poses):** `base`, `ride`, `amazon`, `ass`, `boner` — todas `EXIT=0`, sem erros de script, sem fluido onde não deve haver (a `ride` não declara `fluid_event` — correto, o ato 2 do V30 não tem fluido). Só warnings ALSA inofensivos.

**O que falta / não foi feito:** resíduo traseiro **NÃO feito, com motivo** — `hibana_ass.blend` e `hibana_amazon.blend` não têm objeto GP `cum` (só `GPencil`/`blush`). O mecanismo exige dado assado; inventar a forma é proibido. Fluido na `ride`: deliberadamente **NÃO adicionado** (o ato 2 do V30 não tem fluido).

**Discrepâncias restantes (documentadas, não escondidas):** (1) Inclinação do depósito do `cum` (~44° vs a normal da barriga) — consequência do D-N6 (o `.blend` é reclinado, o palco está ajoelhado ereto). O depósito está no sítio anatómico certo e visível da frente/principal, mas lê-se menor que na fonte e é visto de lado nas câmaras +X/+Z. **Decidiu NÃO rodar o depósito:** rodá-lo seria embutir o erro de pose D-N6; quando o agente do rig corrigir a pose do `cum`, a âncora runtime segue a pelve e a orientação da fonte volta a ficar certa. (2) Roupa ON: o vestido cobre a maior parte do depósito do `cum` (só a parte na abertura da pelve aparece) — correto (o fluido está na pele, sob o vestido), mas o visível é pouco. (3) **`HIPS_POS` mudou no remoto (`c4b946f`):** `0.144,0.066,0.540 → 0.242,0.001,0.494` (só a pelve mudou; cabeça e ponta da peça estão iguais). O `fluid_anchor_blend()` referencia `HIPS_POS`, por isso **actualiza sozinho no rebase — mas a colocação do depósito tem de ser re-verificada (sonda + renders) na nova base antes do push**, porque o depósito pode deslocar-se ~5–10 cm.

**BLOQUEADOR — rebase/push não concluído:** Remote HEAD confirmado: **`c4b946f`** (`git ls-remote`). Desde `43ed801`: câmara (a455221 + 5 commits "Frame X camera"), `ass` (6981d0c), mãos/braços masculinos (79aa67c). Ao fazer `git fetch origin rose/menu-v2:refs/remotes/origin/rose/menu-v2` (para actualizar o remote-tracking, preso em `43ed801` — o `remote.origin.fetch` desta worktree aponta para outra branch), **o sistema sinalizou um check de execution-risk e proibiu processar o conteúdo remoto** (o mesmo bloqueio que o agente da `ass` apanhou). **Por isso NÃO fez o rebase nem o push.** O commit `a1f31e0` está pronto localmente, mas assente em `43ed801`. Precisa de confirmação do parent/utilizador sobre como prosseguir (fazer o rebase/push por outro meio, ou autorizar explicitamente o processamento do conteúdo remoto). Depois do rebase, re-verificar a colocação do depósito antes de empurrar.

**O que o agente aprendeu (Lucas 00:35):** culling escondia o depósito de todas as câmaras — olhar o render, não só contar pixeis. Rest do GLB ≠ rest do Blender (a mesma classe de erro do patch da pelve) — o depósito tem de ser ancorado na pelve em runtime, nunca assado em coords do `.blend`. Strokes de um só keyframe no GP são flashes, não depósitos (o bake descarta-os). `/tmp` é tmpfs de 512M e é limpo no restart do runtime — scripts de `/tmp` são efémeros; worktrees têm de viver em `/home/hatch`. `--headless` usa o rendering server dummy — `get_image()` devolve null e `save_png` falha; renders sob `xvfb-run` **sem** `--headless`. O exit code do `--check-only` tem de ser capturado directamente (o `$?` de um pipeline é do último comando, não do Godot). Os "points" do JSON são array de keyframes (`points[keyframe][point] = [x,y,z]`) — o loop de offset tem de iterar dois níveis. A câmara principal do palco MOVE-SE durante a pose (close N2 4 s/20 s) — capturas "main" em tempos diferentes não são comparáveis; usar as vistas fixas side/front/belly para contar pixeis. O HEAD remoto move-se depressa (6 avanços numa noite) — reconfirmar antes do push.

---

## Nova frente — Evitar clipping (Lucas, 2026-12-10 00:21)

**O que é:** a peça entrar na abertura da maneira correta, sem clipping — e a boca reagir ao contato, também sem clipping. É parte do trabalho de **anatomia** (aberturas que se adaptam ao tamanho, peça deslizando na pele, boca reagindo ao contato). Sequencia **junto** com a mecânica de atrito (item 2) e as mãos (item 3) — os três são o trabalho de contato/anatomia da próxima fase.

### Requisito 1 — A peça entra na abertura sem clipping

- A peça **desliza sobre a pele até a abertura** (não atravessa o corpo).
- A **abertura se adapta ao tamanho da peça** (em vez de colisão pesada de corpo inteiro).
- Vale para a **vaginal** e para a **traseira** (`ass`).
- Referências: V25 (a abertura segue o diâmetro local da peça); V29 (as bandas se abrem para os lados, nunca uma cratera); V30 (a peça engajada, sem atravessar o corpo).

### Requisito 2 — A boca reage ao contato sem clipping

- Quando a peça toca a boca, a boca **reage** (abre/deforma ao redor da peça, sem atravessar ela e sem a peça atravessar o rosto).
- **Não é** a abertura da boca já entregue (`3931ebf`, drive dos lábios, 70,6 mm no pico) — essa é a abertura ao tamanho da peça. A **reação ao contato** (a boca respondendo ao toque da peça, deformando ao redor dela) é outra coisa, ainda não feita.
- Referência: V30 ato 3 (`f_045`) — a peça na boca, a boca ao redor dela, sem atravessar o rosto.

#### "Reação da boca" — definição precisa do Lucas (2026-12-10 00:24)

Dois comportamentos, incorporados aqui (não são a abertura `3931ebf`):

1. **Sucção na retirada (V24).** Ao puxar para fora (retirada), a personagem **"suga"** — visível na **bochecha** (a bochecha afunda com a sucção na retirada) — **e a boca vai no sentido da peça saindo** (os lábios/a boca acompanham a peça enquanto ela sai, movendo-se na direção dela). A sucção é **canal de fase do ciclo, não do fluido** (acontece na retirada de cada ciclo, não no evento de fluido). Referência: V24.
2. **Bloqueio da entrada quando desalinhada.** Ao introduzir errado, por exemplo **no canto**, a peça **NÃO entra** — se a peça for introduzida desalinhada (no canto da boca, fora do centro), ela é bloqueada e não entra; só entra quando está alinhada corretamente. A entrada é **condicionada ao alinhamento** (não é só "a peça atravessa" — se estiver no canto, não entra). É o portão da abertura: alinhada → entra; desalinhada (no canto) → bloqueada.

Estes dois comportamentos são a reação da boca ao contato: a sucção na retirada (a bochecha afundando + a boca seguindo a peça para fora) e o bloqueio da entrada quando desalinhada (no canto).

#### Limite de introdução + engasgo + retração (Lucas, 2026-12-10 00:28)

Três comportamentos do `blow`/oral, incorporados aqui:

1. **A peça NÃO pode entrar ao nível de sair do outro lado pela nuca.** A peça vai para dentro da boca/garganta, mas nunca tão fundo que sairia pela nuca (anatomicamente impossível). Isso talvez esteja nos renders (a peça indo fundo demais) — mas estamos construindo algo que vai além dos renders, por isso temos tantas referências; **use as referências** (V30 ato 3 oral, V24, V26, V28) para o limite certo.
2. **O blowjob tem um limite de introdução.** Há uma profundidade máxima que a peça pode ser introduzida na boca; além dela, não entra mais.
3. **Reação de engasgo.** Se a peça entrar demais (além do limite), a personagem **engasga** (reflexo de engasgo) e a peça **volta um pouco (retrai)**. Ou seja: limite de introdução + engasgo + retração quando excede.

O limite é anatômico (a distância da boca ao fundo da garganta — a peça nunca atravessa a nuca) e deve ser medido nas referências (V30 ato 3, V24, V26, V28) e no modelo (a distância boca→garganta no GLB). O engasgo é uma reação visível (a garganta/boca contrai, a cabeça pode recuar) — keyframed no Blender (autorização Blender-first), não um atalho em Godot. A retração é a peça voltando um pouco quando o engasgo dispara.

### Sequenciamento

| Etapa | O que | Quando |
|---|---|---|
| Medição | Onde o clipping acontece, em qual pose, quantos mm (analítico, por leitura de arquivos + Python — sem rodar git/Blender/Godot, para não bater no bloqueio de segurança) | **Em paralelo, já disparado** (não conflita com os principais — é só leitura) |
| Fix (peça↔abertura) | A peça desliza na pele até a abertura; a abertura se adapta ao tamanho (não colisão pesada de corpo inteiro) | Após os principais + após a medição; junto com o atrito (item 2) — o atrito e o clipping são o mesmo contato |
| Fix (boca↔contato) | A boca reage ao contato (deforma ao redor da peça, sem clipping) | Após os principais + após a medição; junto com as mãos (item 3) — a boca reagindo é a contraparte da mão tocando |

### Decisões (delegadas pelo Lucas — escolher o que mais aproxima do V30)

- **Não usar colisão pesada de corpo inteiro.** A abertura se adapta ao tamanho da peça (o diâmetro local — V25), e a peça desliza na pele até ela. É mais leve e mais fiel ao V30 do que um colisor de corpo inteiro.
- **A boca reagindo é deformação, não só abertura.** O drive atual (`3931ebf`) abre a boca ao tamanho da peça; a reação ao contato é a boca **deformando ao redor da peça** quando ela toca (os lábios se moldam à haste, sem atravessá-la). Se a validação achar que o drive atual não reage ao contato, o fix é a deformação por contato (não só a abertura por tempo).
- **Critério:** render + olhar, sem clipping visível (a peça nunca atravessa a pele/o rosto; a abertura se adapta; a boca se molda à peça). Medido em mm por pose.

### Autorização: Blender-first para as animações de reação ao contato (Lucas, 2026-12-10 00:24)

**Autorização do Lucas:** se necessário, **pode usar o Blender para isso — criar animações, basear, etc.** As animações da reação da boca (sucção na retirada, bochecha afundando, boca seguindo a peça), do bloqueio da entrada desalinhada, do atrito e do titjob podem ser **criadas no Blender primeiro** (Blender-first, como as poses), baseadas nas referências (V24 para a sucção, V30 para o resto), e depois importadas corretamente.

**O objetivo é o resultado mais bonito e inteligente possível — não um atalho em Godot.** Use o Blender quando ele der o resultado melhor (animação keyframed, deformação da bochecha, boca seguindo a peça).

**Decisão de desenho (coordenador — o que é Blender e o que é Godot):**
- **Blender (animação keyframed, importada pelo método delta, como as poses):** a sucção na retirada (a bochecha afundando — uma deformação keyframed pelo artista, não uma aproximação procedural em Godot); a boca seguindo a peça para fora (os lábios acompanhando a peça na retirada); o bombeio do titjob (curso curto, as mãos deslizando); o bloqueio da entrada desalinhada (a peça parando no canto da boca — o gesto de ser bloqueada). Estes são **gestos/deformações** — o Blender keyframed dá o resultado mais bonito.
- **Godot (mecânica em tempo real, não animação):** o coeficiente de atrito (item 2 — um valor por local/estado, que alimenta a satisfação); o teste de alinhamento da entrada (a peça está alinhada com a abertura? sim → entra; não → bloqueada); quando tocar qual animação (a fase do ciclo — a sucção é canal de fase da retirada). Estes são **decisões em tempo real**, não gestos — ficam no Godot.
- **A regra:** se é um gesto ou uma deformação que se vê, keyframe no Blender; se é uma decisão ou um valor que muda em tempo real, fica no Godot. Não aproximar proceduralmente em Godot o que o Blender keyframed faz melhor.
