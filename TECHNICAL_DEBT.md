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

- Descrição. Na branch de trabalho `rose/piece-initial-entry-1.4.10` (`cf6af50`), a peça (`assets/dih.glb`) ficou desproporcional/estranha visualmente, não entra na boca visível da BUBUROSTO, e as posições apresentam câmera/peça deslocadas.
- Gravidade. Alta para a interação adulta nessa branch (não afeta a tag publicada `v1.4.10`).
- Sistema. `gameplay/adult_interaction.gd`, `gameplay/sex_positions.gd`, `rig/active/lab.gd` (`sk` vs `core.skin`) e asset `assets/dih.glb`.
- Causas-raiz comprovadas nesta sessão:
  1. `adult_interaction.gd` e `sex_positions.gd` consultam `sk` (esqueleto numérico de referência criado em `lab.gd`), não `core.skin` (esqueleto físico visível). O desvio medido entre os dois esqueletos chega a 4,9–17,7 cm nas 8 posições (em `oral`, boca `ref` em `(-0.000, 0.955, 0.039)` vs boca física em `(0.010, 0.907, 0.019)`).
  2. `ANCHORS` de `adult_interaction.gd` foram definidos no referencial da Rosé (`Y=+UP, Z=+FRONT`), mas na BUBUROSTO `pelvis` (`root_x`) está invertido (`Y≈-UP, Z≈-FRONT`) e `chest`/`head` têm inclinação local diferente, jogando `vaginal`, `breast_l/r` e `glute_l/r` para o lado oposto da anatomia real.
  3. `assets/dih.glb` foi exportado de `Dih.blend11.blend` com desproporção de eixos (`0,363 m` totais, base até `+0,108 m`) e sombreamento/textura simples, quebrando também o enquadramento em `adult_gameplay_test.gd` (`base_px.y=520.6` em viewport `400x400`).
- Evidência. Inspeção em Blender 5.1.2 (`Dih.blend11.blend`), leitura de `dih.glb` e execução headless no Godot 4.7.2: `piece_initial_entry_test.gd` (4 falhas: recuo no `rear` e `_oral_box_ok` no `low_front`), `adult_present_test.gd` (5 falhas: `tip_behind=true` em `present("oral")`), `adult_gameplay_test.gd` (1 falha: base fora da visão normal), `adult_position_test.gd` (1 falha conhecida).
- Hipóteses ainda não confirmadas em código. Se o ajuste de `_oral_box_ok` sozinho ou com `core.skin` resolve `low_front`, e qual fator exato de escala uniforme de `Dih.blend11.blend` preserva a silhueta original cabendo na boca sem estourar o viewport `400x400`.
- Pendente (não implementado). Reexportar `dih.glb` com escala uniforme fiel ao `.blend`, migrar leituras anatômicas para `core.skin`, calibrar `ANCHORS` por personagem para BUBUROSTO, e revalidar os testes headless e no Galaxy S25.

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
