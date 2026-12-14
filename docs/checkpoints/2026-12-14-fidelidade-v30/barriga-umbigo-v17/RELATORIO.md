# Barriga/umbigo v17 — guarda offline: unificado aberta + pelve sem folha `sheets/` + fila ocupada, `avaliar_v17` fecha 13 furos da v16 (Hibana 0.0.10, NÃO 0.2, dose/D2 NÃO decididas)

Scratch `~/workspace/scratch/barriga-umbigo-v17-2026-12-14/`, kit v3
(`gerar_frente_v3.py --nome barriga-umbigo-v17-2026-12-14 --tipo corpo
--raiz ~/workspace/scratch --destino .../barriga-umbigo-v17-2026-12-14`,
`--validar --estrito` ok no nascimento e após editar etapas reais; plan/run,
manual só após olhar), biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14` (sem
cópia/fork), `nice -n 10`. **Scratch apenas, não integrado, sem
commit/push; nenhum GLB vivo empilhado; nenhum render novo** (folhas
existentes olhadas; nenhum Godot lançado por esta frente — prioridades
perna titjob/braços/mãos/rosto/círculo/nádegas domo não disputadas).
**Sem avanço visual nesta frente** — avanço é de guarda.
Peito H16 perfeito/fechado (2026-12-14 13:08) não iterado, disp0 preservado
no contrato; bico/cap tL rejeitado (13:29), pré-tL preservado; vestido ok.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Hide normativo somente `dress_001*` + `panties_001*`; nunca `body_010*`
normativo (DIAG separado/rotulado nas folhas olhadas).

## Base v16 reconferida (hash integral, relida antes de reutilizar)

RELATORIO `0ec4d27a93b50f003d8d84a45a2af93bca1c41f09e584378d94cac5a48b60425`,
MANIFESTO `be6ba1bb8d5465b07b442ab39b8949022590765ea95da879f0a763a11afd75b5`,
checkpoint `55a0b60aee7d938d7c7ef0677d0e14cb38a2a0de574366c2b269b8a36f77aa69`,
DONE `c69667e93803dd0b5bb968b7810eb216999ee61b62f0c185043e9b07d9b55a48`,
receita `69ecb360579e445f086b539f17d070d625a0ea866bc03141f7f7cbd7f324e978`,
guarda `c2d9b38a7474c6230a42e62dd3ef5985d70371bfe7ab3d914e249900c5a4a818`,
métricas `74964145dc411fabbed0bc4d4f650a3d83ef4de5177f00e383617ba06b2747e5`;
casos v16 23/23 herdados. zM referência (não transplantar sem re-medição):
déficit de corda 1,3 mm, pinça +0,6 mm, OPAQUE candidato, `max_local`
materiais ≤0,0045.

## Guarda (snapshot único, sem polling — `out/guarda.json`)

Condição de re-medição **não cumprida**, logo offline sem competir:

- **corpo-unificado-v11 aberta** (mais nova observada): sem
  DONE/RELATORIO/MANIFESTO, 0 folhas em `sheets/`, etapa `03_render`
  running, checkpoint
  `7ea82e55c806455c913cc383762e4813d39c8ea95904ab07060064f24e564bc6`,
  receita `5f18e83c06c7ed65ffb1ff3d78b8f03a9d292b3ccd7addf8d4e359079151c1a6`.
- **pelve-v15 não fecha a régua estrita** (mais nova observada):
  DONE+RELATORIO+MANIFESTO presentes, mas 0 folhas em `sheets/`
  (10 folhas em `out/` não fecham), checkpoint
  `2f8f57761467600a616f9c55655883a0dc3712f0c918c4fb06414d16abe7404e`.
  Pelve-v14 segue referência anterior, também sem folha `sheets/`.
- **círculo-v19 fechada** (mais nova; no snapshot inicial desta frente ainda
  estava aberta sem DONE/RELATORIO/MANIFESTO/checkpoint, fechou antes do
  snapshot da guarda): DONE+RELATORIO+MANIFESTO, 1 folha em `sheets/`
  (mesmo sha da referência v18, cópia conhecida), checkpoint
  `899e27780c684a9276b2da7b4fed9e5814c204e62b2b9320fbb3aac19d834503`.
  A v18 fechada (checkpoint
  `4953d6833d05afd371286956c567d769efbeb9a9ef46948df765a4d399dbbf35`) não é
  mais a mais nova e não decide sozinha.
- **Fila Godot ocupada**: 6 processos Godot reais `--script` via `/proc`
  no snapshot da guarda (binário real, sem wrapper/self; um Godot/projeto,
  nenhum `pkill`).

Logo `base_fechada_para_re_medir=false`: sem re-medição de
arco/corda/pinça/disp/gap/`max_local`/px, sem empilhar, sem render.
Frentes vivas só como snapshot observado, nunca input hash.

## Avanço v17: `avaliar_v17` fecha 13 furos provados da v16

`avaliar_v16` real extraído por AST da fonte hash-conferida
(`a4ceba8f182def3fa5a908583426cd55bb5caf15f28e9dc10c33cfd0861b445a`, sem
executar o script) para provar os furos; v17 mantém todas as regras v16
(dose só trio zD/zM/zE, OPAQUE, hide exato, círculo antes, disp domo
H16/pelve 0,0 mm, gap sem positivo, `max_local`≤0,30, flips/gap int,
perfil com casaco enquanto D2 aberta, allowlist com fronteira, identidade
distinta, `nos_lista_sha256`, folha exata da versão, cópias conhecidas,
dir == mais_nova, token acessório v16, medidas com piso) e fecha:

- **Dir+mais_nova ambos inventados decidiam**: declarar
  `unificado_dir` **e** `unificado_dir_mais_nova_snapshot` ambos v99 (idem
  pelve/círculo) passava — a v16 só comparava os dois campos entre si e com
  a mínima, sem teto do snapshot; e círculo-v18 velha (ambos os campos)
  passava depois da v19 nascer. v17 exige versão **exata** do snapshot
  (unificado v11, pelve v15, círculo **v19**); base nova legítima fora do
  snapshot bloqueia nesta versão e exige guarda nova que atualize o teto
  (fail-closed, nunca afrouxar no escuro).
- **Acessório/roupa por token novo**: `neck_necklace_001`, `head_veil_001`,
  `arm_armband_001`, `torso_bodysuit_001`, `hip_briefs_001`,
  `hair_hairpin_001` visíveis decidiam — v17 bloqueia por token (com
  plural) em conjunto extra fail-closed.
- **Dígito-fronteira com separador**: `hair_2net_001` e `hair-2net_001`
  reusavam separador+dígito como fronteira — v17 bloqueia token
  `\d+[a-z]…` (legítimo `hair_001`/`hair001` preservado).
- **Folha token colado/dígito e versão velha**: `folha_referencia2.png`,
  `folha_old2_copia2.png`, `folhaReferencia.png` (camel colado),
  `folha_v15.png` e `folha_v9.png` em `v17/sheets/` decidiam — v17 bloqueia
  substring referencia/reference/decisao/copia/copy/old/antiga/legacy/
  backup/herdada no basename e qualquer token de versão `v<17`.
- **Px razão absurda**: base 50 px × titjob 20000 px decidia (ambos dentro
  de [50,20000]) — v17: razão base/titjob ≤4× (mesma folha, enquadramentos
  comparáveis; piso generoso de sanidade, não dose).

Casos 19/19: válido sem dose → `APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE`;
válido com dose do Lucas → `APTO_JULGAMENTO_LUCAS_PC_S25`; fronteira
`max_local`=0,30 preservada; base aberta/dose fora do trio/hide
`body_010` → `BLOQUEADO`; nos 13 casos de furo a v16 decide e a v17 bloqueia.

## Folhas olhadas (sem julgamento visual novo)

`folha_decisao_v9.png`
(`7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510`): zM
intermediária, umbigo fenda pequena; V30 base/zoom/perfil sem equivalente
direto, titjob f_083 parcial. `folha_v2_referencia.png` da círculo-v18
(`b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`): zoom
liso no candidato unificado v11, DIAG rotulado; mesma folha na v19 é cópia
conhecida. Julgamento em `out/julgamento.md`.

## Arquivos v17 (sha256 integrais pré-manifesto)

- `BRIEF.json` `5afd6ef749a31f7602dbd5c37a96e6f9b22ed71a87db8d6cbd97daf2b276089f`
- `front.json` `019b5205c7b51f80630a1e671ae5ba44da29c10077fff5c3954409b7ad4047f1`
- `out/fontes.json` `a48523c5dcf323e1889b99d8dcc52a8ecac172108f47e7ef1280460c66d41fab`
- `out/guarda.json` `d5e5dbbd5318ca005883a66c0d44dd072f733375c4a17c427e80c3189aaf4ba5`
- `receita_contrato_v17.json` `2088b6fd9b1d7f4128cbbbb8bd837c327cbfd191c5648ca916584bd6697f694f`
- `scripts/passo_fontes.py` `5222a26b24bc0921766836a804e8de1bb867788dba1667281bd2f8d9372a4137`
- `scripts/gerar_guarda.py` `31a395f8291ce41f7e4ca936744488059a5e3b187bd86ec494e02deeb631ec7f`
- `scripts/finalizar_v17.py` `50fde2f17dd259cc8ad3e72480504e9c6a1cd1614f6ca58906e6a9ea2b7700bf`
- `out/julgamento.md` `efee5adb8c45542d24419f97313816698a4d75e3834b47ff2894289a4fac45a3`
- `RELATORIO.md`/`MANIFESTO.json`/`metricas.json`: hashes no
  manifesto/checkpoint/DONE.

## Veredito honesto

Guarda fechada por hash e validador endurecido; **nada re-medido e nenhum
avanço visual** porque unificado não fechou, pelve não tem folha própria em
`sheets/` e a fila não está livre — re-medir sobre GLB vivo seria empilhar e
competir com as prioridades. Isto não fecha 0.1 nem integra nada: dose
zD/zM/zE, D2 e integração seguem com Lucas/PC/S25 como portão final.
Próximo passo mecânico quando unificado+pelve+círculo mais novas fecharem
(régua estrita, folha `sheets/` própria) e a fila liberar: protocolo da
receita v17 (dirs == versões exatas do snapshot da re-medição — guarda nova
se a base andar, trio re-medido sem transplantar zM, folha nova exatamente
em v17/sheets/, `avaliar_v17`). Limites: token legítimo novo de acessório,
razão px real >4× e base legítima fora do snapshot bloqueiam — preflight
confere nomes/medidas reais no GLB final e revisa contra o observado, nunca
afrouxando no escuro.

Aprendizado: comparar dois campos auto-declarados entre si não amarra nada
ao mundo — sem teto do snapshot, `dir == mais_nova == v99` inventado decide;
a amarra é a versão exata observada, e base que anda pede guarda nova.
