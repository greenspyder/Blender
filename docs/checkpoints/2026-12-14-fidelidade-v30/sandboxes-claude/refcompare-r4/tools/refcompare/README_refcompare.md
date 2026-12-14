# refcompare — comparador de referência por região (Godot 4.7.2) — rodada 4

Ferramenta genérica que transforma "há diferença aqui" em **o que difere, onde, quanto e o que corrigir primeiro**,
comparando uma imagem candidata com uma referência. Tudo procedural: o sandbox gera as próprias imagens de teste
(um manequim de elipsoides com passe de ID). Nenhum asset externo.

## Status — leia primeiro

- **Godot não estava disponível no ambiente onde isto foi construído. O código GDScript NÃO foi executado.**
  Todas as medições abaixo vêm do **espelho em Python** (`python_mirror/`), que implementa o mesmo algoritmo
  função por função. O autoteste do Godot verifica a paridade com esses números (tolerâncias no topo de
  `refcompare_selftest.gd`) e escreve `PARIDADE OK/DIVERGE` em `results/godot/VEREDITO_<conjunto>.md`.
- A revisão do GDScript foi manual (sem parser disponível). O primeiro `--headless` pode acusar erro de
  sintaxe/tipagem que eu não vi. Nesse caso, o log aponta a linha.
- **Veredito pela letra: NÃO PASSA em nenhuma das quatro rodadas** (v1–v4). Na rodada 4 (a atual), a falha está
  em C1, C6 e C8. Causas: uma farpa pele sobre pele de 7 px, visível para o oráculo (0,056) mas abaixo de τ depois do
  alinhamento (0,043), caiu na região errada; e a coxa −6 % saiu com o tipo certo, mas sem a direção "menor". Detalhes
  na seção "Rodada 4". Os critérios foram escritos antes e não foram mudados depois.

## Comando

```bash
# autoteste completo (DEV + TESTE + TESTE-2 + TESTE-3), saídas em res://results/godot/
godot --headless --path /caminho/do/projeto --script res://tools/refcompare/refcompare_selftest.gd -- --conjunto=todos

# um conjunto só: --conjunto=dev4 | teste4 | teste | teste2 | teste3 | dev
# "todos" = dev4, teste, teste2, teste3, teste4. O veredito v4 é o de teste4; os outros servem para paridade.

# uso real: candidata contra referência (mesmo tamanho; enquadramento pode diferir)
godot --headless --path /caminho/do/projeto --script res://tools/refcompare/refcompare_cli.gd -- \
  --ref=/abs/ref.png --ref_ids=/abs/ref_ids.png --cand=/abs/cand.png --cand_ids=/abs/cand_ids.png --out=/abs/saida
```

O código de saída do autoteste é 0 se a paridade com o Python (`results/python_mirror_v4/resumo_*.json`) bater em
todos os conjuntos, e 1 caso contrário. A paridade agora inclui a classe de visibilidade de cada defeito e o número de
secundários.
O tempo não foi medido no Godot; minha estimativa é de alguns minutos para `todos` (GDScript puro, 240×480).

Espelho Python (para reproduzir as medições daqui): `cd tools/refcompare/python_mirror && python3 selftest.py teste4 ../../../results/python_mirror_v4 && python3 verdict4.py ../../../results/python_mirror_v4/resumo_teste4.json teste4`
(precisa de numpy, scipy, opencv-python).

## Desenho (e de onde veio cada escolha)

Entradas por vista: referência RGBA (alfa = cobertura) + **passe de ID** (rótulo por pixel), candidata RGBA
(+ passe de ID opcional). Rótulos: cabeca, cabelo, peito_E/D, barriga, nadega_E/D, coxa_E/D, braco_E/D, outros
(E/D = lado **da personagem**). São duas vistas (frente e costas), porque nádega não aparece de frente nem peito de costas.

