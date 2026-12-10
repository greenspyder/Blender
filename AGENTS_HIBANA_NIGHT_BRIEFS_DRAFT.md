# Agentes da noite — Hibana: briefs prontos para criar (RASCUNHO)

> **Status: RASCUNHO, não criar os agentes ainda.**
> Gatilho combinado com o Lucas (2026-12-09 ~02:06 local): só criar quando o Grok
> comitar a versão com o **bake do shader do rosto** na branch `rose/hibana-integration`.
> Verificado 2026-12-09 09:12 local (12:12 UTC): o bake **ainda não chegou aqui** — o checkout local
> está em `61da41b` (auditoria do hip-drag), `HIBANA_HANDOFF.md` não muda desde
> 04:22 UTC e não há ZIP nem arquivo novo da Hibana. O último estado conhecido do
> Grok continua sendo a revisão `e83d7fd` (ZIP `ROSE_1_4_10_Hibana.zip`, 283 arquivos,
> 105.581.312 bytes, SHA-256 `db4922c9…`).
> Quando o bake chegar, conferir commit / tamanho / SHA-256 do ZIP novo e atualizar a
> base abaixo antes de criar os agentes.

## Base comum (todos os 12)

- **Branch:** `rose/hibana-integration`, a partir do commit com o bake (a atualizar).
- **Personagem:** Hibana é a principal; Burnice fica no catálogo marcada como
  depreciada, não selecionável, **não removida**. Rosé e BUBUROSTO seguem ativas até
  o agente 9 depreciá-las (decisão do Lucas) — nunca apagar.
- **Regras da casa:** commits pequenos e bem descritos; **nunca afrouxar um teste
  para obter PASS**; medir antes/depois do defeito específico; número headless nunca
  é aprovação — só o Galaxy S25 aprova; BUBUROSTO intacta como referência/fallback,
  sem copiar parâmetros dela (nem da Rosé) para a Hibana — medir as bandas da Hibana.
- **Não fazer:** Fase 3; toon shading (só depois de anatomia/clipping); escada de
  reação / rosto vivo (pós-70%); diálogo/afeição (pós-70%); transições sutis V16;
  raio-X (futuro, precisa de canal interno); quarto/cama (backlog).
- **Nota de precedência:** o `AGENTS.md` da raiz diz que a BUBUROSTO é a personagem
  prioritária — essa linha é anterior à decisão do Lucas de 2026-12-09 00:21 (Hibana
  é a principal; Burnice depreciada) e à de 02:11 (agente 9 deprecia Rosé e
  BUBUROSTO). Vale a decisão mais recente do dono, não a linha antiga.
- **Dono de arquivos:** a fixar na criação, a partir da árvore real do commit do
  bake — este checkout local **não tem** a branch da Hibana, então nenhum caminho de
  arquivo da integração foi assumido aqui. Onde houver dependência entre dois agentes
  da mesma frente, o segundo usa o resultado do primeiro.
- **Referências de trabalho:** `REFERENCE_INDEX_FOR_AI.md` (mapa código ↔ vídeos),
  `AUDIT_VIDEO_ACTIONS.md` (203 ações por vídeo/pose), `ROADMAP_NEXT_STEPS_DRAFT.md`,
  `HIBANA_HANDOFF.md` (canônico no ambiente do Grok).

## Fatos medidos da Hibana (base do trabalho)

- Altura **1,595 m** (Burnice ~1,79 m); rig **927 ossos, 173 DEF**; músculos, solas,
  câmera (0,98), massa (60), colisor e divisão de roupa são **cópias da Burnice, não
  re-ajustados**.
- Assimetria de pesos: `butt.l` 107 / **`butt.r` 2** (Burnice era o inverso) — afeta o
  trabalho por lado.
- Mira da peça: oral −9,1°; **traseira +20,9°** (a confirmar no S25); cadeira +6,3°;
  peito +87,2° (quase vertical — **certo** para o `chest_close`).
- Rosto: sem shape keys; boca não abre (máx 5,5 mm); `eye.webp` vazia (0×0);
  `eyebird.webp` é logo. Nariz/boca/blush/íris vêm de shader Eevee (`ShaderToRGB`)
  que o glTF trocou por Principled de cor única — rosto/lábios bege
  (0.70, 0.47, 0.31), olhos disco ciano (0.11, 0.36, 0.44). **Fix = bake + re-export**
  (trabalho do Grok, pendente).
