> Estado: histórico (era 1.3.x, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](../AGENTS.md) e [`docs/INDEX.md`](../docs/INDEX.md).

# ROSE 1.3.5.1.2.2 · Postural Gameplay Integration — Checkpoint

Integração da inteligência postural à experiência principal. Base `0140ee6`,
branch `rose/postural-intelligence-1.3.5.1.2`.

## O que mudou

1. **Habilitação na cena principal**: `postural_intelligence=true` definido em
   `gameplay.gd._ready()` **antes** de `super()`, garantindo que a inicialização dos
   limites da memória (em `lab._ready`) ocorra também no jogo — não apenas na bancada.
   A bancada `postural_lab.tscn` permanece como ferramenta interna.
2. **Memória dirigida por liberação** (correção de qualidade): a captura só dispara após
   uma manipulação (`held → livre`), depois de acomodação (`SETTLE_AFTER_RELEASE`) e
   consolidação (`MIN_STABLE`). Fora disso a memória é um **alvo fixo** que o corpo segue,
   em vez de perseguir o corpo em repouso — eliminando o afundamento ("sag") em pé ocioso.
3. **Manutenção por RMS**: a proximidade ao alvo usa o RMS (barato) e não uma nova captura
   de pose a cada tick; perturbações distantes reduzem a confiança para a recuperação
   procedural reassumir. Captura completa só ocorre enquanto armado ou sem memória.
4. Compatibilidade preservada: Rosé e BUBUROSTO, troca de personagem e reinício de cena
   re-inicializam a memória via nova instância da cena (`character_manager.switch_to`).

## Testes (headless)

- Regressão completa: **61 execuções, 0 falhas**; 155 scripts sem erro.
- `postural_memory_test.gd` (14 asserções) — estados de armação/liberação/sustentação.
- `postural_integration_test.gd` — manipulação sintética do tórax, formação da memória,
  continuidade (maior passo 0,000 m), RMS máx 0,026 m, erro pivô/pele, oscilação, custo
  (~0,7 ms/tick) e persistência após perturbação.

## Limitações

- A memória atua no repouso (`movement==0`); sentar/agachar/caminhar continuam dirigidos
  pelo Action Composer. Posturas no chão (deitada) usam o caminho `floor_pose` próprio.
- Persistência regional de braços sobre superfícies segue pendente.
- Validação em Android real pendente (apenas headless).

## Commits

- `cc9c0a5` — Tornar a memória postural dirigida por liberação.
- `c52a6da` — Habilitar inteligência postural por padrão na experiência principal.

## Próxima ação

Validar no Android: importar, **Executar Projeto**, arrastar um segmento e soltar — a
postura deve se sustentar sem afundar nem voltar forçadamente à anterior.
