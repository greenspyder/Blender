# Checkpoint por frente — padrão de adoção (ROSE/Hibana 0.0.10)

Decisão do Lucas (2026-12-14 12:51): **toda frente nova nasce com checkpoint**.
Motivo: a VM reinicia e mata agentes; o disco sobrevive. Com checkpoint, a
frente retomada refaz **no máximo a etapa que estava aberta** — o resto é
provado por hash e pulado. Sem checkpoint, o estado vive na memória do
agente morto e a frente recomeça do zero ou de um relatório velho.

Mecanismo verificado no sandbox (caos 44 SIGKILL) e adotado aqui com
correções — ver `RELATORIO.md`. Stdlib puro, Python 3.12, Linux (`flock`).

## Uso rápido

Até a integração no repositório (decisão do coordenador; esta frente é
scratch, sem commit/push), a biblioteca vive aqui:

```bash
export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14
cd ~/workspace/scratch/<minha-frente>

# 1. declarar (template corpo ou infra) e EDITAR o front.json
python3 -m checkpoint_frentes init --front . --template corpo --id <nome-da-frente>

# 2. executar / retomar (idempotente: rodar de novo é no-op se nada mudou)
python3 -m checkpoint_frentes run .

# 3. etapa manual feita (ex.: julgamento visual depois de OLHAR a folha)
python3 -m checkpoint_frentes mark . 05_julgamento_visual --note "olhei: perfil ok, bico blob"
python3 -m checkpoint_frentes run .        # continua de onde parou

# 4. onde estou? (só leitura, não escreve nada)
python3 -m checkpoint_frentes plan .
python3 -m checkpoint_frentes status . --json
```

Pós-reinício da VM, o coordenador varre e retoma tudo de uma vez:

```bash
python3 -m checkpoint_frentes plan   ~/workspace/scratch   # quem é órfã, qual o plano
python3 -m checkpoint_frentes resume ~/workspace/scratch   # retoma o retomável
```

`resume` não inventa julgamento: frente parada em etapa manual volta como
`aguardando_manual` para o agente dono olhar/marcar; frente com outra
retomada viva volta `em_uso` (flock) e ninguém duplica trabalho.

Códigos de saída: `0` ok/concluída · `1` etapa falhou · `2` spec/uso ·
`3` em_uso · `4` aguardando manual.

## O que declarar (front.json)

`front.json` é **nome reservado** da spec de checkpoint (brief da
frente se chama `BRIEF.json` ou similar — colisão real vista na adoção).
Uma frente = um diretório (o scratch dela) com `front.json` +
`checkpoint.json` + `DONE` + `.lock` + `eventos.jsonl`. Etapas em ordem,
cada uma com entradas e saídas declaradas:

```json
{"name": "02_build", "fn": "cmd", "version": 1,
 "params": {"argv": ["{python}", "build.py"], "timeout_s": 1800},
 "inputs": ["out/fontes.json", "build.py"],
 "outputs": ["out/modelo.glb", "out/metricas.json"]}
```

- **`fn: "cmd"`** — comando sem shell (`argv` lista; `{front}` e `{python}`
  são substituídos). É o caso build/render/teste/caos.
- **`fn: "manual"`** — trabalho do agente (implementar, olhar a folha,
  escrever relatório). `run` para nela com a `params.instrucao`; o agente
  faz, escreve as saídas declaradas e marca com `mark` (hash registrado
  na hora). **Marcar sem olhar é mentir para o checkpoint** — a etapa de
  julgamento visual existe para a regra "renderizar e olhar" sobreviver
  ao reinício: se o agente morre antes de olhar, a frente retoma
  exatamente no olhar, não no anúncio.
- **`fn: "<nome>"`** — função Python de um registro da frente
  (`run --registry registro.py`, esqueleto em `templates/registro_exemplo.py`).

Regras que fazem o hash valer:

1. **Toda saída que importa é declarada.** Etapa sem saída declarada é
   recusada — não há o que conferir depois da morte.
2. **Entrada é tudo que, se mudar, invalida a etapa** — incluindo o
   próprio script (`build.py` como input: mudou o build, refaz). Mudou o
   comportamento sem mudar arquivo de entrada? Suba o `version` da etapa.
