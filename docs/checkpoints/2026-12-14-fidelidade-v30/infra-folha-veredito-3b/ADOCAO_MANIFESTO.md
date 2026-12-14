# Adoção do manifesto pelas frentes prioritárias (sem tocar no trabalho delas)

Para perna/braços/mãos/rosto (e qualquer frente de corpo): adoção é
**copiar o snippet abaixo para dentro da própria frente** quando forem
montar a folha — nada aqui edita arquivo de outra frente, e adotar não
exige parar render nem mudar harness, só declarar o pacote no formato.

## O que a frente declara (por entrega de folha)

- Renders sem roupa: hide exatamente `dress_001*`+`panties_001*`, nunca
  `body_010*`; DIAG em pacote separado/rotulado, fora da folha normativa.
- Por vista: `<vista>.png` + `<vista>.id.png` (passe de ID, ver
  `RECEITA_PASSE_ID_REAL.md`; sem ID o rótulo não vale e o validador
  estrito recusa a célula).
- Referência por vista: `v30_frame` (V30 lado a lado, mesma
  pose/enquadramento) OU `sem_equivalente_declarado` + `motivo_...`.
- Variantes `antes`/`depois` (ou nomes próprios) cobrindo todas as
  `vistas` declaradas — célula ausente é recusada, não ignorada.

## Snippet (adaptar caminhos; exemplo completo em out/manifesto_exemplo.json)

```python
import sys, json
sys.path.insert(0, "/home/hatch/workspace/scratch/infra-folha-veredito-id-3b-2026-12-14/scripts")
sys.path.insert(0, "/home/hatch/workspace/scratch/infra-folha-veredito-id-2026-12-14/codigo")
from validar_manifesto_estrito import validar_estrito
import folha_veredito as fv, comparador_id
man = json.load(open("manifesto_folha.json"))   # formato do exemplo
validar_estrito(man)                            # recusa antes de renderizar folha
rep = fv.build(man, "out_folha", comparador_id.compare_id)
# folha REF|ANTES|DEPOIS + relatorio.json/md + veredito.json (nasce pendente)
```

## Regras que o validador cobra (testes negativos em resultados/testes.json)

Sem roupa; hide normativo exato; `body_010*` nunca oculto; DIAG fora;
V30 ou sem-equivalente **com motivo** por vista; célula com imagem **e**
ID; vistas não vazias. Gate `max_local` tau 0,04 por par; sugestão
automática nunca aprova — veredito/2 nasce pendente, Lucas/PC/S25 decide.
Hash de imagem/ID/referência mudou ⇒ só aquela vista volta para revisão
(`fv.to_review`); aprovado com hash igual é herdado sem reauditar.
