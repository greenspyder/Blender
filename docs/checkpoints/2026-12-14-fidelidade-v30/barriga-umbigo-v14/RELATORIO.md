# Barriga/umbigo v14 — guarda offline: unificado/pelve abertas + fila ocupada, `avaliar_v14` fecha 13 furos da v13 (Hibana 0.0.10, NÃO 0.2, dose/D2 NÃO decididas)

Scratch `~/workspace/scratch/barriga-umbigo-v14-2026-12-14/`, kit v3
(`gerar_frente_v3.py --raiz ~/workspace/scratch --validar --estrito` ok no
nascimento e após editar etapas reais; plan/run, manual só após olhar),
biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14` (sem
cópia/fork), `nice -n 10`. Sem integração/commit/push; nenhum GLB vivo
empilhado; **nenhum render novo** (folhas existentes olhadas; nenhum Godot
lançado por esta frente — prioridades perna/braços/mãos/rosto não disputadas).
Peito H16 perfeito não iterado, bico tL fora, vestido ok.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Base v13 reconferida (hash integral)

RELATORIO `de7aace0fc1393408dae10a0993d2d3e934ddeff04b084421495b4e04481aa49`,
MANIFESTO `4ffb688723a409efe84e64022b50697ad6d64740676bd828a5fecc6be21de4bc`,
checkpoint `14b3e0d9addf30242a119d1ab33e08f11aac492e944c3becc7416d6218871a79`,
contrato `11cddd2ae2d5e3b1bd3b6e36f92e19b4a2f9e14ba9e47c3b77db44deb54e934f`,
guarda `182292f9b1f2a55f9f093f3ea72045acc6d149e254f8881946eef8f2fe59f9a3`;
casos v13 15/15 herdados. zM referência (não transplantar): déficit de corda
1,3 mm, pinça +0,6 mm, OPAQUE candidato, `max_local` materiais ≤0,0045.

## Guarda (snapshot único, sem polling — `out/guarda.json`)

Condição de re-medição **não cumprida**, logo offline sem competir:

- **corpo-unificado-v11 aberta** (mais nova observada): sem DONE/RELATORIO,
  0 folhas em `sheets/`, etapa `03_render` running, checkpoint
  `7ea82e55c806455c913cc383762e4813d39c8ea95904ab07060064f24e564bc6`, receita
  `5f18e83c06c7ed65ffb1ff3d78b8f03a9d292b3ccd7addf8d4e359079151c1a6`.
- **pelve-v15 aberta** (mais nova observada): sem DONE/RELATORIO, 0 folhas em
  `sheets/` (5 folhas em `out/` são herdadas da v14 e não fecham), etapa
  `02_render_v15` running, checkpoint
  `9c62d426bba36c12272fbb7e0458021edea539812362d04afd56bf9cc70562d8`.
  Pelve-v14 (DONE+RELATORIO, folhas em `out/`, checkpoint
  `d7ba3d88e7567a14624e320631ed7d4bcd32027aff1b951e87a6de14bfcbf5a6`) segue
  referência anterior, não base nova.
- **círculo-v17 fechada** (nova desde a v13; checkpoint
  `257d6920069f78fd2df53dafe08ff28dbd54f65a6b2069bd419173c3688027f3`, folha em
  `sheets/`); lições dela (allowlist, lista de nós, folha exata) aplicadas aqui.
- **Fila Godot ocupada**: 4 processos Godot reais `--script` no snapshot da
  guarda (contagem varia com as frentes vivas; nunca livre neste ciclo).

Logo `base_fechada_para_re_medir=false`: sem re-medição de
arco/corda/pinça/disp/gap/`max_local`/px, sem empilhar, sem render. Frentes
vivas só como snapshot observado, nunca input hash.

## Avanço v14: `avaliar_v14` fecha 13 furos provados da v13

`avaliar_v13` real extraído por AST da fonte hash-conferida
(`23afedde3489e752490462be499387dc1f21b12cf84b542ee212f3a890c946ea`, sem
executar o script) para provar os furos; v14 mantém todas as regras v13
(dose só trio zD/zM/zE, OPAQUE, hide exato `dress_001*`/`panties_001*` nunca
`body_010*` DIAG rotulado, círculo antes, arco completo sem bool, disp domo
H16/pelve 0,0 mm, gap sem positivo, `max_local`≤0,30, flips/gap int, perfil
com casaco enquanto D2 aberta, identidade checkpoints/GLB/folha por sha,
cópias conhecidas) e fecha:

- **Denylist de roupa/genérico/segundo corpo**: `outfit_001` (sinônimo fora
  dos tokens), `mesh_002` (genérico, pode ser roupa sem nome), `body_011` e
  `body_010.001` (segundo/duplicado) visíveis decidiam — v14: allowlist de
  hastes não-roupa conhecidas para todo nó visível (desconhecido bloqueia,
  fail-closed p/ preflight revisar contra os nomes reais observados, nunca
  afrouxando no escuro) + exatamente um `body_010` canônico.
- **Lista de nós solta**: `nos_glb_sha256` amarrava o GLB, mas a lista podia
  ser subset limpa omitindo nó real — v14 exige `nos_lista_sha256` == sha256
  da serialização canônica da lista declarada (registro da extração).
- **Folha velha/futura/referência**: folha `v>=13` sem teto aceitava folha
  da v13, futura v99 e `folha_v2_referencia.png` renomeada — v14 exige
  exatamente `barriga-umbigo-v14-2026-12-14/sheets/` e basename fora dos
  nomes de referência conhecidos.
- **Identidade cruzada**: `base_glb == candidato` (sem patch/base nova) e
  `folha_arquivo == glb` decidiam — v14 bloqueia base==candidato e folha
  igual a GLB/base/checkpoints.
- **Medida sem sinal/presença**: `px_umbigo=0`, arco `z_centro` negativo e
  mínimo/deficit/pinça negativos (sinal invertido) decidiam — v14 exige
  px>0, arco>0 e mínimo/deficit/pinça ≥0.

Casos 19/19: válido sem dose → `APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE`; válido
com dose do Lucas → `APTO_JULGAMENTO_LUCAS_PC_S25`; fronteira
`max_local`=0,30 preservada; base aberta/dose fora do trio/hide `body_010` →
`BLOQUEADO`; nos 13 casos de furo a v13 decide e a v14 bloqueia.

## Folhas olhadas (sem julgamento visual novo)

`folha_decisao_v9.png`
(`7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510`): zM
intermediária, umbigo fenda pequena, sem círculo nesta base; V30 base/zoom/
perfil sem equivalente direto, titjob f_083 parcial. `folha_v2_referencia.png`
da círculo-v17
(`b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`): zoom
liso no candidato unificado v11, DIAG rotulado. Julgamento em
`out/julgamento.md`.

## Arquivos v14 (sha256 integrais pré-manifesto)

- `BRIEF.json` `913b4911d92f65ef95791721c168c3c7d597cba8ac60b38b202e65de5eb6b086`
- `front.json` `20ed58579120491fdada463b8d46e9e431b02bdfe1a391d9a48f4f99f0b3c9bf`
- `out/fontes.json` `58b352332222e00700ae167d12163bdb05af364bc3c6ae1f41a57e106fc7aaf0`
- `out/guarda.json` `87bd3d4bd84ba64a55fee83c86f6274fec0ade40b122ded7ead944b86e1769ef`
- `receita_contrato_v14.json` `5edefac55f123e3e2953798b685657f7c8dc2b970e3b24f2ab3a1b3de12a0a5c`
- `scripts/passo_fontes.py` `62197b67e9ccc5167449355aff40347263b75d635e84688913314d4ff61bc5fc`
- `scripts/gerar_guarda.py` `85f28c8e5ecf77c47cea04e98fb5e92badde1a218622c8371aabe2ffbe227434`
- `scripts/finalizar_v14.py` `e03d59fb7f681fabe31f1fb1ab9320d5af51fbec6b7860b9be7d0a1d3ea2cb45`
- `out/julgamento.md` `c6fd42599940c869501f79d22c8d6f3f6046ccd261321c6f8901ef6ae2c20f18`
- `RELATORIO.md`/`MANIFESTO.json`/`metricas.json`: hashes no
  manifesto/checkpoint/DONE.

## Veredito honesto

Guarda fechada por hash e validador endurecido; **nada re-medido** porque
unificado+pelve não fecharam versões novas com hash+folha e a fila não está
livre — re-medir sobre GLB vivo seria empilhar e competir com as prioridades.
Isto não fecha 0.1 nem integra nada: dose, D2 e integração seguem com
Lucas/PC/S25 como portão final. Próximo passo mecânico quando
unificado+pelve fecharem e a fila liberar: protocolo da receita v14 (trio
re-medido, folha nova exatamente em v14/sheets/, `avaliar_v14`). Limite da
allowlist: nó legítimo fora das hastes (osso com nome próprio, acessório
exótico) bloqueia — preflight confere os nomes reais no GLB final e revisa a
allowlist contra o observado.

Aprendizado: denylist de nomes nunca fecha "sem roupa" (lição círculo-v17) —
só allowlist do visível + lista amarrada por hash fecha; e medida finita sem
sinal/presença (px0, arco negativo) é número, não prova.
