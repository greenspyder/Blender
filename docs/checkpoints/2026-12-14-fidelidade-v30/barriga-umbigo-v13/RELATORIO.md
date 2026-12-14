# Barriga/umbigo v13 — guarda offline: unificado/pelve abertas + fila ocupada, `avaliar_v13` fecha 9 furos da v12 (Hibana 0.0.10, NÃO 0.2, dose/D2 NÃO decididas)

Scratch `~/workspace/scratch/barriga-umbigo-v13-2026-12-14/`, kit v3
(`gerar_frente_v3.py --raiz ~/workspace/scratch --validar --estrito` ok no
nascimento e após editar etapas reais; plan/run, manual só após olhar),
biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14` (sem
cópia/fork), `nice -n 10`. Sem integração/commit/push; nenhum GLB vivo
empilhado; **nenhum render novo** (folhas existentes olhadas; nenhum Godot
lançado por esta frente — prioridades perna/braços/mãos/rosto não disputadas).
Peito H16 perfeito não iterado, bico tL fora, vestido ok.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Base v12 reconferida (hash integral)

RELATORIO `c22d2b18dc7ead533de7044c5a81e880fe8f1701e7a10329caa110757c9fa69d`,
MANIFESTO `f812e2ee713239e97d43833815b5f978cf2df0a024c12a23f2b4bc0a428c3ca9`,
checkpoint `a0429e457a7a43c1b259b5de0ed5976997fec26e03ec407f3f3d10a4c4246876`,
contrato `c29d8890e43fced82091f8e1ce7e1d62c5aecb958e0b7d6e0edd809420058c64`,
guarda `cbe8f267c646cb13d2cf0b2fc6ead9517ec736f21d2641e9a0a98f00bdb95e20`;
casos v12 13/13 herdados. zM referência (não transplantar): déficit de corda
1,3 mm, pinça +0,6 mm, OPAQUE candidato, `max_local` materiais ≤0,0045.

## Guarda (snapshot único, sem polling — `out/guarda.json`)

Condição de re-medição **não cumprida**, logo offline sem competir:

- **corpo-unificado-v11 aberta**: sem DONE/RELATORIO, 0 folhas em `sheets/`,
  etapa `03_render` running, checkpoint
  `7ea82e55c806455c913cc383762e4813d39c8ea95904ab07060064f24e564bc6`, receita
  `5f18e83c06c7ed65ffb1ff3d78b8f03a9d292b3ccd7addf8d4e359079151c1a6`.
- **pelve-v15 aberta**: sem DONE/RELATORIO, 0 folhas em `sheets/` (5 folhas
  em `out/` são herdadas da v14 e não fecham), etapa `02_render_v15` running,
  checkpoint `9c62d426bba36c12272fbb7e0458021edea539812362d04afd56bf9cc70562d8`.
  Pelve-v14 (DONE+RELATORIO, folhas em `out/`, checkpoint
  `d7ba3d88e7567a14624e320631ed7d4bcd32027aff1b951e87a6de14bfcbf5a6`) segue
  referência anterior, não base nova.
- **círculo-v16 fechada** (checkpoint
  `1a4c96adc6b0564d02d1cc81a28e209f559e9aeb73de8bed38d14459db049704`, folha em
  `sheets/`); **círculo-v17 aberta** no snapshot (etapa `02_decisao_v17`
  running) — não é base, só snapshot observado.
- **Fila Godot ocupada**: 4 processos Godot reais `--script` no snapshot da
  guarda (contagem varia com as frentes vivas; nunca livre neste ciclo).

Logo `base_fechada_para_re_medir=false`: sem re-medição de
arco/corda/pinça/disp/gap/`max_local`/px, sem empilhar, sem render. Frentes
vivas só como snapshot observado, nunca input hash.

## Avanço v13: `avaliar_v13` fecha 9 furos provados da v12

`avaliar_v12` real extraído por AST da fonte hash-conferida
(`21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa`, sem
executar o script) para provar os furos; v13 mantém todas as regras v12
(dose só trio zD/zM/zE, OPAQUE, hide exato `dress_001*`/`panties_001*` nunca
`body_010*` DIAG rotulado, círculo antes, arco completo, disp domo H16/pelve
0,0 mm, gap sem positivo, `max_local`≤0,30, flips 0, perfil com casaco
enquanto D2 aberta, identidade nós/folha por sha, cópias conhecidas) e fecha:

- **Identidade base/círculo solta**: `base_fechada=True` e
  `circulo_conferido_antes=True` eram só booleanos declarativos — v13 exige
  `unificado/pelve/circulo_checkpoint_sha256` + `base_glb_sha256`, checkpoints
  distintos entre si e diferentes do GLB candidato/base.
- **Roupa fora dos tokens v12** (`casaco_001`, `top_001`, `bra_001` visíveis
  passavam): tokens expandidos (casaco/coat/jacket/top/bra/sutia/shirt/camisa/
  bikini/underwear/lingerie/shorts/calca/pants/meia/stocking/sapato/shoe/heel/
  chapeu/luva/glove/manga/sleeve/gola/collar/uniforme…), fail-closed.
- **Tipo frouxo**: arco com `True` (bool é int em Python) e `flips=False`/
  `gap_n_positivo=False` passavam como 1/0 — v13 exige número não-bool no arco
  e int exato em flips/gap.
- **Folha velha e hide vazio**: folha em `barriga-umbigo-v>=13/sheets/` (v12
  não decide mais) e ≥1 `dress_001*` + ≥1 `panties_001*` reais (hide `[]` com
  só `body_010` passava sem provar o hide normativo).

Casos 15/15: válido sem dose → `APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE`; válido
com dose do Lucas → `APTO_JULGAMENTO_LUCAS_PC_S25`; fronteira
`max_local`=0,30 preservada; base aberta/dose fora do trio/hide `body_010` →
`BLOQUEADO`; nos 9 casos de furo a v12 decide e a v13 bloqueia.

## Folhas olhadas (sem julgamento visual novo)

`folha_decisao_v9.png`
(`7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510`): zM
intermediária, umbigo fenda pequena, sem círculo nesta base; V30 base/zoom/
perfil sem equivalente direto, titjob f_083 parcial. `folha_v2_referencia.png`
da círculo-v16
(`b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f`): zoom
liso no candidato unificado v11, DIAG rotulado. Julgamento em
`out/julgamento.md`.

## Arquivos v13 (sha256 integrais pré-manifesto)

- `BRIEF.json` `7162d36cb549f03a31e78404c019ce93f7d382a69b299ea7f17bcf4d6b69f870`
- `front.json` `45dacc5c3924d5ddcb8406dd7cef1661553f79e247fb23c3ba7ec915a2aa8dbd`
- `out/fontes.json` `8647415178bc65e4ea1b8721fbf62214a55781258f08adb1f69e9e08626399d7`
- `out/guarda.json` `182292f9b1f2a55f9f093f3ea72045acc6d149e254f8881946eef8f2fe59f9a3`
- `receita_contrato_v13.json` `11cddd2ae2d5e3b1bd3b6e36f92e19b4a2f9e14ba9e47c3b77db44deb54e934f`
- `scripts/passo_fontes.py` `1256fe6aad8d4568dd9801fd049f045790be8a5275a78a331927557b9faaa2f4`
- `scripts/gerar_guarda.py` `23afedde3489e752490462be499387dc1f21b12cf84b542ee212f3a890c946ea`
- `scripts/finalizar_v13.py` `1d4b5cc18a7b6418486f8cc8ed4820c5e382586f5c63a82694bafd0d260049e3`
- `out/julgamento.md` `d186dfb3ef4a4ba422150a57793933501cd1f02ec7e604643afd27fadefb5248`
- `RELATORIO.md`/`MANIFESTO.json`/`metricas.json`: hashes no
  manifesto/checkpoint/DONE.

## Veredito honesto

Guarda fechada por hash e validador endurecido; **nada re-medido** porque
unificado+pelve não fecharam versões novas com hash+folha e a fila não está
livre — re-medir sobre GLB vivo seria empilhar e competir com as prioridades.
Isto não fecha 0.1 nem integra nada: dose, D2 e integração seguem com
Lucas/PC/S25 como portão final. Próximo passo mecânico quando
unificado+pelve fecharem e a fila liberar: protocolo da receita v13 (trio
re-medido, folha nova v>=13, `avaliar_v13`).

Aprendizado: booleano declarativo (`base_fechada`, `circulo_conferido`) sem
amarra ao sha do checkpoint que o prova é o mesmo nome solto de sempre — e
`bool` em Python passa por número em qualquer checagem `isinstance(int)`
descuidada.