1. **Alinhamento antes de medir** — similaridade (translação, escala, rotação), inicializada por momentos da
   silhueta e refinada por descida coordenada minimizando a soma **L1** de |α_ref − α_cand∘T|, primeiro numa grade
   grossa e depois numa faixa de 8 px em torno da borda. O L1 sobre a silhueta é robusto a defeito local: um defeito de
   área A custa A, e "explicá-lo" deslocando tudo custa perímetro × deslocamento. A ideia de registro por
   coeficiente de correlação (ECC) e por correlação de fase/Fourier–Mellin orientou o modelo de transformação
   (similaridade) e a inicialização grosso→fino. O resíduo é declarado (`residuo_px` = |Δα| médio por pixel de borda).
   **Fora do quadro** (v3): pixel cuja posição na candidata cai fora da imagem não é comparado e é declarado.
2. **Mapa de erro** — diferença de luminância por pixel. Na faixa de borda (alfa parcial **ou** degrau de
   luminância > 0,05/px, que é a borda de oclusão interna) aplica-se **tolerância por intervalo**: o erro é a distância de C(p)
   ao intervalo [mín, máx] de R na 3×3, e vice-versa. Isso generaliza a detecção de antialiasing do pixelmatch
   (que ignora pixels em rampa de intensidade). Depois vem a média 5×5 ("erro local", a estatística que você já validou)
   e o limiar τ_vis. Mapas locais em janela seguem a linha de SSIM/FLIP: o mapa de erro é o produto, não um escalar.
3. **Regiões semânticas** — cada blob (componente conexa de e_w > τ_vis) é atribuído à região pela maioria dos
   rótulos (com os rótulos "crescidos" 12 px para fora, para pegar o que sai da silhueta). Se a candidata tem passe de ID
   e um rótulo **invadiu** em forma estreita (farpa), o blob é desse rótulo (v2). A **direção** vem da comparação
   de rótulos: área (maior/menor), centróide (mais alto/baixo) e separação do par E/D (mais separado/junto). É a
   avaliação por classe dos benchmarks de parsing humano (IoU por parte), mas medindo direção em vez de só sobreposição.
4. **Silhueta como curva** — varredura por linha (bordas ~verticais) e por coluna (~horizontais), com borda
   subpixel em α = 0,5. Cada borda da referência é casada com a borda da candidata de mesma polaridade. O desvio sai em
   px e mm (escala declarada: corpo = 1650 mm), com + = candidata para fora. O perfil por altura vai para
   `perfil_silhueta_<vista>.csv`, e os trechos fora/dentro de τ_sil para o JSON. **Curvatura**: d''(t) do desvio ao
   longo da borda (κ_cand − κ_ref ≈ d''), de modo que dobra/farpa aparece como pico. Distâncias a contorno são locais, ponto a ponto, e não
   um Hausdorff global: a literatura de avaliação de contorno aponta justamente que o Hausdorff dá um número só e
   esconde onde está o erro.
5. **Tipo, em regras ordenadas** — farpa (invasão estreita para fora: comprimento ≥ 2,5 px e ≥ 1,5 × largura) →
   dobra (idem para dentro) → massa deslocada/maior/menor (mudança de região: deslocamento relativo vs. mudança de
   tamanho relativa) → vinco (interno e alongado ≥ 3:1 nos momentos do erro bruto) → sombreamento.
6. **Impacto e ordem** — impacto = Σ e_w no blob (massa de erro: área × contraste). Blobs da mesma
   (região, tipo) são unidos. Entre as vistas, vale a maior. Uma entrada de outra vista com < 25 % do impacto
   é dobrada na principal ("também visível").

Saída por caso: `relatorio.json` (máquina), `relatorio.txt` (humano), `perfil_silhueta_*.csv`, `painel_*.png`
(referência | candidata alinhada | mapa de erro local | caixas). Cada discrepância traz região, tipo, impacto, erro
local máx., área, direção, confiança (detecção e tipo), motivo, trechos de silhueta e sugestão de correção.

## Rodada 4: visibilidade mínima e supressão de secundários

### Regra de visibilidade (pré-registrada)
Cada defeito plantado é medido por um **oráculo**: render da verdade com câmera idêntica, só aquele defeito, o mesmo
e(p)/e_w do comparador e nenhum alinhamento. V = maior pico de e_w entre as duas vistas.

| Classe | Condição | Consequência |
|---|---|---|
| visível | V ≥ 0,05 (1,25 × τ_vis) | detecção exigida (C1); tipo (C5) e direção (C6) contam |
| zona de limiar | 0,04 ≤ V < 0,05 | não exigido, não penaliza, resultado registrado |
| abaixo do visível | V < 0,04 | não exigido; se reportado, vira "detectado acima do controle", não falso positivo |

