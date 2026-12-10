# Decisões pendentes — N1–N7 e P-1–P-7 (folha de respostas)

_Para responder sem reler o roadmap e a spec. Uma linha por decisão basta._
_Preparada em 2026-12-05. D1–D5 já decididas (ver `DECISIONS_D1_D5.md`)._
_Nenhuma destas trava a R5, que está rodando. N1, N2, N3 e N5 travam a R6._
_Atualizada em 2026-12-05 após a varredura de medição (commit `3a57bc3`, relatórios em `phase-2-2/sweep-2026-12-05/`): G21, G12, G15, G23 e G7 resolvidos; N5 atualizada com a auditoria da S4b._

## A. Bloqueiam a R6 — responder primeiro

### N1 — Supina de pernas para cima (V6-D) entra na 2.2 ou vai para o backlog?
- **Opções:** (a) entra na 2.2 · (b) backlog
- **O que se sabe:** única pose inteiramente nova do conjunto. Pelve apoiada, tronco supino, pernas no ar sem apoio — é o problema inverso do prone: exige torque de quadril mantido contra a gravidade, sem apoio externo. Trabalho de porte parecido com o do prone. Não há menção a ela no diagnóstico. Ritmo medido na varredura (G21, 50 fps + FFT): V6-D ~2,78 Hz (±0,15) — não "~2 Hz" (o valor antigo sofria aliasing a 5 fps).
- **Resposta:** **(b) backlog — decidido por Lucas em 2026-12-05.**
- **Opções:** (a) cabeça virada · (b) espelho / face-cam (segunda câmera) · (c) corte para close frontal
- **O que se sabe:** cabeça virada está **descartada por medição** — a R0 mediu yaw máximo cabeça-vs-peito de +51,05°, cadeia total ~128° contra ~180° necessários. Face-cam custa uma segunda câmera no S25. O corte é o mais barato e já existe como linguagem nos vídeos (V1/V7). A N7 é esta mesma escolha: o fallback é necessário, resta decidir qual. Varredura (G15/G12, 2026-12-05): em V8 o rosto **não** trava no quadril — a boca segura cada estado 4–15 s enquanto o quadril oscila a ~1 Hz, sem fase preferencial, e o estado (f) **não existe** ((e)→(g) direto em 43,17 s); já em V7 o travamento é em lag zero (r = −0,79, olhos abertos no topo da excursão da cabeça). Ou seja: face-cam mostraria um rosto que na maior parte do tempo não acompanha o ritmo do quadril, mas acompanha a profundidade da cabeça em V7. Transições de expressão têm dois regimes medidos: snap de keyframe de 1–3 quadros e rampa contínua de 0,6–1,0 s.
- **Resposta:** **corte para close frontal — decidido por Lucas em 2026-12-05** (letra (b) na mensagem que ele respondeu; na tabela desta folha é a opção (c)).
- **Opções:** (a) pose nova · (b) variante de `chair` · (c) fora de escopo
- **O que se sabe:** afeta menu e transições. Em qualquer variante, o encosto vira corpo estático com altura/posição conhecidas (alvo de IK das mãos) + trava de deriva da pelve. Correção da spec: a pose é ajoelhada/sentada de frente para o encosto, não "inclinada com pernas estendidas".
- **Resposta:** **(b) variante de `chair` — decidido por Lucas em 2026-12-05.**
- **Opções:** (a) incluir (IK com alvo móvel + coordenação mão–cabeça) · (b) só visual · (c) adiar
- **O que se sabe:** hoje as mãos são só visuais (`procedural_hands`, sem força). Sem decisão, a mão continua visual e o movimento da cabeça parecerá desconectado da peça. **Atualizado (auditoria da S4b, 2026-12-05): a mão articulada de 5 dedos FOI entregue** — 5 dedos × 3 segmentos, polegar opositor, power/palm/pinch; `test_grip` e `test_grip_release` PASS (pegada segura a barra até 36,7 N, o cabo até 14,0 N, a esfera em pinch até 9,7 N). **Pendente: a decisão do creep** — `test_grip_hold` FALHA nas 2 corridas (deriva 4,52 mm na barra, 11,99 mm no cabo; sem atrito estático no Godot Physics); opções: aceitar, weld, ou congelar enquanto segura (preferida pela auditoria para objetos dinâmicos). Sem essa decisão o Claude não fecha o `test_grip_hold`. **Também pendente:** o acoplamento da mão ao ragdoll (pulso seguindo o antebraço, junta pulso–palma, mão esquerda) — só antes do porte da R6 — e a mensagem de correção do ajoelhar + stepping, já pronta para colar. O creep **não** se aplica à peça da ROSE (cinemática/analítica); o que transfere é ratchet + settle-lock. Detalhes em `~/workspace/sandbox-ragdoll-s4b/S4B_AUDIT.md`.
- **Resposta:** **(c) adiar — esperar o Claude — decidido por Lucas em 2026-12-05.**

