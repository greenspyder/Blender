# Relatório — infraestrutura 1: checkpoint por frente já

Frente scratch `infra-checkpoint-frentes-2026-12-14`, ROSE/Hibana 0.0.10,
decisão do Lucas 2026-12-14 12:51. **Sem commit/push/integração**; nada de
corpo tocado, `proj-hibana` intocado. A própria frente nasceu usando
checkpoint (8 etapas na raiz deste scratch; `front.json`/`checkpoint.json`/
`DONE` ao lado desta entrega).

## Fontes conferidas (etapa 01, hashes do handoff)

- `RELATORIO_VERIFICACAO.md` sha256
  `a5bd2c0345902c472313355b16b3781805aea81fa08a2a317053556a2305d70b` ✓
- `pipeline_sandbox/checkpoint/ckpt.py` sha256
  `bb8a0e47d9212c57e10551e80e7e260883bb4e65f0f2fbbed39185b585a76b25` ✓

Verificação de origem: caos 44 SIGKILL, A1/A2a/A3/A4/A5/A6/A7 aprovados,
A2b reprovado só por contenção (loadavg 3–38). Mecanismo atômico+hash+flock
correto/transferível — adotado, não reinventado.

## O que foi entregue

- `checkpoint_frentes/` — biblioteca+CLI, stdlib puro (`ckpt.py`,
  `__main__.py`, `__init__.py`): estado mínimo por frente, escrita atômica
  (temp+fsync+rename+fsync dir), hash confere ou refaz, plano de retomada
  determinístico e somente-leitura, flock contra retomadas concorrentes,
  corrupção detectada/refeita, retomada repetida no-op, etapas `cmd`,
  `manual` (mark) e função Python via registro, `resume` de raiz inteira,
  saída `--json` e códigos de saída distintos (0/1/2/3/4).
- `templates/front-corpo.json`, `front-infra.json`, `registro_exemplo.py` —
  declaração de etapas para frentes de corpo (fontes→build→render→folha→
  julgamento visual manual→relatório) e infra (fontes→implementação
  manual→testes→estresse→docs→manifesto). `init --template` testado nos dois.
- `exemplos/aplicado-pelve-v12/` — exemplo real sobre frente existente sem
  tocar originais (abaixo).
- `testes/test_ckpt.py` (19 testes), `testes/caos.py` + `caos_worker.py`
  (caos proporcional, semente fixa, reproduzível).
- `README.md` — uso para coordenador/frentes, com texto pronto para colar
  na tarefa de frente nova. `MANIFESTO.json` — sha256 completo de cada
  arquivo entregue (estado vivo fora: checkpoint/DONE/.lock/eventos).

## Correções sobre o código do sandbox (por que não foi cópia)

1. **DONE confiado às cegas** → DONE só vale com sha256 do checkpoint atual
   + todas as saídas conferindo. No original, o A5 precisou apagar o DONE
   à mão para a corrupção ser refeita; aqui corrupção pós-DONE refaz
   sozinha (teste unitário + C5 do caos, sem tocar no DONE).
2. **`scan` apagava `.tmp` sem lock** → podia apagar a escrita em andamento
   de uma frente viva. Aqui `plan`/`scan` é somente leitura (provado em
   teste e no C2); limpeza de resto só sob flock.
3. **Checkpoint corrompido derrubava a varredura** → `scan` reporta
   `corrompida` e segue; `run` põe em quarentena
   (`checkpoint.corrompido-<hash>.json`) e refaz.
4. **Hash lia o arquivo inteiro na memória** → blocos de 1 MiB (GLB grande).
5. **Só funções Python** → etapas `cmd` (argv sem shell, `{front}`/`{python}`,
   timeout) e `manual` com `mark`, que é como frentes de corpo/infra
   realmente trabalham — inclusive o julgamento visual como etapa que
   sobrevive ao reinício.
6. **Sem validação de spec** → nomes únicos, saídas confinadas à frente e
   sem colisão, reservados protegidos, etapa sem saída recusada, `create`
   com spec diferente é erro (não silêncio), fn fora do registro falha
   antes de tocar no estado.
7. **No-op de verdade** → frente concluída não reescreve o checkpoint
   (bytes e mtime intactos, testado), não só "0 etapas".

## Critérios antes/depois

| Critério | Antes (frentes sem checkpoint) | Depois (medido aqui) |
|---|---|---|
| VM reinicia no meio da frente | estado na memória do agente morto; recomeço do zero ou de relatório velho | perda ≤ 1 etapa aberta; resto provado por hash e pulado |
| Saber onde a frente parou | ler logs/relatórios e torcer | `plan` determinístico, só leitura, com motivo por etapa |
| Saída corrompida/truncada | descoberta no olho, tarde | hash não confere ⇒ refaz só ela (jusante idêntico volta a pular) |
| Duas retomadas ao mesmo tempo | trabalho duplicado/sobrescrito | flock: uma executa, outra recebe `em_uso`; 0 sobreposições, 0 duplicadas no caos |
| Retomar frente pronta | reexecutar "por garantia" | no-op: 0 etapas, checkpoint intacto byte a byte |
| Julgamento visual | some com o agente; risco de anunciar sem olhar | etapa manual: retomada para exatamente no olhar |

