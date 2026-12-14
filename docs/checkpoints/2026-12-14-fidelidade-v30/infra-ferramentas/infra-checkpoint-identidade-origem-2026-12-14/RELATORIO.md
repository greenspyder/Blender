# Relatório — infraestrutura 1g: identidade de origem do destino `tools/`

Frente scratch `infra-checkpoint-identidade-origem-2026-12-14`,
ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2; infra baixa prioridade, sem
competir render com perna/braços/mãos/rosto; peito H16 perfeito, não
tocado). Nasceu pelo gerador v2 da 1e, validada `--estrito` ok/schema,
6 etapas com checkpoint. **Sem integração/commit/push/fetch/clone,
`proj-hibana`/protegidos intocados, nenhuma frente viva migrada/tocada,
biblioteca não copiada/forkada** (ensaios em descartável removidos e
conferidos ausentes; nenhum `ckpt.py`/`checkpoint_frentes/` nesta
frente). Destino `tools/checkpoint_frentes/` continua **pendente**.

## Fontes conferidas (etapa 01, `out/fontes.json` sha256
`14cf7c14893779958bcd1ec1c6451eb5cf2c50d2824e1229daaf1691579fcaea`)

Originais 1f por sha256 integral: RELATORIO
`2259a4af7274c0bdc4294e901ef8d0147ca06da2216e681f6c17975dee25d5ba`,
brief destino `00c5d243c2bc1d48e701d6b40b214b1808a0d96f46571ff2d6566ed1c678722f`,
receita `b803980949cca3a0d5d2d52ecf04a0053f0c2e61b1a3d6df7e40d1d2eadda0b3`,
ensaio origem `0f49eef45d90eeb022dca646bb634e2574d79af736bcbf26b104adf44648e177`;
manifesto 1f **15/15**, pacote 1b **13/13** itens do manifesto,
`tools/` 11 arquivos/64.817 B sem BRIEF/front nem ORIGEM, gerador v2
`d69fd9ac061ff39bee8d8fc80c73264dbf339414f859ed83753ed25ef00084cf`,
`ckpt.py` `6b59a953b8b4ab4acb5661ee4f550223ab7d2860c530fcd29e21687833b51726`.
Estado herdado da 1f (não remedido): adoção 21, validador 20/21, kit
v2 em 2/6 nascimentos, ensaio origem 9/9.

## Medido nesta frente

- **Ensaio das 3 opções** (`resultados/ensaio_opcoes.json` sha256
  `274dcdfbd8f1e08ffe0d7308efe99ccccbbcecfaf93c874612e8ae3c4f8717ae`,
  **24/24**, tmp removido): (a) BRIEF/front em `tools/` reconhece mas
  declara 6 etapas com 11/12 entradas inexistentes — `tools/` vira
  frente falsa. (b) modo origem puro (flag sem artefato, simulado, não
  implementado) reconhece **e** reconhece cópia em frente comum com a
  origem declarada nela: afrouxa o fork, rejeitado. **(c)
  `ORIGEM.json` no pacote + validador v3 reconhece** (`biblioteca_origem:
  true`, formato `origem_pacote`, CLI e `plan` importando do destino
  ok) sem BRIEF/front em `tools/`.
- **Negativos/adulteração (c), todos falha alto:** ckpt adulterado;
  hash do artefato adulterado; **ckpt+artefato adulterados juntos**
  (a âncora fora do pacote pega); `front_id`/schema trocados; artefato
  removido/ilegível; outro arquivo do pacote (`__main__.py`)
  adulterado ou removido; pacote inteiro copiado para frente comum =
  fork + `identidade_origem_fora_da_origem`; `ORIGEM.json` solto em
  frente = problema; origem não atualizada = fork; v2 no destino (c)
  = `front.json ausente` (falha alto). Frente comum sem cópia ok, com
  cópia fork, symlink para a origem não é cópia.
- **Regressão v3** (`resultados/regressao.json` sha256
  `14ab09c91d332157393b11843a0d0aa3d879ff95b947c3b13f8b638bdfb96c00`,
  **8/8**, tmp removido): unittest **19/19** importando do destino
  simulado com `ORIGEM.json`; origem antiga scratch continua origem;
  esta frente estrito ok; nascimento v3 com marcador
  `gerar_frente/3` e mesmo schema; concordância v2×v3 (ok e problemas
  idênticos) em frente comum, legado, corpo sem julgamento e fork.
- **Entregues:** `pacote-simulado/ORIGEM.json` (1.814 B, sha256
  `8d0caa0d6dd1728a7117437c930097de4774d97af27cf0b923c4dfd77438fc9f`,
  pronto para o commit futuro; pacote passa a 12 arquivos + snippet =
  13 itens), `pacote-simulado/README_IDENTIDADE.md`,
  `scripts/gerar_frente_v3.py` (sha256
  `36b951e9ab4d28d90ec429b7a1e674ba6bb91276906d66ee9b975228dec8ffed`;
  +97/−8 linhas sobre o v2), brief de decisão e receita atualizados,
  `MANIFESTO.json` (hashes de todos os entregáveis nele).
- O próprio checkpoint provou a retomada no caminho: editar o v3 após
  a etapa 02 marcada fez o `plan` apontar hash divergente e o `run`
  refazer 03/04 — hash confere ou refaz, sem confiar em relatório.

## Riscos e limites

- `ORIGEM.json` é declaração, não assinatura: a âncora é o hash
  esperado no validador + caminho declarado. Quem controla os dois
  controla o reconhecimento — igual a (a) e (b). O ganho de (c) é
  identidade auditável no pacote sem fingir frente e sem afrouxar fork.
- Identidade exige validador v3 junto: integrar o pacote sem trocar o
  validador/kit mantém a falha alto da 1f (agora com o artefato
  presente, o v2 nem o lê). Troca do texto do kit é do coordenador;
  sem ela, adoção do v3 não é mensurável pelo marcador.
- Manutenção nova: mudar arquivo do pacote sem atualizar `ORIGEM.json`
  quebra a auditoria da origem de propósito — atrito intencional, mas
  atrito; a receita manda atualizar no mesmo commit.
- Ensaio simulado não prova `.gdignore`/export do Godot nem o repo
  real; destino, repo/branch e `PYTHONPATH` seguem decisão pendente.

## Aprendizado

- Identidade de origem é artefato **com âncora fora dele**: o arquivo
  no pacote resolve "onde mora" sem etapas falsas, mas só não vira
  salvo-conduto porque o hash esperado mora no validador — adulterar
  pacote e artefato juntos continua falhando. Flag sem artefato (b)
  parece mais simples e é exatamente a que afrouxa: simplicidade que
  remove a prova remove também a auditoria.
- Comparar opção rejeitada no ensaio (não só argumentar) pagou: o
  custo de (a) virou número (11/12 entradas falsas) e o risco de (b)
  virou caso executado, não opinião.