### N4 — Duas peças simultâneas (V6-E)
- **Opções:** (a) backlog explícito · (b) fora de escopo
- **O que se sabe:** exigiria duas instâncias de contato com alvos distintos. Não bloqueia nada na 2.2.
- **Resposta:** **(b) fora de escopo — decidido por Lucas em 2026-12-05 (não precisa; duas peças simultâneas, V6-E).**

### N6 — Convenções de apoio por pose onde os vídeos não mostram os apoios
- **Opções:** (a) decisão registrada por pose · (b) material complementar
- **O que se sabe:** nenhuma especificação de apoio pode ser fechada só com estes vídeos. Casos: pés na V2, postura inferior na V3, braços na V5, joelhos/mãos na V8, postura inferior na V9, mãos na V6-D (seguram as pernas?).
- **Resposta:** **(a) decisão registrada por pose — decidido por Lucas em 2026-12-05 (os próprios vídeos respondem os apoios por pose).**

## C. Decisões de produto (estados de clímax e apresentação)

### P-1 — Pós-clímax: o que acontece depois do clímax?
- **Opções:** (a) retorno a neutro · (b) permanência no estado pós-clímax · (c) fade e reinício do loop · (d) outra
- **O que se sabe:** **nenhum vídeo mostra recuperação.** V7 termina dentro do estado pós-fluido; V8 sustenta o estado até o fade; V9 reinicia o loop; V1/V3 cortam para cartão; V4 termina estático; V5 termina em contato; V6 corta para o próximo segmento.
- **Resposta:** **(b) permanência no estado pós-clímax — decidido por Lucas em 2026-12-05.**

### P-2 — Respiração: canal torácico, facial/gráfico, ou sem respiração visível?
- **Opções:** (a) torácico · (b) facial-gráfico · (c) ausente
- **O que se sabe:** nenhum vídeo isola um ciclo respiratório; decisão de produto, informada pela sonda R5-C4.
- **Resposta:** **ignorar por enquanto — decidido por Lucas em 2026-12-05 (nenhum vídeo mostra respiração).**

### P-3 — Clímax feminino existe como estado distinto, ou só a ejaculação do POV?
- **Opções:** (a) sim, com marcador · (b) não, só ejaculação do POV
- **O que se sabe:** nenhuma reação corporal feminina distinta de clímax é resolvível a 1 fps em nenhum vídeo; todos os "clímax" documentados são ejaculação do POV. Varredura (G12/G15): a reação ao clímax é facial — dois regimes medidos (snap de 1–3 quadros; rampa de 0,6–1,0 s), latência do aperto dos olhos no jato de V3 ~0,33 s; nenhum espasmo/contração corporal no clímax em nenhum vídeo.
- **Resposta:** **ignorar por enquanto — decidido por Lucas em 2026-12-05.**

### P-4 — Jato visível ou elidido?
- **Opções:** (a) mostrar o jato · (b) elidir por fade-corte
- **O que se sabe:** V1 elide; V3 mostra os arcos; V8 escorre sem projeção. A escolha muda a máquina de estados do clímax.
- **Resposta:** **(a) mostrar o jato — decidido por Lucas em 2026-12-05, pelo critério "o que mais ficar igual aos vídeos": o fluido é mostrado na maioria dos vídeos (V3 arcos, 4 pulsos medidos 74,80–81,30 s; V5-T2 e V6-E2 fios finos no ar; V8 escorrendo) e só a V1 elide; referência do jato são os arcos da V3.**

### P-5 — Marcadores gráficos (corações, suor desenhado, linhas de velocidade, nuvens de sopro, grade de cor) entram como efeito na ROSE?
- **Opções:** (a) sim · (b) não · (c) parcial
- **O que se sabe:** são camadas de apresentação separáveis do rig; V3 e V5 os usam como marcadores de estado.
- **Resposta:** **(a) sim — decidido por Lucas em 2026-12-05.**

### P-7 — Pano branco da V1 e marca circular no abdômen (~93 s): convenção ou descartar como detalhe de cena?
- **Opções:** (a) convenção · (b) descartar
- **O que se sabe:** a marca em si está resolvida (ver abaixo); só a escolha — convenção ou descartar como detalhe de cena — não é decidível por vídeo. Não afeta pose ou contato. **Confirmado na varredura (G7, 2026-12-05): a marca é um anel oval estático, desenho deliberado, não fluido.**
- **Resposta:** **ignorar por enquanto — decidido por Lucas em 2026-12-05.**

### Extra (registrado na R4) — Peça no clímax: congelar o avanço ou outra coisa?
- **O que se sabe:** os vídeos não mostram reação nenhuma da peça (R4-S8 confirmado: retrai monotonicamente, sem pulsação inventada). Falta decidir o comportamento. **Fechado como [NÃO OBSERVÁVEL] definitivo na varredura (G23, 2026-12-05):** ponta medida em resolução original a 30 fps em V3 (74–85 s) — degrau único de −11,8% na largura (105,4 → 93,0 px) através de P1, hipótese de redesenho ~0,89×, **sem pulsação, latejo ou contração rítmica**; durante os jatos a ponta é ocluída pelo jato branco. Não afirmar pulsação; congelar o avanço continua sendo decisão de produto, agora sem nenhuma evidência em contrário.
- **Resposta:** **ignorar por enquanto — decidido por Lucas em 2026-12-05.**