## Medições desta frente (contenção declarada)

- **Testes unitários: 19/19 OK** (`resultados/testes.json`).
- **Caos proporcional** (`resultados/caos_report.json`, semente 20261214,
  3 frentes × 6 etapas, SIGKILL sorteado 0,5–2,0 s): **16 mortes, aprovado
  C1–C7** — perda máx. por morte 0,116 s ≤ etapa máx. 0,384 s; saídas
  idênticas à referência byte a byte; scan p95 0,429 s e somente-leitura;
  no-op com checkpoint intacto; corrupção truncada/trocada/ausente
  pós-DONE refeita exatamente nas 3 etapas; 15 mortes durante a retomada
  recuperadas; concorrência 0/0. Loadavg 6→3 (1 min) com média de 15 min em 17–18: tempos
  são sob contenção residual, o que se prova é correção. Rodada anterior
  do mesmo caos (loadavg 33→14) também aprovou C1–C7.
  - Primeira rodada do caos **reprovou C5 por bug do medidor** (fatia de
    eventos misturava frentes; refeitas lidas `03,04,05` em vez de
    `01,03,05`) e mortes caíam antes da 1ª etapa com loadavg 42 (perda 0
    trivial). Medidor corrigido, janela alargada, e a retomada pelo
    próprio checkpoint refez **só a etapa 06** — demonstração ao vivo do
    padrão. Não repetir as 44 mortes da verificação: proporcional ao que
    mudou (código de adoção), com a verificação original como base.
- **Exemplo real aplicado** (`out/exemplo.json`): frente-exemplo declarada
  sobre artefatos fechados da `pelve-v13-2026-12-14` (só leitura):
  `RELATORIO_V12.md` sha256
  `76ff970cfaf17451014a310e778d8686d916a1d84c96db8887b81743ede3e56e`,
  `MANIFESTO_V12.sha256` sha256
  `a83af21e182d8b24cc82f846b6ec82669b703f973fe112a03413f739699a491b`
  (165 linhas). Inventário→verificação→resumo executados, retomada
  repetida `ja_concluida` com 0 etapas, **originais intactos em hash e
  mtime antes/depois**. Nenhum arquivo da frente existente foi tocado.
- **Esta frente**: 01 fontes (hashes conferem) → 02/03 manuais marcadas →
  04 exemplo, 05 testes, 06 caos executados por `run` → 07 docs manual →
  08 manifesto. Plano final e DONE no estado entregue.

## Limites / o que NÃO foi provado

- Não é fila de render nem orquestrador (frentes seguintes da adoção);
  não decide prioridade, não acorda agente, não paraleliza dentro da
  frente (ordem linear; paralelismo é entre frentes).
- Etapa `cmd` morta no meio pode deixar saída parcial visível para quem
  ler fora do checkpoint; dentro dele, sem registro ⇒ refaz. Comando
  idempotente com escrita atômica continua sendo responsabilidade da frente.
- `mark` registra hash, não prova julgamento: a prova é a saída escrita
  pelo agente (julgamento.md) e o olho do Lucas nos prints.
- Hash de entradas/saídas grandes custa tempo sob contenção (GLB ~200 MB:
  ordem de 0,2–1 s por conferência). Declarar folha+manifesto, não 500 PNGs.
- flock local apenas; timestamps de parede no checkpoint (commitável como
  estado, não reproduzível byte a byte); Linux/Python 3.10+.
- Biblioteca ainda mora neste scratch (`PYTHONPATH` no README). Integrar
  no repositório (ex.: `tools/checkpoint_frentes/`) é decisão do
  coordenador — copiar a pasta para cada frente criaria forks; não fazer.
- Varredura da raiz do scratch já encontra adoção paralela
  (`infra-render-ponte-watchdog` concluída neste schema) e uma colisão:
  `infra-render-medicao` usa `front.json` como brief — o scan reporta
  `erro` com a orientação de renomear para `BRIEF.json`; alinhar é do
  coordenador, não toquei em frente alheia.
- Frentes já em andamento não foram migradas (só o exemplo somente-leitura);
  padrão vale para frente nova, como decidido. Migrar uma frente viva é
  declarar o `front.json` sobre os artefatos fechados dela, como no exemplo.

## Aprendizado

- O defeito mais perigoso do original não era de caos, era de confiança:
  DONE sem verificação transforma corrupção silenciosa em "concluída".
  Estado durável só vale se for conferido na leitura, não só escrito com
  cuidado.
- Medidor de caos também precisa de revisão: a primeira reprovação era do
  instrumento, não do mecanismo — e só apareceu porque o critério era
  exato (lista de etapas refeitas), não "parece que refez".
- Etapa manual é a peça que liga infraestrutura à regra visual do projeto:
  sem ela, checkpoint retomaria o build e pularia o olhar.
