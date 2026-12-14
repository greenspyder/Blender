# refcompare — comparador de referência por região (Godot 4.7.2)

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
- **Veredito pela letra: NÃO PASSA em nenhuma das três rodadas** (v1, v2, v3). Detalhes e causas abaixo. A falha
  restante do v3 é um defeito plantado que **nem o oráculo enxerga** (mudança de 0,55 px por borda, abaixo do
  limiar declarado). Não reescrevi o critério depois de ver o resultado.

## Comando

```bash
# autoteste completo (DEV + TESTE + TESTE-2 + TESTE-3), saídas em res://results/godot/
godot --headless --path /caminho/do/projeto --script res://tools/refcompare/refcompare_selftest.gd -- --conjunto=todos

# um conjunto só: --conjunto=dev | teste | teste2 | teste3

# uso real: candidata contra referência (mesmo tamanho; enquadramento pode diferir)
godot --headless --path /caminho/do/projeto --script res://tools/refcompare/refcompare_cli.gd -- \
  --ref=/abs/ref.png --ref_ids=/abs/ref_ids.png --cand=/abs/cand.png --cand_ids=/abs/cand_ids.png --out=/abs/saida
```

O código de saída do autoteste é 0 se a paridade com o Python bater em todos os conjuntos, e 1 caso contrário.
O tempo não foi medido no Godot; minha estimativa é de alguns minutos para `todos` (GDScript puro, 240×480).

Espelho Python (para reproduzir as medições daqui): `cd tools/refcompare/python_mirror && python3 selftest.py teste3 ../../../results/python_mirror_v3`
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
- `tools/refcompare/python_mirror/`: espelho Python (`figure.py`, `compare.py`, `selftest.py`, `verdict.py`, `sweep.py`)
- `tools/refcompare/CRITERIOS.md`: critérios, casos e desvios, com data
- `results/python_mirror*/`: resultados das três rodadas (v1, v2, v3), com vereditos e pós-hoc separados

Não há componente temporal (são imagens estáticas), então a regra de validar em 60 s contínuos não se aplica aqui.

## Fontes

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
