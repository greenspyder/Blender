# Receita de adoção do kit (atualizada na 1g, sem integrar destino)

Estado: **nada integrado, destino `tools/checkpoint_frentes/` pendente**
(brief ao lado). Atualiza a receita 1f sha256
`b803980949cca3a0d5d2d52ecf04a0053f0c2e61b1a3d6df7e40d1d2eadda0b3` no
item identidade da origem: opção (c) provada, (a)/(b) rejeitadas.

## Adoção imediata (scratch, hoje) — inalterada da 1f

1. Coordenador cola o texto v2 da 1e trocando só nome/objetivo;
   agente gera com o gerador v2, `--validar . --estrito`, etapas
   reais (corpo: julgamento visual manual obrigatório), `plan`+`run`.
2. Auditoria sem `--estrito`; legado/ausente é aviso, problema de
   mecanismo/identidade/fork/julgamento é do dono. Nunca migrar
   frente viva nem reescrever BRIEF alheio.
3. Saúde por parse/stat; hash de saída é do `plan` da própria frente.

O gerador v3 desta frente (`scripts/gerar_frente_v3.py`) já pode ser
usado no lugar do v2 sem mudar o nascimento (mesmo schema, marcador
`gerar_frente/3`, concordância v2×v3 provada em comum/legado/corpo/
fork) — mas trocar o texto do kit é decisão do coordenador; sem
trocar, o marcador continua medindo o v2.

## Quando o destino for decidido (pós-integração)

1. Comando exato e pré-condições do brief 1d; pacote agora **12
   arquivos** (11 do 1b + `checkpoint_frentes/ORIGEM.json` de
   `pacote-simulado/` desta frente) **+ snippet `.gitignore` = 13
   itens**. Conferir hashes pelo `MANIFESTO.json` desta frente e o
   `ORIGEM.json` contra os arquivos copiados antes do commit.
2. **Identidade da origem (opção c, provada 24/24):** validador v3
   junto do pacote (ao lado em `tools/`, fora do pacote, conforme a
   decisão do kit); atualizar `--origem <repo>/tools`/constantes
   `ORIGEM_PADRAO` e manter a âncora `CKPT_SHA256`. Não criar
   `BRIEF.json`/`front.json` em `tools/` (etapas falsas) nem flag de
   modo origem sem artefato (afrouxa o fork).
3. Verificar no destino antes do commit: unittest 19/19 importando
   de `tools/`, `--validar <repo>/tools --origem <repo>/tools` =
   `biblioteca_origem: true`, `plan` de uma frente importando do
   destino, varredura somente leitura comparável à 1f.
4. Manutenção: mudou arquivo do pacote ⇒ atualizar o hash dele em
   `ORIGEM.json` no mesmo commit; mudou `ckpt.py` ⇒ também a âncora
   no validador. Divergência falha alto na auditoria, de propósito.
5. Rollback: `git revert` do commit único e/ou voltar ao texto v2;
   frentes schema continuam válidas, `PYTHONPATH` volta ao scratch.
