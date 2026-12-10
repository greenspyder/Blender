# Decisões D1–D5 — Phase 2.2 (pré-requisito de implementação)

Status em 2026-12-04: diagnóstico pronto (`DIAGNOSIS_2_2.md`), nada
implementado, nenhuma branch criada, nenhum commit feito. A
implementação (12 commits, branch `rose/buburosto-phase-2-2-refinement`
a partir de `5802b16a`) só começa depois destas respostas. Este arquivo
é só um resumo para responder — não altera código nem decide nada
sozinho. Fontes: `DIAGNOSIS_2_2.md` §§2, 7, 8 e 12, e
`PRONE_REFERENCE.md`.

## D1 — Prone: alvo e apoio físico (bloqueia P0, commits C3–C4)

**Já decidido (parcial, 2026-12-04):** o alvo visual é o da referência
`prone-reference.jpg` — deitada de bruços, corpo horizontal e
estendido, rosto de lado, braços para a frente, pernas estendidas para
trás, quadril como ponto mais alto, peito apoiado na superfície. É o
oposto do medido na sonda: pelve 0,446–0,459 m nas transições
`chest_close→prone` / `low_front→prone`, com o peito virado para baixo
(`peito_up` −0,33/−0,35), corpo enrolado.

**Decidido por Lucas em 2026-12-04 (apoio físico): os próprios joelhos
dela sustentam a postura** — joelhos apoiados na superfície, coxas
sustentando a altura da pelve, tronco para a frente e horizontal, peito
apoiado, pernas dobradas a partir dos joelhos. Nenhum corpo de apoio
externo, cunha ou travesseiro. Coerente com a R0: os joelhos já assentam
em ~110–115° (limite 116°) com os pés plantados — o corpo já tenta
essa configuração, só não carrega o peso nela.

**Ainda falta responder:**

1. O que sustenta fisicamente o quadril nessa altura? Opções do
   diagnóstico: corpo estático novo na cena, cunha, travesseiro, ou
   outro. Sem um corpo de apoio, o alvo elevado é inalcançável só por
   referência (`gameplay.gd:203-210` — `place_pose_support()` só cria
   assento para `chair`; o único outro corpo estático é o piso).
   Na referência, o peito está apoiado na superfície em que ela está
   deitada e o quadril fica acima dela — ou seja, o apoio precisa
   elevar a pelve em relação ao apoio do peito, não só elevar o corpo
   inteiro.
2. Altura-alvo da pelve e orientação-alvo do tronco: **não inventar
   aqui**. As faixas da BUBUROSTO precisam ser medidas nela depois que
   o apoio for escolhido (a suíte da Rosé aceita pelve 0,04–0,22 m e
   tronco −0,06–0,45, e a sonda mostra que esses números "passam" num
   corpo dobrado — pelve 0,177 m, tronco −0,004, `pelve_up`/`peito_up`
   0,23).

## D2 — Contato: onde age a correção (bloqueia C8–C10)

**Decidido por Lucas em 2026-12-04: a correção age na peça; remover
a questão do corpo.** Hoje a autoridade está invertida: quando a peça
"encosta", o código puxa o corpo até a peça (`adult_interaction.gd:1532-1565`,
`apply_grip`). A ideia original era dar a sensação de que a personagem
tem vida e escolha própria, mas esse não é o melhor approach — o
corpo mantém a autonomia dele, e a peça é que é contida pelo contato.
Se necessário, o comportamento de puxar o corpo é removido.

## D3 — Contato: arquitetura (bloqueia C8–C10)

**Decidido por Lucas em 2026-12-04: fazer o recomendado** — (c)
sistema compartilhado de contato, com parâmetros por personagem (uma
consulta — penetração, normal, ponto de superfície e região — com dados
por personagem; provar primeiro na BUBUROSTO), com (d) colisão
contínua / subpassos como complemento obrigatório para movimentos
rápidos. Não criar um segundo solver sem justificativa medida, nem
mascarar penetração com forças ou deslocamentos arbitrários.

## D4 — Low front: zona favorecida (bloqueia C6)

**Decidido por Lucas em 2026-12-04: oral — e confirmado pela análise
dos vídeos** (`video-analysis.md`: V3, V6, V7 e V9 mapeiam `low_front`
para a zona oral — frontal em V3/V7, em perfil em V9). `low_front.primary
== "oral"` está certo na tabela; o que falta corrigir são os dois
defeitos de código independentes — `_presenting()` verdadeiro em toda
posição com chave `pose`, e `present_kind` pegajoso entre posições
(H-P3-1/H-P3-2).

## D5 — Surface: botão some ou fica desabilitado (bloqueia C1)

**Decidido por Lucas em 2026-12-04: mostrar o botão desabilitado como "depreciada".** A depreciação em si já está decidida (Surface fora da experiência jogável, código e histórico preservados). R1 em andamento a partir desta resposta: flag `deprecated`, `list_playable()`, botão desabilitado no menu, guardas em `select_position` e na restauração de save, base 7 intacta.

## Como responder

Basta uma linha por decisão, por exemplo: "D1: cunha sob a pelve;
D2: peça primeiro, corpo só se…; D3: (c), medir antes; D4: oral;
D5: omitir." Com isso, a implementação começa pela depreciação da
Surface (C1) e pelo prone (C3–C4).
