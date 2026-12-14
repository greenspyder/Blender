# Pacote simulado atualizado — identidade de origem (1g, opção c)

Estado: **simulado, nada integrado**; destino `tools/checkpoint_frentes/`
continua decisão pendente. Este diretório **não** contém cópia da
biblioteca (proibido copiar/forkar `checkpoint_frentes/` para a frente):
contém só o artefato novo e este README. O ensaio monta o destino
descartável a partir do pacote 1b e remove tudo ao fim.

## O que muda no commit futuro (sobre o pacote 1b provado)

```
tools/checkpoint_frentes/…   11 arquivos / 64.817 B (1b, inalterados)
tools/checkpoint_frentes/ORIGEM.json   NOVO: 1 arquivo / 1.814 B
+ snippet .gitignore (327 B, 1b)
= 12 arquivos no pacote + snippet = 13 itens de commit
```

`ORIGEM.json` (schema `checkpoint-origem/1`) declara `front_id`,
`ckpt_sha256` e o sha256 de cada um dos 11 arquivos do pacote. Ele é
**declaração, não assinatura**: a âncora continua fora do pacote — o
hash esperado no validador (`CKPT_SHA256`/`--biblioteca-hash`) mais o
caminho declarado da origem (`--origem <repo>/tools` ou constantes
atualizadas na integração).

## Validador v3 (obrigatório junto)

`scripts/gerar_frente_v3.py` desta frente evolui o gerador v2 da 1e
(mesmo schema `brief-frente/1`, marcador `gerar_frente/3`). Sem ele, o
pacote com `ORIGEM.json` continua lendo `front.json ausente` no v2 —
falha alto, não silenciosa (provado no ensaio). Onde o v3 mora no
destino é a decisão já aberta do gerador/kit (sugestão 1e/1f: ao lado
da biblioteca em `tools/`, fora do pacote `checkpoint_frentes/`).

Reconhecimento da origem no v3, tudo junto ou problema:
caminho == origem declarada **e** `ORIGEM.json` confere (schema,
`front_id`, `ckpt_sha256` == âncora == ckpt no disco, cada arquivo
listado confere) ⇒ `biblioteca_origem: true`, sem exigir
`BRIEF.json`/`front.json` em `tools/`. Adulterar ckpt, artefato, os
dois juntos, remover o artefato, copiar o pacote para uma frente ou
soltar `ORIGEM.json` numa frente ⇒ problema (`origem_divergente` /
fork / `identidade_origem_fora_da_origem`).

## Manutenção

Qualquer mudança futura num arquivo do pacote exige atualizar o hash
dele em `ORIGEM.json` no mesmo commit — e, se `ckpt.py` mudar, também
a âncora no validador. Divergência é falha alto na auditoria, que é o
comportamento desejado: identidade desatualizada não passa calada.
