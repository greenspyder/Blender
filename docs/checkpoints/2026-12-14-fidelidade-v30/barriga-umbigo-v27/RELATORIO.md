# Barriga/umbigo v27 — guarda offline: teto sobe p/ círculo-v29 fechada, unificado/pelve/círculo-v30 abertas + fila ocupada, `avaliar_v27` fecha 14 furos da v26 incl. vista legível **por câmera completa** Lucas 17:22–17:26 (Hibana 0.0.10, NÃO 0.2, dose/D2 NÃO decididas)

Scratch `~/workspace/scratch/barriga-umbigo-v27-2026-12-14/`, kit v3
(`gerar_frente_v3.py --nome barriga-umbigo-v27-2026-12-14 --tipo corpo
--raiz ~/workspace/scratch --destino .../barriga-umbigo-v27-2026-12-14`,
`--validar --estrito` ok no nascimento e após editar etapas reais; plan/run,
manual só após olhar), biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14` (sem
cópia/fork), `nice -n 10`. **Scratch apenas, não integrado, sem
commit/push; nenhum GLB vivo empilhado; nenhum render novo** (folhas
existentes olhadas; nenhum Godot lançado por esta frente — prioridades
nádegas/perna/braços/mãos/rosto/círculo não disputadas).
**Sem avanço visual nesta frente** — avanço é de guarda.
Peito H16 perfeito/fechado (2026-12-14 13:08) não iterado, disp0 preservado
no contrato; bico tL rejeitado; vestido ok.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Hide normativo somente `dress_001*` + `panties_001*`; nunca `body_010*`
normativo. Correção Lucas 17:22–17:26: render que não mostra a parte não
conta; vista legível sem roupa de verdade com `body_010` oculto só como
**exceção Lucas rotulada**, enquadramento **afastado/aberto**, barriga/umbigo
frontal **e** perfil, referência V30 lado a lado ou sem equivalente direto
declarado; perfil com casaco cobrindo a barriga não conta.

## Base v26 reconferida (hash integral, relida antes de reutilizar)

RELATORIO `8a35498ad5416d8522b7fbd421a0f4aa7dfbed8102a6830b7950f9bdd4e6f05d`,
MANIFESTO `54a25442e054532f3128fcbe44c912c020f8ea1b455a0ffb9cdb055b243b980b`
(11/11), checkpoint `3ac246c18b7b5981ed06a47ff5f2d06c2032186efa140a534a66f7b869a4cba1`,
DONE arquivo `dddae0ee59027f76821ed4ae73bf5153e117280e46184576ed73d84dd5658c4a`,
receita `c4cd015fdd99462208f1b7fc6a64fc4cb1674d89e22e3b0da5f4adc086cf4db5`,
guarda `c82d5af5ddc9f3885ec69993c53534647744c9f61ee49f050357fdb82524e33c`,
métricas `12ecdd1ecdcd5b46859b7f955f62c568941a8a0b55adf0b00b1e3e2e848b30aa`,
`gerar_guarda.py` `6f8576a45d942b23c84c530eb3d8ea37740e7fff3b3fa972137d0b7074043b04`;
casos v26 22/22 herdados. zM referência (não transplantar sem re-medição):
déficit de corda 1,3 mm entre zD 2/zE 0,5, pinça +0,6 mm, OPAQUE candidato,
`max_local` materiais ≤0,0045, disp H16/pelve 0, BLEND eliminado, umbigo
intermediário, círculo ausente na base.

## Guarda (snapshot único, sem polling — `out/guarda.json`)

Condição de re-medição **não cumprida**, logo offline sem competir. Teto do
`avaliar_v27` atualizado só para as versões fechadas: **v11/v16/v29**
(círculo-v29 fechou a régua estrita desde a guarda v26 e era a mais nova
fechada); versão viva não é perseguida nem há re-snapshot. No snapshot
único da guarda a círculo mais nova já era a **v30 aberta** (nasceu depois
do nascimento desta frente) — teto não sobe para ela, ela não decide e
exige guarda nova quando fechar (fail-closed).

- **corpo-unificado-v11 aberta** (mais nova observada): sem
  DONE/RELATORIO/MANIFESTO, 0 folhas em `sheets/`, etapa `03_render`
  running, checkpoint
  `7ea82e55c806455c913cc383762e4813d39c8ea95904ab07060064f24e564bc6`.
- **pelve-v16 aberta** (mais nova observada): sem DONE/RELATORIO/MANIFESTO,
  0 folhas em `sheets/`, etapa `02_render_v16` running no snapshot da
  guarda, checkpoint
  `d1622ed706661867f9c4bc6bc5e1bf0ab3834085118233b15983f550092639b6`.
- **círculo-v30 aberta** (mais nova observada): sem DONE/RELATORIO/MANIFESTO,
  1 folha em `sheets/` (`folha_v2_referencia.png`
  `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`, cópia
  conhecida), etapa `03_julgamento_visual` aguardando_manual, checkpoint
  `f9f38c50237c502717be16490184ed8ed8fa84e2fce535e46a5af11073cb1c0e`.
  Anterior **círculo-v29 fechada** (fonte/teto desta frente):
  DONE+RELATORIO+MANIFESTO, 1 folha em `sheets/`, checkpoint
  `c7f6b8c42625072cbd13eee00ed3817ab0e6b06ec140852ba8e70fe2f04a4c90`,
  RELATORIO `a401919964e7e6cc4c826a2dc89fb4530e7f3ad2cbe382dec8f1644b44bb328e`,
  MANIFESTO `9fc72d8c27b2c19ba640647fd8e0ae9a9030f22b17f404fe14fd3b01f12df546`.
  Não decide sozinha com unificado/pelve/v30 abertas; versão mais nova que
  fechar depois fica fora do teto v29 e exige guarda nova (fail-closed).
- **Fila Godot ocupada**: 3 processos Godot reais `--script` via `/proc`
  no snapshot da guarda (binário real, sem wrapper/self; um Godot/projeto,
  nenhum `pkill`).

Logo `base_fechada_para_re_medir=false`: sem re-medição de
arco/corda/pinça/disp/gap/`max_local`/px, sem empilhar, sem render.
Frentes vivas só como snapshot observado, nunca input hash.

## Avanço v27: `avaliar_v27` fecha 14 furos provados da v26

`avaliar_v26` real extraído por AST da fonte hash-conferida
(`6f8576a45d942b23c84c530eb3d8ea37740e7fff3b3fa972137d0b7074043b04`, sem
executar o script) para provar os furos; v27 mantém todas as regras v26
(dose só trio zD/zM/zE, OPAQUE, hide exato, círculo antes, disp domo
H16/pelve 0,0 mm, gap sem positivo, `max_local`≤0,30, flips/gap int,
perfil com casaco enquanto D2 aberta, allowlist com fronteira, identidade
distinta, `nos_lista_sha256`, folha exata da versão, cópias conhecidas,
dir == mais_nova, token acessório v26, token conhecido colado a dígitos,
medidas com piso, razão px ≤4×, vista legível v26 com `body_010` oculto +
afastado por câmera) e fecha:

- **Vista legível por câmera completa ausente do schema v26** (4 furos): a
  v26 pôs `body_010` oculto e afastado por câmera, mas barriga/umbigo
  visível, sem roupa, exceção rotulada e referência seguiam os globais da
  v24, então decidiam na v26 e bloqueiam na v27 — perfil que não mostra a
  barriga/umbigo atrás do global visível
  (`vista_perfil_barriga_umbigo_visivel=False`), perfil com roupa atrás do
  global sem-roupa (`vista_perfil_sem_roupa=False`), exceção sem rótulo no
  perfil atrás do global rotulado
  (`vista_perfil_excecao_casaco_rotulada_lucas=False`) e perfil sem
  referência nem sem-equivalente atrás do global
  (`vista_perfil_referencia="nenhuma"`). A v27 soma 8 chaves `vista_*` ao
  schema exato (visível/sem-roupa/exceção-rotulada/referência ×
  frontal/perfil); os globais seguem exigidos e o perfil normativo com
  casaco continua existindo como contexto enquanto D2 aberta, mas **não
  conta** como vista legível da barriga.
- **Acessório/roupa por token novo**: `torso_toga_001`, `torso_manto_001`,
  `torso_veste_001`, `torso_traje_001`, `torso_blazer_001`,
  `torso_colete_001`, `torso_jaleco_001`, `torso_bombacha_001`,
  `torso_sunga_001` visíveis decidiam — v27 bloqueia por token (com
  plural) em conjunto extra fail-closed. Prefixo allowlistado (`torso_`)
  para o furo ser do token, não da fronteira. Token novo colado a dígitos
  (`torso_toga001`) também fecha (união v15–v27).
- **Folha sinônimo de fossilizada/envelhecida**: `folha_fossilizada_envelhecida.png`
  decidia — v27 bloqueia substring fossilizada/fossilizado/envelhecida/
  envelhecido.
- **Folha token EN novo**: `folha_fossil_medieval.png` e
  `folha_vintage_ancient.png` decidiam — v27 bloqueia token
  `fossil`/`medieval`/`vintage`/`ancient` no basename, e o colado a
  dígitos (`folha_fossil001_medieval001.png`, continuação estrutural: a
  união de radicais da v26 não tinha os tokens novos) também fecha. Folha
  legítima com dígito (`folha_v27.png`) não bloqueia.
- **Folha versão velha exata**: `folha_v26.png` decidia na v26 (versão
  exata dela) — v27 exige token de versão exatamente `v27` sem zero à
  esquerda, quando presente (`folha_v27.png` válido provado em caso
  próprio; futura/zero-padded já bloqueavam na v26 e seguem bloqueando).

Casos 22/22: válido sem dose → `APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE`;
válido com dose do Lucas → `APTO_JULGAMENTO_LUCAS_PC_S25`; válido com
`folha_v27.png`; válido com referência V30 lado a lado nas duas câmeras;
fronteira `max_local`=0,30 preservada; base aberta/dose fora do trio/hide
`body_010` → `BLOQUEADO`; nos 14 casos de furo a v26 decide e a v27
bloqueia.

## Folhas olhadas (sem julgamento visual novo)

`folha_decisao_v9.png`
(`7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510`):
zoom/frontal legível sem roupa, umbigo fenda pequena, zM intermediária, mas
zoom perto demais não é vista afastada e frontal afastada tem `body_010`
visível; V30 base/zoom/frontal/perfil sem equivalente direto, titjob f_083
parcial (umbigo não visível — não conta p/ umbigo); perfil normativo com
casaco cobre a barriga (não é vista legível de perfil, Lucas 17:22–17:26),
perfil legível afastado só nas linhas DIAG `body_010` oculto rotuladas.
`folha_v2_referencia.png` da círculo-v29
(`b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`): zoom
perto demais, frontal afastada lisa sem círculo mas com casaco visível,
perfil com casaco cobrindo a barriga (não conta como vista legível), V30
f_080/f_083 parcial, DIAG sem `body_010` rotulado só frontal. Nenhuma das
duas satisfaz frontal+perfil afastada com `body_010` oculto **em cada
câmera** — são espelhos: na v9 falta a frontal sem casaco, no círculo
falta o perfil sem casaco; a próxima folha tem de trazer as duas câmeras
afastadas com `body_010` oculto e exceção rotulada em cada uma. Julgamento
em `out/julgamento.md`.

## Arquivos v27 (sha256 integrais pré-manifesto)

- `BRIEF.json` `d63add01c6db3dd5d224ebbbe2314c726e4ba9bfd9024d80cd52e62437de8b1f`
- `front.json` `621e832e807235cdc9c8a993b4880fe2bf9ea33c82ae43d32b6a092b93a9cfaa`
- `out/fontes.json` `51c41e30967d4219bff6efc7ab87c7c02f7d1d748e8a1e1665930b3fdbb21923`
- `out/guarda.json` `02b774e674fb2ce5a6e7b9c3a958b9d293d3587c03e828875028f6f79ba69a11`
- `receita_contrato_v27.json` `bd8c1af8d281366186820d845709acf41488e02b840afa7a36b82778a87e4180`
- `scripts/passo_fontes.py` `aa02feeff095e456154e77d11b6babbf4da0531850f6e61e6d70ad4c62820a87`
- `scripts/gerar_guarda.py` `02bf92d215895cb75f04e1cb11dbe239f7809ed25c3fa4d598d4064a37a78375`
- `scripts/finalizar_v27.py` `d23641a78531274fd80a6708f28728db0cb7103ea813621cb09fbccaba35b943`
- `out/julgamento.md` `24552f533f531e3b9e348f1c3a4f69ef540743beb78881618942db7bfcaaea88`
- `RELATORIO.md`/`MANIFESTO.json`/`metricas.json`: hashes no
  manifesto/checkpoint/DONE.

## Veredito honesto

Guarda fechada por hash e validador endurecido com vista legível **por
câmera completa** do Lucas 17:22–17:26 no schema; **nada re-medido e
nenhum avanço visual** porque unificado, pelve e círculo-v30 mais novas
não fecharam a régua estrita e a fila não está livre — re-medir sobre GLB
vivo seria empilhar e competir com as prioridades. Isto não fecha 0.1 nem
integra nada: dose zD/zM/zE, D2 e integração seguem com Lucas/PC/S25 como
portão final. Próximo passo mecânico quando unificado+pelve+círculo mais
novas fecharem (régua estrita, folha `sheets/` própria) e a fila liberar:
guarda nova atualizando o teto para as versões então mais novas (a v27 só
decide o teto v11/v16/v29), protocolo da receita v27 (trio re-medido sem
transplantar zM, folha nova exatamente em v27/sheets/ com vista legível
frontal+perfil afastada `body_010` oculto em cada câmera exceção rotulada
em cada uma, `avaliar_v27`). Limites: token legítimo novo de acessório,
sinônimo novo de folha velha e base legítima fora do snapshot bloqueiam —
preflight confere nomes/medidas reais no GLB final e revisa contra o
observado, nunca afrouxando no escuro; a declaração `vista_*` é
auto-declarada no schema e só vale com a folha olhada (render que não
mostra a parte não conta).

Aprendizado: fechar `body_010`/afastado por câmera na v26 não bastava —
os globais restantes da v24 (visível, sem roupa, rótulo, referência)
ainda mascaravam a câmera errada; vista legível só fecha quando **todos**
os atributos moram por câmera, com a exceção do casaco rotulada separada
do hide normativo.