O desenho segue o que métricas de visibilidade profissionais fazem: elas produzem um mapa de probabilidade de
detecção por região, não um sim/não global. O limiar é um ponto escolhido na função psicométrica (tipicamente 75 %),
e a faixa de guarda de 25 % cobre a incerteza perto desse ponto. Ela também cobre a divergência já medida entre o
pico alinhado e o oráculo (até ~2×).

### Regra de supressão de secundários (pré-registrada)
- **S0**: só com passe de ID da candidata; sem passe, nada é suprimido (o relatório avisa).
- **S1**: farpa/dobra e atribuição de região por invasão exigem largura média ≥ 1 px. A fita de oclusão de 1 px do
  antigo T12 deixou de virar "farpa".
- **S2**: B vira **secundária de A** se A é massa_deslocada/maior/menor de outra região, com impacto maior; B não
  é farpa nem dobra; ≥ 20 % dos pixels de B mudaram de rótulo; e ≥ 50 % desses envolvem a região de A. B sai da
  lista principal e vai para `secundarios`, com `causa` e a sugestão "corrigir a causa primeiro". Nada é apagado.

A ideia combina três práticas. Correlação de alarmes: o alarme-sintoma é ligado à causa raiz e rebaixado de
prioridade, e resolver a causa resolve os sintomas. Non-max merging: em vez de descartar a detecção redundante, ela é
fundida. E a cautela clássica do NMS guloso, que pode suprimir coisa real. Por isso a regra exige evidência de rótulo
(e não só proximidade) e protege farpa e dobra.

### Medições — TESTE-4 (held-out da rodada 4, vale como veredito)

| Caso | max e_w (frente / costas) | Lista principal | Secundários | Defeito: classe (oráculo) → tipo [direção] |
|---|---|---|---|---|
| T18 limpo, corte lateral e pés | 0,0170 / 0,0170 | 0 | 0 | — |
| T19 limpo, corte na cabeça | 0,0147 / 0,0147 | 0 | 0 | — |
| T20 vinco 15 px raso | 0,0454 / 0,0170 | 1 | 0 | barriga: zona de limiar (0,0455) → vinco |
| T21 coxa E −6 % | 0,0333 / 0,0776 | 2 | 0 | coxa_E: visível (0,0765) → massa_menor **[sem direção]** |
| T22 farpa 7 px pele sobre pele | 0,0433 / 0,0170 | 1 | 0 | peito_E: visível (0,0564) → **não detectado** (saiu "outros/sombreamento") |
| T23 peito E 5 px para fora | 0,1640 / 0,0170 | 1 | 0 | peito_E: visível → massa_deslocada [mais separado] |
| T24 coxa D 7 px para baixo | 0,4119 / 0,2335 | 1 | 0 | coxa_D: visível → massa_deslocada [mais baixo] |
| T25 braço D 4 px para fora | 0,5872 / 0,6027 | 1 | 0 | braco_D: visível → massa_deslocada [mais alto, mais separado] |
| T26 peito E −10 %, com ID | 0,1081 / 0,0147 | 1 | 0 | peito_E: visível → massa_menor [menor] |
| T27 peito E −10 %, sem ID | 0,1081 / 0,0147 | 2 | — (desligada) | peito_E: visível → sombreamento (esperado sem ID) |
| T28 múltiplo | 0,1844 / 0,5277 | 3 | 1 | nádega E → massa_deslocada [mais baixo]; coxa D → vinco; braço E → farpa |

Secundário rebaixado em T28: "coxa_E/sombreamento ← massa_deslocada em nadega_E" (correto). Antes da supressão havia 2
secundários falsos no TESTE-4; depois, 1. O que restou é o T22, que não é efeito de vizinho: é o próprio defeito
atribuído à região errada. Nenhum defeito real foi suprimido. No DEV-4, o caso do antigo T4 ("massa_menor outros" ←
peito D deslocado) também foi rebaixado corretamente.

### Veredito v4 (TESTE-4): **NÃO PASSA**

