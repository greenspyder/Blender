> Estado: histórico (era 1.4.10 → transição, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE · dívida técnica

Problemas conhecidos na ponta `dc66ecb`. Hipótese não é causa comprovada. Número de Linux não é aprovação no Galaxy S25. Medições da 1.4.10 estão no [CHECKPOINT.md](CHECKPOINT.md). Método em [VALIDATION.md](VALIDATION.md).

## 1.4.9.3 sem aprovação no aparelho

- Descrição. A postura foi corrigida no Godot de editor e nas capturas llvmpipe. O usuário ainda não aprovou no Galaxy S25. A 1.4.9.2 foi reprovada nesse aparelho.
- Gravidade. Alta para o produto. O código publicado não está em disputa; a experiência está.
- Sistema. Apresentações e percepção no Android.
- Evidência. Testes headless em 0 e capturas em `captures/1.4.9.3`. Nenhuma sessão neste dispositivo.
- Causa. Não há causa de falha no aparelho porque a build não foi executada lá. A reprovação anterior era flutuação e pose que não chegava, no código da 1.4.9.2.
- Tentativas. 1.4.9.3 tirou o grip de levantamento e separou as bases. Ver [CHECKPOINT.md](CHECKPOINT.md).
- Descartado. Mascarar com câmera. Reescrever o solver do Active Body nesta edição.
- Dependência. O usuário, com o ZIP `v1.4.9.3`, no Galaxy S25.
- Critério. As seis poses, nas duas ordens (direto e depois de outra), sem flutuar e com apoio visível. Boca fechada. Câmera livre sem arrastar o corpo.

## De bruços não eleva o quadril

- Descrição. "De bruços elevada" fica de barriga no chão. Pelve cerca de 0,11 m. Antebraços, mãos e pés apoiam. O quadril fica pouco acima do peito.
- Gravidade. Média. A pose é estável e distinta da deitada, mas não é a elevação pedida no nome.
- Sistema. `gameplay.tick` base 8 e `fit_floor_reference`.
- Evidência. `postural_fidelity_test` e `captures/1.4.9.3/prone_lado.png`. Apoios no `apoios.txt` dessa pasta.
- Causa confirmada até aqui. Subir a referência da pelve no ar zera o apoio. O chão não empurra um quadril que não o toca, e o motor não segura essa carga.
- Descartado. Pitch extra na referência (afundava o rosto ou apoiava o quadril nas mãos). Grip `_lift_pelvis` (flutuava e contaminava a pose seguinte).
- Dependência. Um apoio real sob a pelve, que não existe na cena, ou uma mudança de motor que esta edição proibiu.
- Critério. Quadril claramente acima do peito, com pés ou antebraços ainda no chão, estável por 10 s, igual na entrada direta e depois de outra pose.

## Sobre superfície é o chão

- Descrição. Não há mesa. A deitada usa o `Ground`.
- Gravidade. Média, de expectativa. O corpo não flutua.
- Sistema. Base 7 em `gameplay.tick`. Durante a transição, `fit_floor_reference` soma uma folga senoidal (0,58 comprimentos de perna na superfície, 3,4 s; de bruços usa 0,42 e 2,6 s) para soltar os pés. Se, depois disso, o tronco ainda aponta para cima (`dot` com `UP` maior que 0,02) e `floor_entry_time` é menor que 6,4 s, há uma segunda folga de 0,32 comprimentos de perna. Ela desliga quando o tronco deita.
- Evidência. Pelve no chão nas trocas do `postural_fidelity_test` e em `surface_lado.png`.
- Causa. Decisão de produto: não criar geometria nova. A folga é transição, não a pose.
- Descartado. Deixar a base na inclinação (era a mesma pose da frontal aproximada).
- Critério. Se uma mesa entrar no escopo, ela precisa existir como corpo estático, a pelve ou as costas têm de apoiar nela, e a troca com as outras cinco poses não pode herdar o banco da cadeira.

## Em pé inclinada e frontal aproximada parecidas

- Descrição. As duas ficam de pé, pés no chão, pelve cerca de 0,91 m. A inclinada pede lombar +16°, tórax +18° e cabeça −6° em `adjust_reference`. A frontal pede cabeça −14°. O corpo não chega numa flexão funda.
- Gravidade. Média. São poses distintas de apoio (uma olha a pelve por trás, a outra o peito pela frente), mas a silhueta é próxima.
- Sistema. Referência do compositor e `active_body.drive`.
- Evidência. Capturas `stand_lean_lado.png` e `chest_close_lado.png`. Tronco medido cerca de 0,96 a 0,98 nos dois.
- Causa. Não comprovada no interior do motor. Confirmado só o sintoma: a referência pede mais flexão do que a pose física mostra. Hipótese: contato dos pés e o limite de torque seguram o tronco antes do ângulo pedido. Não foi medido o torque na junta.
- Descartado. Grip `_lean_along` / `_lean_chest`, que flutuavam. Reescrever o solver.
- Critério. Duas silhuetas separáveis de lado, pés no chão, sem força artificial, iguais na entrada direta e depois de outra pose.

## Câmera da traseira no teste automático

- Descrição. `adult_position_test` falha em "a câmera fica atrás das nádegas". Olho em z cerca de −0,65. A oral do mesmo teste, na 1.4.9.2, abria a boca a cerca de 0,76 com a ponta nos lábios.
- Gravidade. Baixa no teste, desconhecida no aparelho. A 1.4.9.3 não reabriu o teste de propósito, para não enfraquecer a asserção.
- Sistema. `sex_positions.want` na traseira usa a horizontal entre nádegas e vagina. O teste compara com o +Z do esqueleto.
- Evidência. Falha estável nas edições 1.4.9.1 e 1.4.9.2. Não há captura de aparelho desta câmera na 1.4.9.3.
- Causa confirmada do vermelho no teste. Os dois referenciais não são o mesmo. Não está confirmado qual dos dois o jogador deveria ver.
- Descartado. Afrouxar o teste para ficar verde.
- Critério. Ou o teste passa com o referencial da estação e a imagem mostra a câmera atrás, ou o quadro muda e o teste continua no referencial antigo, com captura dos dois.

## Grips de levantamento ainda no arquivo

- Descrição. `_lift_pelvis`, `_open_thighs`, `_lean_along` e `_lean_chest` em `adult_interaction.gd` não têm chamador. Um agente pode religá-los e repetir a flutuação da 1.4.9.2.
- Gravidade. Média, de regressão futura.
- Sistema. Apresentação.
- Evidência. Busca no jogo: só as definições.
- Causa. Foram deixados para não apagar código morto no meio da correção.
- Descartado. Chamá-los com ganho menor. O alvo travado no mundo ainda contaminava a pose seguinte.
- Critério. Nenhuma apresentação chama esses quatro. Se a função sair, os testes de fidelidade e de boca continuam em 0.

## Aviso de velocidade nos pés e nas mãos

- Descrição. Nas trocas de pose o log mostra "Velocidade excepcional" em pé, mão ou antebraço.
- Gravidade. Baixa. O segmento corta o pico e a pose seguinte ainda assenta.
- Sistema. `rig/active/segment.gd`.
- Evidência. Log do `postural_fidelity_test` na 1.4.9.3, com o teste em 0 mesmo assim.
- Causa. Não investigada além do corte. Hipótese: a referência de piso gira mais rápido do que o limite de velocidade do segmento.
- Descartado. Editar o corte para calar o aviso.
- Critério. Ou o aviso some sem aumentar a folga da referência, ou fica documentado como esperado na transição.

## Contato residual do vestuário

- Descrição. Na 1.4.10 a calça ainda entra na pele no arraste rápido. Pico 52,62 mm. O maior passo medido subiu de 50,27 mm para 69,99 mm. A blusa segue penetrada nos 32 quadros amostrados da queda. Sustentação e soltura da calça, na sonda detalhada, foram a 0/7 e 0/11.
- Gravidade. Alta para o vestuário. A postura da 1.4.9.3 é outra dívida, abaixo.
- Sistema. `cloth/xpbd.gd`, `cloth/controller.gd`, `garment_profile.loose_contact`, envelope da pele.
- Evidência. Tabela do checkpoint. Capturas do quadro 056 e 144 no [run 46974621839](https://github.com/greenspyder/Blender/actions/runs/46974621839).
- Causa. Não fechada. Confirmado só o sintoma e o que a integração mudou: planos convexos pelos extremos da pele, varredura entre a pose anterior e a atual, nove ou treze direções na calça conforme o joelho na retirada.
- Tentativas que não se repetem sem dado novo. Correção só na borda do tecido: baixou quadros penetrados e chegou a 1,85× no P99 da blusa. Difundir a correção pelos vizinhos: a calça seguia penetrada durante toda a sustentação. Sonda antiga de integridade: passava na 1.4.9.3 com 32/32 quadros ruins no gesto rápido.
- Descartado. Tratar o commit `1695463` como prova de contato resolvido. Merge cego desse experimento sem medir a pele desenhada.
- Dependência. Custo no S25 não medido. Tick P99 no Linux subiu de 27,17 ms para 29,46 ms.
- Critério. O gesto rápido e a queda mostram a pele coberta no quadro, pico e passo não piores que a base, e o P99 do tick cabe no que o S25 sustentar. Sem isso, não é a próxima release.

## Desalinhamento de esqueleto e âncoras na branch `rose/piece-initial-entry-1.4.10`

- Descrição. Na branch `rose/piece-initial-entry-1.4.10`, foram diagnosticados e corrigidos em código/asset os três desvios principais: uso de `sk` numérico em vez de `core.skin`, `ANCHORS` da Rosé aplicados à BUBUROSTO, e exportação desproporcional de `assets/dih.glb` (reexportado uniformemente de `Dih.blend11.blend` com `s=0.0076`, `TIP_LENGTH=0.146`).
- Gravidade. Média/Alta até a reexecução dos testes e validação visual no aparelho.
- Sistema. `gameplay/adult_interaction.gd`, `gameplay/sex_positions.gd`, `assets/dih.glb`.
- Estado atual após implementação:
  - Aplicado: `_phys_sk()` (`core.skin`), `_model_basis()`, `BUBUROSTO_ANCHORS` separados de `ANCHORS` legado, `_zone()` por eixo anatômico real, reexportação uniforme de `assets/dih.glb` com `Subdivision` nível 2 e texturas assadas, ajuste de `present("oral")`, `_place_attached` e câmeras de estação.
  - Pendente de validação: os testes automáticos (`piece_initial_entry_test.gd`, `adult_present_test.gd`, `adult_gameplay_test.gd`, `adult_position_test.gd`, `presentation_position_test.gd`, etc.) **ainda não foram executados após estas alterações**, nem houve captura visual ou teste no Galaxy S25. Além disso, `adult_position_test.gd` e `presentation_position_test.gd` ainda consultam `g.sk` em suas asserções.
- Critério. Reexecutar os testes headless no Godot 4.7.2 (verificando se `piece_initial_entry_test`, `adult_present_test` e `adult_gameplay_test` zeram as falhas e se `adult_position_test` acompanha a mudança para `core.skin`) e validar no Galaxy S25 antes de gerar pacote. Roteiro detalhado em [NEXT_STEPS.md](NEXT_STEPS.md).

## Postura e câmera ainda abertas

A 1.4.9.3 não foi aprovada no aparelho. A 1.4.10 não refez essa validação. Permanecem, com o detalhe já escrito nas seções seguintes: de bruços sem quadril suspenso, superfície igual ao chão, em pé inclinada parecida com a frontal aproximada, `adult_position_test` vermelho na câmera traseira, grips de levantamento sem chamador, aviso de velocidade na transição. Não reabrir a fundação facial `d8c1236` nem a volta imediata da câmera da 1.4.9.2 sem um defeito novo.


## Rótulos velhos

- Descrição. `project.godot` diz versão 1.4.0 e nome de janela da 1.2.6. `TUTORIAL_ANDROID.md` ensina a cena `mobile_lab.tscn` e um ZIP da 1.1. O pacote atual abre `main.tscn`.
- Gravidade. Baixa para o jogador, alta para um agente que siga o tutorial antigo.
- Sistema. Empacotamento e documentação histórica.
- Evidência. Leitura desses arquivos na ponta `b0f218c`.
- Causa. Os arquivos não foram atualizados quando a cena principal mudou.
- Descartado. Nada nesta consolidação. Não é correção de jogo.
- Critério. Um agente novo instala pelo `package_integration.py` e por [AGENTS.md](AGENTS.md), não pelo tutorial 1.1.

## Teste de Vitality com aviso de árvore

- Descrição. `vitality_test` termina em 0 falhas e ainda avisa `!is_inside_tree` num stub.
- Gravidade. Baixa.
- Sistema. Teste, não o relógio de Vitality no jogo.
- Evidência. Checkpoint da 1.4.9.2. Não reexecutado na 1.4.9.3; a Vitality não foi editada.
- Causa. Não reaberta. O aviso já existia com o teste verde.
- Critério. O teste continua em 0 e o aviso some, sem mudar o resultado visual do repouso.

## Surface depreciada (Fase 2.2, R1)

- Descrição. Decisão de produto (2026-12-04, D5): a Surface está fora da experiência jogável; o botão aparece desabilitado como "depreciada". O registro, o código específico (`gameplay.gd:482,521,564,569`, `adult_interaction.gd:2023,2117`), as configurações e o histórico estão preservados para uma possível retomada. A base 7 ("Deitada") sobrevive, independente da posição.
- Gravidade. Baixa para o jogador; o risco era esquecer o guarda do save ou apagar a base 7 por engano — nenhum dos dois aconteceu.
- Sistema. `gameplay/sex_positions.gd` (`"deprecated":true`, `is_deprecated()`, `list_playable()`), `gameplay/gameplay.gd` (guardas), `gameplay/ui/actions_view.gd` (botão desabilitado), 4 suítes atualizadas, teste novo `surface_deprecation_test.gd`.
- Evidência. Regressão headless, Godot 4.7.2, duas corridas por suíte, na branch `rose/buburosto-phase-2-2-refinement` (commits `797efa2`..`a7c107d`): import e boot exit 0; depreciação 0/0; entrada 24/24 igual ao baseline.
- Causa. A Surface nunca resolveu o tronco (medido +0,09 no `5802b16a`, fora da faixa) e a decisão de produto foi retirá-la temporariamente em vez de reinterpretá-la.
- Não confundir. "Remover a surface" não remove o assistente de joelho de chão (0,22): ele vive no ramo `floor_pose` e também sustenta o prone. A remoção também não resolve o tronco da surface nem o prone.
- Critério. Surface inacessível ao jogador por qualquer caminho (menu, seleção direta, save, transição automática); base 7 funciona; nenhum outro teste quebra por causa da depreciação.

## Prone de bruços com apoio nos joelhos (Fase 2.2, R2)

- Descrição. Decisão de produto (2026-12-04, D1): a BUBUROSTO se apoia nos próprios joelhos no prone. A referência de "prone" estava de costas nela (o giro `Rx(−90°)` foi autorado para a Rosé, frente −Z; na BUBUROSTO a frente é +Z). Corrigido com flip rig-dependente + referência de escora de joelhos (C3) e memória de perna semeada no chão (C4); suíte postural própria da BUBUROSTO (C5).
- Gravidade. Média para o jogador: o prone era a pose mais visivelmente errada (corpo enrolado, de costas). Resolvido no headless; sem validação no Galaxy S25.
- Sistema. `gameplay/gameplay.gd` (prone BUBUROSTO-only, `rig_front_sign()`, `fit_floor_reference`), `rig/active/active_body.gd` (assistente de joelho com gate na orientação do tronco, joelhos como apoio), `rig/active/postural_memory.gd` (semeadura da memória de perna), `tests/buburosto_postural_fidelity_test.gd` (novo).
- Evidência. Medições headless, Godot 4.7.2, na branch `rose/buburosto-phase-2-2-refinement` (commits `67e7ad2`, `5494378`, `e832a02`): prone direta pelve 0,453–0,474 m, tronco −0,25 a −0,39, joelho 102–112°, dois pés no chão; suíte nova 0/0 (2 corridas) e 8 falhas só no prone contra o comportamento antigo; entrada da peça 21/21 (era 24).
- Causa. O giro de deitado era rig-dependente e a referência de perna quase reta lutava contra a geometria que o corpo já encontrava (joelhos a 110–115°, limite 116°).
- Não confundir. Os joelhos pairam a ~0,10 m sem carregar peso — a pelve fica a Rx~75°, não Rx90°; a escora é referência + memória, não ancoragem de cadeia fechada. O pé no chão por IK foi tentado (3 variantes) e revertido: o `solve_leg` não serve para pelve a ~90°.
- Critério. Suíte nova em 0; prone de bruços (barriga para baixo, peito apoiado, joelhos dobrados) na direta e nas transições; sem regressão na entrada da peça nem no oral (as 3 falhas orais do `5802b16a` sumiram; 1 falha nova, `ação cíclica aceita na cadeira`, para investigar).

## Rear, transições chão→em pé e câmera≠pose (Fase 2.2, R3)

- Descrição. Quatro motores medidos e corrigidos na branch `rose/buburosto-phase-2-2-refinement` (HEAD `2def9ec`, 6 commits acima de `3f6f607`): (1) o grip da pelve segurava o corpo para baixo em rear (pelve 0,646 m) — cortado (peso 0,12 → 0, D2); (2) prone→stand_lean travava em estado 4 porque a Recovery reiniciava a saída do chão e `stop_recovery` restaurava um prior já 4 — guarda de origem + nunca restaurar prior 4 + saída de estado 4 assentado; (3) soltar o olho em rear desligava os grips e a pelve subia 0,131 m sem voltar — corrigido na fonte pela C1, o desacoplo dos guards foi revertido (o grip é catraca: o tip é colocado em relação à âncora que ele puxa); (4) a cadeira deixava o corpo flutuando no §4 — aceitação restaurada pela guarda da C2 (os pés descem durante a transição). Detalhes e sondas em `phase-2-2/r3-logs/R3_IMPLEMENTATION.md`.
- Gravidade. Média para o jogador: rear afundado, stand_lean travado após prone e flex recusado na cadeira eram defeitos visíveis; resolvidos no headless; sem validação no Galaxy S25.
- Sistema. `gameplay/adult_interaction.gd` (`_attached_contact`: corte do grip de rear; `_oral_feeding`/`_auto_insertion`: desacoplo do olho livre mantido, limitado, sem força no corpo), `gameplay/gameplay.gd` (`observe_recovery`: guarda de origem; `stop_recovery`: nunca restaurar prior 4; ramo de assentado: sair do estado 4).
- Evidência. Medições headless, Godot 4.7.2: rear pelve 0,812–0,819 m; prone→stand_lean `pelve_up` 0,987, `peito_up` 0,993, restarts 0; soltar o olho em rear 0,818 → 0,818 → 0,817; flex na cadeira aceito (pés=2); regressão final 13 suítes × 2, byte-idêntica por suíte, 40 falhas/corrida (baseline R2: 39) — hotfix 0, observation 2, postural 6, buburosto 0.
- Causa. Grip puxando o corpo para a peça (D2 resolveu na fonte); Recovery tratando saída do chão como queda e restaurando o próprio estado 4; `floor_pose` travado herdando `chair_from_floor`.
- Não confundir. A excursão lenta de ~0,10 m em rear persiste — é ciclo-limite intrínseco (mesmo modo da oscilação em pé livre), não deriva do grip; o candidato do deadband de joelho foi refutado por sonda. A histerese do assento e a quebra do latch de chão foram tentadas e revertidas (quebraram observação e hotfix). O arraste manual tem o sinal invertido (IN tira, OUT insere) — não é atalho da R3; correção de modelo na R4 (C9).
- Trade-off aberto. O corte do grip de rear quebra o toque manual em oral (entrada 21 → 24): sem o puxão de rear, o corpo chega à visita oral mais baixo/dobrado, a câmera oral fica abaixo da boca olhando para cima (`lens_up` 0,594 > `HIDE_UP` 0,52), o pivot esconde e `_penis_hit` falha; o auto oral funciona (depth 0,046, sat 8,45). Provado por restauração (peso R2 ×0,12 → entrada 21, lista idêntica à da R2). Correção na R4 (C9): o toque não deveria depender de `pivot.visible` com o tip na tela, ou o olho oral deveria ficar acima da boca independente do histórico.
- Critério. Rear assentado ≥ 0,80 m sem deriva líquida; prone→stand_lean `pelve_up` ≥ 0,95 em todas as origens; soltar o olho não move a pelve; flex aceito na cadeira nas duas personagens; sem regressão nas suítes de postura.

## Porte S2 — P1 (carga por perna) e P2 (quadril) (Fase 2.2, 2026-12-05)

- Descrição. P1 portada do sandbox (`mannequin.gd:1021-1101`) na branch `rose/buburosto-phase-2-2-refinement` (commits `95513c9` + `0917ab1` acima de `66a614c`): rampa de carga no chão (o `weight_assist` some só assentado e deitado, e volta no ato ao sair da pose) + joelho de chão (coxa + metade da pelve, eixo da dobradiça) + assistente 0,22 mantido como hold de ângulo. P2 (XCoM + PI + quadril, `mannequin.gd:1167-1234`) implementada, medida e **removida** — não passou nos gates. P3 (ajoelhar) não portada, por decisão. Detalhes e sondas em `phase-2-2/PORT_IMPLEMENTATION.md` e `PORT_PROBE_RESULTS.md`.
- Gravidade. Baixa para o jogador (P1 não muda nenhuma contagem de falha; P2 removida antes de pousar). Alta como lição de medição: o erro de call-site 16x invalida qualquer conclusão tirada com o feedforward ligado antes da correção.
- Sistema. `rig/active/active_body.gd` (`drive()`: rampa `floor_load_ramp`; `_gravity_compensation()`: joelho de chão; ramo ereto e perna ereta desligados).
- Evidência. Medições headless, Godot 4.7.2: prone BUBUROSTO pelve 0,455 → 0,411 m, canela-fundo 0,018/0,021 → −0,000/0,003 m; regressão final 13 suítes × 2, byte-idêntica por suíte, 40 falhas/corrida (igual à R3) — entrada 24, present 4, gameplay 1, position 2, observation 2, postural 6, buburosto 0. P2: rear deriva (0,0042, 0,0025) → (0,0322, −0,0817), amp_x 0,0263 → 0,1186; observação 7/8 idêntica (0,145/0,138).
- Causa. P1: a pelve era segurada pelo `weight_assist` nas poses de chão, então as pernas não carregavam — a rampa transfere a carga para o contato. P2: o erro XCoM tem offset estático ~0,05 m dependente da pose (sem linha de base o PI saturaria); a referência do rear cicla (ação adulta), então a trava de pose assentada não segura e o controle desliga na excursão; o arrasto da observação é a referência seguindo o jogador, não um erro de XCoM.
- Não confundir. O call-site 16x (`_gravity_compensation()` dentro do laço de corpos) não é um problema do mecanismo do sandbox — é um erro de integração desta branch, corrigido em `0917ab1`. O ramo ereto a 1x ainda regressa (+5/corrida) por deslocar as alturas assentadas entre visitas, não pelo artefato. O mecanismo correto do sandbox para poses de contato (`_apply_contact_gravity_comp`, carga virtual sobre os pontos de contato) não foi portado — é o próximo candidato se a rampa + joelho não bastarem no S25.
- Critério. Joelhos a ~0 m em prone sem regressão na suíte da BUBUROSTO (atendido: fundo ~0,000 m, 0 falhas). Rear sem deriva líquida e observação 7/8 passando — **não atendidos pela P2**; seguem abertos para outro mecanismo.

## R5: o dent alimenta o envelope (G7 falha)

- Descrição. O dent da R5 escreve blend shapes (`Breast fix`, `Butt fix`, `VaginaOpen`, `Mouth_Open01`) e o envelope lê a pele *morfada*: `direct/surface_picker.gd::vertex(s, i, displayed:=true)` aplica os morphs ativos (`update_surface` lê `get_blend_shape_value`), e `cloth/body_envelope.gd::update` refaz witnesses/box/radii a cada 1/18 s a partir desses vértices. O contato têxtil (XPBD) muda e o corpo assenta diferente.
- Gravidade. Média. O gate G7 (física idêntica com dent on/off, ≤1e-6 m) falha: comparação dos logs da regressão entre C3 (sem dent) e C4 (com dent) — 11/13 suítes byte-idênticas, mas a postural da BUBUROSTO difere por mm (y 0,851 vs 0,850; joelho 56,8/62,0 vs 50,3/63,1). A S4/S5 provou física idêntica porque lá o dent era *shader*; na ROSE é *blend shape*.
- Sistema. `gameplay/adult_interaction.gd` (`_dent`), `direct/surface_picker.gd`, `cloth/body_envelope.gd`.
- Evidência. `phase-2-2/r5-logs/regression/g7-c3/` vs `g7-c4/`; `phase-2-2/r5-logs/R5_IMPLEMENTATION.md` §G7.
- Causa confirmada. O mecanismo acima, lido no código.
- Descartado. Ignorar por nome (`Breast fix`/`Butt fix` são compartilhados com a pose — o valor é max(pose, dent) — e excluir o nome tiraria também a contribuição da pose).
- Dependência. Decisão de produto/arquitetura: criar canais próprios de dent (não há morph localizado na malha) ou separar a contribuição da pose da do dent no refit.
- Critério. A regressão C3-vs-C4 volta a ser byte-idêntica nas 13 suítes, com o dent visual intacto.

## R5: prone mira fora da âncora vaginal

- Descrição. Em prone a linha de aproximação da estação não passa pela âncora vaginal: o tip fica a ~164 mm da âncora, ~157 mm lateral; o vetor tip→âncora faz ~58° com o eixo da peça. O resolvedor contém a penetração em 0,0 mm, mas o tip oscila na superfície do envelope (varredura bloqueada 479/480 ticks, haste empurrada 219 vezes em 480q, depth [−0,034, +0,055]).
- Gravidade. Média. É defeito de posicionamento da estação, pré-existente (a R5-1 já media penetração de envelope de 90,6–200,8 mm em prone). O amp de depth do G5 em prone é inflado por essa oscilação lateral e não é sinal limpo de "peça ciclando na cavidade".
- Sistema. `gameplay/sex_positions.gd` (estação de prone), `gameplay/adult_interaction.gd` (`_place_attached`).
- Evidência. Sondas R5-12/R5-13 (`r5-logs/r5-12-pronereg-run1.log`, `r5-13-axis-run1.log`); `R5_PROBE_RESULTS.md` §8.1.
- Critério. O approach de prone passa pela âncora vaginal; o tip assenta na cavidade sem oscilar na superfície do envelope. Trabalho de posicionamento, para a R6.

## R5: custo da D2 no entry (oral manual 10 mm mais raso)

- Descrição. A remoção do grip de `_attached_contact` (D2) tirou o puxão da cabeça em oral: a boca não alinha mais com o tip e `_oral_box_ok` falha em `up`/`side`. A inserção oral manual em low_front foi de depth 0,066 (real=true, sat 6,05) para 0,056 (real=false, sat 1,47). Bissecção: em C2 (antes da D2) passa; em C3+ falha. A inserção solta (DETACHED) é marginal (passa numa partida limpa, falha após o histórico da seção 2 do teste).
- Gravidade. Média. Entry 0→2 na regressão. D2 é decisão travada e não foi reaberta.
- Sistema. `gameplay/adult_interaction.gd` (grip removido no C3).
- Evidência. `r5-logs/regression/piece_initial_entry_test-fix1.log` vs `piece_initial_entry_test-c2.log`; `R5_IMPLEMENTATION.md`.
- Critério. Decisão de Lucas: restaurar um alinhamento de boca sem puxão, ou aceitar o entry em 2.

## R6: G7 separado por construção (b) — atribuição da R5 confundida

- Descrição. O refit do envelope passou a usar pesos só da pose, sem o dent (R6 item 6, `28db08c`): `_dent_write` publica `pose_morph_weights`, `surface_picker.vertex()` aceita `overrides` e `body_envelope.update()` os aplica no refit. Volumes idênticos a 0,0000 mm com o dent ligado/desligado (chair +800q, 16 volumes). O dent visual não muda.
- Medição nova (R6-6). A reprodução do C3-vs-C4 NÃO se reproduz pelo dent no HEAD atual: dent ligado vs desligado (duas formas independentes) dá buburosto e oral_climax byte-idênticos, e precisos a 1e-6 m nas 5 poses diretas; a outra mudança do C4 (amostragem da haste, 4 → 5 amostras) também não move o corpo. A atribuição da R5 ("o dent move o corpo") está confundida — a causa da diferença C3/C4 não foi isolada. O mecanismo (dent → envelope) é real no código (caixa da pelve muda 0,4–0,8 mm), mas o corpo não sente o tecido (`fit_skin_contact` roda uma vez no boot; o `skin_shift` do XPBD move só as partículas do tecido).
- Candidata (a) descartada. Não há canal de dent dedicado na malha (25 blend shapes, todos forma/pose/expressão) e (a) sozinha não funcionaria (o envelope lê todos os morphs ativos).
- Gravidade. Baixa (o corpo já era idêntico a 1e-6 m); o fix é endurecimento arquitetural, com regressão zero medida.
- Sistema. `gameplay/adult_interaction.gd` (`pose_morph_weights`), `direct/surface_picker.gd`, `cloth/body_envelope.gd`.
- Evidência. `phase-2-2/r6-logs/R6_PROBE_RESULTS.md` §R6-6; `r6-logs/r6-6g-g7-preciso-on-run1.log` vs `r6-6g-g7-preciso-off-run1.log`; `r6-logs/r6-6i-g7-vol-on-run1.log` vs `r6-6i-g7-vol-off-run1.log`.
- Critério. Refit do envelope independente do dent (volumes idênticos on/off), dent visual intacto. Atingido.

## R6: prone re-mirado; rear/chair/stand_lean re-mirados na parte 2

- Descrição. A estação de prone foi re-mirada (R6 item 1, `03d9271`): ângulo 35,6° → 5,4°, lateral 31,9 → 5,2 mm, resolvedor 0/0/0. Na parte 2 (`dc05c21`), rear/chair/stand_lean foram re-mirados com a mesma técnica (peso 0,90 por estação, escopo pelo id da estação — `_present_pose()` não expressa o rear): rear 49,1° → 6,3° (lateral 37,9 → 5,5 mm), chair 42,0° → 5,5° (42,7 → 6,2 mm), stand_lean 45,0° → 6,1° (39,0 → 7,3 mm), sem custo de entry e sem o equilíbrio deslocado da parte 1 (pushed=0 em todas). A re-mira vale só para a BUBUROSTO (portão `_is_buburosto()`): a forma sem portão custa +1 na postural da Rosé (4 → 5, por histórico de assentamento — o estado persistente segue aberto, como o hotfix); com o portão a Rosé fica byte-idêntica à linha de base.
- Gravidade. Resolvido para o approach (todas as vaginais ~5–6°).
- Sistema. `gameplay/adult_interaction.gd` (`_place_attached`, `_resolve_piece`).
- Evidência. `phase-2-2/r6-logs/R6_PROBE_RESULTS.md` §R6-1; `r6-logs/r6-1-prone-run5.log`; `phase-2-2/r6-logs/R6_PART2_IMPLEMENTATION.md` §1; `r6-logs/r6p2-1-probe-final-run1.log`.
- Critério. O approach passa pela âncora vaginal em todas as vaginais. Atingido.

## R6: custo da D2 no entry — resolvido

- Descrição. O alinhamento de boca foi restaurado sem puxão (R6 item 3, `abe11f3`): o fallback de `_depth_axis()` sem toque ativo usa a base da peça, não o `touch_start` resíduo (22,8° de erro). Entry 2 → 0 (low_front manual depth 0,066, side 0,000, real=true, sat 6,05).
- Gravidade. Resolvido. Entry 0/0 nas 2 corridas da regressão final.
- Sistema. `gameplay/adult_interaction.gd` (`_depth_axis`).
- Evidência. `phase-2-2/r6-logs/R6_PROBE_RESULTS.md` §R6-3; `r6-logs/r6-3j-entry-afterfix-run1.log`.
- Critério. Atingido.

## R6: custo do prone re-aim no hotfix (seguimento 0,143/0,181) — mecanismo isolado na parte 2, sem fix

- Descrição. A re-mira de prone (item 1) empurrou `stability_hotfix_test` de 0 para 2 falhas: o seguimento em chest_close após 20 ciclos vai de 0,079/0,100 (R5) para 0,137/0,173 (pelve/cabeça; limites 0,12/0,16). Bisseccão por commit: 49f2175 0 → 03d9271 2 (valores idênticos em todos os commits seguintes). Na parte 2 o mecanismo foi **isolado**: a causa é o peso 0,90 (a própria re-mira), não a supressão do empurrão — variante A (só peso) = HEAD 0,143/0,181, variante B (só supressão) = R5 0,079/0,100, com a "sonda A" re-executada com log sobrevivente; o peso só em prone custa +0,058/+0,073 e a extensão a rear/chair/stand_lean acrescenta só +0,006/+0,008. Nenhum resíduo escalar (tudo 0,0; corpo byte-idêntico após cada visita); o único resíduo é o tip mais fundo nas vaginais (profundidade de contato 0,085 vs 0,064–0,067 m). O seguimento não deriva — oscila, e o endpoint amostra a fase: o `until_quiet` muda 104 vs 171 ticks, os 20 ciclos começam 67 ticks depois, e o ciclo 19 cai no pico da 2ª elevação no HEAD e na descida com peso 0,45; a variante B, que passa, também viola o gate no meio da corrida (ciclo 14: dp 0,143) — passa/falha é sorte de fase. Não há fix no escopo: não há estado para zerar, reverter o peso desfaz o re-aim, e mudar a métrica do teste seria mudar o portão. Os limites NÃO foram afrouxados.
- Gravidade. Média. É o custo medido do fix exigido (58° fora é defeito maior); o hotfix é um portão secundário.
- Sistema. `gameplay/adult_interaction.gd` (`_place_attached`, peso do approach em prone).
- Evidência. `phase-2-2/r6-logs/R6_PART2_IMPLEMENTATION.md` §3; `phase-2-2/r6-logs/R6P2_3_HOTFIX_MECHANISM.md`; `r6-logs/r6p2-3-varA-weight-only-run1.log` vs `r6-logs/r6p2-3-varB-*.log`.
- Critério. Isolar o driver da elevação em `chest_close` e decidir se o gate por endpoint é o instrumento certo para um corpo que oscila assim. Para a R6 parte 3 / decisão do Lucas.

## R6: N3 parcial — tronco 38,9° (spec 0±10° declarada inalcançável sem mudar limite de junta)

- Descrição. A variante `chair_lean` existe e funciona (ajoelha no assento, pelve travada no centro, peito/antebraços no encosto), mas não atinge a spec. Na parte 2 (`f4d1fb0`, trava de deriva da pelve fortalecida com rampa + splay de quadril ±12°): pelve (0,03, 0,96, −0,30), joelhos agora ambos na borda traseira, simétricos, canelas apoiadas (marginal: 0,01–0,04 m atrás da borda); tronco físico **38,9°** (mín 24,1°, máx 82,1° — balanço traseiro breve a +480q, depois estável); cotovelos a 0,27–0,36 m do topo, sem contato; palmas físicas a 0,34–0,45 m do topo; peito 0,14–0,19 m acima do topo. Geometria do encosto varrida (10 variantes, nenhuma puxa o tronco abaixo da referência); braços não tracionam (contato sem grip só empurra); rampa mais lenta piora. Causa raiz: os limites de junta (pelve 28° + lombar 26° + peito 29°) travam a referência do tronco em 46,2° (piso) e o físico só inclina ~14° além dela; o tronco real é 0,25 m (pelve→peito), não 0,45 m — o peito não alcança a borda a 10°. **Falta ~29° com a pelve em cima e os joelhos plantados; o que seria preciso é elevar o limite de inclinação da pelve de 28° para ~58° (ou equivalente) — mudança estrutural, fora de escopo.** A entrada de free (em pé → ajoelhar no assento) cai de lado; a entrada suportada é chair → chair_lean.
- Gravidade. Média. A pose existe mas não é a da V2. Decisão do Lucas pendente: aceitar o parcial ou autorizar a mudança de limite.
- Sistema. `gameplay/gameplay.gd` (ramo de chão, `chair_lean`), `rig/active/lab.gd` (encosto), `gameplay/sex_positions.gd`.
- Evidência. `phase-2-2/r6-logs/R6_PART2_IMPLEMENTATION.md` §2; `phase-2-2/r6-logs/R6P2_2_N3_IMPLEMENTATION.md`.
- Critério. Tronco 0±10°, antebraços no topo do encosto, os dois joelhos no assento. Exige mudar limite de junta (decisão do Lucas) — sem isso, o parcial é o teto.

## R6: G6 custo com margem fina (ruído de carga — re-medido quieto na parte 2)

- Descrição. O `piece_contact` marcou 2–5 falhas de G6 custo (162–240 µs/tick, gate 160) em várias corridas da R6, sempre só custo (penetração 0,0 mm, passos byte-idênticos). O mesmo código marca 0/0 em re-runs quietos (125–152 µs); quais posições falham muda a cada corrida. O `contact_us` mede só o resolvedor da peça — nem o corte da câmera nem o refit do envelope entram nele. A R5 já registrava margem fina (121–154 µs). Na parte 2, re-medido quieto (load ~1,0–1,2): **119,8–137,7 µs em todas as 6 posições, 0 falhas nas 2 corridas**; carregado (2× `yes`, load 1,98): 2 falhas em cada corrida, posições mudando (run1: chair 551,5 e low_front 162,8; run2: prone 558,3 e rear 579,4), física idêntica (pen 0,0 mm, max_passo byte-idênticos). **G6 é ruído de carga da VM, não regressão** — o número headless não é aprovação; o que vale é o do S25.
- Gravidade. Baixa (artefato de medição, não física). A máquina é compartilhada e o parente rodava auditorias em paralelo.
- Sistema. `tests/piece_contact_test.gd` (gate G6), medição de parede.
- Evidência. `phase-2-2/r6-logs/REGRESSION_R6.md`; `phase-2-2/r6-logs/REGRESSION_R6_PART2.md` §G6; `r6-logs/regression-part2/piece_contact_test-load-run1.log` vs `piece_contact_test-run1.log`.
- Critério. Re-medir o G6 no S25 antes de decidir se é defeito. Não afrouxar o gate.

## R6 parte 2: trava de plantio do pé portada, default desligado — 2 regressões com ela ligada

- Descrição. Porte do mecanismo da S2d como âncora de pé na camada de pose/IK (`rig/active/foot_lock.gd`, chamado 1× por `drive()` após `_gravity_compensation()`; sensor de N novo em `segment.gd`, só telemetria; interruptor `ROSE_FOOT_LOCK`, default desligado; escopo só na subida ajoelhado→em pé e nas poses de pé). Todos os limiares re-medidos na BUBUROSTO (peso 450,8 N, pé 0,649 kg, sola 0,093×0,230 m, 120 Hz): N_MIN 0,05× → 0,02×, LIFT_N 0,025× → 0,01×, V_ENGAGE 0,05 → 0,10 m/s, LIFT_TIME 33 ms → 0,08 s, BETA/GAMMA 0,2/0,1 → 0,05/0,025; MU 1,0 mantido (não medido). O fato decisivo: os pés carregam só 0,03–0,15× o peso por pé em pé (a mola segura 72%) — o N_MIN do sandbox quase nunca engataria; em chair/chair_lean os pés ficam a ~0,001× e a trava nunca engata. O freeze de `foot_goals` foi removido por medição (ancorava a pose na sola do engate e quebrava a repetibilidade, dy até 0,155 m). O que a trava faz de bom: deriva do pé assentado rear 0,056→0,000 m, low_front 0,073→0,027 m; pelve em rear 0,072→0,021 m; postural da Rosé 4→1 com ela ligada. **Com ela ligada há 2 regressões na BUBUROSTO**: prone depois de chair na postural (mecanismo não isolado) e penetração de **85,8 mm na pelvis na prone assentada** (a R5 tinha zerado isso) — por isso o default segue desligado. Não resolve a subida (pés arrastam 0,13–0,63 m com ou sem trava). **Mascaramento registrado**: a pelve oscila ~4,5–5 s, ~0,09–0,11 m pico-a-pico em stand_lean/rear, inalterada pela trava — ela esconde a deriva dos pés sem tocar na oscilação lenta.
- Gravidade. Média (a trava existe e mede, mas não pode ligar por default).
- Sistema. `rig/active/foot_lock.gd`, `rig/active/active_body.gd` (`drive()`), `rig/active/segment.gd` (telemetria de impulso).
- Evidência. `phase-2-2/r6-logs/R6P2_FOOTLOCK_MAPPING.md`; `phase-2-2/r6-logs/R6P2_FOOTLOCK_REPORT.md`; `r6-logs/r6p2-4-off/on-*.log`.
- Critério. Isolar o mecanismo da penetração de 85,8 mm da trava na prone com a peça inserida antes de qualquer uso da trava. Decisão do Lucas: manter o default desligado (recomendado) ou pedir a isolação.
