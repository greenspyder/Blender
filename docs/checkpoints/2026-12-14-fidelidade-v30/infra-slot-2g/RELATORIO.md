# Infraestrutura 2g — patch rollback/fencing do dono offline (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2f conferida por sha256 integral:
RELATORIO `187c8ef7ac2251a0bd2982756f9232c4279ee0643db2f6e18730a8dc2c9287bf`,
MANIFESTO `b6fe254f3b25dcdffae4b5e004bbaeca1036f26df7f2ecccbdb7ad8f0b06178d`
(17/17 verificado pelo coordenador), pacote
`bc408d94ac5c404eeabcd3ab3bd161d0894fded390abed6c95aeb3f5ae0d09c1`.
**Nao executado:** Godot, cordao real, medicao/partida, espera passiva,
toque em frente viva/processo, integracao/commit/push/fetch/clone.
Bases 2d/2e/2f fechadas nao editadas (patch so em copia scratch propria).
**Fila NAO declarada unico caminho** — gate e o contrato. H16 perfeito/
tL rejeitado/vestido ok herdados, nao reabertos. Adocao 0/20 e cordao real
NO-GO herdados da 2f: ack primeiro, agora com versao do gate (pacote abaixo).

## Achado tratado e controle negativo
2f: arquivo ROLLBACK abre o gate dos nao-donos mas nao fenceia o dono
(`autorizar_medicao` da 2e nao o consulta). Reproduzido nesta frente na
base 2e ORIGINAL (import somente leitura, store descartavel): dono em
exclusivo + ROLLBACK presente -> `autorizar_medicao` retornou
`{'ok': True, 'motivo': None}`. E o defeito, medido antes do patch.

## Patch prototipo (copia scratch, diff revisavel)
`slot.py` copia pristine da 2d (sha256
`8d423a8706f6dc7be09ca99b95974369ba5ad8940bb0290cd0c23cc86de1e12e`,
identico). `gate_cliente.py` copia da 2e
(`13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858`) +
patch 2g; `PATCH_2G.diff` (143 linhas) e o diff integral p/ adocao.
Mecanismo: `_transacao_dono` consulta ROLLBACK dentro do flock, na mesma
transacao do efeito no store; presente => geracao avanca
(`maior_token_visto=token+1`), dono/fila limpos, efeito negado sem chamar
o nucleo, auto-fence local permanente. Aplicado a `autorizar_medicao` e a
pedir/iniciar_drenagem/heartbeat/tentar_exclusivo/registrar_godot;
liberar/abortar_seguro livres (limpeza idempotente). Store ilegivel: dono
fail-closed sem excecao (a 2e propagava excecao em autorizar_medicao).
`acionar_rollback(store_dir)` do coordenador: ROLLBACK + avanco de geracao
atomicos sob o mesmo flock; store corrompido => arquivo cru abre o gate
dos nao-donos e o dono segue negado. Assimetria deliberada: rollback abre
nao-donos (comportamento anterior) e fecha o dono (nenhum efeito novo).

## Testes negativos + estresse (offline, relogio falso)
`testes_rollback_fencing.py` **27/27 PASS**: positivo sem rollback autoriza;
rollback cru em exclusivo nega autorizar + abre gate do nao-dono + latch;
remover ROLLBACK nao ressuscita (mesmo cliente, instancia nova com token
velho, heartbeat); proximo ciclo token maior; rollback em drenagem nega
tentar_exclusivo/autorizar e abre gate; dono zumbi pausado 30s (>renew 12s
e TTL 20s) + rollback do coordenador acorda negado em autorizar/heartbeat/
registrar, inclusive apos remover o arquivo; rollback antes de pedir nao
concede token; rollback em reservado nega drenagem (cordao nunca liga);
abortar apos rollback idempotente; store corrompido fail-closed p/ dono e
gate, rollback cru abre gate sem liberar dono; rollback idempotente limpa
fila (ninguem assume durante rollback). Estresse deterministico: 200 ciclos
exclusivo->rollback->reconcessao, tokens 1..200 estritamente crescentes,
zumbi autorizou 0 vezes.

## Pacote ack atualizado
`PACOTE_ACK_ATUALIZADO.md`: pacote 2f com pre-condicao 4 resolvida pelo
patch prototipado; ack passa a `ack-gate 2g <sha256 do gate adotado>` ou
`sem-render` (ack com gate 2e exige atualizacao ou obediencia confirmada do
dono, registrado); rollback do coordenador via `acionar_rollback`; steer
ROLLBACK atualizado; abort extra p/ negacao por rollback nao anunciado.
Cordao real segue NO-GO ate ack quorum — este patch nao muda adocao 0/20.

## Fontes (pesquisadas nesta frente)
- Fencing token monotonico checado no recurso; lease nao para dono
  pausado/zumbi, checar local antes nao basta (pausa entre checagem e
  efeito), token nunca regride/reusa:
  https://ashishpatidar123.github.io/resources/learning/distributed-systems/2026-11-25-leases-failure-detection-fencing-tokens/
  e https://clustron.io/blog/fencing-tokens-zombie-writer/
  e https://katabench.com/blog/fencing-tokens-distributed-locks
- Kill switch/rollback: checar no ultimo momento responsavel, antes de
  cada efeito/iteracao cara, todo caminho de execucao honra o switch,
  fail-closed p/ o caminho novo e fallback seguro p/ o resto:
  https://dev.to/kendrickberg5327/production-feature-flag-kill-switch-incident-rollback-for-logistics-agents-2b8i
  e https://developerlabs.actiknow.com/custom-software-development/application-feature-kill-switch-architecture/
- Fontes 2d/2e/2f (lease/fencing, cordon/drain, canary/rollback, ack 2PC)
  herdadas.

## Limites / nao provado
Prototipo offline em copia: nao prova adocao real, ack real, obediencia de
frentes vivas, drenagem com renders vivos nem partida medida — pendente da
rodada de ack do coordenador com o pacote atualizado. Residual TOCTOU:
pausa entre `autorizar_medicao` ok e o efeito fora da transacao nao fecha
neste patch (autorizar imediatamente antes, nunca cachear; fechamento total
so com efeito dentro da transacao do recurso). ROLLBACK cru fenceia na 1a
consulta do dono; o helper do coordenador fecha a janela arquivo-sem-geracao.
Checkpoint kit v3 do nascimento; biblioteca unica. Hashes em MANIFESTO.json.
