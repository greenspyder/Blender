# Brief de decisão — destino `tools/checkpoint_frentes/` + identidade da origem

Para: coordenador/Lucas. Estado: **decisão pendente, nada integrado**
(1g, 2026-12-14; atualiza o brief 1f sha256
`00c5d243c2bc1d48e701d6b40b214b1808a0d96f46571ff2d6566ed1c678722f` e o
1d, que continuam valendo em opções de repo/pré-condições/rollback).
Sem integração/commit/push/fetch/clone, `proj-hibana`/protegidos
intocados, nenhuma frente viva migrada/tocada, biblioteca não
copiada/forkada (ensaio descartável removido).

## A decisão que a 1f abriu, agora com prova

Onde mora a identidade da origem no destino — as 3 opções foram
ensaiadas em `tools/` descartável (24/24, `resultados/ensaio_opcoes.json`):

- **(a) `tools/BRIEF.json`+`tools/front.json`** — reconhece a origem,
  mas o front declara 6 etapas de frente infra com **11/12 entradas
  inexistentes em `tools/`**: `tools/` leria como frente executável,
  não como biblioteca, e `plan/run` ali criaria estado no repo.
  Funciona mentindo sobre o que `tools/` é. Rejeitada.
- **(b) modo origem puro no validador (flag sem artefato)** — reconhece,
  mas o ensaio prova o afrouxamento: cópia da biblioteca numa frente
  comum, com a origem declarada nela, passa como "origem" sem nenhum
  artefato para auditar. Se a flag vazar para o texto padrão, o fork
  ganha salvo-conduto. Rejeitada — e **não implementada** no v3.
- **(c) `tools/checkpoint_frentes/ORIGEM.json` + validador v3 —
  recomendada e provada.** Artefato `checkpoint-origem/1` (1.814 B)
  dentro do pacote declara `front_id`, `ckpt_sha256` e o sha256 dos
  11 arquivos do pacote. O v3 reconhece a origem só com caminho
  declarado + artefato conferindo + âncora fora do pacote
  (`CKPT_SHA256`/`--biblioteca-hash`). Adulterar ckpt, artefato, os
  dois juntos, outro arquivo do pacote, remover o artefato, copiar o
  pacote para uma frente ou soltar `ORIGEM.json` numa frente: tudo
  falha alto (`origem_divergente`/fork). Frente comum sem cópia ok,
  com cópia fork, symlink para a origem não é cópia — igual ao v2.

## Contagem atualizada do commit futuro

Pacote 1b 11 arquivos/64.817 B **+ `ORIGEM.json` 1.814 B = 12 arquivos
no pacote + snippet `.gitignore` 327 B = 13 itens**. Junto precisa ir
o validador v3 (`scripts/gerar_frente_v3.py` desta frente, evolui o v2
da 1e, mesmo schema, marcador `gerar_frente/3`): com o v2, o pacote
com identidade continua lendo `front.json ausente` — falha alto, não
silenciosa. Onde o v3/kit mora (sugestão 1e/1f: ao lado da biblioteca
em `tools/`, fora do pacote) continua a decisão já aberta.

## O que continua pendente (inalterado)

Qual repo/branch recebe, quem executa, push junto ou depois, troca do
`PYTHONPATH` do kit — brief 1d. A adoção medida na 1f (21 frentes,
validador 20/21, marcador v2 em 2/6 nascimentos) não foi remedida
nesta frente: infra baixa prioridade, sem competir com
perna/braços/mãos/rosto. Com o v3, o marcador de nascimento passa a
`gerar_frente/3`; texto do kit precisa acompanhar para a adoção
continuar mensurável.
