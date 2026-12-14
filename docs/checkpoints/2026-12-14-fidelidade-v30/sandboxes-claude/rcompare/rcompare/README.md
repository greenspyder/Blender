# rcompare — comparação perceptual de renders por região

Ferramenta genérica (Python) para comparar uma imagem de referência com uma imagem atual — ou duas
pastas de frames — **sem se deixar enganar por médias**. Feita para testes de regressão visual de
renders (ex.: personagens com ragdoll no Godot 4.7.2), mas só trabalha com imagens: não depende do motor.

O que ela faz:

1. **FLIP por região** (mapa perceptual da NVIDIA), com regiões por retângulo nomeado ou máscara PNG.
   **SSIM** como segunda opinião. **LPIPS** é opcional (ver "Por que não LPIPS por padrão").
2. **Pior caso, não média**: para cada região, `mean`, `p95`, `p99`, `max`, `max_local`
   (máximo do erro médio numa janela k×k) e `frac_above` (fração de pixels com erro > τ).
3. **IoU de silhueta** por alfa ou por limiar sobre a cor de fundo.
4. **Sequências**: pastas pareadas por nome de arquivo, série temporal por região, pior frame destacado,
   máscaras por frame (`mask_dir`) para regiões que se movem.
5. **Limiares por região** num arquivo JSON/TOML fixado antes do teste (o relatório grava o sha256 dele);
   saída `report.md` + `report.json` + PNGs de mapa de erro; **exit code** 0 = PASS, 1 = FAIL, 2 = erro.

---

## Uso

```bash
pip install -r requirements.txt          # numpy, opencv-python-headless, scikit-image, matplotlib

# um par de imagens
python -m rcompare pair --ref ref.png --cur atual.png --config limiares.toml --out saida/

# regiões direto na linha de comando (px), sem arquivo
python -m rcompare pair --ref ref.png --cur atual.png --region rosto=868,124,184,184 --mask tronco=tronco.png

# sequência (frames com o mesmo nome nas duas pastas)
python -m rcompare seq --ref frames_ref/ --cur frames_atual/ --config limiares.toml --out saida/ --jobs 2
echo $?    # 0 PASS · 1 FAIL · 2 erro de entrada (arquivo faltando, tamanhos diferentes, falha interna)
```

Configuração comentada: [`examples/config.example.toml`](examples/config.example.toml).
Chaves de limiar têm a forma `metrica_estatistica` (`flip_p95`, `ssim_max_local`, …) e são **limites
superiores**; `silhouette.iou_min` é limite inferior. `thresholds.default` vale para todas as regiões e
cada região pode sobrescrever. A região `_imagem_inteira` é sempre incluída.

Saídas em `--out`: `report.md`, `report.json` (todas as estatísticas, limiares, config e sha256),
`errmap_flip.png`, `errmap_ssim.png`, `triptych.png` (ref | atual | FLIP), `silhouette.png`
(cinza = ambos, vermelho = só na referência, ciano = só no atual). Em sequências: `series.png` e
tríptico + silhueta só dos piores frames.

Capturando no Godot: [`godot/capture_frames.gd`](godot/capture_frames.gd) (viewport com fundo
transparente → PNG RGBA → silhueta por alfa) ou o Movie Maker com saída `.png` e `--fixed-fps`, que gera
uma sequência de PNGs com passo de tempo fixo. *(O script GDScript não foi executado neste ambiente.)*

---

## Fontes pesquisadas e o que tirei de cada uma

