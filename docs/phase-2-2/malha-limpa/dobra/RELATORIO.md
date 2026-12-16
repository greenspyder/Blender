# Babado da dobra na malha limpa — diagnóstico + reparo de pesos (2026-12-15 noite)

Sem Godot, sem commit. `export/hibana_limpa.glb` intacto (sha `65dcf9e8…cb93e`).

## Entregas nesta pasta
- `reparar_dobra.py <entrada.glb> <saida.glb> [--limiar 0.12] [--medial]` —
  adaptação autocontida de `retomada3-buracos/scripts/fechar_buracos.py`
  (difusão espelhada L/R só nas arestas com salto de peso L1 > limiar na
  máscara da dobra; conjunto thigh/thigh.001/pelvis L/R + spine/spine.001;
  massa por vértice preservada; pele+roupa mesma fórmula). Guardas: recusa
  saída = entrada e saída dentro de `export/`. Prova byte a byte embutida.
- `hibana_limpa_dobra.glb` — variante teste, sha256
  `2da944e76de6dedc9e69fcd016330ddc2bb36e0299ef6352dd8bd98e3e413f44`,
  mesmo tamanho da limpa (8.896.256 B). **Só JOINTS_0/WEIGHTS_0 mudaram**:
  10.581 bytes diferentes, 0 fora desses accessors; POSITION/NORMAL/UV
  byte a byte idênticos em todas as prims (script verifica e imprime).
  Vértices tocados: body.011 prim0 579, body.010 (casaco) 112, dress.001 132.
- `hibana_limpa_dobra_medial.glb` — idem + estágio medial do original
  (`--medial`), sha `6f2e5628…d11b8`. **Não é a recomendada** (abaixo).
- `medir_dobra.py` + `medir_saida.txt` — degraus + esticamento LBS em python
  (BASE_POSE dos .gd do harness, sem corretivos; cola ORG=DEF não afeta a dobra).
- `hibana_ce3b786.glb` — GLB atual extraído do objeto git `ce3b786`
  (sha `348dce87…01ea`, 16.204.268 B; a wt do harness já tinha a limpa por cima).

## Diagnóstico (body.011 prim0, máscara da dobra, 1.849 arestas na limpa)
Degrau = salto de peso L1 entre vizinhos no conjunto REL, espelhado no sulco.

| | L1>0,12 | L1>0,25 | L1>0,50 | p95 | máx |
|---|---|---|---|---|---|
| limpa v0 (fonte, sem reparo) | 588 | 160 | 50 | 0,413 | 0,532 |
| atual ce3b786 (com reparo 4154991)* | 541 | 69 | 27 | 0,196 | 0,709 |
| **variante limpa+dobra** | **40** | **0** | **0** | **0,119** | **0,143** |
| variante + medial | 281 | 32 | 0 | 0,182 | 0,372 |

\* ce3b786 tem outra casca/topologia (2.562 arestas na máscara) — comparação
de ordem de grandeza, não par a par. Mesmo reparado, ele mantém degraus
fortes no sulco (|x| med 0,003 nos L1>0,25), onde a máscara não atua.

- Degraus fortes da limpa concentrados em y≈0,86 (p10–p90 0,84–0,87),
  |x| med 0,077, z med −0,039: a transição thigh→thigh.001 logo abaixo da
  dobra — a fileira que em flexão abre o babado. Massa na máscara é quase
  toda DEF-thigh L/R (165/170 de 424 vértices); DEF-ass ≈ 0, pelvis/spine
  pequenos — a nádega limpa segue a coxa, como na fonte.
- Não há degrau lateral fora da máscara: posterior y 0,78–1,10 tem
  |x| máx 0,175 (quadril estreito da v0), dentro do alcance lateral da
  máscara (|x|<0,18–0,24). O "lateral" do babado está coberto.

## Esticamento LBS (tris da dobra, razão de aresta posado/repouso)
| pose | limpa p95/máx | variante p95/máx | >2× e repouso>5mm limpa→variante |
|---|---|---|---|
| base | 1,16 / 1,63 | 1,17 / 1,85 | 0 → 0 |
| ride | 1,73 / 4,19 | 1,66 / 5,39 | 28 → 23 |
| boner | 1,63 / 3,88 | 1,53 / 5,06 | 20 → 20 |

Deslocamento variante vs limpa: base máx 2,7 mm na região (fora ≤0,11 mm);
ride/boner p95 6,0/5,4 mm, máx 13,2/11,9 mm na região, fora ≤0,68 mm.
Ou seja: base praticamente intacta; em flexão a massa da dobra se move
~6–13 mm — é o efeito pretendido, mas só o render diz se lê melhor.
A cauda (máx, flips 28→31 ride) piora numa aresta curta de 3,1 mm em
(−0,08, 0,98, −0,075): o reparo desloca parte do gradiente para a borda
da máscara (faixa posterior y 0,76–0,82 ganha degraus >0,25: 0→86).
Limiar 0,08 e máscara em y mais larga foram testados e pioram a cauda
(>2×&>5mm ride 78–86) — mantidos máscara e limiar originais.

## Desvios do original, medidos
1. **Estágio medial desligado por padrão** (opt-in `--medial`): na limpa ele
   reintroduz degraus (281 vs 40 arestas >0,12) e desloca o períneo até
   17,5 mm já na base (vértices x±0,004, y≈0,90, z≈+0,01). Na malha velha
   fechava a teia entre as coxas, que a folha da limpa não mostra.
2. **Leitura de pesos acumula (`+=`)**: o original atribuía (`=`) e um slot
   de padding peso 0 com a mesma junta zerava o peso lido (28 vértices no
   ce3b786; a repack antiga criava esse padding com `top[0]`). Padding agora
   é junta 0 — mesmo peso 0, semântica idêntica, sem duplicar junta no slot.

## Riscos / próximo passo
- Numérica não é veredito: renderizar `hibana_limpa_dobra.glb` no harness
  (ride/boner posterior+zpost, sem roupa de verdade) ao lado da limpa v0.
  Se o babado persistir, o suspeito seguinte é a borda inferior da máscara
  (y≈0,78) e o sulco, não mais difusão (limiar menor já piorou a cauda).
- Aplicar **uma vez** sobre export fresco: reaplicar sobre a variante toca
  mais 173 vértices (truncamento top-4 + borda) — não é idempotente.
- Casaco (body.010) e vestido também foram repesados (mesma fórmula, como
  no original); conferir se a roupa acompanha sem aba nova em flexão.
- S25 não provado; 0.1 aberto.
