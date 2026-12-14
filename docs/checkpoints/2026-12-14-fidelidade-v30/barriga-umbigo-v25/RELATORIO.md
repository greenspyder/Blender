# Barriga/umbigo v25 — guarda offline: teto sobe p/ círculo-v27 fechada, unificado/pelve abertas + círculo-v28 aberta fora do teto + fila ocupada, `avaliar_v25` fecha 14 furos da v24 incl. `body_010` oculto + afastado Lucas 17:22–17:26 (Hibana 0.0.10, NÃO 0.2, dose/D2 NÃO decididas)

Scratch `~/workspace/scratch/barriga-umbigo-v25-2026-12-14/`, kit v3
(`gerar_frente_v3.py --nome barriga-umbigo-v25-2026-12-14 --tipo corpo
--raiz ~/workspace/scratch --destino .../barriga-umbigo-v25-2026-12-14`,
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

## Base v24 reconferida (hash integral, relida antes de reutilizar)

RELATORIO `751456bcdd622042230785a109d6d56b7be6ae1c3ee9d1768c2a67c2918c9e29`,
MANIFESTO `7b6126ea2c9ce75d14afe85d53bfcc9b2a2f8f898beb378e86aa9bdc0acec6bb`
(11/11), checkpoint `37e87e5bf8b94aef0c30b202ddea5bcfe330596d7ec951663cbe43415bd0cd30`,
DONE arquivo `4b39dd222b0ac8deaf8045a362887d9f31859bb1113d6970b58b4c8af8ed6596`,
receita `3dfbd639939101def00515a6ac7eb71f4c1b614e1ea335c78f2a5b892cad056c`,
guarda `512dab10d2f8357a78c860b4f5b801f642bd71ddcdd3e7b3cf1dc03c4e537979`,
métricas `797445cead1aedefefc38fd287335815e59b0b95be248b6047138daff86d01c0`,
`gerar_guarda.py` `0148ab2d79c016084f462ca9454436d3dbbaeecf500d718791483f0ef8cc7f90`;
casos v24 23/23 herdados. zM referência (não transplantar sem re-medição):
déficit de corda 1,3 mm, pinça +0,6 mm, OPAQUE candidato, `max_local`
materiais ≤0,0045.

## Guarda (snapshot único, sem polling — `out/guarda.json`)

Condição de re-medição **não cumprida**, logo offline sem competir. Teto do
`avaliar_v25` atualizado só para as versões fechadas no snapshot único:
**v11/v16/v27** (círculo-v26 e v27 fecharam a régua estrita desde a guarda
v24; a mais nova fechada no snapshot era a v27); versão viva não é
perseguida nem há re-snapshot.

- **corpo-unificado-v11 aberta** (mais nova observada): sem
  DONE/RELATORIO/MANIFESTO, 0 folhas em `sheets/`, etapa `03_render`
  running, checkpoint
  `7ea82e55c806455c913cc383762e4813d39c8ea95904ab07060064f24e564bc6`.
- **pelve-v16 aberta** (mais nova observada): sem DONE/RELATORIO/MANIFESTO,
  0 folhas em `sheets/`, etapa `03_audit_folha_v16` running, checkpoint
  `f4e207ec13bf5005c0d5f114b594527db324e8958ab16b767acbdf026bcc2195`.
- **círculo-v27 fechada** (fonte/teto desta frente): DONE+RELATORIO+MANIFESTO,
  1 folha em `sheets/` (`folha_v2_referencia.png`
  `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`, cópia
  conhecida), checkpoint
  `015b85c7b8ef9566b8b5ded05ee1c848fd89b86343dc18f2749cc3639563ef3f`,
  RELATORIO `cc8c7431509bde89c63688676c4470d0d19e626e4c9836a29ca5275a5ffc8919`,
  MANIFESTO `bf4e5ec7346066df57b040c0b9d7f7e39a6623e5440db3bd11ae9d7460d15472`.
  **círculo-v28 já era a mais nova no snapshot único da guarda e está
  aberta** (sem DONE/RELATORIO/MANIFESTO, 1 folha cópia conhecida em
  `sheets/`) — fora do teto v27 bloqueia nesta versão (fail-closed) e exige
  guarda nova que atualize o teto quando fechar; não decide sozinha com
  unificado/pelve abertas.
- **Fila Godot ocupada**: 2 processos Godot reais `--script` via `/proc`
  no snapshot da guarda (binário real, sem wrapper/self; um Godot/projeto,
  nenhum `pkill`; despacho registrava fila 5 na guarda v24).

Logo `base_fechada_para_re_medir=false`: sem re-medição de
arco/corda/pinça/disp/gap/`max_local`/px, sem empilhar, sem render.
Frentes vivas só como snapshot observado, nunca input hash.

## Avanço v25: `avaliar_v25` fecha 14 furos provados da v24

`avaliar_v24` real extraído por AST da fonte hash-conferida
(`0148ab2d79c016084f462ca9454436d3dbbaeecf500d718791483f0ef8cc7f90`, sem
executar o script) para provar os furos; v25 mantém todas as regras v24
(dose só trio zD/zM/zE, OPAQUE, hide exato, círculo antes, disp domo
H16/pelve 0,0 mm, gap sem positivo, `max_local`≤0,30, flips/gap int,
perfil com casaco enquanto D2 aberta, allowlist com fronteira, identidade
distinta, `nos_lista_sha256`, folha exata da versão, cópias conhecidas,
dir == mais_nova, token acessório v24, token conhecido colado a dígitos,
medidas com piso, razão px ≤4×, vista legível v24) e fecha:

- **`body_010` oculto + afastado ausentes do schema v24** (2 furos): a v24
  exigia casaco oculto **ou** afastado da barriga e não tinha campo de
  enquadramento, então decidiam na v24 e bloqueiam na v25 — `body_010`
  visível na vista (`vista_body010_oculto=False`, casaco só afastado do
  centro não é sem roupa de verdade) e câmera perto demais
  (`vista_enquadramento_afastado=False`, zoom/crop que não mostra a parte
  legível afastada). A v25 soma 2 chaves `vista_*` ao schema exato
  (`vista_body010_oculto`, `vista_enquadramento_afastado`); o perfil
  normativo com casaco continua existindo como contexto enquanto D2 aberta,
  mas **não conta** como vista legível da barriga.
- **Acessório/roupa por token novo**: `torso_huipil_001`,
  `torso_rebozo_001`, `torso_choli_001`, `torso_odhni_001`,
  `torso_drysuit_001`, `torso_wetsuit_001`, `torso_coveralls_001`,
  `torso_burkini_001`, `torso_rashguard_001` visíveis decidiam — v25
  bloqueia por token (com plural) em conjunto extra fail-closed
  (`bathrobe`/`dungarees`/`dressinggown` incluídos sem caso próprio;
  provado no caminho que já bloqueavam na v24, por isso não viraram caso de
  furo). Prefixo allowlistado (`torso_`) para o furo ser do token, não da
  fronteira. Token novo colado a dígitos (`torso_huipil001`) também fecha
  (união v15–v25).
- **Folha sinônimo de ultrapassada/caduca**: `folha_ultrapassada_caduca.png`
  e `folha_caducada_ultrapassado.png` em `v25/sheets/` decidiam — v25
  bloqueia substring ultrapassada/ultrapassado/caduca/caducada/caduco/
  caducado.
- **Folha token EN novo**: `folha_obsolete_archaic.png` e
  `folha_trashed_scrapped.png` decidiam — v25 bloqueia token
  `obsolete`/`archaic`/`trashed`/`junked`/`scrapped` no basename
  (`discarded` incluído sem caso próprio; provado que já bloqueava na
  v24), e o colado a dígitos (`folha_obsolete001_archaic001.png`,
  continuação estrutural: a união de radicais da v24 não tinha os tokens
  novos) também fecha. Folha legítima com dígito (`folha_v25.png`) não
  bloqueia.
- **Folha versão velha exata**: `folha_v24.png` decidia na v24 (versão
  exata dela) — v25 exige token de versão exatamente `v25` sem zero à
  esquerda, quando presente (`folha_v25.png` válido provado em caso
  próprio; futura/zero-padded já bloqueavam na v24 e seguem bloqueando).

Casos 22/22: válido sem dose → `APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE`;
válido com dose do Lucas → `APTO_JULGAMENTO_LUCAS_PC_S25`; válido com
`folha_v25.png`; válido com referência V30 lado a lado; fronteira
`max_local`=0,30 preservada; base aberta/dose fora do trio/hide
`body_010` → `BLOQUEADO`; nos 14 casos de furo a v24 decide e a v25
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
`folha_v2_referencia.png` da círculo-v27
(`b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`): zoom
perto demais, frontal afastada lisa sem círculo mas com casaco visível,
perfil com casaco cobrindo a barriga (não conta como vista legível), V30
f_080/f_083 parcial, DIAG sem `body_010` rotulado só frontal. Nenhuma das
duas satisfaz frontal+perfil afastada com `body_010` oculto — a próxima
folha tem de trazer as duas câmeras afastadas com `body_010` oculto e
exceção rotulada. Julgamento em `out/julgamento.md`.

## Arquivos v25 (sha256 integrais pré-manifesto)

- `BRIEF.json` `88a983151ea858fb3421f7ef364112b38a2c732d056a190d4d0302587d5553de`
- `front.json` `5dbdc3c77560e1e5a5996294d055c43ca7f98b2b2112b92011e3b7653e7ac159`
- `out/fontes.json` `14571eb9eae778d928a601065879e75126ea95beee414dc14c506c368a9d68ea`
- `out/guarda.json` `8144a3e324f2801295bcfc8f360794ee22dd4c5badfe38e65cd904890f541d1c`
- `receita_contrato_v25.json` `ff489c9c0ef079fb2aa03c68ebf27a1c50486d085dca4a3dadb9ca7a4ab8bee1`
- `scripts/passo_fontes.py` `4c3b73b873ad09836be7511fb89a300b7394fe780250eb99167602345fc231aa`
- `scripts/gerar_guarda.py` `6de785aa009d0e2631db361e0ba667570406bd451937e0722af2f42898cb08de`
- `scripts/finalizar_v25.py` `3bc48e1c55858b96a351ceeaee00fd721bbe4a9c1bf389645e745fc259b50660`
- `out/julgamento.md` `9217c1b4078ec7f89bfda75a5cb62db53f7da0d9dd3df9d9a0e52ce104a5e50a`
- `RELATORIO.md`/`MANIFESTO.json`/`metricas.json`: hashes no
  manifesto/checkpoint/DONE.

## Veredito honesto

Guarda fechada por hash e validador endurecido com `body_010` oculto +
enquadramento afastado do Lucas 17:22–17:26 no schema; **nada re-medido e
nenhum avanço visual** porque unificado e pelve mais novas não fecharam a
régua estrita, a círculo mais nova (v28) está aberta fora do teto v27 e a
fila não está livre — re-medir sobre GLB vivo seria empilhar e competir com
as prioridades. Isto não fecha 0.1 nem integra nada: dose zD/zM/zE, D2 e
integração seguem com Lucas/PC/S25 como portão final. Próximo passo
mecânico quando unificado+pelve+círculo mais novas fecharem (régua
estrita, folha `sheets/` própria) e a fila liberar: guarda nova
atualizando o teto para as versões então mais novas (a v25 só decide o
teto v11/v16/v27), protocolo da receita v25 (trio re-medido sem
transplantar zM, folha nova exatamente em v25/sheets/ com vista legível
frontal+perfil afastada `body_010` oculto exceção rotulada, `avaliar_v25`).
Limites: token legítimo novo de acessório, sinônimo novo de folha velha e
base legítima fora do snapshot bloqueiam — preflight confere
nomes/medidas reais no GLB final e revisa contra o observado, nunca
afrouxando no escuro; a declaração `vista_*` é auto-declarada no schema e
só vale com a folha olhada (render que não mostra a parte não conta).

Aprendizado: "casaco afastado do centro" e zoom perto passavam como vista
legível na v24 — sem campo de `body_010` oculto nem de afastado no schema,
a correção 17:22–17:26 não tinha onde morar; a v25 põe os dois nas chaves
exatas, com a exceção do casaco rotulada separada do hide normativo.