3. **Saídas dentro da frente; entradas podem apontar para fora** com
   caminho relativo (`../outra-frente/modelo.glb`). Prefira relativo:
   `front.json`/`checkpoint.json`/`DONE` ficam commitáveis e portáveis.
   Entrada absoluta funciona, mas quebra portabilidade.
4. **Entrada externa só de artefato fechado.** Apontar para arquivo que
   outra frente viva ainda escreve faz a chave mudar a cada retomada
   (correto, mas refaz à toa). Declare a versão fechada (ex.: V12, não o
   arquivo que a V13 está gerando).
5. **Granularidade: etapa = minutos, não horas nem segundos.** Perda por
   morte é ≤ 1 etapa aberta; etapa de 40 min perde 40 min. Quebre
   build/render/folha/julgamento/relatório em etapas separadas (templates).
6. **`params` da frente entram na chave de todas as etapas** (mudar refaz
   tudo); parâmetro de uma etapa só vai no `params` dela.
7. **Nunca editar `checkpoint.json`/`DONE` à mão.** Para forçar refazer uma
   etapa: mude uma entrada, suba `version`, ou apague a saída (hash não
   confere ⇒ refaz). Corromper de propósito também funciona, mas é feio.
8. Comando `cmd` deve ser **idempotente e escrever as saídas por último**
   (ideal: temp + rename, como `atomic_write_*` da biblioteca). Se morrer
   no meio, a saída parcial não tem registro ⇒ a retomada refaz a etapa;
   o risco é só outro processo ler a saída parcial fora do checkpoint.

## Semântica da retomada

- Etapa pula **só** se a chave (nome+fn+versão+params+hashes das entradas)
  bate com o registro **e** toda saída existe com o sha256 registrado.
  Qualquer outra coisa refaz: entrada mudou, saída truncada/trocada/
  ausente, spec mudou.
- Etapa refeita que reproduz saída **idêntica** não invalida as seguintes:
  elas voltam a pular sozinhas. (Corrigir um script sem mudar o resultado
  não custa o render de novo.)
- `DONE` só vale se contiver o sha256 do `checkpoint.json` atual e todas
  as saídas conferirem — corrupção depois do DONE é detectada e refeita.
- `checkpoint.json` ilegível vai para quarentena
  (`checkpoint.corrompido-<hash>.json`) e a frente refaz do zero.
- Retomada repetida sobre frente concluída é **no-op de verdade**: 0
  etapas, checkpoint não é reescrito.
- `plan`/`status` são somente leitura (não apagam nem .tmp alheio).
  Limpeza de restos de escrita só sob flock, dentro de `run`/`mark`.
- Uma frente, um executor: flock não-bloqueante; quem chega depois recebe
  `em_uso`. O kernel libera o lock se o processo morrer — sem lock órfão.

## Para o coordenador: texto para colar na tarefa de frente nova

> A frente nasce com checkpoint (padrão desde 2026-12-14):
> `export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
> declare o scratch com `python3 -m checkpoint_frentes init --front . --template corpo|infra --id <nome>`,
> edite o `front.json` com as etapas reais (entradas/saídas declaradas,
> julgamento visual como etapa manual), execute com `run .` e marque as
> manuais só depois de fazer/olhar. Se a VM reiniciar, retome com
> `plan .` + `run .` — nunca recomece do zero nem confie em relatório
> velho sem o plano conferir os hashes. Entrega inclui `front.json`,
> `checkpoint.json`, `DONE` e o plano final no relatório.

## Limites honestos

- Ordem **linear**, sem DAG/paralelismo dentro da frente (paralelismo é
  entre frentes). Etapa que depende de duas anteriores declara as duas
  como entradas; a ordem de execução é a da lista.
- Verificar hasheia entradas e saídas: GLB de 200 MB custa ~0,2–1 s por
  conferência sob contenção. Aceitável por etapa; não declare 500 PNGs
  como saídas individuais — declare a folha e um manifesto.
- `mark` confia no agente: registra o hash do que existe, não prova que
  ele olhou. A prova continua sendo o julgamento escrito na saída.
- flock é local (não NFS/rede); timestamps no checkpoint são de parede
  (estado commitável, não reproduzível byte a byte).
- Não é fila nem agendador: não decide prioridade de render nem acorda
  agente. É só estado durável + retomada determinística.
