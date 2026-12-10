# Prompt — ajuste de contato: a peça nunca cruza a pele, a abertura se adapta à peça

(Copie e cole para a IA. Ela vai trabalhar no repositório `greenspyder/Blender`, branch `rose/buburosto-phase-2-2-refinement`.)

---

Você é um desenvolvedor Godot / artista técnico 3D. Sua tarefa é corrigir o contato entre a peça e o corpo da personagem Burnice, para que a peça nunca cruze a pele e a interação faça sentido em todas as poses.

## Primeiro passo obrigatório

Clone o repositório `greenspyder/Blender`, checkout na branch `rose/buburosto-phase-2-2-refinement` no commit `d39d7e2` ("Document reference similarity targets for Phase 2") — é o HEAD atual da branch —, e **leia o arquivo `BURNICE_HANDOFF.md` na raiz do repo**. **Antes de começar: empurre (push) os seus commits locais pendentes (a melhoria interativa) — eles estão sobre o `cf68c9b`, então faça rebase sobre o `d39d7e2` antes de empurrar. Depois parta do HEAD mais recente da branch.** Depois instale as skills: leia `skills/README.md` e as skills em `skills/` (5 de Godot, 8 de Blender) — leia a skill que cabe na tarefa antes de começar e siga o que ela diz. As regras da ROSE prevalecem sobre os guias genéricos das skills. Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`. **Depois leia a auditoria completa: `phase-2-2/CLIPPING_AUDIT.md` no checkout local** (o relatório que mede o defeito abaixo — ele é a referência do que precisa ser corrigido). **E leia `docs/SIMILARITY.md` no repo — o modelo de atrito por local está na §8, e os alvos de semelhança são a referência do comportamento que o fix tem de preservar.**

## Dependência: o eixo da peça

O fix constrói sobre o eixo corrigido da peça. A rodada atual (íris, direção da peça, zoom da câmera) está em andamento na mesma branch — se ela ainda não pousou, trabalhe a partir da ponta dela quando pousar, para não conflitar com o modelo corrigido. **Antes de construir sobre o eixo, re-meça-o:** a auditoria mediu, em `3de8d84`, o eixo da haste a 5,2° de `-Z` do pivot (ponta da malha a −126,9 mm = `tip_reach` com ereção 0), ou seja, a rotação da malha estava certa naquele HEAD — mas a mira da estação continua fora do canal anatômico (até 65° em uma pose, ver abaixo). Verifique o eixo no HEAD de partida com a sonda da auditoria e só então construa sobre ele. A base da peça estende-se 47,2 mm atrás do pivot (`+Z`): leve em conta que a base também pode tocar.

## O defeito (medido, não estimado)

Auditoria headless (Godot 4.7.2, sonda malha-vs-malha na pele posada, 9 amostras tip→base, raio 37 mm no tip e 31 mm na haste — `CLIPPING_AUDIT.md` §1). A peça engajada cruza a pele fechada em todas as poses, nas duas personagens — não há abertura modelada em nenhuma das duas malhas:

| personagem | oral | traseira | cadeira | de bruços | em pé inclinada | frontal baixa |
|---|---|---|---|---|---|---|
| BUBUROSTO | 30,7 mm | 29,9 mm | 30,2 mm | 30,8 mm | 30,8 mm | 34,9 mm |
| Burnice | 26,8 mm | 30,4 mm | 35,9 mm | 32,6 mm | 27,0 mm | 25,9 mm |

A centerline da peça corre a 0,2–5,1 mm da superfície da pele com raio de 31–37 mm — a haste está enterrada até quase o raio inteiro em pele fechada. O tip é cravado sempre a 68,0 mm da âncora (`INSERT_PAST`), em todas as poses: a profundidade é um cap fixo, nunca uma capacidade anatômica. A frontal baixa erra o alvo nas duas personagens (lateral 37–46 mm, sem contato efetivo; a peça termina no pescoço/peito).

Causas no código (detalhes e linhas em `CLIPPING_AUDIT.md` §2):

1. O resolvedor (`_resolve_piece`, `gameplay/adult_interaction.gd:1477`) só empurra a peça para fora ao longo da normal — **não existe deslizamento tangencial** em direção à abertura.
2. A janela de "entrada" (`adult_interaction.gd:1525-1533`) aceita o tip até 53 mm fora do eixo da abertura como se estivesse entrando por ela.
3. O tubo livre da cavidade (`gameplay/contact_query.gd:138-142`) é esculpido ao longo do eixo da peça, não do canal — com o approach 33–65° fora do eixo anatômico, o tubo corta a pele e o resolvedor o trata como livre.
4. A Burnice não tem dado autorado de contato: cai nos portais de fallback (`contact_query.gd:58-60,75-77`) e não tem regiões de bloqueio (`:103-105`). Os dados dela precisam ser medidos na própria malha dela — nunca copiados da BUBUROSTO.
5. A boca não abre para o tamanho da peça: a abertura é guiada por proximidade e profundidade (`_reactions`, `adult_interaction.gd:2049-2055`), nunca pela grossura. Capacidade medida: o morph de boca da BUBUROSTO desloca no máximo 17,1 mm — contra 62 mm de haste e 74 mm de tip. **A Burnice não tem nenhum morph no Godot** (`adult.face` vazio, `morph_cache` vazio): não há boca que abra, nem abertura do quadril, nem pressões de peito/quadril. É preciso autorar os morphs dela.
6. A abertura do quadril da BUBUROSTO desloca no máximo 24,4 mm (`VaginaOpen`, valor 1,00 no engajamento); na Burnice o sinal de pressão é calculado (21,0 mm) mas não escreve em nada (`_dent_write` retorna sem o morph).
7. O portão analítico (G3, `tests/piece_contact_test.gd`) mede **0,0 mm** nas mesmas poses — ele é cego para este defeito por construção (a cavidade esculpida isenta a haste). O critério de aceitação do fix é **zero penetração malha-vs-malha** (§ "Entrega esperada"), não o G3.

## O que precisa funcionar

### 1. A peça nunca cruza a pele
Em nenhuma pose, em nenhum momento, nenhuma parte da peça pode atravessar a superfície da pele. Se a peça chegaria a cruzar a pele, ela desliza sobre a pele até a abertura e se recentraliza, sem cruzar.

### 2. Por trás: deslizar sobre a pele até a abertura
Quando a peça se aproxima por trás e encontraria a pele, ela desliza naturalmente sobre a superfície da pele até a abertura e se recentraliza nela, sem cruzar. O contato é com a superfície, não através dela. Isso exige um termo tangencial no resolvedor, guiado pela geometria do portal — o empurrão normal sozinho não resolve.

### 3. Na frente: a boca abre exatamente ao tamanho da peça
A boca abre exatamente ao tamanho da peça, guiada pela grossura dela, até o máximo. Se a peça for grande demais, ela não entra por completo — a profundidade de inserção é limitada pela capacidade da boca/garganta. A boca nunca abre mais do que precisa nem menos do que a peça exige. Para a Burnice, autorar o morph de boca (não existe); para a BUBUROSTO, ampliar o alcance do morph existente (17,1 mm é insuficiente para 62–74 mm). A profundidade máxima de inserção passa a depender da capacidade, não de caps fixos (`INSERT_PAST`, `ORAL_FEED_MAX`, `VAGINAL_DEPTH_MAX`).

### 4. A abertura precisa existir e se adaptar
A abertura (boca, quadril) abre/deforma para acomodar a peça, guiada pelo tamanho/grossura dela, até o limite de capacidade. É a abertura que se adapta à peça, não a peça colidindo com pele fechada. Autorar os dados da Burnice na própria malha dela (portais e regiões em `contact_query.gd`; morphs de abertura). Corrigir a mira da frontal baixa e da cadeira como parte do fix (são os piores casos medidos).

### 5. O corpo reage ao toque e à pressão (não colide como corpo rígido)
A superfície se deforma sob o contato e a pressão e se recupera — resposta de tecido mole no ponto de contato. Os canais já existem e já são locais: o dent (`DENT_CAP`, `DENT_IN_RATE`, `DENT_OUT_RATE`, `adult_interaction.gd:171-173,2124-2140`) escreve morphs de pressão por região com entrada rápida e saída lenta. O fix estende esse idioma (pressão → deformação local → recuperação). Só os pontos de contato reais precisam de resposta — a peça nem vai tocar em tudo.

### 6. Atrito por local — parte do modelo de contato
O contato inclui o atrito da peça nos locais da personagem (peito, boca, quadril) — sem ele a interação não faz sentido: cada local tem um perfil de atrito diferente, e o atrito é o que dá a sensação de resistência e de contato real. Ele alimenta a resposta do corpo e a reação. O modelo é leve e só vale nos pontos de contato reais:

- **O que define o atrito:** a pressão normal no contato (o quanto a peça pressiona a superfície — o sinal de pressão do dent já existe, `dent_targets`/`dent_values`, calculado em `_resolve_piece`), a superfície/local (o coeficiente varia por local e por estado, ex.: lubrificação — os estados de saliva e fluido já existem no jogo) e a velocidade relativa (o quanto a peça desliza — `tip_velocity`/`speed` já existem). O atrito se opõe ao movimento: `F = μ(local, estado) · N · (−v̂)`.
- **Onde ele atua:** (a) resistência do arraste manual — com mais atrito, o mesmo gesto avança menos; com lubrificação, avança mais; (b) modulador da deformação do tecido — a componente tangencial soma à pressão normal no alvo de deformação da região; (c) modulador da reação — a resistência sentida é parte do estímulo, por local (`stimulate`, `adult_interaction.gd:1435`).
- **Como medir:** no estado engajado, por local, registrar o triplo (pressão do dent, `tip_velocity`, avanço do arraste manual) em três regimes — parado, deslizamento lento, deslizamento rápido — e em dois estados — seco e lubrificado. Derivar μ por local/estado a partir da resistência observada. μ é por local e por estado, medido/autorado por local — nunca copiado entre locais nem entre personagens. Custo: O(1) por tick, só quando há contato ativo e só na região ativa. Precedentes no código (reutilizar o idioma, não inventar outro solver): `cloth/xpbd.gd:319,327-328` e `direct/grip_physics.gd:31-33`. A peça hoje não tem atrito nenhum.

## Performance é inegociável

**A solução NÃO pode ser nada que trave ou deixe lento o aplicativo.** Nada de colisão da peça contra o corpo inteiro, nada de sistema pesado que cheque a peça contra tudo a cada quadro, nada de malha-vs-malha em runtime. O fix é local e O(1) por tick: resposta do corpo ao toque/pressão no ponto de contato real, aberturas que abrem para a peça, deslizamento tangencial guiado pela geometria do portal, atrito por local — tudo avaliado só no ponto de contato ativo. A sonda malha-vs-malha da auditoria é instrumento de auditoria (roda fora do jogo, por pose, para medir o fix), nunca mecanismo de runtime. O fix precisa provar que não custa (o custo do resolvedor segue o portão G6, `< 160 µs/tick` de média).

## Método: comparar com as referências amplected
Para cada pose, compare o contato peça-corpo no Blender (arquivo de cena) com o do Godot. A peça só se move em reta do alvo (aproximar/afastar/introduzir), então a direção dela já está alinhada com o eixo de aproximação — o trabalho aqui é o contato: deslizar na superfície, entrar pela abertura, e a boca abrir ao tamanho certo. **Caveat medido na auditoria (`CLIPPING_AUDIT.md` §4):** a fonte (`yuri_backshots.blend`, peça `penis.001`, corpo `body.002`) **também não tem abertura modelada** — o tip fica dentro do volume fechado do corpo (10–29 mm da pele mais próxima) e o cruzamento é escondido pela fenda. A regra do produto (zero cruzamento + deslize + abertura que se adapta) é mais estrita que a geometria da fonte: use a fonte como referência de *onde* a peça desliza, *onde* entra e *como* a cena enquadra o contato — não como prova de zero clipping. (`burnice_blow.blend` não teve o engajamento medido na auditoria — identifique o quadro engajado e o corpo que executa antes de usá-lo como referência.)

## Regras inegociáveis
- **O aparelho (Galaxy S25) é o juiz.** Resultado headless nunca é aprovação no aparelho. Nunca dê porcentagem de semelhança a partir de números headless.
- **Nunca afrouxe um teste ou critério para obter PASS.** Corrija o defeito visível específico no código, meça, rode a regressão uma vez como rede de segurança.
- **Pergunta em aberto resolve pela opção que deixa o modelo no Godot mais fiel à fonte no Blender** — não pergunte de novo a cada decisão.
- **Não toque na BUBUROSTO.** Ela fica intacta como referência e fallback. Nada dela é apagado, renomeado ou alterado — exceto o estritamente necessário para o fix, e só o que a auditoria nomear (o alcance dos morphs de abertura dela é um deles).
- **Active Body é a única autoridade motora do corpo.** Não passe esse papel ao tecido, a um soft-body novo ou a um grip de apresentação.
- Commits pequenos, mensagem em inglês no imperativo, autor `ROSE <dev@local>` via variáveis de ambiente, sem `git config`. **Sem push sem decisão explícita do dono.**
- Não versione `.godot`, `__pycache__`, `*.uid` soltos ou sondas temporárias. Um processo Godot por vez. Testes SceneTree: `godot --headless --fixed-fps 60 --path DynamicInteraction/game -s res://tests/<suite>.gd`, sem `--quit-after`.
- Leia as regras da casa antes de editar: `AGENTS.md` na raiz do repo e em `phase-2-1-2/proj-5802/`.

## Contexto útil
- A personagem é a Burnice (modelo do artista amplected). O exportador está em `tools/export_burnice.py` e o mapa de pais dos ossos em `tools/burnice_bone_parents.json` (commit `a8bb0f0`).
- O modelo exportado está em `assets/burnice.glb`. A peça está em `assets/penis_burnice.glb` (comprimento da ponta `TIP_LENGTH` 0,141).
- A rodada atual (íris, direção da peça, zoom da câmera) está em andamento na mesma branch — se ela ainda não pousou, trabalhe a partir da ponta dela quando pousar, para não conflitar com o modelo corrigido.
- Godot 4.7.2: `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64` (se tiver acesso a essa pasta).

## Entrega esperada
Relatório final com: diagnóstico por pose com evidência (incluindo a comparação lado a lado com as referências), **medição malha-vs-malha por pose/personagem (zero penetração é o critério — o G3 analítico não basta)**, **medição do atrito por local (μ por local/estado, protocolo da auditoria §6.2)**, **prova de custo (o resolvedor segue o portão G6)**, commits, verificação headless, ZIP (nome, tamanho e SHA-256), pendências e decisões para o dono. Trabalhe com implementador e verificador independentes — só reporte o que o verificador confirmou com as próprias sondas.
