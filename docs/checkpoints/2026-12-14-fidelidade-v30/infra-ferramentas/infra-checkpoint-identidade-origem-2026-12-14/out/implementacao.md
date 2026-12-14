# Implementação 1g — comparação das opções de identidade de origem

Problema (1f, ensaio 9/9): o pacote 1b em `tools/` não carrega
identidade; com `--origem` atualizado ele valida como
`front.json ausente` + `origem_divergente`. Integrar como está faz a
primeira auditoria apontar a própria biblioteca como problema.

## Opções comparadas (ensaio descartável, etapa 03)

| | (a) BRIEF/front em `tools/` | (b) modo origem puro no validador | (c) `ORIGEM.json` no pacote + validador v3 |
|---|---|---|---|
| Reconhece a origem | sim (1f) | sim, só com a flag | sim |
| Custo no commit | +2 arquivos em `tools/` (13+snippet) | 0 arquivo; flag no texto/comando | +1 arquivo no pacote (12+snippet) |
| Efeito colateral | `tools/` vira "frente": front declara 6 etapas infra cujas entradas não existem em `tools/` (medido no ensaio); `plan/run` em `tools/` criaria estado no repo | nenhum artefato para auditar; identidade mora só na flag | pacote se autodescreve; `tools/` não é frente |
| Risco de afrouxar fork | baixo | **alto, provado**: cópia em frente comum + origem declarada nela = "origem" sem artefato | baixo: caminho declarado + artefato + âncora fora do pacote; cópia continua fork |
| Adulteração | hash do ckpt pega | hash pega, se a flag/origem estiverem certas | ckpt, artefato, os dois juntos (âncora), arquivo do pacote, remoção: tudo falha alto |
| Auditoria sem flag | ok | volta a apontar problema | ok com `--origem`/constantes atualizadas |

**Recomendada: (c).** (a) funciona mas mente sobre o que `tools/` é —
etapas falsas são exatamente o tipo de artefato que o checkpoint
existe para não ter. (b) é a única que afrouxa o fork: sem artefato,
"origem" vira só uma declaração de caminho, e o ensaio prova que ela
reconhece uma cópia em frente comum. (c) mantém as três pernas da
identidade da 1e/1f (caminho declarado + sha256 + `front_id`), troca
o `front_id` de um front falso pelo `front_id` do artefato, e ainda
amarra os 11 arquivos do pacote por hash.

## O que foi implementado

- `pacote-simulado/ORIGEM.json` — artefato pronto para o commit
  futuro (`checkpoint-origem/1`, 1.814 B, hashes do manifesto 1b
  conferidos na etapa 01). Sem cópia da biblioteca nesta frente.
- `scripts/gerar_frente_v3.py` — validador/gerador v3: evolui o v2 da
  1e (base sha256 conferido na etapa 01), mesmo schema
  `brief-frente/1`, marcador `gerar_frente/3`. Novo: `_ler_identidade`
  + reconhecimento de origem-pacote; **sem** flag de modo origem.
  Fora do caminho declarado, `ORIGEM.json` é problema novo
  (`identidade_origem_fora_da_origem`), nunca salvo-conduto.
- `scripts/passo_ensaio_opcoes.py` / `passo_regressao.py` — prova em
  descartável removido (biblioteca não fica copiada na frente).

Limite honesto: `ORIGEM.json` é declaração, não assinatura. Quem
controla o validador (âncora) e a origem declarada controla o
reconhecimento — igual às opções (a) e (b). O ganho de (c) é o pacote
carregar a própria identidade auditável sem fingir ser uma frente e
sem afrouxar o fork.
