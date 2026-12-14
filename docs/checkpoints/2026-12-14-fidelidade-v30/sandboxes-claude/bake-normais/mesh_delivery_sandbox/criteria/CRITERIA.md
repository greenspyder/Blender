# Critérios pré-registrados (escritos antes de rodar)

Os números estão em `criteria.json`. `tools/lock_criteria.py` grava o sha256 deste arquivo e do JSON em
`results/criteria_lock.json` **antes** da primeira execução. O runner recusa veredito "PASSA" se o hash
mudou (marca `CRITERIO_ALTERADO`). Critério que se mostrar mal especificado é registrado em
`results/criteria_issues.md` e reportado — não reescrito.

## Definições operacionais das métricas

- **Erro de render**: imagens em códigos sRGB 0–255. "Antes" = shader procedural avaliado por pixel com
  supersampling 4×4 (verdade de referência). "Depois" = textura assada, amostragem trilinear com mip
  escolhido por derivada de UV, sem supersampling. `p99_abs` = percentil 99 de |Δ| por pixel (máx. dos 3
  canais). `max_local8` = máximo, sobre janelas 8×8 (passo 4), da média de |Δ| — "erro local máximo".
- **Contaminação de costura**: textura com canal de cobertura (1 dentro das ilhas e no padding, 0 no
  fundo). Pirâmide de mips por média 2×2. Para pontos 3D na borda de ilha, amostra-se a cobertura no mip k;
  contaminação = 1 − cobertura (fração de fundo misturada na cor).
- **Erro de espaço de cor**: rampa linear escura 0–0.2 armazenada em 8 bits (sRGB vs linear), decodificada
  e reencodada para exibição; erro máximo em códigos de exibição.
- **Sobrevivência de detalhe**: contraste retido = (contraste medido no render final)/(contraste autorado),
  no centro do detalhe. Sobrevive se ≥ 0.5.
- **Silhueta**: máscara de cobertura do render; IoU entre duas máscaras.
- **Redondeza R**: correlação de Pearson, sobre pixels das massas, entre luminância Lambert renderizada e a
  luminância de referência "intenção redonda" (geometria redonda + normal de esfera-proxy), média sobre 8
  direções de luz.
- **Fração de platô**: fração dos pixels das massas com |∇L| < 0.002/px e L > 0 (topo achatado = prateleira).
- **Contraste do sulco C_g**: (média de L em faixas laterais das massas − média de L na faixa central
  |x| < 0.01) / média lateral, sob a luz principal.
- **Vinco de profundidade**: máximo do Laplaciano do buffer de profundidade na faixa central (linha que
  um detector de contorno por profundidade desenharia).
- **Ilhas de banda**: componentes conexos (8-viz.) de cada banda de cel-shading dentro de cada massa.
- **Serrilhado de borda de banda**: perímetro da fronteira de banda / perímetro da mesma banda com
  normais de referência.
- **Rachaduras de contorno (casco invertido)**: pares de vértices coincidentes com normais de extrusão
  diferentes (abertura > 0 ao extrudar).
- **Desvio de normal**: ângulo entre normal fonte e normal após round-trip, por vértice, com
  correspondência por posição+UV quantizados.
- **Detector (Parte C2)**: sinaliza se qualquer vértice desviar > 0.5°, OU render `max_local8` > 3/255, OU
  qualquer diferença de inventário. Falso positivo = sinal em round-trip limpo.