| Critério | Resultado | Detalhe |
|---|---|---|
| C1 FN entre visíveis = 0 | NÃO PASSA | 9/10; falta T22 (farpa pele sobre pele, oráculo 0,056) |
| C2 FP = 0 | PASSA | 0 |
| C3 ordenação (visíveis) | PASSA | deslocamento > vinco > farpa = oráculo |
| C4 alinhamento | PASSA | pior: 0,009 px, 0,009 %, 0,004° |
| C5 tipo ≥ 80 % | PASSA | 9/10 |
| C6 direção | NÃO PASSA | T21: tipo massa_menor certo, direção vazia |
| C8 secundários falsos restantes = 0 | NÃO PASSA | 1 (T22, região errada do próprio defeito) |
| margem limpo ≤ 0,02 | OK | 0,0170 |

Causas, sem correção nesta rodada (corrigir agora seria pós-hoc):
1. **T22**: depois do alinhamento, só 6 px da farpa passam de τ (pico 0,043 contra 0,056 do oráculo). Fragmento
   pequeno demais para contar como invasão, então a região cai na maioria ("outros"). É o teto de contraste pele sobre
   pele, agora dentro da faixa visível.
2. **T21**: área −5,8 %, logo abaixo do portão de 3 % de raio que o texto de direção exige. O tipo veio do fallback de
   silhueta, que não preenche direção. É uma inconsistência entre tipo e direção.

Pós-hoc (não vale como veredito), com o código v4: TESTE-2 e TESTE-3 passam com a regra de visibilidade (o braço −10 %
fica "abaixo do visível", e a farpa de T12 fica na "zona de limiar"). No TESTE antigo houve uma **regressão** de S1: a
farpa da cabeça sobre o cabelo ainda é detectada, mas deixa um fragmento extra "cabelo/sombreamento" (falha C8).

Propostas para uma rodada 5 (não aplicadas): (a) direção "menor"/"maior" sempre que o tipo vier do fallback de
silhueta; (b) blob com rótulo mudado em ≥ 50 % dos pixels atribuído à região que ganhou pixels, mesmo sem forma de
farpa; (c) agrupar fragmentos da mesma região com tipos diferentes (T21, T27 e o antigo T7 têm um fragmento
"sombreamento"/"vinco" pequeno junto do item principal).

## Limiares (declarados antes de rodar — `CRITERIOS.md`)

| | |
|---|---|
| τ_vis (erro local 5×5) | 0,04 |
| τ_sil (silhueta) | 1,5 px |
| Diferença zero visível | max e_w ≤ 0,04 **e** \|desvio de silhueta\| ≤ 1,5 px |
| Margem exigida no caso limpo | max e_w ≤ 0,02 (senão, limiar inválido) |

Nos casos limpos o máximo medido foi 0,0175 (margem OK, mas apertada: 0,0175 contra 0,02). Com ida e volta por
PNG de 8 bits, o caso limpo deu 0,012–0,013 e o vinco de 15 px e a farpa de 3 px continuaram detectados com o tipo
certo.

## Protocolo e vereditos

Três rodadas. Cada uma tem conjunto de ajuste (DEV) e conjunto held-out **novo**, congelado antes de escrever o código
daquela rodada. Todos os desvios estão registrados com data em `CRITERIOS.md`.

| Rodada | Mudança | Held-out | Veredito | Causa da falha |
|---|---|---|---|---|
| v1 | — | TESTE (T0a–T7) | **NÃO PASSA** (C1, C3) | farpa de 5 px da cabeça desenhada por cima do cabelo: blob no lugar certo, mas atribuído a "cabelo" |
| v2 | região pela invasão estreita; dobra entre vistas | TESTE-2 (T8–T12) | **NÃO PASSA** (C1, C2, C3, margem) | câmera de T8 corta os pés: "fora do quadro" lido como "vazio" (bug real). Farpa de 5 px pele sobre pele com massa de oráculo 0,31, que cai abaixo de τ depois da reamostragem |
| v3 | máscara fora-do-quadro | TESTE-3 (T13–T17) | **NÃO PASSA** (C1, C3, C6) | massa menor do braço E (−10 % nos raios) **invisível até para o oráculo** (0,55 px por borda < τ_sil; massa de erro de oráculo = 0). O critério C1 exigia detectar todo defeito plantado, mesmo abaixo do limiar. Falha de desenho do meu caso, mas vale a letra |
| v4 | visibilidade pelo oráculo; supressão de secundários; largura mínima de invasão | TESTE-4 (T18–T28) | **NÃO PASSA** (C1, C6, C8) | farpa pele sobre pele de 7 px visível para o oráculo, mas abaixo de τ depois do alinhamento (região errada); coxa −6 % sem direção |

