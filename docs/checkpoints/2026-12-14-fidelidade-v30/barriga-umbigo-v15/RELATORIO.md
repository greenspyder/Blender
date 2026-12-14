# Barriga/umbigo v15 — guarda offline: unificado/pelve abertas + fila ocupada, `avaliar_v15` fecha 14 furos da v14 (Hibana 0.0.10, NÃO 0.2, dose/D2 NÃO decididas)

Scratch `~/workspace/scratch/barriga-umbigo-v15-2026-12-14/`, kit v3
(`gerar_frente_v3.py --nome barriga-umbigo-v15-2026-12-14 --tipo corpo
--raiz ~/workspace/scratch`, `--validar --estrito` ok no nascimento e após
editar etapas reais; plan/run, manual só após olhar), biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14` (sem
cópia/fork), `nice -n 10`. **Scratch apenas, não integrado, sem
commit/push; nenhum GLB vivo empilhado; nenhum render novo** (folhas
existentes olhadas; nenhum Godot lançado por esta frente — prioridades
perna titjob/braços/mãos/rosto/círculo não disputadas; nádegas domo/entradas
são frente própria). **Sem avanço visual nesta frente** — avanço é de guarda.
Peito H16 perfeito/fechado (2026-12-14 13:08) não iterado, disp0 preservado
no contrato; bico/cap tL rejeitado (13:29), pré-tL preservado; vestido ok.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Hide normativo somente `dress_001*` + `panties_001*`; nunca `body_010*`
normativo (DIAG separado/rotulado nas folhas olhadas).

## Base v14 reconferida (hash integral, relida antes de reutilizar)

RELATORIO `0c8f80fc655ee4dfc64519d6b0035d4aab762ba3adc057e49f39c842cb4ad05e`,
MANIFESTO `3d8c29659adb7bf45c5dfef02b119ed7509f7ecf591ef850f878a7be768a56e4`,
checkpoint `3c428d44a0d57b67b7cd7d3a18afaf2115f143ac8ac8135fd92a390433bfa104`,
receita `5edefac55f123e3e2953798b685657f7c8dc2b970e3b24f2ab3a1b3de12a0a5c`,
guarda `87bd3d4bd84ba64a55fee83c86f6274fec0ade40b122ded7ead944b86e1769ef`,
métricas `51c8af9918b15ff73b3c171b204a97d106ba9d51551cbe9067b15c74f3143305`;
casos v14 19/19 herdados. zM referência (não transplantar sem re-medição):
déficit de corda 1,3 mm, pinça +0,6 mm, OPAQUE candidato, `max_local`
materiais ≤0,0045.

## Guarda (snapshot único, sem polling — `out/guarda.json`)

Condição de re-medição **não cumprida**, logo offline sem competir:

- **corpo-unificado-v11 aberta** (mais nova observada): sem
  DONE/RELATORIO/MANIFESTO, 0 folhas em `sheets/`, etapa `03_render`
  running, checkpoint
  `7ea82e55c806455c913cc383762e4813d39c8ea95904ab07060064f24e564bc6`,
  receita `5f18e83c06c7ed65ffb1ff3d78b8f03a9d292b3ccd7addf8d4e359079151c1a6`.
- **pelve-v15 aberta** (mais nova observada): sem DONE/RELATORIO/MANIFESTO,
  0 folhas em `sheets/` (5 folhas em `out/` não fecham), etapa
  `03_audit_folha_v15` running (avançou desde a v14), checkpoint
  `2b1e37bd1c8e09f905e7412fac5005678f683c5a1b6652194b755f497d79394f`.
  Pelve-v14 (DONE+RELATORIO+MANIFESTO, folhas só em `out/`, checkpoint
  `d7ba3d88e7567a14624e320631ed7d4bcd32027aff1b951e87a6de14bfcbf5a6`) segue
  referência anterior, não base nova — pela régua estrita
  DONE/RELATORIO/MANIFESTO/folha própria ela também não conta fechada.
- **círculo-v17 fechada** (mais nova; checkpoint
  `257d6920069f78fd2df53dafe08ff28dbd54f65a6b2069bd419173c3688027f3`,
  folha própria em `sheets/`).
- **Fila Godot ocupada**: 4 processos Godot reais `--script` via `/proc`
  no snapshot da guarda (binário real, sem wrapper/self; um Godot/projeto,
  nenhum `pkill`).

Logo `base_fechada_para_re_medir=false`: sem re-medição de
arco/corda/pinça/disp/gap/`max_local`/px, sem empilhar, sem render.
Frentes vivas só como snapshot observado, nunca input hash.

## Avanço v15: `avaliar_v15` fecha 14 furos provados da v14

`avaliar_v14` real extraído por AST da fonte hash-conferida
(`85f28c8e5ecf77c47cea04e98fb5e92badde1a218622c8371aabe2ffbe227434`, sem
executar o script) para provar os furos; v15 mantém todas as regras v14
(dose só trio zD/zM/zE, OPAQUE, hide exato, círculo antes, disp domo
H16/pelve 0,0 mm, gap sem positivo, `max_local`≤0,30, flips/gap int,
perfil com casaco enquanto D2 aberta, allowlist, `nos_lista_sha256`,
folha exata da versão, cópias conhecidas) e fecha:

- **Prefixo allowlist sem fronteira**: `breastplate_001` (armadura via
  `breast`), `hairnet_001`, `hipster_001`, `necklace_001` visíveis
  decidiam — v15 exige fronteira após a haste (fim/`_`/`.`/`-`/dígito ou
  haste terminada em `_`) + token de acessório/roupa bloqueia
  (`torso_wrap_001` também decidia e agora bloqueia).
- **Folha de referência disfarçada**: `Folha_v2_referencia.png` (caixa),
  `folha_v2_referencia_old.png` (sufixo) e `.folha.png` (oculta) em
  `v15/sheets/` decidiam — v15 exige basename visível começando
  alfanumérico e sem stem de referência em caixa baixa.
- **Identidade `nos_lista` cruzada**: folha com sha == `nos_lista_sha256`
  e checkpoint == `nos_lista_sha256` decidiam — v15 exige GLB/base/
  checkpoints/folha/`nos_lista` todos distintos (igualdades legítimas
  `nos_glb==glb` e folha arquivo==declarada preservadas).
- **Medida zero/absurda/inconsistente**: mínimo/deficit/pinça 0 com
  `max_local=0` (nada aplicado), arco 10000 mm/px 999999/gap −9999 mm e
  mínimo 10 mm > max(arco) 3 mm decidiam — v15: arco em (0,30] mm,
  mínimo/deficit/pinça em (0,30] e mínimo≤max(arco), px em [1,20000],
  gap em [−10,0], `max_local` em (0,0,30] (tetos generosos de sanidade,
  fail-closed p/ preflight, não dose).
- **Base sem vínculo dir/versão**: checkpoint de referência antiga
  passava como base nova (schema sem dir) — v15 exige
  `unificado_dir`/`pelve_dir`/`circulo_dir` no padrão com versão mínima
  do snapshot (v11/v15/v17); dirs v10/v14/v16 bloqueiam.

Casos 20/20: válido sem dose → `APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE`;
válido com dose do Lucas → `APTO_JULGAMENTO_LUCAS_PC_S25`; fronteira
`max_local`=0,30 preservada; base aberta/dose fora do trio/hide
`body_010` → `BLOQUEADO`; nos 14 casos de furo a v14 decide e a v15 bloqueia.

## Folhas olhadas (sem julgamento visual novo)

`folha_decisao_v9.png`
(`7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510`): zM
intermediária, umbigo fenda pequena; V30 base/zoom/perfil sem equivalente
direto, titjob f_083 parcial. `folha_v2_referencia.png` da círculo-v17
(`b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`): zoom
liso no candidato unificado v11, DIAG rotulado. Julgamento em
`out/julgamento.md`.

## Arquivos v15 (sha256 integrais pré-manifesto)

- `BRIEF.json` `269a61d301ef749192d99f4dcbab2b47a9d5e051278e761406ac10f2d11c5547`
- `front.json` `39bd455403d157b78c61c833adfe97944cc9031262b58a46dd0ec721e72b4694`
- `out/fontes.json` `2058534ca2a99087a79872f36d784cec7538690c0d162c853c06ad892ddeca48`
- `out/guarda.json` `5940e74a29b6d47db3824dd768d7cfd30a8b3f4537f3e1067e9124efb0466e0d`
- `receita_contrato_v15.json` `464e3e002026103964ee005528a1026478148b4c69f432a7381285af35f68a11`
- `scripts/passo_fontes.py` `e70d7a890bf889744d0ed82d4d574d0eec357e87538c4dd29be33eeaed0e1d08`
- `scripts/gerar_guarda.py` `b676ed1c3a30fb3f2b3866832db8c830ef537939d08dc6bbaee3ffa09fb0d676`
- `scripts/finalizar_v15.py` `8c11915531ec6abbc878d7ad8d73e587e9af71a257f75f406434a6533019e17c`
- `out/julgamento.md` `6cd8b202a653f5d3926715b70f630f80b484ddb15043d7a002f725f405f0f3fc`
- `RELATORIO.md`/`MANIFESTO.json`/`metricas.json`: hashes no
  manifesto/checkpoint/DONE.

## Veredito honesto

Guarda fechada por hash e validador endurecido; **nada re-medido e nenhum
avanço visual** porque unificado+pelve não fecharam versões novas com
DONE/RELATORIO/MANIFESTO/folha própria e a fila não está livre — re-medir
sobre GLB vivo seria empilhar e competir com as prioridades. Isto não
fecha 0.1 nem integra nada: dose zD/zM/zE, D2 e integração seguem com
Lucas/PC/S25 como portão final. Próximo passo mecânico quando
unificado+pelve fecharem (régua estrita) e a fila liberar: protocolo da
receita v15 (dirs declarados, trio re-medido sem transplantar zM, folha
nova exatamente em v15/sheets/, `avaliar_v15`). Limites: haste legítima
composta sem fronteira (ex.: `eyeball`) e medida real fora dos tetos de
sanidade bloqueiam — preflight confere nomes/medidas reais no GLB final e
revisa contra o observado, nunca afrouxando no escuro.

Aprendizado: allowlist por prefixo sem fronteira é denylist disfarçada
(`breast`+`plate`); e identidade amarrada só aos pares lembrados deixa o
hash novo (`nos_lista`) virar curinga — identidade tem de ser distinta no
conjunto inteiro.
