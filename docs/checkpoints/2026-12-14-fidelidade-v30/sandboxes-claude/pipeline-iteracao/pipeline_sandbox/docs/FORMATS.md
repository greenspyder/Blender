# Formatos de arquivo (o único acoplamento entre os módulos)

Os três módulos (`checkpoint/`, `renderq/`, `compare/`) não importam uns aos outros.
Eles se encontram só nestes formatos. Todo arquivo é escrito com write-temp + fsync + rename
no mesmo diretório; arquivos `.<nome>.tmp<pid>` são lixo de escrita interrompida e podem ser apagados.

## 1. Checkpoint de frente (`checkpoint/`)

```
<raiz>/<frente>/front.json        spec imutável (criada uma vez)
<raiz>/<frente>/checkpoint.json   estado mínimo para retomar (reescrito a cada etapa)
<raiz>/<frente>/DONE              marcador de conclusão = sha256 do checkpoint final (escrito por último)
<raiz>/<frente>/.lock             flock exclusivo de quem executa a frente (kernel libera se o processo morrer)
```

`front.json`
```json
{"schema":"ckpt/1","front_id":"frente_03","params":{"pose":"reach","resolution":256},
 "steps":[{"name":"1_antes_frente","fn":"render","version":1,"params":{"yaw":0},
           "inputs":[],"outputs":["out/antes_frente.png"]},
          {"name":"8_mosaico","fn":"mosaic","version":1,"params":{},
           "inputs":["out/antes_frente.png", "..."],"outputs":["out/mosaico.png","out/resumo.json"]}]}
```
`inputs` relativos à frente ou absolutos (entrada externa, p.ex. a referência). `version` sobe quando a
função muda de comportamento — invalida o que foi feito com a versão antiga.

`checkpoint.json`
```json
{"schema":"ckpt/1","front_id":"frente_03","seq":17,"updated_at":1765720000.1,"status":"running",
 "params":{...},"steps_declared":["1_antes_frente","..."],
 "current_step":null,"next_step":"5_depois_frente",
 "completed":{"1_antes_frente":{"key":"<sha256 da chave>","inputs":{},"outputs":{"out/antes_frente.png":"<sha256>"},
                                "duration_s":0.47}}}
```
Chave da etapa = sha256(nome, fn, version, params da frente + da etapa, sha256 de cada entrada).
Regra de retomada: pula ⇔ chave registrada == chave atual **e** cada saída existe com o sha256 registrado.

## 2. Pedido e resultado da fila (`renderq/`)

```
<spool>/requests/<id>.json    pedido        <spool>/cancel/<id>      cancelamento (arquivo vazio)
<spool>/results/<id>.json     resultado     <spool>/cas/<chave>.png  render (+ .id.png, .meta.json)
<spool>/metrics.jsonl         uma linha por pedido concluído/cancelado
<spool>/STOP                  pede ao daemon para sair quando ocioso
```
Pedido:
```json
{"id":"frente_04-a1b2","front":"frente_04","scene":{"pose":{...},"segment_scale":{},"defects":[]},
 "camera":{"yaw":45,"elev":5,"pan_px":[0,0]},"resolution":256,"priority":50,
 "awaiting_human":false,"supersede_key":"slot_braco","submitted_at":1765720000.0}
```
`supersede_key`: no mesmo (frente, slot) só o pedido mais novo é renderizado; os outros saem como `obsoleto`.
Chave de render (dedup) = sha256(scene, camera, resolution, versão do motor, hash dos assets).

Resultado:
```json
{"id":"...","front":"...","ok":true,"key":"...","image":".../cas/<chave>.png","id_image":"...",
 "sha256":"...","cache_hit":false,"coalesced_with":null,"t_submit":0,"t_pick":0,"t_done":0,
 "queue_s":3.2,"render_s":0.46,"engine_cold_start_paid_s":0.0}
```
Cancelado: `{"id":..., "ok":false, "cancelled":true, "reason":"cancelado pela frente" | "obsoleto (...)"}`.

## 3. Protocolo do motor (JSON por linha, stdin → stdout)

O motor segura o lock do projeto (`<projeto>/.engine.lock`, flock) durante toda a vida.
```
<- {"event":"ready","engine_version":"sim-1.0","asset_hash":"...","pid":123,"cold_start_s":1.5}
-> {"op":"render","id":"...","scene":{...},"camera":{...},"resolution":256,"out":"/abs/x.png"}
<- {"id":"...","ok":true,"sha256":"...","id_sha256":"...","render_s":0.45}
-> {"op":"quit"}
```
`engine/engine_sim.py` implementa direto; `engine/godot_bridge.py` traduz para TCP e o
`engine/godot/render_server.gd` responde (não testado aqui).

## 4. Pacote de comparação (`compare/`)

Manifesto de entrada:
```json
{"package_id":"demo-0001","comparator":"compare.comparator_stub:compare","usar_id":false,
 "vistas":["frente","tres_quartos","lado","costas"],
 "referencia":{"frente":{"image":"ref_frente.png","id":"ref_frente.id.png"}},
 "variantes":{"antes":{"frente":{"image":"..."}},"depois":{"frente":{"image":"..."}}},"top_k":5}
```
Interface do comparador: `fn(candidate_rgb, reference_rgb, id_pair=None) -> {"discrepancies":[...], "global":{...}}`;
cada discrepância precisa de `nome, bbox[x0,y0,x1,y1], tipo, severidade, severidade_rotulo, visibilidade`.

Saída: `folha.png`, `relatorio.json` (pares variante/vista com discrepâncias ordenadas,
`sem_referencia`, `regressoes`, `recortes`, `escala_celulas`), `relatorio.md`, `veredito.json` (rascunho).

## 5. Veredito (`compare/verdict.py`)

```json
{"schema":"veredito/1","package_id":"demo-0001","autor":"fulano","comparador":"compare.comparator_stub:compare",
 "vistas":{"frente":{"depois":{"status":"reprovado","sugestao_auto":"reprovar","discrepancias":["D1"],
                              "imagem_sha256":"...","referencia_sha256":"...","notas":"coxa engrossou"}}},
 "proxima_acao":"corrigir coxa_e"}
```
`status` ∈ aprovado | reprovado | pendente. Reprovado exige discrepância ou nota; qualquer reprovação exige
`proxima_acao`. A frente seguinte chama `verdict.to_review(veredito_anterior, relatorio_novo)` e só revisa
vistas novas, não aprovadas, ou cujo hash de imagem/referência mudou.