### Extra (2026-12-06) — "Gozar dentro": dentro ou fora, em cada zona?
- **O que se sabe:** a análise comparada (§1.4.1 do spec, 2026-12-06, 17 eventos) mostra que as duas opções existem nas duas zonas: oral-dentro (V3 P3/P4 — arcos continuam com a boca na peça), oral-fora (V3 P1/P2, V7, V6-E2), traseira/vaginal-dentro (V5, V6-B/C/D — fluido depositado, sem jato, peça engajada), traseira/vaginal-fora (V4 retirada total; V6-D2/D4 retirada durante o evento). O estado da peça no onset NÃO determina a gramática; o que separa as gramáticas é a zona (oral vs. traseira).
- **Resposta:** **"gozar dentro" deve ser possível tanto na inserção oral quanto na outra (vaginal) — decidido por Lucas em 2026-12-06.** A máquina de estados do clímax precisa do caminho "dentro" nas duas zonas (e do caminho "fora" também, pela P-4). Isso especifica a dimensão dentro/fora da peça no clímax; a pergunta de congelar o avanço (acima) continua em aberto.

### Extra (2026-12-06) — Transições entre poses: fade + reload
- **O que se sabe:** segunda passada do V1 — todas as mudanças de pose acontecem inteiras dentro de fades para preto (T5 ~58,2–59,9 s, preto total 58,9–59,3 s; T6 ~107,1–109,2 s, preto total 107,6–108,6 s); nenhum movimento corporal, nenhuma transferência de peso e nenhum engajamento de peça é visível durante elas. A peça não atravessa nenhuma transição engajada (engajada por trás em R1/R2, fora de quadro em F1–F3, ausente em E1, reaparece em C1 já em outro contato — oral). Coerente com V1-C7 (fade/corte como dispositivo de transição).
- **Resposta:** **transições entre poses usam fade da tela + reaparição na nova posição, com reload das personagens na nova pose — decidido por Lucas em 2026-12-06.** Isso zera o estado da física (sem velocidade acumulada, sem estado de trava, sem penetração) e evita a classe de defeitos do blow-up. A peça é restabelecida na nova pose após o fade, como no V1. Escopo: saltos entre poses (ex.: prone→chair V1). Transições contínuas (elevação kneel→standing, movimentos dentro do loop, qualquer coisa em que a peça esteja engajada e um fade quebraria o contato) continuam pela física (trava de plantio, elevação com ajuda das mãos, planejador).

## Decididas em 2026-12-05 (fora desta folha)

- **D2 — custo no entry:** **restaurar o alinhamento de boca sem o puxão (opção (a))** — critério de Lucas: o que deixar mais próximo aos vídeos. A boca alinha com a peça em oral nos vídeos (V3/V7); aceitar o entry em 2 deixaria a inserção oral 10 mm mais rasa, desalinhada.
- **G7 — separar o dent do envelope:** **autorizado por Lucas em 2026-12-05, arquitetura delegada a Muse** ("da forma que achar melhor") — decidir por medição entre (a) canais próprios de dent e (b) separar a contribuição da pose da do dent no refit; o fix entrou no escopo da R6 parte 1. **O Claude não pode fazer este fix** — fica do lado da ROSE, na R6, após a escolha. Motivo: o fix é cirurgia no código de tecido/contato da ROSE (`surface_picker`, refit do envelope, `cloth/xpbd.gd`) — ele nunca toca código ROSE (fronteira do sandbox). No sandbox não existe equivalente: o dent lá é shader visual sem efeito físico e não há envelope lendo vértices morfados. E o Cloth (S6) está adiado por decisão do próprio Lucas.

## Já resolvido — não re-decidir
- **P-6 (apoio de prone):** resolvido em 2026-12-04 — V4 confirma D1 (joelhos na cama, quadril elevado).

## Fontes
- Roadmap: `~/workspace/rose-1.4.10/docs/roadmap/ROSE_1_4_10_VIDEO_REFERENCE_ROADMAP.md` §8.2 (tabela N1–N7) e §4 (R6).
- Spec: `~/workspace/rose-1.4.10/phase-2-2/VIDEO_REPRODUCTION_SPEC.md` §5 (tabela P-1–P-7 e N1–N6).
- R0: yaw cervical máximo +51,05°, cadeia ~128° vs ~180° (`phase-2-2/R0_PROBE_RESULTS.md`).
- S4b: prompt no fim de `~/workspace/sandbox-ragdoll-s45/S4_S5_AUDIT.md` (§ "Next prompt for Claude Code (S4b — articulated hand)").
- Varredura 2026-12-05 (commit `3a57bc3`): `phase-2-2/sweep-2026-12-05/g21.md` (frequências V6), `g12g15.md` (expressão e fase), `g23g7.md` (ponta da peça e marca abdominal), `g16.md`, `g22.md`, `g24.md`.
