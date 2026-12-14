# Implementacao 2g — patch rollback/fencing do dono (copia scratch)

Base 2f fechada (RELATORIO 187c8ef7…, MANIFESTO b6fe254f… 17/17, pacote
bc408d94…): ROLLBACK abria gate dos nao-donos mas nao fenceava o dono.
Bases 2d/2e/2f NAO editadas: `slot.py` copia pristine da 2d (sha256
8d423a87…, identico), `gate_cliente.py` copia da 2e (13238b4c…) + patch
2g, diff integral em `PATCH_2G.diff` (143 linhas) para revisao/adocao.

Patch (so gate_cliente.py da copia):
- `_transacao_dono(onde, fn)`: consulta ROLLBACK DENTRO do flock do store,
  na mesma transacao do efeito; presente => avanca geracao
  (`maior_token_visto=token+1`), limpa dono/fila, nega sem chamar o efeito,
  auto-fence local permanente p/ o token. Store ilegivel => dono
  fail-closed sem excecao (antes autorizar_medicao propagava excecao).
- Aplicado a autorizar_medicao (centro do achado) e a todo caminho de
  efeito do dono: pedir, iniciar_drenagem, heartbeat, tentar_exclusivo,
  registrar_godot. liberar/abortar_seguro livres (limpeza idempotente).
- `acionar_rollback(store_dir)`: coordenador cria ROLLBACK sob o mesmo
  flock + avanca geracao na mesma transacao (zumbi fenceado no store antes
  de consultar); store corrompido => arquivo cru abre gate dos nao-donos e
  dono segue negado. Idempotente.
- Remover ROLLBACK nao ressuscita token (fencing monotonico no store, nao
  so latch local — instancia nova com token velho tambem negada).
- Assimetria: ROLLBACK abre nao-donos (comportamento anterior) e fecha o
  dono (nenhum efeito exclusivo novo). Fila NAO declarada unico caminho.

Residual honesto: pausa entre autorizar_medicao ok e o efeito fora da
transacao continua possivel (TOCTOU classico); mitigacao = autorizar
imediatamente antes, nunca cachear; fechamento total so com o efeito
dentro da transacao do recurso. Arquivo ROLLBACK cru (sem helper) fenceia
na 1a consulta do dono; entre criar o arquivo e essa consulta, so o gate
dos nao-donos ja abriu — dono pausado nao age enquanto pausado, e ao acordar
e negado. Sem Godot/cordao real/integracao nesta frente.