- Aberturas: o **desenho externo da vagina e do ânus já existe na pelve** (é o que o
  Lucas queria — correção dele à leitura inicial). O que falta é a geometria
  interna/canal: `vagina.001`/`asshole.001`/`inside.001`/`lips.001` com **0 faces**
  em `body.011` — canal interno é trabalho futuro (pré-requisito do raio-X).
- Pose `free` medida correta (A-pose simétrica); a "torção" do S25 não reproduziu
  headless (deriva em 3 s: tronco 2,6°, cabeça 15°) — discrepância headless-vs-aparelho
  não resolvida; a captura não estava no workspace do Grok.

## Entendendo o agora — os 6 de implementação

### 1a. Rig e pesos
- **Missão:** inspecionar o rig da Hibana e corrigir os pesos.
- **Entradas:** mapa DEF (85 ossos re-mapeados), assimetria `butt.l` 107 / `butt.r` 2,
  `HIBANA_HANDOFF.md` § rig.
- **Entregas:** pesos corrigidos (nádega direita com peso real), mapa DEF verificado,
  medição antes/depois por lado.
- **Critério de saída:** pesos por lado simétricos dentro da tolerância medida; nada
  quebrado em `main.tscn` (0 `SCRIPT ERROR`).
- **Fora:** músculos/poses/mira (1b).

### 1b. Músculos, poses e mira
- **Missão:** re-ajustar o corpo físico e as poses para 1,595 m; corrigir a mira.
- **Entradas:** músculos/solas/câmera/colisor/massa (cópias da Burnice), mira traseira
  +20,9°, poses da Burnice como template.
- **Entregas:** músculos, solas, câmera, colisor e massa recalibrados; poses
  recalibradas para a altura dela; mira da peça verificada por pose.
- **Critério de saída:** ângulos de mira medidos por pose (traseira a confirmar no
  S25); pose `free` em pé ~0°; `main.tscn` 0 `SCRIPT ERROR`.
- **Depende de:** 1a para pesos (sequência, não paralelo no mesmo arquivo).

### 2a. Materiais do rosto e íris
- **Missão:** verificar o bake do Grok e refinar os materiais do rosto.
- **Entradas:** bake do shader Eevee (pendente), `eye.webp` vazia, pele sem toon
  (toon é futuro — não aplicar aqui).
- **Entregas:** rosto com boca, olhos, blush e íris visíveis no Godot; íris corrigida.
- **Critério de saída:** verificação no Godot de que rosto (boca, olhos, blush) e pele
  aparecem — não só "o corpo não está branco".
- **Fora:** mecanismo de abertura da boca (2b); toon shading.

### 2b. Mecanismo da boca e canais faciais
- **Missão:** criar a abertura da boca sem blend shapes; canais de olhar/piscar.
- **Entradas:** boca não abre (máx 5,5 mm), sem shape keys; referência V21 (pegada
  oral) e V24 (bochecha afunda com a sucção, ~0,48 Hz) para o comportamento da boca.
- **Entregas:** boca que abre no tamanho da peça (mecanismo Godot, como o fix da
  Burnice ou novo); olhar/piscar.
- **Critério de saída:** abertura medida (distância dos lábios / ângulo do queixo)
  proporcional à grossura da peça; sem clipping da peça na boca.
- **Depende de:** 2a para os materiais do rosto estarem certos antes de medir o visual.

### 3a. Aberturas
- **Missão:** autorar vaginal/anal no Godot usando o desenho da pelve dela.
- **Entradas:** desenho externo na pelve (base visual); **V29** (referência direta:
  bandas abrem/fecham por afastamento lateral da nádega inteira, sem cratera);
  V25 (abertura segue o diâmetro local da peça: fenda ~30–35 px → oval ~45–47 px →
  ~60+ px ao redor da glande → ~40 px ao redor da haste).
- **Entregas:** morphs/contato de abertura no Godot (mesmo padrão da `VaginaOpen` da
  BUBUROSTO); abertura proporcional ao diâmetro da peça naquele ponto.
- **Critério de saída:** abertura medida por pose; sem cratera/afundamento localizado.
- **Fora:** canal interno / raio-X (futuro).

### 3b. Toque e balanço
- **Missão:** nádegas abrindo caminho lateral sem cratera; peito balançando; contato
  por lado.