v3 em TESTE: PASSA em todos os critérios. v3 em TESTE-2: falha só na farpa pele sobre pele. **Os dois são pós-hoc e não valem
como veredito.**

### Medições v3 — TESTE-3 (held-out, vale como veredito)

| Caso | max e_w (frente / costas) | Discr. | FP | Defeito → tipo obtido (impacto; oráculo) | Erro de alinhamento (px / % / °) |
|---|---|---|---|---|---|
| T13 limpo, corte nos pés | 0,0133 / 0,0133 | 0 | 0 | — | 0,034 / 0,017 / 0,002 |
| T14 limpo, corte na cabeça | 0,0175 / 0,0175 | 0 | 0 | — | 0,011 / 0,007 / 0,003 |
| T15 vinco 30 px, com corte | 0,1452 / 0,0133 | 1 | 0 | barriga → vinco (19,86; 20,22) | 0,034 / 0,017 / 0,002 |
| T16 peito D −12 % | 0,2382 / 0,0140 | 1 | 0 | peito_D → massa_menor, "menor" (51,09; 57,63) | 0,042 / 0,030 / 0,002 |
| T17 múltiplo | 0,1941 / 0,1970 | 2 | 0 | coxa_D → farpa (5,33; 5,43); braco_E → **não detectado** (0; 0); coxa_E → vinco (14,44; 14,70) | 0,046 / 0,021 / 0,001 |

Taxas no TESTE-3: FN 1/5 (o defeito com oráculo = 0), FP 0 em 5 casos (2 limpos). Somando os três held-outs, pela
rodada vigente em cada um: 9 + 6 + 5 = 20 defeitos plantados, 3 FN (um por rodada) e 4 discrepâncias espúrias,
todas no TESTE-2 e todas pelo mesmo motivo (corte dos pés nos 4 casos com a câmera de T8; corrigido no v3).
Tabelas completas de DEV, TESTE e TESTE-2 em `results/python_mirror_v3/`.

Correção de contagem (só relatório): o script de veredito contava duas vezes a discrepância de caso limpo (como FP
e como "discrepância em caso limpo"). O v2 dizia "FP = 5"; o certo é 4. Nenhum PASSA/NÃO PASSA mudou. Os arquivos
de veredito foram regenerados.

### Varreduras de sensibilidade (caracterização, só vista frontal, câmera T0a)

| Defeito | Detecta a partir de | Tipo certo a partir de |
|---|---|---|
| Vinco (profundidade 0,35) | 4 px de comprimento | 10 px (abaixo disso: "sombreamento") |
| Vinco de 15 px | profundidade 0,12 (pico 0,053) | idem |
| Farpa na silhueta (base 2 px) | 1 px | 3 px (abaixo: "sombreamento") |
| Farpa pele sobre pele | 8 px | 8 px |
| Massa menor coxa (raios x/z) | −5 % | −7 % (−5 % sai "sombreamento") |
| Massa menor braço (raios x/z) | −15 % | −15 % |
| Deslocamento do peito | 1,5 px | 1,5 px |

Arquivo: `results/python_mirror_v3/varreduras_sensibilidade.json`.

## Tetos honestos (o que ele não distingue)

- **Abaixo de ~1 px de mudança de silhueta com sombreamento suave, a diferença é invisível por definição.** A tolerância de
  borda absorve ±1 px. Braço −10 % e coxa −3 % saem como "zero visível".
- **Contraste baixo**: farpa pele sobre pele (mesmo albedo) só aparece a partir de ~8 px. Perto do limiar, o pico
  medido depois do alinhamento difere do oráculo em até ~2× para cima ou para baixo (coxa −5 %: 0,047 contra 0,023 do oráculo;
  peito deslocado 1,5 px: 0,097 contra 0,042).