| Fonte | O que usei |
|---|---|
| Andersson et al., *FLIP: A Difference Evaluator for Alternating Images*, HPG 2020 — [artigo](https://research.nvidia.com/sites/default/files/node/3260/FLIP_Paper.pdf), [página](https://research.nvidia.com/publication/flip) | Algoritmo LDR-FLIP: filtro de sensibilidade ao contraste em YCxCz, HyAB com ajuste de Hunt, detecção de bordas/pontos, combinação `ΔE_c^(1−ΔE_f)`. Teste do xadrez vs. xadrez invertido (o FLIP deve dar ~0). |
| [NVlabs/flip](https://github.com/NVlabs/flip) e [flip-evaluator no PyPI](https://pypi.org/project/flip-evaluator/1.6/) | Constantes (a1, b1, a2, b2 por canal, qc = 0,7, pc = 0,4, pt = 0,95, qf = 0,5, σ = 0,082° e ppd ≈ 67) e estrutura da implementação de referência; o pacote oficial é usado automaticamente se estiver instalado. |
| Cópia da implementação de referência em [Image-GS/utils/flip.py](https://huggingface.co/spaces/blanchon/Image-GS/blob/main/utils/flip.py) | Conferência das constantes e da ordem das etapas (filtrar → linear RGB com clamp → L\*a\*b\* → Hunt → HyAB → remapeamento). |
| [LPIPS (PyPI)](https://pypi.org/project/lpips/) / [PerceptualSimilarity](https://github.com/richzhang/PerceptualSimilarity) | Dependências (torch + pesos pré-treinados); modo `spatial=True` dá um mapa por pixel, que é o que a análise por região precisa. |
| [pixelmatch README](https://raw.githubusercontent.com/mapbox/pixelmatch/main/README.md) e [guia de algoritmo](https://camoa.github.io/dev-guides/testing/visual-regression/pixelmatch/pixelmatch-algorithm/) | A ideia de que ruído espalhado (dithering, AA sub-pixel) não se concentra numa janela pequena e um defeito real se concentra → estatística `max_local`. Detecção de AA para não acusar bordas. |
| [Guia de limiares do pixelmatch](https://camoa.github.io/dev-guides/testing/visual-regression/pixelmatch/pixelmatch-tuning-recipes/) | Limiares diferentes para mesmo ambiente e para máquinas/SO diferentes → limiares por região e por projeto, não um número universal. |
| [Vitest — visual regression](https://vitest.dev/guide/browser/visual-regression-testing) e [DEV — "Stop trusting screenshots"](https://dev.to/mihail_147bfaf4bbb8ec9949/stop-trusting-screenshots-why-visual-regression-monitoring-cries-wolf-and-how-to-fix-it-25j1) | Fixar o ambiente de captura vale mais que qualquer limiar; relatório com imagem de diferença. |
| [Godot — Creating movies (4.7)](https://docs.godotengine.org/en/4.7/tutorials/animation/creating_movies.html) e [MovieWriter](https://docs.godotengine.org/ja/4.3/classes/class_moviewriter.html) | Captura determinística de sequências: saída PNG, `--fixed-fps` força delta constante. |
| Wang et al., *Image Quality Assessment: From Error Visibility to Structural Similarity*, IEEE TIP 2004 (via `skimage.metrics.structural_similarity`) | SSIM com janela gaussiana σ = 1,5 e covariância populacional, como no artigo. |

---

## Desenho escolhido e por quê

**FLIP reimplementado em numpy + OpenCV.** O pacote oficial `flip-evaluator` não pôde ser instalado
neste ambiente (sem rede para o pip). Reimplementei o LDR-FLIP a partir do artigo e da referência.
Os kernels 2D da referência são todos separáveis (gaussianas e derivadas de gaussiana; o canal BY é soma
de duas gaussianas), então uso `cv2.sepFilter2D` — mesmo resultado matemático, bem mais barato. Se o
`flip_evaluator` estiver instalado, `flip_backend = "auto"` passa a usá-lo.
**Limitação honesta:** não comparei bit a bit com o FLIP oficial; validei por propriedades (idêntica = 0;
xadrez de 1 px vs invertido ≈ 0; preto vs branco ≈ 0,967, que é o valor que a fórmula dá para ΔL = 100
sem diferença de bordas). Antes de usar em produção, rode `flip_backend = "official"` num par conhecido e
compare os mapas.

**Por que `max_local` além de max e p95.** O `max` de 1 pixel acusa qualquer pixel solto (AA, ruído);
o `p95` só enxerga defeitos que ocupam mais de 5 % da região. Um vinco tem poucas centenas de pixels
numa região de centenas de milhares — os números abaixo mostram o p95 em **0,000** para vincos de até
120 px. O `max_local` (máximo da média k×k, k = 5 por padrão) pega o vinco porque ele é *denso*, e fica
baixo para ruído espalhado. Os três (`max`, `max_local`, `p99`) e `frac_above` ficam no relatório;
o limiar decide qual reprova.

**Por que não LPIPS por padrão.** LPIPS exige PyTorch e pesos pré-treinados baixados na primeira
execução — centenas de MB, contra "dependências leves". Também não estava disponível aqui (sem torch).
Ficou como opção (`metrics = [..., "lpips"]`, modo espacial), **não testada neste ambiente**.
A segunda opinião padrão é SSIM (scikit-image), que é leve e dá mapa por pixel.

**Silhueta.** Alfa > 0,5 quando a imagem tem alfa; senão, distância por canal > `tolerance` da cor de
fundo (fixa ou mediana da borda da *referência* — a mesma cor é usada nas duas imagens).

**Sequências.** Pareamento por nome de arquivo; frame faltando ou sobrando = FAIL. Cada frame é
processado em um processo separado (`spawn`, OpenCV com 1 thread por processo); só os piores frames
têm mapas recalculados e salvos, para não escrever 100 PNGs de erro.

---

## Números medidos (`python tests/criteria.py`)

Todas as imagens são procedurais (`tests/synth.py`): um boneco sombreado 1920×1080 com textura e alfa.
Limiares do teste: `flip_mean ≤ 0,03`, `flip_p95 ≤ 0,15`, `flip_max_local ≤ 0,35` (rosto: 0,25), `iou_min = 0,98`.
Resultados brutos em `work/results.json` após rodar o script.

### Sanidade: imagem idêntica
Maior valor de qualquer estatística, qualquer métrica, qualquer região: **0,0**. IoU = **1,0**. PASS, exit 0.

### Vinco artificial no tronco (2 px de largura, 45 % mais escuro)
Região do tronco: 259×324 px ≈ 84 mil pixels.

| comprimento | média tronco | p95 | p99 | máx | máx local | média imagem inteira | reprovou por |
|---|---|---|---|---|---|---|---|
| 0 (sem vinco) | 0,0000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000000 | — |
| 15 px | 0,0011 | 0,000 | 0,000 | 0,720 | 0,579 | 0,000043 | `flip_max_local` |
| 30 px | 0,0020 | 0,000 | 0,008 | 0,746 | 0,599 | 0,000079 | `flip_max_local` |
| 60 px | 0,0037 | 0,000 | 0,085 | 0,753 | 0,614 | 0,000149 | `flip_max_local` |
| 120 px | 0,0071 | 0,000 | 0,276 | 0,755 | 0,614 | 0,000287 | `flip_max_local` |
| 240 px | 0,0125 | 0,019 | 0,467 | 0,754 | 0,615 | 0,000509 | `flip_max_local` |

Conclusão: a média quase não muda (imagem inteira: 0,00004–0,0005; tronco: < 0,013, abaixo do limite de
0,03 em todos os casos); `max` e `max_local` detectam desde 15 px. **O p95 *não* detecta vincos
pequenos** — só sai de zero quando o vinco passa de ~5 % da região. Por isso o limiar que pega vinco é o
de `max_local` (ou `max`), não o de p95.

### Falsos positivos: deslocamento sub-pixel do personagem inteiro e ruído
| mudança | tronco máx | tronco máx local | rosto máx local | IoU | veredito |
|---|---|---|---|---|---|
| ruído ±2/255 em todos os pixels | 0,052 | 0,041 | — | 1,000 | PASS |
| deslocamento 0,25 px | 0,195 | 0,143 | 0,117 | 0,9953 | PASS |
| deslocamento 0,5 px | 0,283 | 0,198 | 0,181 | 0,9908 | PASS |
| deslocamento 1,0 px | 0,394 | 0,303 | 0,274 | 0,9817 | FAIL (média do tronco 0,055; máx local do rosto 0,274 > 0,25) |

A margem entre jitter de AA (máx local ≤ 0,20 até 0,5 px) e um vinco de 15 px (0,58) é larga.
Deslocar o boneco inteiro em 1 px reprova — é uma mudança real, e o limite do rosto é o mais rígido.

### IoU de silhueta: deslocamento conhecido vs. conta à mão
| forma | deslocamento | esperado | medido | erro |
|---|---|---|---|---|
| retângulo 400×600 | 5 px em x | 395/405 = 0,975309 | 0,975309 | 0 |
| retângulo 400×600 | (3, 4) px | 0,972160 | 0,972160 | 0 |
| retângulo 400×600 | 20 px | 380/420 = 0,904762 | 0,904762 | 0 |
| retângulo, modo limiar de fundo (sem alfa) | 5 px | 0,975309 | 0,975309 | 0 |
| círculo r = 200 com AA (alfa > 0,5) | 5 px | 0,968668 (área da lente) | 0,968758 | 9×10⁻⁵ |
| círculo r = 200 com AA | 20 px | 0,880344 | 0,880627 | 2,8×10⁻⁴ |

Fórmulas: retângulo `(w−dx)(h−dy) / (2wh − (w−dx)(h−dy))`; círculo
`A = 2r²·acos(d/2r) − (d/2)·√(4r²−d²)`, `IoU = A / (2πr² − A)`. No círculo, a diferença vem da
rasterização da borda (o limiar de alfa quantiza a borda em pixels).

### Sanidade perceptual: xadrez de 1 px vs. o mesmo xadrez invertido
Diferença absoluta média = 1,0 (todo pixel trocou); FLIP médio = **0,0017**. Era o esperado pelo
artigo: nessa distância de visão as duas imagens parecem cinza uniforme.

### Custo (2 núcleos de CPU, sem GPU; mediana de 7 execuções)
| caso | tempo |
|---|---|
| par 1080p, FLIP + SSIM + estatísticas + IoU | **1 159 ms** (FLIP 695, SSIM 199, leitura de PNG 143, estatísticas 44) |
| par 1080p, só FLIP | **890 ms** |
| par 1080p com relatório e PNGs gravados | ~1,6 s |
| sequência 100 frames 1080p, só FLIP, 1 processo | **86 s** (864 ms/frame) |
| sequência 100 frames 1080p, só FLIP, 2 processos | **51 s** (508 ms/frame) |
| sequência 100 frames 1080p, FLIP + SSIM, 2 processos | **58 s** (583 ms/frame) |

Numa execução anterior com a máquina mais carregada, o par 1080p levou 1,37 s; considere ±20 %.

### Sequência: vinco nos frames 40–44 de 100, personagem em movimento (±120 px)
Tronco com máscara por frame (`mask_dir`). Resultado: tronco **FAIL** exatamente nos frames
`0040`–`0044`, pior frame `frame_0043.png` (máx local 0,615); rosto, quadril e silhueta PASS.

### Códigos de saída
| caso | exit |
|---|---|
| imagem idêntica | 0 |
| vinco | 1 |
| arquivo inexistente | 2 |
| tamanhos diferentes | 2 |
| sequência com vinco | 1 |

---

## Armadilhas encontradas

1. **Percentil 95 não pega vinco.** Medido acima: p95 = 0 até 120 px de vinco. Use `max_local`/`max`
   para defeitos finos e p95/média para defeitos espalhados.
2. **`max` de 1 pixel é frágil**: qualquer pixel de AA diferente o sobe. `max_local` (janela 5×5) é o
   meio-termo; ajuste `local_window` à espessura do menor defeito que importa.
3. **`fork` + OpenCV = deadlock.** A primeira versão usava `multiprocessing` com `fork` depois de o
   OpenCV iniciar suas threads; o processo travou com CPU em zero. Passei para `spawn`.
4. **`spawn` reexecuta o script principal** nos filhos: um script que chama `compare_sequence` sem
   `if __name__ == "__main__":` faz cada filho rodar o script inteiro de novo (aqui isso sobrescreveu
   arquivos no meio da leitura). Proteja seu script.
5. **Exceção não pode virar FAIL.** Na primeira versão um erro interno saía com código 1, igual a um
   FAIL. Agora todo erro sai com 2, para o pipeline distinguir "regressão" de "teste quebrado".
6. **Nunca redimensionar em silêncio.** Tamanhos diferentes → exit 2. Redimensionar inventa erro de
   reamostragem em toda borda.
7. **Bordas da imagem no filtro.** Com borda "replicar", o xadrez vs invertido dava erro 0,40 na borda;
   com reflexão (`BORDER_REFLECT_101`) caiu para 0,0017 em toda a imagem.
8. **Máscara estática em personagem que se move mede outra coisa.** Na sequência de teste o rosto e o
   quadril usam retângulos fixos enquanto o boneco anda ±120 px: o retângulo passa a cobrir fundo. Para
   movimento, exporte uma máscara por frame (ex.: um viewport de IDs/cores no Godot) e use `mask_dir`.
9. **Alfa precisa de composição antes do FLIP.** O FLIP não usa alfa; as imagens RGBA são compostas
   sobre `composite_bg` (alfa reto). Se o Godot salvar alfa pré-multiplicado, a composição muda.
10. **Determinismo da captura**: TAA, FSR, ruído temporal, física não determinística e delta variável
    geram diferenças que nenhum limiar resolve. Para ragdolls, capture com `--fixed-fps` e semente fixa.
11. **ppd importa.** O FLIP assume uma distância de visão (67 px/grau por padrão). Valores menores
    escondem detalhe fino; ao comparar números entre projetos, fixe o mesmo `ppd`.

---

## Estrutura

```
rcompare/flip.py      LDR-FLIP (numpy + cv2), backend oficial opcional
rcompare/metrics.py   leitura, silhueta/IoU, máscaras, estatísticas, SSIM, LPIPS opcional
rcompare/core.py      par, sequência, config, veredito
rcompare/report.py    Markdown, JSON, mapas de erro, gráfico de série
rcompare/cli.py       CLI (python -m rcompare)
tests/synth.py        imagens procedurais
tests/criteria.py     reproduz todos os números deste README
examples/             configuração comentada
godot/                script de captura de exemplo
```