- **Entradas:** V29 (abertura de caminho, não afundamento); V5/V15 (nádegas movem
  juntas como massa: rolamento ~3–5°, balanço lateral ~1,5%, alongamento ~30%);
  jiggle ~1,75 Hz, atraso ~0,10 s; regra de não-clipping (peça desliza na pele até
  a abertura).
- **Entregas:** contato por lado (cada nádega/seio separadamente); balanço do peito.
- **Critério de saída:** toque deforma/desloca o tecido visivelmente, nunca atravessa
  sem mudar nada; se o resultado for afundamento localizado, está errado.
- **Depende de:** 3a (aberturas) e 1a (pesos por lado).

## Planejando o futuro — os 3 de análise

### 7. Investigar (só investiga, não muda código)
- **Missão:** cruzar V1–V29 com a Hibana; olhar os testes headless; identificar
  gargalos e oportunidades.
- **Entradas:** `AUDIT_VIDEO_ACTIONS.md` (203 ações; 126 cabem em poses existentes,
  71 exigem poses novas), `REFERENCE_INDEX_FOR_AI.md`, suítes atuais.
- **Entregas:** relatório de lacunas por pose + lacunas dos testes headless
  (o que não cobrem, o que está defasado/flaky) + gargalos priorizados por impacto
  na semelhança.
- **Fora:** mudar código ou documentação (isso é 8/9).

### 8. Documentar (só documenta)
- **Missão:** transformar os achados do 7 em aprendizado acumulado e plano de melhoria.
- **Entregas:** documentação do aprendizado + caminho do produto daqui para frente
  (o que fazer, em que ordem, com que critério).
- **Depende de:** 7.

### 9. Aplicar (só aplica o que foi investigado e documentado)
- **Missão:** implementar as melhorias do 7/8.
- **Entregas (já decididas pelo Lucas):** **depreciar Rosé e BUBUROSTO** (não faz
  sentido ter a Burnice depreciada e duas mais antigas ativas — marcar como
  depreciadas, não apagar); **remover a peça do centro da tela na visão livre**
  (já documentado como depreciado: no `Soltar olhar` a peça fica escondida);
  melhorar os testes headless conforme o 7 apontar.
- **Depende de:** 7 e 8. Se tocar em algo da Hibana, coordena com o agente da frente
  afetada; é dono das mudanças que aplica.

## Abstraindo a ideia — os 3 de expansão

### 10. Fluido
- **Missão:** portar o jato de líquido provado do sandbox; fluido como estado do loop.
- **Entradas:** `liquid_jet.gd` / `liquid_deposit.gd` do sandbox (arco, gotas, respingo,
  depósito, pulsos, filete); gramática por zona (oral aéreo em 3 de 8; traseira
  nunca jato aéreo, sempre depositado); escorrimento por gravidade depois de gozar
  dentro (V6-D2, V4, V8/V15).
- **Entregas:** fluido implementado como estado do loop, não evento único.
- **Depende de:** 3a (aberturas certas). **Não começar antes.**

### 11. Roupa
- **Missão:** o sistema de roupa da Hibana.
- **Entradas:** divisão do vestido não re-ajustada; referência vestida mas o jogo
  mostra o corpo nu (roupa entra desligada); V12 (despir-se sozinha = primeira
  recompensa de jogabilidade); regra: roupa removida totalmente some (~0,2 s, V11);
  se não removida totalmente, permanece (V12).
- **Entregas:** divisão do vestido re-ajustada para a Hibana; despir-se especificado.
- **Depende de:** corpo certo (1a/1b). **Não começar antes.**

### 12. Pesquisa de campo (a ideia)
- **Missão:** pesquisa extensiva, a noite inteira em paralelo com os outros, durando
  tanto quanto o trabalho deles.
- **Entradas:** internet + referências (implementações de referência, boas práticas,
  armadilhas comuns — instrução permanente do Lucas); vídeos V1–V29; princípios por
  trás deles (anatomia, biomecânica, física, animação).
- **Entregas:** princípios profundos extraídos (a "ideia" por trás do produto)
  documentados no projeto.
- **Fora:** performance (decisão do Lucas: já está boa, não precisa de agente).
- **Começa junto com os outros** — é o único dos 3 de expansão sem dependência de
  implementação.

## Ordem de criação

1. **Primeiro os 9** (6 de implementação + 3 de análise). O 12 começa junto (paralelo).
2. **10 e 11 depois**, quando 3a / 1a-1b entregarem — dependem de aberturas e corpo.
3. Se o bake atrasar, nada começa: os briefs ficam guardados neste arquivo.