- **Pose e câmera 3D**: só similaridade 2D. Câmera com guinada ou pose articulada diferente (braço levantado) não
  é compensada. Aparece como diferença regional (massa deslocada) e não dá para separar "pose" de "modelagem"
  numa imagem só.
- **Sem passe de ID da candidata**: massa interna sem mudança de silhueta (peito menor visto de frente) sai como
  "sombreamento", sem direção.
- **Efeitos secundários de oclusão**: deslocar uma região muda o rótulo visível da vizinha. Pode surgir um item
  secundário errado: "massa_menor outros" em T4, e "farpa" de 1 px × 28 px na nádega E em T12, porque a fita de oclusão
  de 1 px passa na regra de invasão estreita. Correção provável: exigir largura média ≥ 1 px na invasão. Não foi
  aplicada porque exigiria uma rodada nova com held-out novo.
- **Tipo para defeitos pequenos**: vinco < 10 px e farpa < 3 px são detectados, mas tipados como "sombreamento".
- **Fora do quadro**: o que a candidata cortou não é comparado. É declarado no relatório, não avaliado.
- **Supressão de secundários depende do passe de ID** e de evidência de rótulo. Uma farpa real de outra região que
  caia exatamente na faixa que a região deslocada ganhou/perdeu continua protegida por ser farpa. Já um sombreamento
  real nessa faixa seria rebaixado; não testado.
- **Fragmentos da mesma região** com tipo diferente (pequeno "sombreamento" ou "vinco" junto do item principal)
  ainda aparecem na lista principal. Não são falsos positivos nem secundários de vizinho, mas são ruído.
- Direção pode trazer componente extra pequeno (T25: "mais alto" além de "mais separado", porque o centróide
  visível sobe 0,5 px).
- Classificação por regras ajustadas num manequim de elipsoides. Em malha real, os limiares de forma (2,5 px, 1,5×,
  3:1) precisam ser revalidados com casos plantados no próprio personagem.

## Usando com renders reais do Godot

- **Cor**: `SubViewport` com `transparent_bg = true`, para que o alfa seja a cobertura. Referência e candidata do mesmo
  tamanho.
- **Passe de ID**: o mesmo frame renderizado com material unshaded por região, com cor = ID/255 no canal R
  (sem AA, sem tonemapping, com MSAA e FXAA desligados nesse passe).
- Rode as duas vistas e una você mesmo (o CLI é por vista), ou adapte `merge()` do autoteste.

## Arquivos

- `tools/refcompare/refcompare_figure.gd`: manequim procedural + defeitos plantados (vinco, massa, deslocamento, farpa, dobra)
- `tools/refcompare/refcompare_core.gd`: alinhamento, mapa de erro, regiões, silhueta, classificação
- `tools/refcompare/refcompare_selftest.gd`: autoteste (casos congelados, oráculo, veredito C1–C7, paridade)
- `tools/refcompare/refcompare_cli.gd`: comparação de imagens reais
- `tools/refcompare/python_mirror/`: espelho Python (`figure.py`, `compare.py`, `selftest.py`, `verdict.py` para v1–v3,
  `verdict4.py` para v4, `sweep.py`)
- `tools/refcompare/CRITERIOS.md`: critérios, casos e desvios, com data
- `results/python_mirror*/`: resultados das quatro rodadas (v1–v4), com vereditos e pós-hoc separados; v4 em
  `results/python_mirror_v4/` (`VEREDITO_v4_TESTE4.md`, `DEV4_v4.md`, `POSHOC_v4_em_*.md`, e por caso `relatorio.json`
  com `discrepancias` e `secundarios`)

Não há componente temporal (são imagens estáticas), então a regra de validar em 60 s contínuos não se aplica aqui.

## Fontes

Rodada 4 (visibilidade e supressão):
- HDR-VDP-2 (Mantiuk et al., SIGGRAPH 2011): mapa de probabilidade de detecção, que cai com luminância baixa e mascaramento — https://www.cl.cam.ac.uk/~rkm38/pdfs/mantiuk11hdrvdp2.pdf
- HDR-VDP (MPI): o VDP gera um mapa de probabilidade de notar a diferença por parte da imagem — https://resources.mpi-inf.mpg.de/hdr/vdp
- HDR-VDP-3 (tarefa de detecção calibrada em dados psicofísicos) — https://arxiv.org/pdf/2304.13625
- Ye et al. 2019: métricas de visibilidade são mais precisas perto do limiar; mapa local de probabilidade — https://www.cl.cam.ac.uk/~rkm38/pdfs/ye2019visibilitymetric_vc.pdf
- Limiar como ponto da função psicométrica (75 % = 1 JND) — https://techreports.cs.unc.edu/papers/90-006.pdf ; https://arxiv.org/pdf/2410.09501
- Non-maximum suppression (GreedyNMS e o risco de aceitar/descartar errado) — https://arxiv.org/pdf/1705.02950
- Non-Max Merging (fundir em vez de descartar) — https://blog.roboflow.com/non-max-merging/
- Correlação de alarmes, causa raiz × sintoma — https://patents.google.com/patent/US6707795 ; rebaixar alertas de nós dependentes — https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/8890676
- Root cause analysis em teste visual (Applitools, Percy) — https://applitools.com/docs/eyes/concepts/reviewing-tests/root-cause-analysis ; https://www.browserstack.com/docs/percy/root-cause-analysis/overview
- Agrupamento de diferenças semelhantes e ruído de AA/subpixel — https://applitools.com/solutions/playwright/

Rodadas 1–3:

- pixelmatch: detecção de pixel de antialiasing por rampa de intensidade e diferença perceptual YIQ — https://github.com/mapbox/pixelmatch ; descrição do algoritmo: https://camoa.github.io/dev-guides/testing/visual-regression/pixelmatch/pixelmatch-algorithm/
- Vitest, visual regression: ambiente controlado e imagem de diferença como artefato de depuração — https://vitest.dev/guide/browser/visual-regression-testing
- "Stop trusting screenshots": o problema de alinhamento antes do diff, e afrouxar o limiar global como armadilha — https://dev.to/mihail_147bfaf4bbb8ec9949/stop-trusting-screenshots-why-visual-regression-monitoring-cries-wolf-and-how-to-fix-it-25j1
- ECC (Evangelidis & Psarakis, IEEE TPAMI 2008), registro paramétrico com pirâmide grosso→fino — https://sites.google.com/site/georgeevangelidis/ecc ; exemplo OpenCV: https://docs.opencv.org/4.1.0/dd/d93/samples_2cpp_2image_alignment_8cpp-example.html
- Correlação de fase e extensão log-polar (Fourier–Mellin) para escala/rotação — https://en.wikipedia.org/wiki/Phase_correlation
- Procrustes (melhor transformação de similaridade e resíduo) — https://en.wikipedia.org/wiki/Procrustes_analysis ; https://www.mathworks.com/help/stats/procrustes.html
- SSIM (Wang et al. 2004), mapa local em janela deslizante — https://www.cns.nyu.edu/~lcv/ssim ; janela local (scikit-image, 7 px): https://arxiv.org/pdf/2605.27132
- FLIP (NVIDIA, HPG 2020), mapa de erro por pixel como produto principal — https://research.nvidia.com/publication/flip
- Shape contexts (Belongie, Malik, Puzicha) — https://vision.ucsd.edu/sites/default/files/publications/pdfs/Matching%20Shapes.pdf
- Curvature Scale Space (Mokhtarian & Murase), curvatura de silhueta — https://math.ucdavis.edu/~saito/data/morphometrics/mokhtarian-murase_silhouett-obj-rec.pdf
- Métricas de silhueta humana (Hu, XOR, Chamfer), alinhamento como pré-requisito — https://library.cim.mcgill.ca/data/papers/apl/CRV2016.pdf
- Armadilhas de Hausdorff e distâncias de contorno — https://arxiv.org/pdf/2410.02630 ; distância local ponto a superfície em vez de número global: https://pmc.ncbi.nlm.nih.gov/articles/PMC4108711
- Look Into Person (LIP), avaliação por parte do corpo (IoU por classe) — https://arxiv.org/pdf/1703.05446
- Transformada de distância exata usada (sem link consultado): P. Felzenszwalb & D. Huttenlocher, "Distance Transforms of Sampled Functions", Theory of Computing, 2012.
